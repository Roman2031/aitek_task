import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:hive/hive.dart';
import 'package:peanut/models/acount_model.dart';
import 'package:peanut/repositories/profile_repository.dart';
import 'package:peanut/services/api_client.dart';

class MockApiClient extends Mock implements ApiClient {}
class MockBox extends Mock implements Box {}

void main() {
  group('ProfileRepository', () {
    late ProfileRepository profileRepository;
    late MockApiClient mockApiClient;
    late MockBox mockBox;

    final accountMap = {
      'name': 'Test User', 'address': 'Test Addr', 'balance': 100.0, 'city': 'City',
      'country': 'Country', 'currency': 1, 'currentTradesCount': 0, 
      'currentTradesVolume': 0.0, 'equity': 100.0, 'freeMargin': 100.0, 
      'isAnyOpenTrades': false, 'isSwapFree': false, 'leverage': 100, 
      'phone': '123', 'totalTradesCount': 0, 'totalTradesVolume': 0.0, 
      'type': 1, 'verificationLevel': 1, 'zipCode': '000'
    };
    final accountModel = AccountModel.fromJson(accountMap);

    setUp(() {
      mockApiClient = MockApiClient();
      mockBox = MockBox();
      profileRepository = ProfileRepository(apiClient: mockApiClient, profileBox: mockBox);
    });

    test('getAccountInfo returns data from API and caches it on success', () async {
      when(() => mockApiClient.postJson(any(), any()))
          .thenAnswer((_) async => accountMap);
      when(() => mockBox.put(any(), any())).thenAnswer((_) async => {});

      final result = await profileRepository.getAccountInfo('123', 'token');

      expect(result.name, 'Test User');
      verify(() => mockBox.put('account_123', any())).called(1);
    });

    test('getAccountInfo returns cached data on API failure', () async {
      when(() => mockApiClient.postJson(any(), any()))
          .thenThrow(ApiException('Network error'));
      when(() => mockBox.containsKey('account_123')).thenReturn(true);
      when(() => mockBox.get('account_123')).thenReturn(accountModel);

      final result = await profileRepository.getAccountInfo('123', 'token');

      expect(result.name, 'Test User');
      verify(() => mockBox.get('account_123')).called(1);
    });
  });
}
