import 'package:hive/hive.dart';

class Trade {
  final int id;
  final double profit;
  final Map<String, dynamic> raw;

  Trade({required this.id, required this.profit, required this.raw});

  factory Trade.fromJson(Map<String, dynamic> json) {
    final id = int.tryParse(json['id']?.toString() ?? '') ?? 0;
    final profit = double.tryParse(json['profit']?.toString() ?? '') ?? 0.0;
    return Trade(id: id, profit: profit, raw: Map<String, dynamic>.from(json));
  }
}

class TradeAdapter extends TypeAdapter<Trade> {
  @override
  final int typeId = 1;

  @override
  Trade read(BinaryReader reader) {
    final id = reader.readInt();
    final profit = reader.readDouble();
    final raw = Map<String, dynamic>.from(reader.readMap());
    return Trade(id: id, profit: profit, raw: raw);
  }

  @override
  void write(BinaryWriter writer, Trade obj) {
    writer.writeInt(obj.id);
    writer.writeDouble(obj.profit);
    writer.writeMap(obj.raw);
  }
}
