import 'package:flutter_test/flutter_test.dart';
import 'package:peanut/models/acount_model.dart';

void main() {
  group('AccountModel Parsing', () {
    test('parses correct JSON', () {
      final json = {
        'address': '123 St',
        'balance': 1000.50,
        'city': 'NY',
        'country': 'USA',
        'currency': 1,
        'currentTradesCount': 5,
        'currentTradesVolume': 100.0,
        'equity': 1200.0,
        'freeMargin': 200.0,
        'isAnyOpenTrades': true,
        'isSwapFree': false,
        'leverage': 100,
        'name': 'John Doe',
        'phone': '1234567890',
        'totalTradesCount': 10,
        'totalTradesVolume': 500.0,
        'type': 1,
        'verificationLevel': 2,
        'zipCode': '10001'
      };
      final account = AccountModel.fromJson(json);
      expect(account.balance, 1000.50);
      expect(account.name, 'John Doe');
    });

    test('parses JSON with Strings for numbers and nulls', () {
      final json = {
        'address': null,
        'balance': "1000.50", // String instead of num
        'city': null,
        'country': null,
        'currency': "1", // String
        'currentTradesCount': null, // null, should default 0
        'currentTradesVolume': 0,
        'equity': 1200, // int
        'freeMargin': "200.0",
        'isAnyOpenTrades': null,
        'isSwapFree': null,
        'leverage': null,
        'name': null,
        'phone': null,
        'totalTradesCount': null,
        'totalTradesVolume': null,
        'type': null,
        'verificationLevel': null,
        'zipCode': null
      };
      
      final account = AccountModel.fromJson(json);
      
      expect(account.balance, 1000.50);
      expect(account.currency, 1);
      expect(account.name, '');
      expect(account.currentTradesCount, 0);
    });
  });
}
