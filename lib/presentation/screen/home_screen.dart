// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peanut/blocs/auth/auth_bloc.dart';
import 'package:peanut/blocs/auth/auth_event.dart';
import 'package:peanut/presentation/screen/profile_tab.dart';
import 'package:peanut/presentation/screen/promos_tab.dart';
import 'package:peanut/presentation/screen/trades_tab.dart';

class HomeScreen extends StatefulWidget {
  final String login;
  final String token;

  const HomeScreen({super.key, required this.login, required this.token});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  void _logout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Logout'),
          content: const Text('Are you sure you want to log out?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.read<AuthBloc>().add(LogoutRequested());
              },
              child: const Text('Logout', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _getTab() {
    switch (_selectedIndex) {
      case 0:
        return ProfileTab(login: widget.login, token: widget.token);
      case 1:
        return TradesTab(login: widget.login, token: widget.token);
      case 2:
        return PromosTab();
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aitek'),
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: _getTab(),
      bottomNavigationBar: NavigationBar(
        onDestinationSelected: _onItemTapped,
        selectedIndex: _selectedIndex,
        destinations: const <Widget>[
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'Trades',
          ),
          // NavigationDestination(
          //   icon: Icon(Icons.campaign_outlined),
          //   selectedIcon: Icon(Icons.campaign),
          //   label: 'Promos',
          // ),
        ],
      ),
    );
  }
}