import 'package:blocc/core/routers/router_name.dart';
import 'package:blocc/features/auth/presentation/pages/login/login_page.dart';
import 'package:blocc/features/home/presentation/pages/home_page.dart';
import 'package:blocc/features/slash/presentation/pages/slash_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RouterCustom {
  static final router = GoRouter(
    initialLocation: RouterName.slash,
    routes: [
      GoRoute(path: RouterName.slash, builder: (context, state) => SlashPage()),
      GoRoute(
        path: RouterName.home,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: RouterName.login,
        builder: (context, state) => const LoginPage(),
      ),
    ],
    errorBuilder: (context, state) =>
        Scaffold(body: Center(child: Text('Route error: ${state.error}'))),
    debugLogDiagnostics: true,
    redirect: (context, state) {
      print('Navigating to: ${state.uri.path}');
      return null;
    },
  );
}
