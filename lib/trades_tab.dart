// lib/widgets/trades_tab.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peanut/blocs/trades/trades_bloc.dart';
import 'package:peanut/blocs/trades/trades_event.dart';
import 'package:peanut/blocs/trades/trades_state.dart';
import 'package:peanut/repositories/trades_repository.dart';
import 'package:peanut/widgets/network_error.dart';

class TradesTab extends StatefulWidget {
  final String login;
  final String token;

  const TradesTab({super.key, required this.login, required this.token});

  @override
  _TradesTabState createState() => _TradesTabState();
}

class _TradesTabState extends State<TradesTab> {
  late final TradesBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = TradesBloc(repository: TradesRepository());
    _bloc.add(LoadTrades(widget.login, widget.token));
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  Future<void> _refresh() async {
    _bloc.add(RefreshTrades(widget.login, widget.token));
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: BlocProvider.value(
        value: _bloc,
        child: BlocBuilder<TradesBloc, TradesState>(
          builder: (context, state) {
            if (state is TradesLoading) {
              return ListView(children: const [SizedBox(height: 200, child: Center(child: CircularProgressIndicator()))]);
            }
            if (state is TradesError) {
              return ListView(children: [SizedBox(height: 200, child: NetworkError(message: state.message, onRetry: _refresh))]);
            }
            if (state is TradesLoaded) {
              final trades = state.trades;
              final total = state.totalProfit;
              return ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                itemCount: trades.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text('Total Profit: \$${total.toStringAsFixed(2)}', style: Theme.of(context).textTheme.titleLarge),
                    );
                  }
                  final trade = trades[index - 1];
                  final id = trade.id.toString();
                  final profit = trade.profit.toStringAsFixed(2);
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: ListTile(
                      title: Text('Trade ID: $id'),
                      subtitle: Text('Profit: $profit'),
                    ),
                  );
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
