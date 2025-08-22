import 'package:bloc/bloc.dart';
import 'package:blocc/di.dart';
import 'package:blocc/features/auth/domain/entities/user_entity.dart';
import 'package:blocc/features/auth/domain/usecases/sign_in_anonymous_usecase.dart';
import 'package:blocc/features/auth/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:blocc/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:blocc/features/auth/domain/repositories/auth_repository.dart';
import 'dart:async';

// Events
abstract class AuthEvent {}

class SignInWithGoogleEvent extends AuthEvent {}

class SignOutEvent extends AuthEvent {}

class CheckAuthStateEvent extends AuthEvent {}

// States
abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}
// enum { Loading , }

class AuthAuthenticated extends AuthState {
  final UserEntity user;
  AuthAuthenticated(this.user);
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

class AuthCubit extends Cubit<AuthState> {
  final SignInWithGoogleUseCase _signInWithGoogleUseCase;
  final SignOutUseCase _signOutUseCase;
  final AuthRepository _authRepository;
  late final StreamSubscription<UserEntity?> _authSubscription;

  AuthCubit({
    required SignInWithGoogleUseCase signInWithGoogleUseCase,
    required SignOutUseCase signOutUseCase,
    required AuthRepository authRepository,
  }) : _signInWithGoogleUseCase = signInWithGoogleUseCase,
       _signOutUseCase = signOutUseCase,
       _authRepository = authRepository,
       super(AuthInitial()) {
    print('AuthCubit: Constructor called');
    _authSubscription = _authRepository.authStateChanges.listen((
      UserEntity? user,
    ) {
      try {
        print('AuthCubit: authStateChanges listener triggered');
        if (user != null) {
          emit(AuthAuthenticated(user));
        } else {
          emit(AuthUnauthenticated());
        }
      } catch (e) {
        print('Error in auth state listener: $e');
        emit(AuthError('Lỗi cập nhật trạng thái đăng nhập'));
      }
    });
  }

  @override
  Future<void> close() async {
    print('AuthCubit: Closing and cancelling subscription');
    await _authSubscription.cancel();
    return super.close();
  }

  Future<void> signInWithGoogle() async {
    try {
      // Wrap everything in try-catch to prevent any crashes
      emit(AuthLoading());
      print('AuthCubit: Starting Google Sign-In...');

      final result = await _signInWithGoogleUseCase().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          print('AuthCubit: Google Sign-In timeout after 30 seconds');
          return null;
        },
      );

      if (result != null) {
        print('AuthCubit: Sign-In successful for ${result.displayName}');
        emit(AuthAuthenticated(result));
      } else {
        print('AuthCubit: Sign-In failed or cancelled');
        emit(AuthError('Đăng nhập bị hủy hoặc thất bại'));
      }
    } catch (e, stackTrace) {
      print('AuthCubit: Error during sign-in: $e');
      print('AuthCubit: Stack trace: $stackTrace');
      // Always emit error state, never let exception bubble up
      emit(AuthError('Lỗi đăng nhập: ${e.toString()}'));
    }
  }

  Future<void> signOut() async {
    try {
      emit(AuthLoading());
      print('AuthCubit: Starting sign out...');

      await _signOutUseCase();
      print('AuthCubit: Sign out completed');
      emit(AuthUnauthenticated());
    } catch (e) {
      print('AuthCubit: Error during sign out: $e');
      emit(AuthError('Lỗi đăng xuất: ${e.toString()}'));
    }
  }

  void checkAuthState() {
    try {
      final user = _authRepository.getCurrentUser();
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      print('AuthCubit: Error checking auth state: $e');
      emit(AuthError('Lỗi kiểm tra trạng thái đăng nhập'));
    }
  }

  Future<void> signInWithAnonymous() async {
    try {
      emit(AuthLoading());
      print("Auth Cubit: Starting Anonymous sign in");

      final UserEntity? result = await sl<SignInWithAnonymousUseCase>()
          .call()
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              print('AuthCubit: Anonymous Sign-In timeout after 30 seconds');
              return null;
            },
          );

      if (result != null) {
        print("Auth Cubit: Sign in Anonymous success for ${result.id}");
        emit(AuthAuthenticated(result));
      } else {
        print("Auth Cubit: Sign in Anonymous failed");
        emit(AuthError("Đăng nhập ẩn danh thất bại"));
      }
    } catch (e, stackTrace) {
      print("AuthCubit: Sign in Anonymous error: $e");
      print("AuthCubit: Stack trace: $stackTrace");
      // Always emit error state, never let exception bubble up
      emit(AuthError("Lỗi đăng nhập ẩn danh: ${e.toString()}"));
    }
  }
}
