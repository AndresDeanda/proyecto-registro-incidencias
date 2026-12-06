import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/inicio_screen.dart';
import 'services/api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Si el usuario ya guardó una dirección del servidor, se usa esa
  final prefs = await SharedPreferences.getInstance();
  final guardada = prefs.getString('servidor_url');
  if (guardada != null) {
    baseUrl = guardada;
  }

  runApp(const InciTechApp());
}

class InciTechApp extends StatelessWidget {
  const InciTechApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'InciTech',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1769AA)),
        scaffoldBackgroundColor: const Color(0xFFF4F7FB),
      ),
      home: const InicioScreen(),
    );
  }
}
