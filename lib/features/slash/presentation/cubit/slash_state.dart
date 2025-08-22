part of 'slash_cubit.dart';

sealed class SlashState {}

final class SlashInitial extends SlashState {}

final class UnAuthorization extends SlashState {}

final class Authorization extends SlashState {}
