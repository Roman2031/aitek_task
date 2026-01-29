import 'package:bloc/bloc.dart';
import 'promos_event.dart';
import 'promos_state.dart';
import 'package:peanut/repositories/promos_repository.dart';
import 'package:peanut/services/api_client.dart';

class PromosBloc extends Bloc<PromosEvent, PromosState> {
  final PromosRepository repository;

  PromosBloc({required this.repository}) : super(PromosInitial()) {
    on<LoadPromos>(_onLoad);
    on<RefreshPromos>(_onRefresh);
  }

  Future<void> _onLoad(LoadPromos event, Emitter<PromosState> emit) async {
    emit(PromosLoading());
    try {
      final promos = await repository.fetchPromos();
      emit(PromosLoaded(promos));
    } catch (e) {
      if (e is ApiException) {
        emit(PromosError(e.message));
      } else {
        emit(PromosError('Failed to load promos'));
      }
    }
  }

  Future<void> _onRefresh(RefreshPromos event, Emitter<PromosState> emit) async {
    try {
      final promos = await repository.fetchPromos();
      emit(PromosLoaded(promos));
    } catch (e) {
      if (e is ApiException) {
        emit(PromosError(e.message));
      } else {
        emit(PromosError('Failed to refresh promos'));
      }
    }
  }
}
