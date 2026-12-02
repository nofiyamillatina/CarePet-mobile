import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  runApp(const CarePetApp());
}

class CarePetApp extends StatelessWidget {
  const CarePetApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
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
