import 'package:blocc/di.dart';
import 'package:blocc/features/auth/domain/entities/user_entity.dart';
import 'package:blocc/features/auth/domain/repositories/auth_repository.dart';

class SignInWithAnonymousUseCase {
  Future<UserEntity?> call() async {
    return await sl<AuthRepository>().signInAnonymous();
  }
}
