import 'package:flutter/material.dart';
import '../models/user_model.dart'; // Menggunakan model User
import 'personal_data_page.dart';  // Navigasi ke halaman Personal Data

class ProfilePage extends StatefulWidget {
  final UserModel user; // Terima data pengguna yang sudah login

  const ProfilePage({super.key, required this.user});

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Fungsi untuk memperbarui data pengguna setelah perubahan
  void updateUserData(UserModel updatedUser) {
    setState(() {
      widget.user.name = updatedUser.name;
      widget.user.email = updatedUser.email;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: Colors.purple,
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
              widget.user.name, // Nama pengguna yang diteruskan dari halaman login
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              widget.user.email, // Email pengguna yang diteruskan
              style: const TextStyle(fontSize: 18, color: Colors.black45),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Navigasi ke halaman Personal Data untuk mengedit
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PersonalDataPage(user: widget.user), // Pass data user
                  ),
                ).then((updatedUser) {
                  if (updatedUser != null) {
                    // Perbarui data user di halaman Profile setelah kembali dari PersonalDataPage
                    updateUserData(updatedUser);
                  }
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple.shade400,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 14),
              ),
              child: const Text("Edit Profile"),
            ),
          ],
        ),
      ),
    );
  }
}
