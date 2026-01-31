import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object> get props => [];
}

class FetchProfile extends ProfileEvent {
  final String login;
  final String token;

  const FetchProfile({required this.login, required this.token});

  @override
  List<Object> get props => [login, token];
}
