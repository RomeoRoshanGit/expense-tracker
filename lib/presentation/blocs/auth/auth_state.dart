import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class OtpSent extends AuthState {
  final String phone;
  final String correctOtp;
  final bool userExists;
  final String? nickname;
  final String tempToken;

  const OtpSent({
    required this.phone,
    required this.correctOtp,
    required this.userExists,
    this.nickname,
    required this.tempToken,
  });

  @override
  List<Object?> get props => [phone, correctOtp, userExists, nickname, tempToken];
}

class AuthFailure extends AuthState {
  final String message;
  const AuthFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class AuthNeedsNickname extends AuthState {
  final String phone;
  final String tempToken;

  const AuthNeedsNickname({required this.phone, required this.tempToken});

  @override
  List<Object?> get props => [phone, tempToken];
}

class AuthAuthenticated extends AuthState {
  final String? nickname;
  const AuthAuthenticated({this.nickname});

  @override
  List<Object?> get props => [nickname];
}

class AuthUnauthenticated extends AuthState {}
