// lib/widgets/profile_tab.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:peanut/models/acount_model.dart';

class ProfileTab extends StatefulWidget {
  final String login;
  final String token;

  const ProfileTab({super.key, required this.login, required this.token});

  @override
  _ProfileTabState createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  Map<String, dynamic> _accountInfo = {};
  String _phoneLastFour = '';
  String _errorMessage = '';
  bool _isLoading = true;
  AccountModel? _account;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      setState(() {
        _errorMessage = 'No internet connection.';
        _isLoading = false;
      });
      return;
    }

    try {
      // GetAccountInformation
      final infoResponse = await http.post(
        Uri.parse('https://peanut.ifxdb.com/api/ClientCabinetBasic/GetAccountInformation'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'login': int.parse(widget.login), 'token': widget.token}),
      );
      print('GetAccountInformation response status: ${infoResponse.statusCode}');

      if (infoResponse.statusCode == 200) {
        _accountInfo = jsonDecode(infoResponse.body);
        print('Account Info: $_accountInfo');
        _account = AccountModel.fromJson(_accountInfo);
        print('Parsed Account Model: ${_account!.name}, ${_account!.name}');
      } else {
        _errorMessage = 'Failed to fetch account info.';
      }

      // GetLastFourNumbersPhone
      final phoneResponse = await http.post(
        Uri.parse('https://peanut.ifxdb.com/api/ClientCabinetBasic/GetLastFourNumbersPhone'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'login': widget.login, 'token': widget.token}),
      );

      if (phoneResponse.statusCode == 200) {
        _phoneLastFour = jsonDecode(phoneResponse.body)['phone'] ?? ''; // Assume key
      } else {
        _errorMessage += '\nFailed to fetch phone number.';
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
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        Text('Account Information:', style: Theme.of(context).textTheme.titleLarge),
        ..._accountInfo.entries.map((e) => ListTile(title: Text('${e.key}: ${e.value}'))),
        ListTile(title: Text('Phone Last Four: $_phoneLastFour')),
      ],
    );
  }
}