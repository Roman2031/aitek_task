// lib/widgets/trades_tab.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peanut/blocs/trades/trade_bloc.dart';
import 'package:peanut/blocs/trades/trade_event.dart';
import 'package:peanut/blocs/trades/trade_state.dart';
import 'package:peanut/presentation/widgets/network_error.dart';

class TradesTab extends StatefulWidget {
  final String login;
  final String token;

  const TradesTab({super.key, required this.login, required this.token});

  @override
  State<TradesTab> createState() => _TradesTabState();
}

class _TradesTabState extends State<TradesTab> {
  @override
  void initState() {
    super.initState();
    _fetchTrades();
  }

  Future<void> _fetchTrades() async {
    context.read<TradeBloc>().add(FetchTrades(login: widget.login, token: widget.token));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TradeBloc, TradeState>(
      builder: (context, state) {
        if (state is TradesLoading) {
           return const Center(child: CircularProgressIndicator());
        }
        if (state is TradesError) {
          return NetworkError(message: state.message, onRetry: _fetchTrades);
        }
        if (state is TradesLoaded) {
          return RefreshIndicator(
            onRefresh: _fetchTrades,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              itemCount: state.trades.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('Total Profit: \$${state.totalProfit.toStringAsFixed(2)}', style: Theme.of(context).textTheme.titleLarge),
                  );
                }
                final trade = state.trades[index - 1];
                final id = trade['id']?.toString() ?? '—';
                final profitVal = trade['profit'];
                final profit = profitVal?.toString() ?? '—';
                final isPositive = (profitVal is num) ? profitVal >= 0 : true;

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isPositive ? Colors.green.shade100 : Colors.red.shade100,
                      child: Icon(
                        isPositive ? Icons.trending_up : Icons.trending_down,
                        color: isPositive ? Colors.green : Colors.red,
                      ),
                    ),
                    title: Text('Trade #$id', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Profit: \$$profit', 
                      style: TextStyle(
                        color: isPositive ? Colors.green.shade700 : Colors.red.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                  ),
                );
              },
            ),
          );
        }
        return const Center(child: Text('No trades loaded.'));
      },
    );
  }
}
