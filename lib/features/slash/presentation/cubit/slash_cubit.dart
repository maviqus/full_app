import 'package:bloc/bloc.dart';

// States
abstract class SlashState {}

class SlashInitial extends SlashState {}

class SlashLoading extends SlashState {}

class Authorization extends SlashState {}

class UnAuthorization extends SlashState {}

class SlashError extends SlashState {
  final String message;
  SlashError(this.message);
}

class SlashCubit extends Cubit<SlashState> {
  SlashCubit() : super(SlashInitial());

  Future<void> initApp() async {
    try {
      print('SlashCubit: Starting ...');
      emit(SlashLoading());

      await Future.delayed(const Duration(seconds: 2));
      print('SlashCubit: delay 2s');

      print('SlashCubit:loi');
      emit(UnAuthorization());
    } catch (e) {
      print('SlashCubit: Error during initialization: $e');
      emit(SlashError('Lỗi khởi tạo ứng dụng: ${e.toString()}'));

      await Future.delayed(const Duration(seconds: 1));
      emit(UnAuthorization());
    }
  }
}
