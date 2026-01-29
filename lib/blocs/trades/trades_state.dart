import 'package:equatable/equatable.dart';
import 'package:peanut/models/trade_model.dart';

abstract class TradesState extends Equatable {
  @override
  List<Object?> get props => [];
}

class TradesInitial extends TradesState {}

class TradesLoading extends TradesState {}

class TradesLoaded extends TradesState {
  final List<Trade> trades;
  final double totalProfit;

  TradesLoaded(this.trades, this.totalProfit);

  @override
  List<Object?> get props => [trades, totalProfit];
}

class TradesError extends TradesState {
  final String message;
  TradesError(this.message);

  @override
  List<Object?> get props => [message];
}
