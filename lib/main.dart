// lib/main.dart
import 'package:flutter/material.dart';
import 'package:peanut/home_screen.dart';
import 'package:peanut/login_screen.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:peanut/services/local_storage.dart';
import 'package:peanut/repositories/auth_repository.dart';
import 'package:peanut/blocs/auth/auth_bloc.dart';
import 'package:peanut/blocs/auth/auth_event.dart';
import 'package:peanut/blocs/auth/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load environment variables first
  await dotenv.load(fileName: '.env');

  await LocalStorage.init();
  await LocalStorage.migratePrefsToHive();

  final authRepository = AuthRepository();
  final authBloc = AuthBloc(authRepository: authRepository);
  authBloc.add(AppStarted());

  runApp(BlocProvider.value(value: authBloc, child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        Widget home;
        if (state is AuthAuthenticated) {
          home = HomeScreen(login: state.login, token: state.token);
        } else if (state is AuthUnauthenticated) {
          home = const LoginScreen();
        } else {
          home = const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Peanut Client App',
          theme: ThemeData(
            primarySwatch: Colors.blue,
            visualDensity: VisualDensity.adaptivePlatformDensity,
          ),
          home: home,
        );
      },
    );
  }
}