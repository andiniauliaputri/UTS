import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/user_model.dart';

class DatabaseService {
  static const String _filename = 'users_database.json';

  // Mendapatkan path file database
  Future<File> _getDatabaseFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_filename');
  }

  // Membaca semua user dari database JSON
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      final file = await _getDatabaseFile();
      
      if (!await file.exists()) {
        return [];
      }
      
      final contents = await file.readAsString();
      final json = jsonDecode(contents) as Map<String, dynamic>;
      final users = json['users'] as List? ?? [];
      return List<Map<String, dynamic>>.from(users);
    } catch (e) {
      print('Error reading users: $e');
      return [];
    }
  }

  // Mencari user berdasarkan email
  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    try {
      final users = await getAllUsers();
      try {
        final user = users.firstWhere((u) => u['email'] == email);
        return user;
      } catch (e) {
        return null;
      }
    } catch (e) {
      print('Error finding user: $e');
      return null;
    }
  }

  // Menyimpan user baru (register)
  Future<bool> saveUser(String name, String email, String password) async {
    try {
      final file = await _getDatabaseFile();
      
      // Baca data yang ada
      List<Map<String, dynamic>> users = await getAllUsers();
      
      // Cek apakah email sudah terdaftar
      try {
        users.firstWhere((u) => u['email'] == email);
        return false; // Email sudah terdaftar
      } catch (e) {
        // Email belum terdaftar, lanjutkan
      }
      
      // Buat user baru
      final newUser = {
        'id': DateTime.now().millisecondsSinceEpoch,
        'name': name,
        'email': email,
        'password': password,
        'createdAt': DateTime.now().toIso8601String(),
      };
      
      users.add(newUser);
      
      // Simpan kembali ke file
      final data = {'users': users};
      await file.writeAsString(jsonEncode(data));
      
      return true;
    } catch (e) {
      print('Error saving user: $e');
      return false;
    }
  }

  // Verifikasi login dengan email dan password
  Future<UserModel?> verifyLogin(String email, String password) async {
    try {
      final user = await getUserByEmail(email);
      
      if (user == null) {
        return null;
      }
      
      // Verifikasi password
      if (user['password'] != password) {
        return null;
      }
      
      // Jika berhasil, return UserModel
      return UserModel(
        id: user['id'] ?? 1,
        name: user['name'] ?? '',
        email: user['email'] ?? '',
        password: user['password'] ?? '',
        reminderActive: true,
        shubuhReminder: true,
        dhuhrReminder: true,
        asharReminder: true,
        maghribReminder: true,
        isyaReminder: true,
      );
    } catch (e) {
      print('Error verifying login: $e');
      return null;
    }
  }

  // Menghapus semua data (untuk testing/reset)
  Future<bool> clearDatabase() async {
    try {
      final file = await _getDatabaseFile();
      if (await file.exists()) {
        await file.delete();
      }
      return true;
    } catch (e) {
      print('Error clearing database: $e');
      return false;
    }
  }
}
