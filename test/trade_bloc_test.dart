import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:peanut/blocs/trades/trade_bloc.dart';
import 'package:peanut/blocs/trades/trade_event.dart';
import 'package:peanut/blocs/trades/trade_state.dart';
import 'package:peanut/repositories/trade_repository.dart';
import 'package:peanut/services/api_client.dart';

class MockTradeRepository extends Mock implements TradeRepository {}

void main() {
  group('TradeBloc', () {
    late TradeRepository tradeRepository;

    setUp(() {
      tradeRepository = MockTradeRepository();
    });

    test('initial state is TradesInitial', () {
      expect(TradeBloc(tradeRepository: tradeRepository).state, TradesInitial());
    });

    blocTest<TradeBloc, TradeState>(
      'emits [TradesLoading, TradesLoaded] when FetchTrades is successful',
      build: () {
        when(() => tradeRepository.getOpenTrades(any(), any()))
            .thenAnswer((_) async => [
                  {'id': 1, 'profit': 100.0},
                  {'id': 2, 'profit': 50.0}
                ]);
        return TradeBloc(tradeRepository: tradeRepository);
      },
      act: (bloc) => bloc.add(const FetchTrades(login: '123', token: 'token')),
      expect: () => [
        TradesLoading(),
        const TradesLoaded(trades: [
          {'id': 1, 'profit': 100.0},
          {'id': 2, 'profit': 50.0}
        ], totalProfit: 150.0),
      ],
    );

    blocTest<TradeBloc, TradeState>(
      'emits [TradesLoading, TradesError] when FetchTrades fails',
      build: () {
        when(() => tradeRepository.getOpenTrades(any(), any()))
            .thenThrow(ApiException('Network error'));
        return TradeBloc(tradeRepository: tradeRepository);
      },
      act: (bloc) => bloc.add(const FetchTrades(login: '123', token: 'token')),
      expect: () => [
        TradesLoading(),
        const TradesError(message: 'Network error'),
      ],
    );
  });
}
