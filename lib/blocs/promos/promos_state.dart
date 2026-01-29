import 'package:equatable/equatable.dart';
import 'package:peanut/models/promo_model.dart';

abstract class PromosState extends Equatable {
  @override
  List<Object?> get props => [];
}

class PromosInitial extends PromosState {}

class PromosLoading extends PromosState {}

class PromosLoaded extends PromosState {
  final List<Promo> promos;

  PromosLoaded(this.promos);

  @override
  List<Object?> get props => [promos];
}

class PromosError extends PromosState {
  final String message;
  PromosError(this.message);

  @override
  List<Object?> get props => [message];
}
