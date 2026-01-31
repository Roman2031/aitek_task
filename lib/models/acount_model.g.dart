// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'acount_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AccountModelAdapter extends TypeAdapter<AccountModel> {
  @override
  final int typeId = 0;

  @override
  AccountModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AccountModel(
      address: fields[0] as String,
      balance: fields[1] as double,
      city: fields[2] as String,
      country: fields[3] as String,
      currency: fields[4] as int,
      currentTradesCount: fields[5] as int,
      currentTradesVolume: fields[6] as double,
      equity: fields[7] as double,
      freeMargin: fields[8] as double,
      isAnyOpenTrades: fields[9] as bool,
      isSwapFree: fields[10] as bool,
      leverage: fields[11] as int,
      name: fields[12] as String,
      phone: fields[13] as String,
      totalTradesCount: fields[14] as int,
      totalTradesVolume: fields[15] as double,
      type: fields[16] as int,
      verificationLevel: fields[17] as int,
      zipCode: fields[18] as String,
    );
  }

  @override
  void write(BinaryWriter writer, AccountModel obj) {
    writer
      ..writeByte(19)
      ..writeByte(0)
      ..write(obj.address)
      ..writeByte(1)
      ..write(obj.balance)
      ..writeByte(2)
      ..write(obj.city)
      ..writeByte(3)
      ..write(obj.country)
      ..writeByte(4)
      ..write(obj.currency)
      ..writeByte(5)
      ..write(obj.currentTradesCount)
      ..writeByte(6)
      ..write(obj.currentTradesVolume)
      ..writeByte(7)
      ..write(obj.equity)
      ..writeByte(8)
      ..write(obj.freeMargin)
      ..writeByte(9)
      ..write(obj.isAnyOpenTrades)
      ..writeByte(10)
      ..write(obj.isSwapFree)
      ..writeByte(11)
      ..write(obj.leverage)
      ..writeByte(12)
      ..write(obj.name)
      ..writeByte(13)
      ..write(obj.phone)
      ..writeByte(14)
      ..write(obj.totalTradesCount)
      ..writeByte(15)
      ..write(obj.totalTradesVolume)
      ..writeByte(16)
      ..write(obj.type)
      ..writeByte(17)
      ..write(obj.verificationLevel)
      ..writeByte(18)
      ..write(obj.zipCode);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AccountModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
