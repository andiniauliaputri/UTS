import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:io';
import 'services/prayer_record_service.dart';
import 'services/notification_service.dart'; // ✅ TAMBAHKAN INI
import 'pages/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // ✅ Inisialisasi sqflite_ffi untuk desktop platform
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  
  // Inisialisasi database
  await PrayerRecordService.instance.database;
  
  // ✅ TAMBAHKAN: Inisialisasi NotificationService untuk mobile
  if (Platform.isAndroid || Platform.isIOS) {
    try {
      final notificationService = NotificationService();
      await notificationService.init();
      print('✅ NotificationService initialized successfully');
    } catch (e) {
      print('❌ Failed to initialize NotificationService: $e');
    }
  }
  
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