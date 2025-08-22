import 'package:blocc/features/auth/auth.dart';
import 'package:blocc/features/auth/domain/usecases/sign_in_anonymous_usecase.dart';
// import removed: 'package:blocc/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';

final sl = GetIt.instance;

Future<void> setup() async {
  // services

  final googleSignIn = GoogleSignIn(
    scopes: const ['email', 'profile'],
    serverClientId:
        '430225860662-8cqu6gj9ppksfu030ib05au7c3pl9l52.apps.googleusercontent.com',
  );

  final localDataSource = AuthLocalDataSourceImpl();
  final remoteDataSource = AuthRemoteDataSourceImpl();
  sl.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(
      googleSignIn: googleSignIn,
      localDataSource: localDataSource,
      remoteDataSource: remoteDataSource,
    ),
  );
  // Usecases đăng nhập
  sl.registerLazySingleton<SignInWithGoogleUseCase>(
    () => SignInWithGoogleUseCase(),
  );
  sl.registerLazySingleton<SignInWithAnonymousUseCase>(
    () => SignInWithAnonymousUseCase(),
  );

  // Usecases
  sl.registerLazySingleton<SignOutUseCase>(
    () => SignOutUseCase(sl<AuthRepository>()),
  );

  // respo

  // usecase
}
