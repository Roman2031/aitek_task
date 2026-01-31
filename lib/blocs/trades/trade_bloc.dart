import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peanut/repositories/trade_repository.dart';
import 'package:peanut/blocs/trades/trade_event.dart';
import 'package:peanut/blocs/trades/trade_state.dart';
import 'package:peanut/services/api_client.dart';

class TradeBloc extends Bloc<TradeEvent, TradeState> {
  final TradeRepository tradeRepository;

  TradeBloc({required this.tradeRepository}) : super(TradesInitial()) {
    on<FetchTrades>(_onFetchTrades);
  }

  Future<void> _onFetchTrades(FetchTrades event, Emitter<TradeState> emit) async {
    emit(TradesLoading());
    try {
      final trades = await tradeRepository.getOpenTrades(event.login, event.token);
      
      double total = 0.0;
      for (final trade in trades) {
        final profitRaw = trade['profit'];
        double p = 0.0;
        if (profitRaw is num) {
          p = profitRaw.toDouble();
        } else {
          p = double.tryParse(profitRaw?.toString() ?? '') ?? 0.0;
        }
        total += p;
      }

      emit(TradesLoaded(trades: trades, totalProfit: total));
    } on ApiException catch (e) {
      emit(TradesError(message: e.message ?? 'Failed to load trades'));
    } catch (_) {
      emit(const TradesError(message: 'An unexpected error occurred'));
    }
  }
}
