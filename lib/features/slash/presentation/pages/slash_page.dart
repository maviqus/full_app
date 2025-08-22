import 'package:blocc/core/routers/router_name.dart';
import 'package:blocc/features/slash/presentation/cubit/slash_cubit.dart';
import 'package:blocc/features/slash/presentation/pages/slash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SlashPage extends StatelessWidget {
  const SlashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SlashCubit(),
      child: BlocListener<SlashCubit, SlashState>(
        listener: (context, state) {
          print('SlashPage: State changed to ${state.runtimeType}');

          if (state is UnAuthorization) {
            print('SlashPage: Navigating to login');
            Future.microtask(() => context.go(RouterName.login));
          }
          if (state is Authorization) {
            print('SlashPage: Navigating to home');
            Future.microtask(() => context.go(RouterName.home));
          }
          if (state is SlashError) {
            print('SlashPage: Error occurred: ${state.message}');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: const SlashScreen(),
      ),
    );
  }
}
