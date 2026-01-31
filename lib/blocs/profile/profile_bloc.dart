import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peanut/blocs/profile/profile_event.dart';
import 'package:peanut/blocs/profile/profile_state.dart';
import 'package:peanut/repositories/profile_repository.dart';
import 'package:peanut/services/api_client.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository profileRepository;

  ProfileBloc({required this.profileRepository}) : super(ProfileInitial()) {
    on<FetchProfile>(_onFetchProfile);
  }

  Future<void> _onFetchProfile(FetchProfile event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());
    try {
      final account = await profileRepository.getAccountInfo(event.login, event.token);
      final phone = await profileRepository.getLastFourNumbersPhone(event.login, event.token);
      
      emit(ProfileLoaded(account: account, phoneLastFour: phone));
    } on ApiException catch (e) {
      emit(ProfileError(message: e.message ?? 'Failed to load profile'));
    } catch (e) {
      emit(ProfileError(message: 'An unexpected error occurred: $e'));
    }
  }
}
