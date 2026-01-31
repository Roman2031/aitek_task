import 'package:hive/hive.dart';

part 'acount_model.g.dart';

@HiveType(typeId: 0)
class AccountModel extends HiveObject {
  @HiveField(0)
  final String address;
  @HiveField(1)
  final double balance;
  @HiveField(2)
  final String city;
  @HiveField(3)
  final String country;
  @HiveField(4)
  final int currency;
  @HiveField(5)
  final int currentTradesCount;
  @HiveField(6)
  final double currentTradesVolume;
  @HiveField(7)
  final double equity;
  @HiveField(8)
  final double freeMargin;
  @HiveField(9)
  final bool isAnyOpenTrades;
  @HiveField(10)
  final bool isSwapFree;
  @HiveField(11)
  final int leverage;
  @HiveField(12)
  final String name;
  @HiveField(13)
  final String phone;
  @HiveField(14)
  final int totalTradesCount;
  @HiveField(15)
  final double totalTradesVolume;
  @HiveField(16)
  final int type;
  @HiveField(17)
  final int verificationLevel;
  @HiveField(18)
  final String zipCode;

  AccountModel({
    required this.address,
    required this.balance,
    required this.city,
    required this.country,
    required this.currency,
    required this.currentTradesCount,
    required this.currentTradesVolume,
    required this.equity,
    required this.freeMargin,
    required this.isAnyOpenTrades,
    required this.isSwapFree,
    required this.leverage,
    required this.name,
    required this.phone,
    required this.totalTradesCount,
    required this.totalTradesVolume,
    required this.type,
    required this.verificationLevel,
    required this.zipCode,
  });

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      address: json['address']?.toString() ?? '',
      balance: _parseUniqueDouble(json['balance']),
      city: json['city']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      currency: int.tryParse(json['currency']?.toString() ?? '0') ?? 0,
      currentTradesCount: int.tryParse(json['currentTradesCount']?.toString() ?? '0') ?? 0,
      currentTradesVolume: _parseUniqueDouble(json['currentTradesVolume']),
      equity: _parseUniqueDouble(json['equity']),
      freeMargin: _parseUniqueDouble(json['freeMargin']),
      isAnyOpenTrades: json['isAnyOpenTrades'] == true,
      isSwapFree: json['isSwapFree'] == true,
      leverage: int.tryParse(json['leverage']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      totalTradesCount: int.tryParse(json['totalTradesCount']?.toString() ?? '0') ?? 0,
      totalTradesVolume: _parseUniqueDouble(json['totalTradesVolume']),
      type: int.tryParse(json['type']?.toString() ?? '0') ?? 0,
      verificationLevel: int.tryParse(json['verificationLevel']?.toString() ?? '0') ?? 0,
      zipCode: json['zipCode']?.toString() ?? '',
    );
  }

  static double _parseUniqueDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'address': address,
      'balance': balance,
      'city': city,
      'country': country,
      'currency': currency,
      'currentTradesCount': currentTradesCount,
      'currentTradesVolume': currentTradesVolume,
      'equity': equity,
      'freeMargin': freeMargin,
      'isAnyOpenTrades': isAnyOpenTrades,
      'isSwapFree': isSwapFree,
      'leverage': leverage,
      'name': name,
      'phone': phone,
      'totalTradesCount': totalTradesCount,
      'totalTradesVolume': totalTradesVolume,
      'type': type,
      'verificationLevel': verificationLevel,
      'zipCode': zipCode,
    };
  }
}
