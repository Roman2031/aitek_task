import 'package:equatable/equatable.dart';
import 'package:peanut/models/acount_model.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();
  
  @override
  List<Object> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final AccountModel account;
  final String phoneLastFour;

  const ProfileLoaded({required this.account, required this.phoneLastFour});

  @override
  List<Object> get props => [account, phoneLastFour];
}

class ProfileError extends ProfileState {
  final String message;

  const ProfileError({required this.message});

  @override
  List<Object> get props => [message];
}
