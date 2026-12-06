import 'package:flutter/material.dart';

import 'screens/inicio_screen.dart';

void main() {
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
