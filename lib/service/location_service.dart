import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class LocationService {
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

  static Future<String?> reverseGeocode(double lat, double lng) async {
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=$lat&lon=$lng&accept-language=id',
      );
      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'FP-PBB-Disaster-Alert-App/1.0',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final address = data['address'] as Map<String, dynamic>?;
        if (address != null) {
          final road = address['road'] as String?;
          final neighbourhood = address['neighbourhood'] as String?;
          final suburb = address['suburb'] as String?;
          final village = address['village'] as String?;
          final city = address['city'] as String? ??
              address['town'] as String? ??
              address['municipality'] as String?;

          final List<String> parts = [];
          if (road != null) {
            parts.add(road);
          } else if (neighbourhood != null) {
            parts.add(neighbourhood);
          }

          final localArea = suburb ?? village;
          if (localArea != null) {
            parts.add(localArea);
          }
          if (city != null) {
            parts.add(city);
          }

          if (parts.isNotEmpty) {
            return parts.join(', ');
          }
        }
        return data['display_name'] as String?;
      }
    } catch (_) {
      return null;
    }
    return null;
  }
}
