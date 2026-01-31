import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:aitek/blocs/promos/promo_bloc.dart';
import 'package:aitek/blocs/promos/promo_event.dart';
import 'package:aitek/blocs/promos/promo_state.dart';
import 'package:aitek/models/promo_model.dart';
import 'package:aitek/repositories/promo_repository.dart';
import 'package:aitek/services/api_client.dart';

class MockPromoRepository extends Mock implements PromoRepository {}

void main() {
  group('PromoBloc', () {
    late PromoRepository promoRepository;
    final promosList = [Promo(title: 'Promo 1', link: 'http://link', image: 'http://img')];

    setUp(() {
      promoRepository = MockPromoRepository();
    });

    test('initial state is PromosInitial', () {
      expect(PromoBloc(promoRepository: promoRepository).state, PromosInitial());
    });

    blocTest<PromoBloc, PromoState>(
      'emits [PromosLoading, PromosLoaded] when FetchPromos is successful',
      build: () {
        when(() => promoRepository.getPromos()).thenAnswer((_) async => promosList);
        return PromoBloc(promoRepository: promoRepository);
      },
      act: (bloc) => bloc.add(FetchPromos()),
      expect: () => [
        PromosLoading(),
        PromosLoaded(promos: promosList),
      ],
    );

    blocTest<PromoBloc, PromoState>(
      'emits [PromosLoading, PromosError] when FetchPromos fails',
      build: () {
        when(() => promoRepository.getPromos()).thenThrow(ApiException('Network error'));
        return PromoBloc(promoRepository: promoRepository);
      },
      act: (bloc) => bloc.add(FetchPromos()),
      expect: () => [
        PromosLoading(),
        const PromosError(message: 'Network error'),
      ],
    );
  });
}
