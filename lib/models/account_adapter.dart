import 'package:hive/hive.dart';
import 'acount_model.dart';

class AccountModelAdapter extends TypeAdapter<AccountModel> {
  @override
  final int typeId = 2;

  @override
  AccountModel read(BinaryReader reader) {
    final map = Map<String, dynamic>.from(reader.readMap());
    return AccountModel.fromJson(map);
  }

  @override
  void write(BinaryWriter writer, AccountModel obj) {
    writer.writeMap(obj.toJson());
  }
}
