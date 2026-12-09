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
        primary: CarePetColors.ink,
        onPrimary: CarePetColors.white,
        secondary: CarePetColors.dusk,
        onSecondary: CarePetColors.white,
        surface: CarePetColors.white,
        onSurface: CarePetColors.ink,
        error: Color(0xFFB91C1C),
        onError: CarePetColors.white,
      ),
      scaffoldBackgroundColor: CarePetColors.alabaster,
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        backgroundColor: CarePetColors.ink,
        foregroundColor: CarePetColors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: CarePetColors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: CarePetColors.white,
        surfaceTintColor: CarePetColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CarePetStyle.cardRadius),
          side: const BorderSide(color: CarePetColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: CarePetColors.border,
      ),
      iconTheme: const IconThemeData(color: CarePetColors.dusk),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: CarePetColors.ink,
          foregroundColor: CarePetColors.white,
          disabledBackgroundColor: CarePetColors.denim.withValues(alpha: .45),
          disabledForegroundColor: CarePetColors.white,
          minimumSize: const Size(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(CarePetStyle.buttonRadius),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: CarePetColors.white,
          foregroundColor: CarePetColors.ink,
          side: const BorderSide(color: CarePetColors.border),
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(CarePetStyle.buttonRadius),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: CarePetColors.dusk,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: CarePetColors.ink,
        contentTextStyle: TextStyle(color: CarePetColors.white),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: CarePetColors.white,
        surfaceTintColor: CarePetColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CarePetStyle.cardRadius),
        ),
        titleTextStyle: const TextStyle(
          color: CarePetColors.ink,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: const TextStyle(color: CarePetColors.ink, height: 1.4),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: CarePetColors.ink, fontSize: 15, height: 1.4),
        bodyMedium: TextStyle(color: CarePetColors.ink, fontSize: 14, height: 1.4),
        bodySmall: TextStyle(color: CarePetColors.denim, fontSize: 12, height: 1.35),
        titleLarge: TextStyle(
          color: CarePetColors.ink,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: CarePetColors.ink,
          fontWeight: FontWeight.w700,
        ),
        titleSmall: TextStyle(
          color: CarePetColors.ink,
          fontWeight: FontWeight.w600,
        ),
        labelLarge: TextStyle(
          color: CarePetColors.ink,
          fontWeight: FontWeight.w600,
        ),
        labelMedium: TextStyle(color: CarePetColors.denim),
        labelSmall: TextStyle(color: CarePetColors.denim),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CarePetColors.white,
        hintStyle: const TextStyle(color: CarePetColors.denim, fontSize: 14),
        labelStyle: const TextStyle(color: CarePetColors.denim, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CarePetStyle.inputRadius),
          borderSide: const BorderSide(color: CarePetColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CarePetStyle.inputRadius),
          borderSide: const BorderSide(color: CarePetColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CarePetStyle.inputRadius),
          borderSide: const BorderSide(color: CarePetColors.dusk, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CarePetStyle.inputRadius),
          borderSide: const BorderSide(color: Color(0xFFB91C1C)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CarePetStyle.inputRadius),
          borderSide: const BorderSide(color: Color(0xFFB91C1C), width: 1.6),
        ),
      ),
    ),
    home: const SplashScreen(),
  );
}
