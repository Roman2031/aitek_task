import 'package:xml/xml.dart';
import 'package:peanut/models/promo_model.dart';

class PromosParser {
  static List<Promo> parseFromXmlString(String xmlString) {
    final document = XmlDocument.parse(xmlString);
    final promoElements = document.findAllElements('Promo');

    return promoElements.map((element) {
      final title = element.getElement('Title')?.innerText.trim() ?? '';
      final link = element.getElement('Link')?.innerText.trim() ?? '';
      final image = element.getElement('Image')?.innerText.trim() ?? '';
      return Promo(title: title, link: link.replaceAll('forex-images.instaforex.com', 'forex-images.ifxdb.com'), image: image.replaceAll('forex-images.instaforex.com', 'forex-images.ifxdb.com'));
    }).toList();
  }
}
