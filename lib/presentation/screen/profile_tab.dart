// lib/widgets/profile_tab.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peanut/blocs/profile/profile_bloc.dart';
import 'package:peanut/blocs/profile/profile_event.dart';
import 'package:peanut/blocs/profile/profile_state.dart';

class ProfileTab extends StatefulWidget {
  final String login;
  final String token;

  const ProfileTab({super.key, required this.login, required this.token});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  void _fetchProfile() {
    context.read<ProfileBloc>().add(
      FetchProfile(login: widget.login, token: widget.token),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        if (state is ProfileLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ProfileError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  state.message,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _fetchProfile,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        if (state is ProfileLoaded) {
          final account = state.account;
          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildProfileHeader(context, account.name, state.phoneLastFour),
              const SizedBox(height: 24),
              Text(
                'Account Details',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildInfoTile(
                context,
                'Balance',
                '\$${account.balance}',
                Icons.account_balance,
              ),
              _buildInfoTile(
                context,
                'Equity',
                '\$${account.equity}',
                Icons.show_chart,
              ),
              _buildInfoTile(
                context,
                'Free Margin',
                '\$${account.freeMargin}',
                Icons.money,
              ),
              const Divider(),
              _buildInfoTile(
                context,
                'Address',
                account.address,
                Icons.location_on,
              ),
              _buildInfoTile(
                context,
                'City/Country',
                '${account.city}, ${account.country}',
                Icons.map,
              ),
              _buildInfoTile(context, 'Phone', '${account.phone}', Icons.phone),
              _buildInfoTile(
                context,
                'Total Trades Count',
                '${account.totalTradesCount}',
                Icons.bar_chart,
              ),
              _buildInfoTile(
                context,
                'IsAnyOpenTrades',
                '${account.isAnyOpenTrades}',
                Icons.transgender,
              ),
              _buildInfoTile(
                context,
                'Currency',
                '${account.currency}',
                Icons.currency_bitcoin_sharp,
              ),
              _buildInfoTile(
                context,
                'VerificationLevel',
                '${account.verificationLevel}',
                Icons.verified,
              ),
            ],
          );
        }
        return const Center(child: Text('No profile data.'));
      },
    );
  }

  Widget _buildProfileHeader(BuildContext context, String name, String phone) {
    return Column(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: TextStyle(
              fontSize: 32,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          name,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(
          'Phone: $phone',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildInfoTile(
    BuildContext context,
    String title,
    String value,
    IconData icon,
  ) {
    return Card(
      elevation: 0,
      color: Theme.of(
        context,
      ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(
          title,
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
