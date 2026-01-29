// lib/widgets/promos_tab.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peanut/blocs/promos/promos_bloc.dart';
import 'package:peanut/blocs/promos/promos_event.dart';
import 'package:peanut/blocs/promos/promos_state.dart';
import 'package:peanut/repositories/promos_repository.dart';
import 'package:peanut/widgets/network_error.dart';
import 'package:url_launcher/url_launcher.dart';

class PromosTab extends StatefulWidget {
  const PromosTab({super.key});

  @override
  _PromosTabState createState() => _PromosTabState();
}

class _PromosTabState extends State<PromosTab> {
  late final PromosBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = PromosBloc(repository: PromosRepository());
    _bloc.add(LoadPromos());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: BlocBuilder<PromosBloc, PromosState>(
        builder: (context, state) {
          if (state is PromosLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is PromosError) {
            return NetworkError(
              message: state.message,
              onRetry: () => _bloc.add(LoadPromos()),
            );
          }
          if (state is PromosLoaded) {
            final promos = state.promos;
            return RefreshIndicator(
              onRefresh: () async {
                _bloc.add(LoadPromos());
                // wait for state change
                await _bloc.stream.firstWhere((s) => s is! PromosLoading);
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: promos.length,
                itemBuilder: (context, index) {
                  final promo = promos[index];
                  return Card(
                    child: ListTile(
                      leading: promo.image.isNotEmpty ? Image.network(promo.image, errorBuilder: (ctx, err, st) => const Icon(Icons.broken_image)) : null,
                      title: Text(promo.title),
                      onTap: () async {
                        final url = Uri.tryParse(promo.link);
                        if (url != null && await canLaunchUrl(url)) {
                          await launchUrl(url);
                        }
                      },
                    ),
                  );
                },
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}