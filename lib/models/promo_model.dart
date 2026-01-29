class Promo {
  final String title;
  final String link;
  final String image;

  Promo({required this.title, required this.link, required this.image});

  @override
  String toString() => 'Promo(title: $title, link: $link, image: $image)';
}
