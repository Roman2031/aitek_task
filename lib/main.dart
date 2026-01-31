// lib/main.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peanut/blocs/auth/auth_bloc.dart';
import 'package:peanut/blocs/auth/auth_event.dart';
import 'package:peanut/blocs/auth/auth_state.dart';
import 'package:peanut/blocs/profile/profile_bloc.dart';
import 'package:peanut/blocs/promos/promo_bloc.dart';
import 'package:peanut/blocs/trades/trade_bloc.dart';
import 'package:peanut/models/acount_model.dart';
import 'package:peanut/models/promo_model.dart';
import 'package:peanut/presentation/screen/home_screen.dart';
import 'package:peanut/presentation/screen/login_screen.dart';
import 'package:peanut/presentation/widgets/network_error.dart';
import 'package:peanut/repositories/auth_repository.dart';
import 'package:peanut/repositories/profile_repository.dart';
import 'package:peanut/repositories/promo_repository.dart';
import 'package:peanut/repositories/trade_repository.dart';
import 'package:peanut/services/api_client.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Hive.initFlutter();

  Hive.registerAdapter(AccountModelAdapter());
  Hive.registerAdapter(PromoAdapter());

  // Open boxes
  await Hive.openBox('authBox');
  await Hive.openBox('tradeBox');
  await Hive.openBox('profileBox');
  await Hive.openBox('promoBox');

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final StreamSubscription<InternetStatus> _subscription;
  bool _isConnected = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _checkConnection();
    // Listen for changes
    _subscription = InternetConnection().onStatusChange.listen((status) {
      setState(() {
        _isConnected = status == InternetStatus.connected;
      });

      if (!_isConnected) {
        // Optional: show snackbar, dialog, etc.
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('No internet connection')));
      }
    });
  }

  Future<void> _checkConnection() async {
    final status = await InternetConnection().internetStatus;
    setState(() => _isConnected = status == InternetStatus.connected);
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => ApiClient()),
        RepositoryProvider(
          create: (context) => AuthRepository(
            apiClient: context.read<ApiClient>(),
            authBox: Hive.box('authBox'),
          ),
        ),
        RepositoryProvider(
          create: (context) => TradeRepository(
            apiClient: context.read<ApiClient>(),
            tradeBox: Hive.box('tradeBox'),
          ),
        ),
        RepositoryProvider(
          create: (context) => ProfileRepository(
            apiClient: context.read<ApiClient>(),
            profileBox: Hive.box('profileBox'),
          ),
        ),
        // RepositoryProvider(
        //   create: (context) => PromoRepository(promoBox: Hive.box('promoBox')),
        // ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                AuthBloc(authRepository: context.read<AuthRepository>())
                  ..add(AppStarted()),
          ),
          BlocProvider(
            create: (context) =>
                TradeBloc(tradeRepository: context.read<TradeRepository>()),
          ),
          BlocProvider(
            create: (context) => ProfileBloc(
              profileRepository: context.read<ProfileRepository>(),
            ),
          ),
          // BlocProvider(
          //   create: (context) =>
          //       PromoBloc(promoRepository: context.read<PromoRepository>()),
          // ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Peanut',
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF1A237E), // Deep Blue
              secondary: const Color(0xFFFFD700), // Gold
              brightness: Brightness.light,
            ),
            textTheme: GoogleFonts.poppinsTextTheme(),
            appBarTheme: const AppBarTheme(
              centerTitle: true,
              elevation: 0,
              backgroundColor: Color(0xFF1A237E),
              foregroundColor: Colors.white,
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF1A237E),
                  width: 2,
                ),
              ),
            ),
          ),
          home: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (_isConnected) {
                if (state is Authenticated) {
                  return HomeScreen(login: state.login, token: state.token);
                }
                if (state is Unauthenticated) {
                  return const LoginScreen();
                }
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              if (!_isConnected) {
                return Scaffold(
                  body: Center(
                    child: NetworkError(message: 'No internet connection', onRetry: _checkConnection),
                  ),
                );
              }
               else {
                return const Scaffold(body: Center());
              }
            },
          ),
        ),
      ),
    );
  }
}
