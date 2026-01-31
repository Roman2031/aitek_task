import 'package:equatable/equatable.dart';

abstract class TradeState extends Equatable {
  const TradeState();
  
  @override
  List<Object> get props => [];
}

class TradesInitial extends TradeState {}

class TradesLoading extends TradeState {}

class TradesLoaded extends TradeState {
  final List<Map<String, dynamic>> trades;
  final double totalProfit;

  const TradesLoaded({required this.trades, required this.totalProfit});

  @override
  List<Object> get props => [trades, totalProfit];
}

class TradesError extends TradeState {
  final String message;

  const TradesError({required this.message});

  @override
  List<Object> get props => [message];
}
