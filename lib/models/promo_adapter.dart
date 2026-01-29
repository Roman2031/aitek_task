import 'package:hive/hive.dart';
import 'promo_model.dart';

class PromoAdapter extends TypeAdapter<Promo> {
  @override
  final int typeId = 0;

  @override
  Promo read(BinaryReader reader) {
    final title = reader.readString();
    final link = reader.readString();
    final image = reader.readString();
    return Promo(title: title, link: link, image: image);
  }

  @override
  void write(BinaryWriter writer, Promo obj) {
    writer.writeString(obj.title);
    writer.writeString(obj.link);
    writer.writeString(obj.image);
  }
}
