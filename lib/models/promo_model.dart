import 'package:hive/hive.dart';

part 'promo_model.g.dart';

@HiveType(typeId: 10)
class Promo extends HiveObject {
  @HiveField(0)
  final String title;
  @HiveField(1)
  final String link;
  @HiveField(2)
  final String image;

  Promo({required this.title, required this.link, required this.image});

  @override
  String toString() => 'Promo(title: $title, link: $link, image: $image)';
}
