import 'package:flutter/material.dart';

/// Lokasi kota untuk prakiraan cuaca BMKG (kode adm4 terverifikasi).
class WeatherCity {
  final String name;
  final String province;
  final String adm4;
  const WeatherCity(this.name, this.province, this.adm4);

  static const List<WeatherCity> all = [
    WeatherCity('Jakarta', 'DKI Jakarta', '31.74.04.1003'),
    WeatherCity('Bandung', 'Jawa Barat', '32.73.09.1001'),
    WeatherCity('Semarang', 'Jawa Tengah', '33.74.07.1001'),
    WeatherCity('Yogyakarta', 'D.I. Yogyakarta', '34.71.05.1001'),
    WeatherCity('Surabaya', 'Jawa Timur', '35.78.23.1001'),
    WeatherCity('Denpasar', 'Bali', '51.71.01.1001'),
    WeatherCity('Makassar', 'Sulawesi Selatan', '73.71.03.1001'),
  ];
}

class WeatherForecast {
  final DateTime? localDateTime;
  final double temperature;
  final int humidity;
  final String description;
  final double windSpeed;

  WeatherForecast({
    required this.localDateTime,
    required this.temperature,
    required this.humidity,
    required this.description,
    required this.windSpeed,
  });

  factory WeatherForecast.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic v) =>
        v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
    int toInt(dynamic v) => v is num ? v.round() : int.tryParse('$v') ?? 0;

    return WeatherForecast(
      localDateTime: DateTime.tryParse(
        (json['local_datetime'] ?? '').toString().replaceFirst(' ', 'T'),
      ),
      temperature: toDouble(json['t']),
      humidity: toInt(json['hu']),
      description: (json['weather_desc'] ?? '-').toString(),
      windSpeed: toDouble(json['ws']),
    );
  }

  IconData get icon {
    final d = description.toLowerCase();
    if (d.contains('petir')) return Icons.thunderstorm;
    if (d.contains('lebat') || d.contains('hujan')) {
      return Icons.water_drop;
    }
    if (d.contains('kabut') || d.contains('asap') || d.contains('udara')) {
      return Icons.foggy;
    }
    if (d.contains('cerah berawan')) return Icons.wb_cloudy;
    if (d.contains('berawan') || d.contains('mendung')) return Icons.cloud;
    if (d.contains('cerah')) return Icons.wb_sunny;
    return Icons.cloud_queue;
  }
}

class WeatherResult {
  final String kotkab;
  final String kecamatan;
  final List<WeatherForecast> forecasts;

  WeatherResult({
    required this.kotkab,
    required this.kecamatan,
    required this.forecasts,
  });

  WeatherForecast? get current {
    if (forecasts.isEmpty) return null;
    final now = DateTime.now();
    WeatherForecast best = forecasts.first;
    Duration bestDiff = const Duration(days: 999);
    for (final f in forecasts) {
      final dt = f.localDateTime;
      if (dt == null) continue;
      final diff = dt.difference(now).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        best = f;
      }
    }
    return best;
  }

  factory WeatherResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    Map<String, dynamic> lokasi = {};
    final List<WeatherForecast> forecasts = [];

    if (data is List && data.isNotEmpty) {
      final first = data.first as Map<String, dynamic>;
      lokasi = (first['lokasi'] as Map<String, dynamic>?) ?? {};
      final cuaca = first['cuaca'];
      if (cuaca is List) {
        for (final day in cuaca) {
          if (day is List) {
            for (final item in day) {
              if (item is Map<String, dynamic>) {
                forecasts.add(WeatherForecast.fromJson(item));
              }
            }
          }
        }
      }
    }

    if (lokasi.isEmpty && json['lokasi'] is Map<String, dynamic>) {
      lokasi = json['lokasi'] as Map<String, dynamic>;
    }

    return WeatherResult(
      kotkab: (lokasi['kotkab'] ?? '-').toString(),
      kecamatan: (lokasi['kecamatan'] ?? '-').toString(),
      forecasts: forecasts,
    );
  }
}
