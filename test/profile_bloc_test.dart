import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:peanut/blocs/profile/profile_bloc.dart';
import 'package:peanut/blocs/profile/profile_event.dart';
import 'package:peanut/blocs/profile/profile_state.dart';
import 'package:peanut/models/acount_model.dart';
import 'package:peanut/repositories/profile_repository.dart';
import 'package:peanut/services/api_client.dart';

class MockProfileRepository extends Mock implements ProfileRepository {}
class FakeAccountModel extends Fake implements AccountModel {}

void main() {
  group('ProfileBloc', () {
    late ProfileRepository profileRepository;
    final accountModel = AccountModel(
        address: 'Addr', balance: 100, city: 'City', country: 'US', currency: 1, 
        currentTradesCount: 0, currentTradesVolume: 0, equity: 100, freeMargin: 100, 
        isAnyOpenTrades: false, isSwapFree: false, leverage: 100, name: 'User', 
        phone: '123', totalTradesCount: 0, totalTradesVolume: 0, type: 1, 
        verificationLevel: 1, zipCode: '000');

    setUp(() {
      profileRepository = MockProfileRepository();
    });

    test('initial state is ProfileInitial', () {
      expect(ProfileBloc(profileRepository: profileRepository).state, ProfileInitial());
    });

    blocTest<ProfileBloc, ProfileState>(
      'emits [ProfileLoading, ProfileLoaded] when FetchProfile is successful',
      build: () {
        when(() => profileRepository.getAccountInfo(any(), any()))
            .thenAnswer((_) async => accountModel);
        when(() => profileRepository.getLastFourNumbersPhone(any(), any()))
            .thenAnswer((_) async => '1234');
        return ProfileBloc(profileRepository: profileRepository);
      },
      act: (bloc) => bloc.add(const FetchProfile(login: '123', token: 'token')),
      expect: () => [
        ProfileLoading(),
        ProfileLoaded(account: accountModel, phoneLastFour: '1234'),
      ],
    );

    blocTest<ProfileBloc, ProfileState>(
      'emits [ProfileLoading, ProfileError] when getAccountInfo fails',
      build: () {
        when(() => profileRepository.getAccountInfo(any(), any()))
            .thenThrow(ApiException('Network error'));
        return ProfileBloc(profileRepository: profileRepository);
      },
      act: (bloc) => bloc.add(const FetchProfile(login: '123', token: 'token')),
      expect: () => [
        ProfileLoading(),
        const ProfileError(message: 'Network error'),
      ],
    );
  });
}
