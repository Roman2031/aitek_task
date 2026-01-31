// lib/widgets/promos_tab.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peanut/blocs/promos/promo_bloc.dart';
import 'package:peanut/blocs/promos/promo_event.dart';
import 'package:peanut/blocs/promos/promo_state.dart';
import 'package:url_launcher/url_launcher.dart';

class PromosTab extends StatefulWidget {
  const PromosTab({super.key});

  @override
  State<PromosTab> createState() => _PromosTabState();
}

class _PromosTabState extends State<PromosTab> {
  @override
  void initState() {
    super.initState();
    context.read<PromoBloc>().add(FetchPromos());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PromoBloc, PromoState>(
      builder: (context, state) {
        if (state is PromosLoading) {
           return const Center(child: CircularProgressIndicator());
        }
        if (state is PromosError) {
          return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
        }
        if (state is PromosLoaded) {
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: state.promos.length,
            itemBuilder: (context, index) {
              final promo = state.promos[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                clipBehavior: Clip.antiAlias,
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: InkWell(
                  onTap: () async {
                    final url = Uri.parse(promo.link);
                    if (await canLaunchUrl(url)) {
                      await launchUrl(url);
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (promo.image.isNotEmpty)
                        Image.network(
                          promo.image,
                          height: 150,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(height: 150, color: Colors.grey.shade200, child: const Icon(Icons.image_not_supported)),
                        ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              promo.title, 
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Tap to learn more",
                              style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w500),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }
        return const Center(child: Text('No promos found.'));
      },
    );
  }
}