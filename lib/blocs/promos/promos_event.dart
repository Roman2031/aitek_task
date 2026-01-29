import 'package:equatable/equatable.dart';

abstract class PromosEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadPromos extends PromosEvent {}

class RefreshPromos extends PromosEvent {}
