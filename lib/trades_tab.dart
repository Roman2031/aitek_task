// lib/widgets/trades_tab.dart
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:peanut/services/api_client.dart';
import 'package:peanut/widgets/network_error.dart';

class TradesTab extends StatefulWidget {
  final String login;
  final String token;

  const TradesTab({super.key, required this.login, required this.token});

  @override
  _TradesTabState createState() => _TradesTabState();
}

class _TradesTabState extends State<TradesTab> {
  List<Map<String, dynamic>> _trades = [];
  double _totalProfit = 0.0;
  String _errorMessage = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchTrades();
  }

  Future<void> _fetchTrades() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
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
      final trades = await ApiClient.getOpenTrades(widget.login, widget.token);

      double total = 0.0;
      for (final trade in trades) {
        final profitRaw = trade['profit'];
        double p = 0.0;
        if (profitRaw is num) {
          p = profitRaw.toDouble();
        } else {
          p = double.tryParse(profitRaw?.toString() ?? '') ?? 0.0;
        }
        total += p;
      }

      if (!mounted) return;
      setState(() {
        _trades = trades;
        _totalProfit = total;
        _isLoading = false;
        _errorMessage = '';
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load trades.';
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'An unexpected error occurred.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _fetchTrades,
      child: _isLoading
          ? ListView(
              children: const [
                SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
              ],
            )
          : _errorMessage.isNotEmpty
              ? ListView(
                  children: [
                    SizedBox(height: 200, child: NetworkError(message: _errorMessage, onRetry: _fetchTrades)),
                  ],
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  itemCount: _trades.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text('Total Profit: \$${_totalProfit.toStringAsFixed(2)}', style: Theme.of(context).textTheme.titleLarge),
                      );
                    }
                    final trade = _trades[index - 1];
                    final id = trade['id']?.toString() ?? '—';
                    final profit = trade['profit']?.toString() ?? '—';
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: ListTile(
                        title: Text('Trade ID: $id'),
                        subtitle: Text('Profit: $profit'),
                      ),
                    );
                  },
                ),
    );
  }
}
