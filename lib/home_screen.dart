// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:peanut/login_screen.dart';
import 'package:peanut/profile_tab.dart';
import 'package:peanut/promos_tab.dart';
import 'package:peanut/trades_tab.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  final String login;
  final String token;

  const HomeScreen({super.key, required this.login, required this.token});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  late String _token;
  late String _login;

  @override
  void initState() {
    super.initState();
    _token = widget.token;
    _login = widget.login;
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  Future<bool> _checkTokenValidity() async {
    // Simulate checking token by trying a simple API call
    // In reality, call one of the APIs and check if it returns 401 or similar
    return true; // Placeholder, implement actual check
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _getTab() {
    switch (_selectedIndex) {
      case 0:
        return ProfileTab(login: _login, token: _token);
      case 1:
        return TradesTab(login: _login, token: _token);
      case 2:
        return PromosTab();
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _checkTokenValidity(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasData && !snapshot.data!) {
          _logout();
          return const SizedBox.shrink();
        }
        return Scaffold(
          appBar: AppBar(
            title: const Text('Peanut Client'),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: _logout,
              ),
            ],
          ),
          body: _getTab(),
          bottomNavigationBar: BottomNavigationBar(
            items: const <BottomNavigationBarItem>[
              BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
              BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Trades'),
              BottomNavigationBarItem(icon: Icon(Icons.campaign), label: 'Promos'),
            ],
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
          ),
        );
      },
    );
  }
}