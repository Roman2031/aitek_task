import 'package:equatable/equatable.dart';

abstract class TradeEvent extends Equatable {
  const TradeEvent();

  @override
  List<Object> get props => [];
}

class FetchTrades extends TradeEvent {
  final String login;
  final String token;

  const FetchTrades({required this.login, required this.token});
  
  @override
  List<Object> get props => [login, token];
}
