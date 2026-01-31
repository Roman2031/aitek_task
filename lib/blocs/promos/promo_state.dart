import 'package:equatable/equatable.dart';
import 'package:peanut/models/promo_model.dart';

abstract class PromoState extends Equatable {
  const PromoState();
  
  @override
  List<Object> get props => [];
}

class PromosInitial extends PromoState {}

class PromosLoading extends PromoState {}

class PromosLoaded extends PromoState {
  final List<Promo> promos;

  const PromosLoaded({required this.promos});

  @override
  List<Object> get props => [promos];
}

class PromosError extends PromoState {
  final String message;

  const PromosError({required this.message});

  @override
  List<Object> get props => [message];
}
