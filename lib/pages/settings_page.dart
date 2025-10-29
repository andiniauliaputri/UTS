import 'package:flutter/material.dart';
import '../models/user_model.dart';
import 'personal_data_page.dart';  // Ensure you have the PersonalDataPage import
import 'reminder_preferences_page.dart'; // Add this import for ReminderPreferencesPage

class SettingsPage extends StatelessWidget {
  final UserModel user;

  const SettingsPage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.purple.shade400,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context); // Go back to the previous screen
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.grey.shade300,
              child: const Icon(Icons.person, size: 50, color: Colors.black),
            ),
            const SizedBox(height: 10),
            Text(
              user.name, // User's name from the passed data
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              user.email, // User's email from the passed data
              style: const TextStyle(fontSize: 18, color: Colors.black45),
            ),
            const SizedBox(height: 40),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Personal Data option
                ListTile(
                  leading: const Icon(Icons.person),
                  title: const Text('Personal Data'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // Navigate to PersonalDataPage
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PersonalDataPage(user: user), // Pass user data
                      ),
                    );
                  },
                ),
                // Reminder Preferences option
                ListTile(
                  leading: const Icon(Icons.notifications),
                  title: const Text('Reminder Preferences'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // Navigate to ReminderPreferencesPage
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReminderPreferencesPage(user: user), // Pass user data
                      ),
                    );
                  },
                ),
              ],
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                Navigator.popUntil(context, ModalRoute.withName('/login'));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple.shade400,
                padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Logout', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
