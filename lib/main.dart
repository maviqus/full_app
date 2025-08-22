import 'dart:async';
import 'package:blocc/di.dart';
import 'package:blocc/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:blocc/core/routers/router_custom.dart';
import 'package:blocc/features/auth/auth.dart';
import 'package:blocc/features/slash/presentation/cubit/slash_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() {
  runZonedGuarded(
    () async {
      try {
        print('Main: Starting app initialization...');
        WidgetsFlutterBinding.ensureInitialized();
        print('Main: Flutter binding initialized');

        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
        await setup();

        runApp(const MyApp());
        print('Main: runApp called');
        print('Main: App started successfully');
      } catch (e) {
        print('Main: Error during app initialization: $e');
        rethrow;
      }
    },
    (error, stackTrace) {
      print('Application error: $error');
      print('Stack trace: $stackTrace');
    },
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SlashCubit>(create: (_) => SlashCubit()),
        BlocProvider<AuthCubit>(
          create: (_) {
            final authRepository = sl<AuthRepository>();
            final signInWithGoogleUseCase = sl<SignInWithGoogleUseCase>();
            final signOutUseCase = sl<SignOutUseCase>();

            return AuthCubit(
              signInWithGoogleUseCase: signInWithGoogleUseCase,
              signOutUseCase: signOutUseCase,
              authRepository: authRepository,
            );
          },
        ),
      ],
      child: MaterialApp.router(
        title: 'Blocc App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        routerConfig: RouterCustom.router,
        debugShowCheckedModeBanner: true,
      ),
    );
  }
}
