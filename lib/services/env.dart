import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  static String apiBaseUrl() => dotenv.env['API_BASE_URL'] ?? 'https://peanut.ifxdb.com';

  static String promosUrl() => dotenv.env['SOAP_PROMOS_URL'] ?? 'https://api-forexcopy.contentdatapro.com/Services/CabinetMicroService.svc';

  static String soapAction() => dotenv.env['SOAP_ACTION'] ?? 'http://tempuri.org/ICabinetMicroService/GetCCPromo';

  static Duration timeout() => Duration(seconds: int.tryParse(dotenv.env['TIMEOUT_SECONDS'] ?? '') ?? 10);
}
