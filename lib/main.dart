import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/session/session_events.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  runApp(const CarePetApp());
}

class CarePetApp extends StatefulWidget {
  const CarePetApp({super.key});

  @override
  State<CarePetApp> createState() => _CarePetAppState();
}

class _CarePetAppState extends State<CarePetApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _sessionEvents = SessionEvents.instance;

  @override
  void initState() {
    super.initState();
    _sessionEvents.addListener(_handleSessionExpired);
  }

  @override
  void dispose() {
    _sessionEvents.removeListener(_handleSessionExpired);
    super.dispose();
  }

  void _handleSessionExpired() {
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return;
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(sessionExpired: true),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: _navigatorKey,
    title: 'CarePet',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff2d2d2d)),
      scaffoldBackgroundColor: const Color(0xfffaf9f7),
      useMaterial3: true,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    home: const SplashScreen(),
  );
}
