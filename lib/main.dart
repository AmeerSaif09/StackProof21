import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const StackProofApp());
}

class StackProofApp extends StatelessWidget {
  const StackProofApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseColor = Colors.indigo;

    return MaterialApp(
      title: 'StackProof',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: baseColor),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFAFAFC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.black87,
          elevation: 0,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
