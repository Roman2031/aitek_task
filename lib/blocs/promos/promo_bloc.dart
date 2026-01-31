import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peanut/blocs/promos/promo_event.dart';
import 'package:peanut/blocs/promos/promo_state.dart';
import 'package:peanut/repositories/promo_repository.dart';
import 'package:peanut/services/api_client.dart';

class PromoBloc extends Bloc<PromoEvent, PromoState> {
  final PromoRepository promoRepository;

  PromoBloc({required this.promoRepository}) : super(PromosInitial()) {
    on<FetchPromos>(_onFetchPromos);
  }

  Future<void> _onFetchPromos(FetchPromos event, Emitter<PromoState> emit) async {
    emit(PromosLoading());
    try {
      final promos = await promoRepository.getPromos();
      emit(PromosLoaded(promos: promos));
    } on ApiException catch (e) {
      emit(PromosError(message: e.message ?? 'Failed to load promotions'));
    } catch (e) {
      emit(PromosError(message: 'An unexpected error occurred'));
    }
  }
}
