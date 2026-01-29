import 'dart:async';
import 'package:peanut/services/promos_parser.dart';
import 'package:http/http.dart' as http;
import 'package:peanut/models/promo_model.dart';
import 'package:peanut/services/env.dart';
import 'package:peanut/services/api_client.dart';
import 'package:peanut/services/local_storage.dart';

class PromosRepository {
  Future<List<Promo>> fetchPromos() async {
    const soapBody = '''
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
      final response = await http
          .post(
            Uri.parse(Env.promosUrl()),
            headers: {
              'Content-Type': 'text/xml; charset=utf-8',
              'SOAPAction': Env.soapAction(),
            },
            body: soapBody,
          )
          .timeout(Env.timeout());

      if (response.statusCode == 200) {
        final promos = PromosParser.parseFromXmlString(response.body);
        // store promos in Hive
        await LocalStorage.storePromos(promos);
        return promos;
      }

      throw ApiException('Failed to fetch promos (HTTP ${response.statusCode})', statusCode: response.statusCode);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      // try returning cached promos
      final cached = LocalStorage.fetchPromos();
      if (cached != null && cached.isNotEmpty) return List<Promo>.from(cached);
      throw ApiException('Request timed out while fetching promos');
    } catch (e) {
      final cached = LocalStorage.fetchPromos();
      if (cached != null && cached.isNotEmpty) return List<Promo>.from(cached);
      throw ApiException('Failed to fetch promos');
    }
  }
}
