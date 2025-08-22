import 'package:blocc/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity?> signInWithGoogle();
  Future<void> signOut();
  UserEntity? getCurrentUser();
  Stream<UserEntity?> get authStateChanges;
  Future<UserEntity?> signInAnonymous();
  Future<UserEntity?> signInWithGitHub();
}
