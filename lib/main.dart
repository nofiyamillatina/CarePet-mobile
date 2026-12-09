import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/carepet_design.dart';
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
      colorScheme: const ColorScheme.light(
        primary: CarePetColors.dusk,
        onPrimary: CarePetColors.alabaster,
        secondary: CarePetColors.denim,
        onSecondary: CarePetColors.ink,
        surface: CarePetColors.alabaster,
        onSurface: CarePetColors.ink,
        error: CarePetColors.dusk,
        onError: CarePetColors.alabaster,
      ),
      scaffoldBackgroundColor: CarePetColors.canvas,
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        backgroundColor: CarePetColors.prussian,
        foregroundColor: CarePetColors.alabaster,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: CarePetColors.alabaster,
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: CarePetColors.prussian,
        indicatorColor: CarePetColors.dusk,
        iconTheme: WidgetStatePropertyAll(
          IconThemeData(color: CarePetColors.alabaster),
        ),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            color: CarePetColors.alabaster,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      cardTheme: const CardThemeData(
        color: CarePetColors.alabaster,
        surfaceTintColor: CarePetColors.alabaster,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      dividerTheme: DividerThemeData(
        color: CarePetColors.denim.withValues(alpha: .35),
      ),
      iconTheme: const IconThemeData(color: CarePetColors.dusk),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: CarePetColors.dusk,
          foregroundColor: CarePetColors.alabaster,
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: CarePetColors.prussian,
          side: const BorderSide(color: CarePetColors.denim),
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: CarePetColors.prussian,
        contentTextStyle: TextStyle(color: CarePetColors.alabaster),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: CarePetColors.alabaster,
        surfaceTintColor: CarePetColors.alabaster,
        titleTextStyle: TextStyle(
          color: CarePetColors.ink,
          fontSize: 20,
          fontWeight: FontWeight.w500,
        ),
        contentTextStyle: TextStyle(color: CarePetColors.ink),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: CarePetColors.ink, height: 1.4),
        bodyMedium: TextStyle(color: CarePetColors.ink, height: 1.4),
        bodySmall: TextStyle(color: CarePetColors.dusk, height: 1.35),
        titleLarge: TextStyle(
          color: CarePetColors.ink,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: CarePetColors.ink,
          fontWeight: FontWeight.w600,
        ),
        titleSmall: TextStyle(
          color: CarePetColors.ink,
          fontWeight: FontWeight.w600,
        ),
        labelLarge: TextStyle(
          color: CarePetColors.ink,
          fontWeight: FontWeight.w600,
        ),
        labelMedium: TextStyle(color: CarePetColors.dusk),
        labelSmall: TextStyle(color: CarePetColors.dusk),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CarePetColors.alabaster,
        hintStyle: const TextStyle(color: CarePetColors.dusk),
        labelStyle: const TextStyle(color: CarePetColors.dusk),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: CarePetColors.denim.withValues(alpha: .55),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: CarePetColors.denim.withValues(alpha: .55),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: CarePetColors.dusk, width: 2),
        ),
      ),
    ),
    home: const SplashScreen(),
  );
}
