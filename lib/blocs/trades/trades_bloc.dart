import 'package:bloc/bloc.dart';
import 'trades_event.dart';
import 'trades_state.dart';
import 'package:peanut/repositories/trades_repository.dart';
import 'package:peanut/services/api_client.dart';

class TradesBloc extends Bloc<TradesEvent, TradesState> {
  final TradesRepository repository;

  TradesBloc({required this.repository}) : super(TradesInitial()) {
    on<LoadTrades>(_onLoad);
    on<RefreshTrades>(_onRefresh);
  }

  Future<void> _onLoad(LoadTrades event, Emitter<TradesState> emit) async {
    emit(TradesLoading());
    try {
      final trades = await repository.fetchTrades(event.login, event.token);
      final total = trades.fold(0.0, (sum, t) => sum + t.profit);
      emit(TradesLoaded(trades, total));
    } catch (e) {
      if (e is ApiException) {
        emit(TradesError(e.message));
      } else {
        emit(TradesError('Failed to load trades'));
      }
    }
  }

  Future<void> _onRefresh(RefreshTrades event, Emitter<TradesState> emit) async {
    try {
      final trades = await repository.fetchTrades(event.login, event.token);
      final total = trades.fold(0.0, (sum, t) => sum + t.profit);
      emit(TradesLoaded(trades, total));
    } catch (e) {
      if (e is ApiException) {
        emit(TradesError(e.message));
      } else {
        emit(TradesError('Failed to refresh trades'));
      }
    }
  }
}
