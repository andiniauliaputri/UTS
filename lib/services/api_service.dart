import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';

class ApiService {
  // Mengambil lokasi pengguna untuk menghitung waktu shalat
  Future<Position> _getUserLocation() async {
    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      throw Exception("Permission denied");
    }
    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  // Mengambil waktu shalat berdasarkan lokasi
  Future<List<String>> getPrayerTimes() async {
    try {
      Position position = await _getUserLocation();
      final coordinates = Coordinates(position.latitude, position.longitude);
      
      // Perbaikan: Gunakan CalculationMethod dengan benar
      final params = CalculationMethod.karachi.getParameters();
      params.madhab = Madhab.shafi;
      
      final prayerTimes = PrayerTimes.today(coordinates, params); 

      return [
        prayerTimes.fajr.toString(),
        prayerTimes.dhuhr.toString(),
        prayerTimes.asr.toString(),
        prayerTimes.maghrib.toString(),
        prayerTimes.isha.toString(),
      ];
    } catch (e) {
      throw Exception("Error fetching prayer times: $e");
    }
  }

  // Fungsi login untuk memverifikasi pengguna
  Future<UserModel?> login(String email, String password) async {
    try {
      if (email == "andini12@gmail.com" && password == "andin123") {
        final prefs = await SharedPreferences.getInstance();
        return UserModel(
          id: 1,
          name: prefs.getString('userName') ?? "ANDIN",
          email: email,
          password: password,
          reminderActive: true,
          shubuhReminder: prefs.getBool('shubuhReminder') ?? true,
          dhuhrReminder: prefs.getBool('dhuhrReminder') ?? true,
          asharReminder: prefs.getBool('asharReminder') ?? true,
          maghribReminder: prefs.getBool('maghribReminder') ?? true,
          isyaReminder: prefs.getBool('isyaReminder') ?? true,
        );
      } else {
        return null;
      }
    } catch (e) {
      throw Exception("Error during login: $e");
    }
  }

  // Fungsi registrasi pengguna
  Future<Map<String, dynamic>> register(String username, String email, String password) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userName', username);
      await prefs.setString('userEmail', email);
      await prefs.setString('userPassword', password);
      return {'success': true, 'message': 'Registration Successful'};
    } catch (e) {
      return {'success': false, 'message': 'Registration Failed: $e'};
    }
  }

  // Fungsi untuk memperbarui data pribadi pengguna
  Future<bool> updatePersonalData({
    required int userId,
    required String fullName,
    required String email,
    required String phoneNumber,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userName', fullName);
      await prefs.setString('userEmail', email);
      await prefs.setString('userPhone', phoneNumber);
      await prefs.setInt('userId', userId);
      return true;
    } catch (e) {
      print('Error updating personal data: $e');
      return false;
    }
  }

  // Mengambil profil pengguna dari SharedPreferences
  Future<Map<String, dynamic>?> getUserProfile(int userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return {
        'id': prefs.getInt('userId') ?? userId,
        'name': prefs.getString('userName') ?? 'ANDIN',
        'email': prefs.getString('userEmail') ?? 'ANDIN@gmail.com',
        'phone': prefs.getString('userPhone') ?? '',
      };
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }

  // Fungsi untuk memperbarui preferensi pengingat shalat
  Future<bool> updateReminderPreferences({
    required int userId,
    required bool shubuhReminder,
    required bool dhuhrReminder,
    required bool asharReminder,
    required bool maghribReminder,
    required bool isyaReminder,
    bool dhuhaReminder = false,
    bool tahajudReminder = false,
    bool witirReminder = false,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('shubuhReminder', shubuhReminder);
      await prefs.setBool('dhuhrReminder', dhuhrReminder);
      await prefs.setBool('asharReminder', asharReminder);
      await prefs.setBool('maghribReminder', maghribReminder);
      await prefs.setBool('isyaReminder', isyaReminder);
      await prefs.setBool('dhuhaReminder', dhuhaReminder);
      await prefs.setBool('tahajudReminder', tahajudReminder);
      await prefs.setBool('witirReminder', witirReminder);
      return true;
    } catch (e) {
      print('Error updating reminder preferences: $e');
      return false;
    }
  }

  // Fungsi logout untuk menghapus status login pengguna
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');
  }

  // Mengecek apakah pengguna sudah login
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }

  // Menetapkan status login pengguna
  Future<void> setLoggedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', value);
  }
}