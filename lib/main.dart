// lib/main.dart
import 'package:flutter/material.dart';
import 'package:peanut/home_screen.dart';
import 'package:peanut/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('token');
  final login = prefs.getString('login');
  runApp(MyApp(initialRoute: token != null && login != null ? HomeScreen(login: login!, token: token) : const LoginScreen()));
}

class MyApp extends StatelessWidget {
  final Widget initialRoute;

  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Peanut Client App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: initialRoute,
    );
  }
}