import 'package:flutter/material.dart';
import 'pages/login_page.dart';

void main() {
  runApp(const SujudTimeApp());
}

class SujudTimeApp extends StatelessWidget {
  const SujudTimeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sujud Time',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purpleAccent),
        scaffoldBackgroundColor: const Color(0xFFF3A8F1),
        textTheme: const TextTheme(bodyMedium: TextStyle(color: Colors.black87)),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.purple.shade300,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          hintStyle: const TextStyle(color: Colors.white),
        ),
      ),
      home: const LoginPage(),
    );
  }
}