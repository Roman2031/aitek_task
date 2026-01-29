import 'package:equatable/equatable.dart';

abstract class TradesEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadTrades extends TradesEvent {
  final String login;
  final String token;

  LoadTrades(this.login, this.token);

  @override
  List<Object?> get props => [login, token];
}

class RefreshTrades extends TradesEvent {
  final String login;
  final String token;

  RefreshTrades(this.login, this.token);

  @override
  List<Object?> get props => [login, token];
}
