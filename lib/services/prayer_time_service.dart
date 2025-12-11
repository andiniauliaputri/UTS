import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class PrayerTimeService {
  // Enum untuk metode perhitungan
  static const String PREF_CALCULATION_METHOD = 'calculation_method';
  
  // Daftar metode perhitungan yang tersedia
  static const Map<String, String> calculationMethods = {
    'muslim_world_league': 'Muslim World League',
    'egyptian': 'Egyptian General Authority',
    'karachi': 'University of Islamic Sciences, Karachi',
    'umm_al_qura': 'Umm al-Qura University, Makkah',
    'dubai': 'Dubai',
    'qatar': 'Qatar',
    'kuwait': 'Kuwait',
    'singapore': 'Singapore',
  };

  // Ambil lokasi user
  Future<Position> _getUserLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied');
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  // Ambil metode perhitungan yang disimpan
  Future<String> _getSavedCalculationMethod() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(PREF_CALCULATION_METHOD) ?? 'muslim_world_league';
  }

  // Simpan metode perhitungan
  Future<void> saveCalculationMethod(String method) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(PREF_CALCULATION_METHOD, method);
  }

  // Dapatkan CalculationParameters berdasarkan metode
  CalculationParameters _getCalculationParameters(String method) {
    switch (method) {
      case 'egyptian':
        return CalculationMethod.egyptian.getParameters();
      case 'karachi':
        return CalculationMethod.karachi.getParameters();
      case 'umm_al_qura':
        return CalculationMethod.umm_al_qura.getParameters();
      case 'dubai':
        return CalculationMethod.dubai.getParameters();
      case 'qatar':
        return CalculationMethod.qatar.getParameters();
      case 'kuwait':
        return CalculationMethod.kuwait.getParameters();
      case 'singapore':
        return CalculationMethod.singapore.getParameters();
      case 'muslim_world_league':
      default:
        return CalculationMethod.muslim_world_league.getParameters();
    }
  }

  // Ambil waktu shalat untuk hari ini
  Future<PrayerTimes> getPrayerTimes() async {
    try {
      Position position = await _getUserLocation();
      final coordinates = Coordinates(position.latitude, position.longitude);
      
      String method = await _getSavedCalculationMethod();
      final params = _getCalculationParameters(method);
      
      // Set madhab (default Shafi untuk Indonesia)
      params.madhab = Madhab.shafi;
      
      final prayerTimes = PrayerTimes.today(coordinates, params);
      return prayerTimes;
    } catch (e) {
      throw Exception('Error getting prayer times: $e');
    }
  }

  // Format waktu shalat menjadi string yang mudah dibaca
  Map<String, String> formatPrayerTimes(PrayerTimes prayerTimes) {
    final timeFormat = DateFormat('HH:mm');
    
    return {
      'Subuh': timeFormat.format(prayerTimes.fajr),
      'Terbit': timeFormat.format(prayerTimes.sunrise),
      'Dzuhur': timeFormat.format(prayerTimes.dhuhr),
      'Ashar': timeFormat.format(prayerTimes.asr),
      'Maghrib': timeFormat.format(prayerTimes.maghrib),
      'Isya': timeFormat.format(prayerTimes.isha),
    };
  }

  // Dapatkan waktu shalat berikutnya
  Map<String, dynamic> getNextPrayer(PrayerTimes prayerTimes) {
    final now = DateTime.now();
    
    Map<String, DateTime> prayers = {
      'Subuh': prayerTimes.fajr,
      'Dzuhur': prayerTimes.dhuhr,
      'Ashar': prayerTimes.asr,
      'Maghrib': prayerTimes.maghrib,
      'Isya': prayerTimes.isha,
    };

    for (var entry in prayers.entries) {
      if (entry.value.isAfter(now)) {
        Duration timeLeft = entry.value.difference(now);
        return {
          'name': entry.key,
          'time': entry.value,
          'timeLeft': timeLeft,
          'formattedTime': DateFormat('HH:mm').format(entry.value),
        };
      }
    }

    // Jika sudah lewat Isya, kembalikan Subuh besok
    final tomorrow = now.add(const Duration(days: 1));
    final tomorrowCoordinates = Coordinates(0, 0); // Will be replaced with actual coordinates
    
    return {
      'name': 'Subuh',
      'time': tomorrow,
      'timeLeft': const Duration(hours: 0),
      'formattedTime': 'Besok',
    };
  }

  // Hitung waktu shalat sunnah
  Map<String, String> getSunnahPrayerTimes(PrayerTimes prayerTimes) {
    final timeFormat = DateFormat('HH:mm');
    
    // Dhuha: 15 menit setelah terbit sampai 15 menit sebelum dzuhur
    final dhuhaStart = prayerTimes.sunrise.add(const Duration(minutes: 15));
    final dhuhaEnd = prayerTimes.dhuhr.subtract(const Duration(minutes: 15));
    
    // Tahajud: sepertiga malam terakhir (sekitar 2-3 jam sebelum subuh)
    final tahajudStart = prayerTimes.fajr.subtract(const Duration(hours: 3));
    final tahajudEnd = prayerTimes.fajr.subtract(const Duration(minutes: 15));
    
    // Witir: setelah Isya sampai sebelum Subuh
    final witirStart = prayerTimes.isha.add(const Duration(minutes: 15));
    final witirEnd = prayerTimes.fajr.subtract(const Duration(minutes: 15));
    
    return {
      'Dhuha (Mulai)': timeFormat.format(dhuhaStart),
      'Dhuha (Akhir)': timeFormat.format(dhuhaEnd),
      'Tahajud (Mulai)': timeFormat.format(tahajudStart),
      'Tahajud (Akhir)': timeFormat.format(tahajudEnd),
      'Witir (Mulai)': timeFormat.format(witirStart),
      'Witir (Akhir)': timeFormat.format(witirEnd),
    };
  }
}
