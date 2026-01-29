// lib/widgets/promos_tab.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class PromosTab extends StatefulWidget {
  const PromosTab({super.key});

  @override
  _PromosTabState createState() => _PromosTabState();
}

class _PromosTabState extends State<PromosTab> {
  List<dynamic> _promos = [];
  String _errorMessage = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchPromos();
  }

  Future<void> _fetchPromos() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      setState(() {
        _errorMessage = 'No internet connection.';
        _isLoading = false;
      });
      return;
    }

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
print('SOAP Body: $soapBody');
    try {
      final response = await http.post(
        Uri.parse('https://api-forexcopy.contentdatapro.com/Services/CabinetMicroService.svc'),
        headers: {
          'Content-Type': 'text/xml; charset=utf-8',
          'SOAPAction': 'http://tempuri.org/ICabinetMicroService/GetCCPromo',
        },
        body: soapBody,
      );

      if (response.statusCode == 200) {
        final document = XmlDocument.parse(response.body);
        // Parse the response, assume structure like <GetCCPromoResult><Promo><Title>...</Title><Link>...</Link><Image>...</Image></Promo>...</GetCCPromoResult>
        final promoElements = document.findAllElements('Promo'); // Adjust based on actual response
        _promos = promoElements.map((element) {
          return {
            'title': element.findElements('Title').single.innerText,
            'link': element.findElements('Link').single.innerText.replaceAll('forex-images.instaforex.com', 'forex-images.ifxdb.com'),
            'image': element.findElements('Image').single.innerText.replaceAll('forex-images.instaforex.com', 'forex-images.ifxdb.com'),
          };
        }).toList();
      } else {
        _errorMessage = 'Failed to fetch promos.';
      }

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'An error occurred: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage.isNotEmpty) {
      return Center(child: Text(_errorMessage, style: const TextStyle(color: Colors.red)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _promos.length,
      itemBuilder: (context, index) {
        final promo = _promos[index];
        return Card(
          child: ListTile(
            leading: promo['image'] != null ? Image.network(promo['image']) : null,
            title: Text(promo['title']),
            onTap: () async {
              final url = Uri.parse(promo['link']);
              if (await canLaunchUrl(url)) {
                await launchUrl(url);
              }
            },
          ),
        );
      },
    );
  }
}