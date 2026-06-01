import 'package:geolocator/geolocator.dart';

/// Mengambil lokasi GPS perangkat dengan penanganan izin yang aman.
class LocationService {
  /// Mengembalikan posisi saat ini, atau `null` bila izin ditolak / GPS mati /
  /// timeout. Tidak pernah melempar error ke pemanggil.
  static Future<Position?> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      ).timeout(const Duration(seconds: 12));
    } catch (_) {
      return null;
    }
  }
}
