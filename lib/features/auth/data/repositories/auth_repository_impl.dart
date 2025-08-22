import 'dart:async';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:blocc/features/auth/domain/entities/user_entity.dart';
import 'package:blocc/features/auth/domain/repositories/auth_repository.dart';
import 'package:blocc/features/auth/data/models/user_model.dart';
import 'package:blocc/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:blocc/features/auth/data/datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final GoogleSignIn _googleSignIn;
  final AuthLocalDataSource _localDataSource;
  final StreamController<UserEntity?> _authStateController;
  final AuthRemoteDataSource? _remoteDataSource;
  UserEntity? _currentUser;

  AuthRepositoryImpl({
    required GoogleSignIn googleSignIn,
    required AuthLocalDataSource localDataSource,
    AuthRemoteDataSource? remoteDataSource,
  }) : _googleSignIn = googleSignIn,
       _localDataSource = localDataSource,
       _remoteDataSource = remoteDataSource,
       _authStateController = StreamController<UserEntity?>.broadcast() {
    _initializeAuthState();
  }

  void _initializeAuthState() async {
    try {
      print('AuthRepository: Initializing auth state...');
      print('AuthRepository: Calling getUser...');
      final currentUser = await _localDataSource.getUser().timeout(
        const Duration(seconds: 5),
      );
      print('AuthRepository: getUser returned');

      print(
        'AuthRepository: Auth state initialized, user: ${currentUser?.displayName ?? 'null'}',
      );
      _currentUser = currentUser;
      _authStateController.add(currentUser);
    } catch (e) {
      print('Error initializing auth state: $e');
      _currentUser = null;
      _authStateController.add(null);
    }
  }

  @override
  Future<UserEntity?> signInWithGoogle() async {
    try {
      print('Starting Google Sign-In process...');
      print('Platform: ${Platform.operatingSystem}');

      // Add timeout to the entire Google Sign-In process
      final Future<UserEntity?> signInFuture = () async {
        // Check platform and handle accordingly
        if (Platform.isIOS) {
          print('iOS detected - Attempting real Google Sign-In');
          return await _attemptRealGoogleSignIn();
        } else if (Platform.isAndroid) {
          print('Android detected - Attempting real Google Sign-In');
          return await _attemptRealGoogleSignIn();
        } else {
          print('Other platform detected - Using test mode');
          return await _createMockUser('Test User', 'test@example.com');
        }
      }();

      final result = await signInFuture.timeout(
        Duration(seconds: 45),
        onTimeout: () {
          print('Google Sign-In process timed out after 45 seconds');
          throw TimeoutException(
            'Overall sign-in timeout',
            Duration(seconds: 45),
          );
        },
      );

      return result;
    } on TimeoutException catch (e) {
      print('Google Sign-In process timed out: ${e.message}');
      print('Creating timeout fallback user to prevent app crash');
      return await _createMockUser(
        'Timeout User (${Platform.operatingSystem})',
        'timeout.${Platform.operatingSystem.toLowerCase()}@example.com',
      );
    } catch (e) {
      print('Error in signInWithGoogle: $e');
      print('Error type: ${e.runtimeType}');

      if (e.toString().contains('network')) {
        print('Network error detected');
      } else if (e.toString().contains('cancelled')) {
        print('User cancelled the sign-in');
      } else if (e.toString().contains('popup')) {
        print('Popup blocked error');
      }

      // For development: create mock user instead of crashing app
      print('Creating fallback mock user to prevent app crash');
      return await _createMockUser(
        'Fallback User (${Platform.operatingSystem})',
        'fallback.${Platform.operatingSystem.toLowerCase()}@example.com',
      );
    }
  }

  Future<UserEntity?> _attemptRealGoogleSignIn() async {
    try {
      print('Attempting real Google Sign-In...');

      // Add timeout to prevent hanging
      final GoogleSignInAccount? googleUser = await _googleSignIn
          .signIn()
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              print('Google Sign-In timed out after 30 seconds');
              return null;
            },
          );

      if (googleUser == null) {
        print(
          'User cancelled Google Sign-In or sign-in failed (googleUser is null)',
        );
        print(
          'Possible causes: SHA1 misconfiguration, Google Play Services issue, or user cancelled.',
        );
        throw Exception('Google Sign-In failed or cancelled.');
      }
      // Exchange Google tokens for Firebase credential
      final googleAuth = await googleUser.authentication.timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          print('Google authentication timeout after 15 seconds');
          throw TimeoutException(
            'Google auth timeout',
            const Duration(seconds: 15),
          );
        },
      );

      print('Google auth tokens received:');
      print('  idToken: ${googleAuth.idToken != null ? "Present" : "NULL"}');
      print(
        '  accessToken: ${googleAuth.accessToken != null ? "Present" : "NULL"}',
      );

      if (googleAuth.idToken == null) {
        print('CRITICAL: idToken is null - Firebase Auth will fail');
        print(
          'Check: serverClientId is set correctly in GoogleSignIn configuration',
        );
        throw Exception(
          'Google idToken is null. Check serverClientId and Firebase config.',
        );
      }

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );

      print('Attempting Firebase Authentication with Google credential...');
      UserCredential userCred = await FirebaseAuth.instance
          .signInWithCredential(credential)
          .timeout(
            const Duration(seconds: 20),
            onTimeout: () {
              print('Firebase sign-in timed out after 20 seconds');
              throw TimeoutException(
                'Firebase auth timeout',
                const Duration(seconds: 20),
              );
            },
          );
      print('✅ Firebase Authentication SUCCESS!');

      final firebaseUser = userCred.user;
      if (firebaseUser == null) {
        print('❌ Firebase returned null user after successful authentication');
        throw Exception('Firebase returned null user.');
      }

      print('✅ Firebase user obtained: ${firebaseUser.uid}');
      print('  Display name: ${firebaseUser.displayName}');
      print('  Email: ${firebaseUser.email}');
      print('  Is anonymous: ${firebaseUser.isAnonymous}');

      // Map FirebaseUser to our UserModel
      final userModel = UserModel(
        id: firebaseUser.uid,
        displayName: firebaseUser.displayName ?? 'Google User',
        email: firebaseUser.email,
        photoURL: firebaseUser.photoURL,
        isAnonymous: firebaseUser.isAnonymous,
      );

      print('Saving user locally and updating auth state...');
      // Save locally and update state
      await _localDataSource.saveUser(userModel);
      _currentUser = userModel;
      _authStateController.add(userModel);

      // Upsert to Firestore (best-effort)
      try {
        await _remoteDataSource?.upsertUser(userModel);
        print('✅ User profile saved to Firestore');
      } catch (e) {
        print('⚠️ Failed to save user to Firestore: $e');
      }

      print(
        '🎉 Google Sign-In completed successfully! User should now appear in Firebase Authentication.',
      );
      return userModel;
    } catch (e, stackTrace) {
      print('Real Google Sign-In failed: $e');
      print('Stack trace: $stackTrace');
      // Show error in UI via AuthError
      _authStateController.add(null);
      throw Exception('Google Sign-In error: ${e.toString()}');
    }
  }

  Future<UserEntity?> _createMockUser(String displayName, String email) async {
    print('Creating mock user: $displayName');

    final mockUser = UserModel(
      id: 'mock_user_${DateTime.now().millisecondsSinceEpoch}',
      displayName: displayName,
      email: email,
      photoURL: null,
    );

    print('Mock user created: ${mockUser.displayName}');

    await _localDataSource.saveUser(mockUser);
    print('Mock user saved to local storage');

    _currentUser = mockUser;
    _authStateController.add(mockUser);
    print('Auth state updated with mock user');

    try {
      await _remoteDataSource?.upsertUser(mockUser);
      print('Mock user upserted to Firestore');
    } catch (e) {
      print('Failed to upsert mock user to Firestore: $e');
    }

    return mockUser;
  }

  @override
  Future<void> signOut() async {
    try {
      print('Starting sign out process...');

      await Future.wait([
        _googleSignIn.signOut(),
        _localDataSource.clearUser(),
      ]);

      _currentUser = null;
      _authStateController.add(null);
      print('Sign out completed successfully');
    } catch (e) {
      print('Error signing out: $e');
      try {
        await _localDataSource.clearUser();
        _authStateController.add(null);
      } catch (clearError) {
        print('Error clearing local data: $clearError');
      }
    }
  }

  @override
  UserEntity? getCurrentUser() {
    return _currentUser;
  }

  @override
  Stream<UserEntity?> get authStateChanges => _authStateController.stream;

  void dispose() {
    _authStateController.close();
  }

  @override
  Future<UserEntity?> signInAnonymous() async {
    try {
      final userCredential = await FirebaseAuth.instance.signInAnonymously();
      final firebaseUser = userCredential.user;

      if (firebaseUser != null) {
        final user = UserModel(
          id: firebaseUser.uid,
          displayName: "Người dùng ẩn danh",
          email: null,
          isAnonymous: true,
        );

        await _localDataSource.saveUser(user);
        _authStateController.add(user);

        print('Đăng nhập ẩn danh thành công. UID: ${user.id}');

        try {
          await _remoteDataSource?.upsertUser(user);
          print('Anonymous user upserted to Firestore');
        } catch (e) {
          print('Failed to upsert anonymous user to Firestore: $e');
        }
        return user;
      } else {
        print('FirebaseAuth trả về user null.');
        return null;
      }
    } catch (e) {
      print("Đăng nhập ẩn danh thất bại: $e");
      return null;
    }
  }

  @override
  Future<UserEntity?> signInWithGitHub() async {
    print('AuthRepository: signInWithGitHub called but not implemented.');
    return null;
  }
}
