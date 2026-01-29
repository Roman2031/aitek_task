// lib/widgets/profile_tab.dart
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:peanut/services/api_client.dart';
import 'package:peanut/models/acount_model.dart';
import 'package:peanut/widgets/network_error.dart';
import 'package:peanut/services/local_storage.dart';

class ProfileTab extends StatefulWidget {
  final String login;
  final String token;

  const ProfileTab({super.key, required this.login, required this.token});

  @override
  _ProfileTabState createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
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
    setState(() {
      _isLoading = true;
    });

    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'No internet connection.';
        _isLoading = false;
      });
      return;
    }

    try {
      final loginNum = int.tryParse(widget.login);
      if (loginNum == null) {
        if (!mounted) return;
        setState(() {
          _errorMessage = 'Invalid login format.';
          _isLoading = false;
        });
        return;
      }

      final accountData = await ApiClient.getAccountInformation(loginNum, widget.token);
      _account = AccountModel.fromJson(accountData);
      // cache account
      await LocalStorage.storeAccountForLogin(widget.login, _account);

      final phone = await ApiClient.getLastFourNumbersPhone(widget.login, widget.token);
      if (phone is Map && phone.containsKey('phoneLastFour')) {
        _phoneLastFour = phone['phoneLastFour']?.toString() ?? '';
      } else {
        _phoneLastFour = '';
      }

      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    } on ApiException catch (e) {
      // try cached account
      final cached = LocalStorage.fetchAccountForLogin(widget.login);
      if (cached != null) {
        _account = cached is AccountModel ? cached : AccountModel.fromJson(Map<String, dynamic>.from(cached));
        if (!mounted) return;
        setState(() {
          _errorMessage = 'Showing cached account data. ${e.message}';
          _isLoading = false;
        });
        return;
      }

      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (e) {
      // try cached account
      final cached = LocalStorage.fetchAccountForLogin(widget.login);
      if (cached != null) {
        _account = cached is AccountModel ? cached : AccountModel.fromJson(Map<String, dynamic>.from(cached));
        if (!mounted) return;
        setState(() {
          _errorMessage = 'Showing cached account data.';
          _isLoading = false;
        });
        return;
      }

      if (!mounted) return;
      setState(() {
        _errorMessage = 'An unexpected error occurred.';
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
      return NetworkError(
        message: _errorMessage,
        onRetry: _fetchProfile,
      );
    }

    if (_account == null) {
      return Center(
        child: Text(
          'No account information available.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchProfile,
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text('Account Information:', style: Theme.of(context).textTheme.titleLarge),
          ListTile(title: Text('Name: ${_account!.name ?? '-'}')),
          ListTile(title: Text('Balance: ${_account!.balance ?? '-'}')),
          ListTile(title: Text('Address: ${_account!.address ?? '-'}')),
          ListTile(title: Text('Country: ${_account!.country ?? '-'}')),
          ListTile(title: Text('City: ${_account!.city ?? '-'}')),
          ListTile(title: Text('Currency: ${_account!.currency ?? '-'}')),
          ListTile(title: Text('Current Trades Count: ${_account!.currentTradesCount ?? 0}')),
          ListTile(title: Text('Current Trades Volume: ${_account!.currentTradesVolume ?? 0}')),
          ListTile(title: Text('Equity: ${_account!.equity ?? '-'}')),
          ListTile(title: Text('Free Margin: ${_account!.freeMargin ?? '-'}')),
          ListTile(title: Text('Has Open Trades: ${_account!.isAnyOpenTrades ?? false}')),
          ListTile(title: Text('Swap Free: ${_account!.isSwapFree ?? false}')),
          ListTile(title: Text('Leverage: ${_account!.leverage ?? '-'}')),
          ListTile(title: Text('Total Trades Count: ${_account!.totalTradesCount ?? 0}')),
          ListTile(title: Text('Type: ${_account!.type ?? '-'}')),
          ListTile(title: Text('Verification Level: ${_account!.verificationLevel ?? '-'}')),
          ListTile(title: Text('Zip Code: ${_account!.zipCode ?? '-'}')),
          ListTile(title: Text('Phone Last Four: ${_phoneLastFour.isNotEmpty ? _phoneLastFour : '-'}')),
        ],
      ),
    );
  }
}