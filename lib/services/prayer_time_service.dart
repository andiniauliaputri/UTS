import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';

class PrayerTimeService {
  Future<PrayerTimes> getPrayerTimes() async {
    // Dapatkan lokasi saat ini
    Position position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );

    // Buat koordinat
    final coordinates = Coordinates(position.latitude, position.longitude);

    // Parameter perhitungan (Muslim World League)
    final params = CalculationMethod.muslim_world_league.getParameters();

    // Hitung waktu shalat untuk hari ini
    final prayerTimes = PrayerTimes.today(coordinates, params);

    return prayerTimes;
  }
}