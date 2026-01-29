import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthUninitialized extends AuthState {}

class AuthAuthenticated extends AuthState {
  final String login;
  final String token;

  AuthAuthenticated(this.login, this.token);

  @override
  List<Object?> get props => [login, token];
}

class AuthUnauthenticated extends AuthState {}

class AuthLoading extends AuthState {}
