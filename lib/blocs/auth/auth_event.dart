import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AppStarted extends AuthEvent {}

class LoggedIn extends AuthEvent {
  final String login;
  final String token;

  LoggedIn(this.login, this.token);

  @override
  List<Object?> get props => [login, token];
}

class LoggedOut extends AuthEvent {}
