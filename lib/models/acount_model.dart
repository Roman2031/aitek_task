class AccountModel {
  final String address;
  final double balance;
  final String city;
  final String country;
  final int currency;
  final int currentTradesCount;
  final double currentTradesVolume;
  final double equity;
  final double freeMargin;
  final bool isAnyOpenTrades;
  final bool isSwapFree;
  final int leverage;
  final String name;
  final String phone;
  final int totalTradesCount;
  final double totalTradesVolume;
  final int type;
  final int verificationLevel;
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
      address: json['address'] as String,
      balance: (json['balance'] as num).toDouble(),
      city: json['city'] as String,
      country: json['country'] as String,
      currency: json['currency'] as int,
      currentTradesCount: json['currentTradesCount'] as int,
      currentTradesVolume:
          (json['currentTradesVolume'] as num).toDouble(),
      equity: (json['equity'] as num).toDouble(),
      freeMargin: (json['freeMargin'] as num).toDouble(),
      isAnyOpenTrades: json['isAnyOpenTrades'] as bool,
      isSwapFree: json['isSwapFree'] as bool,
      leverage: json['leverage'] as int,
      name: json['name'] as String,
      phone: json['phone'] as String,
      totalTradesCount: json['totalTradesCount'] as int,
      totalTradesVolume:
          (json['totalTradesVolume'] as num).toDouble(),
      type: json['type'] as int,
      verificationLevel: json['verificationLevel'] as int,
      zipCode: json['zipCode'] as String,
    );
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
