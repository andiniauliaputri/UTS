import 'package:flutter/material.dart';
import '../models/user_model.dart'; // ✅ Tambahkan user property
import 'sunnah_page.dart';
import 'settings_page.dart';

class MainPage extends StatelessWidget {
  final UserModel user; // ✅ Tambahkan user property
  
  final List<Map<String, String>> prayers = [
    {"name": "Shubuh", "time": "03.50"},
    {"name": "Dhuhr", "time": "11.18"},
    {"name": "Ashar", "time": "14.23"},
    {"name": "Maghrib", "time": "17.26"},
    {"name": "Isya", "time": "18.36"},
  ];

  MainPage({super.key, required this.user}); // ✅ Require user parameter

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("SUJUD TIME"),
        backgroundColor: Colors.purple.shade400,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SettingsPage(user: user), // ✅ Pass user yang sudah ada
                ),
              );
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ...prayers.map((p) => ListTile(
                  title: Text(p['name']!, style: const TextStyle(fontSize: 18)),
                  trailing: Text(p['time']!,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                )),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => SunnahPage()));
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple.shade400,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text("Sunnah Time"),
            ),
            const SizedBox(height: 24),
            const Text(
              "waktu sujud terbaik\nsujud di waktu terbaik untuk meningkatkan kekhusyukan sholat",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14),
            )
          ],
        ),
      ),
    );
  }
}
