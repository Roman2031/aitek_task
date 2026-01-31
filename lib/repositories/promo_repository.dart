import 'package:http/http.dart' as http;
import 'package:peanut/models/promo_model.dart';
import 'package:peanut/services/api_client.dart';
import 'package:peanut/services/promos_parser.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive/hive.dart';

class PromoRepository {
  final http.Client client;
  final Box? promoBox;
  final String promoUrl;

  PromoRepository({http.Client? client, this.promoBox})
    : client = client ?? http.Client(),
      promoUrl = dotenv.env['PROMO_URL'] ?? '';

  Future<List<Promo>> getPromos() async {
    final soapBody = '''
<?xml version="1.0" encoding="utf-8"?>
<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">
  <soap:Body>
    <GetCCPromo xmlns="http://tempuri.org/">
      <lang>en</lang>
    </GetCCPromo>
  </soap:Body>
</soap:Envelope>
''';

    try {
      final response = await client.post(
        Uri.parse(promoUrl),
        headers: {
          'Content-Type': 'text/xml; charset=utf-8',
          'SOAPAction': 'http://tempuri.org/GetCCPromo',
        },
        body: soapBody,
      );

      if (response.statusCode == 200) {
        final promos = PromosParser.parseFromXmlString(response.body);

        // Cache promos, but since PromosLoaded expects List<Promo>, we store List<Promo>
        // But Hive needs to know how to store List<Promo>.
        // Adapters handle converting Promo to binary. Hive handles List automatically if contained items are supported.
        promoBox?.put('promos', promos);

        return promos;
      } else {
        throw ApiException('Failed to fetch promos: ${response.statusCode}');
      }
    } catch (e) {
      if (promoBox != null && promoBox!.containsKey('promos')) {
        final cached = promoBox!.get('promos');
        if (cached is List) {
          return cached.cast<Promo>();
        }
      }
      if (e is ApiException) rethrow;
      throw ApiException('Network error or parsing failed: $e');
    }
  }
}
