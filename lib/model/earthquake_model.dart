/// Model gempa bumi dari API BMKG (data.bmkg.go.id/DataMKG/TEWS).
class Earthquake {
  final String tanggal;
  final String jam;
  final DateTime? dateTime;
  final double latitude;
  final double longitude;
  final String lintang;
  final String bujur;
  final double magnitude;
  final String kedalaman;
  final String wilayah;
  final String potensi;
  final String? dirasakan;

  Earthquake({
    required this.tanggal,
    required this.jam,
    required this.dateTime,
    required this.latitude,
    required this.longitude,
    required this.lintang,
    required this.bujur,
    required this.magnitude,
    required this.kedalaman,
    required this.wilayah,
    required this.potensi,
    this.dirasakan,
  });

  bool get tsunamiRisk {
    final p = potensi.toLowerCase();
    return p.contains('berpotensi') && !p.contains('tidak berpotensi');
  }

  factory Earthquake.fromJson(Map<String, dynamic> json) {
    final coords = (json['Coordinates'] ?? '').toString().split(',');
    double parseCoord(int i) {
      if (coords.length <= i) return 0;
      return double.tryParse(coords[i].trim()) ?? 0;
    }

    return Earthquake(
      tanggal: (json['Tanggal'] ?? '').toString(),
      jam: (json['Jam'] ?? '').toString(),
      dateTime: DateTime.tryParse((json['DateTime'] ?? '').toString()),
      latitude: parseCoord(0),
      longitude: parseCoord(1),
      lintang: (json['Lintang'] ?? '').toString(),
      bujur: (json['Bujur'] ?? '').toString(),
      magnitude: double.tryParse((json['Magnitude'] ?? '0').toString()) ?? 0,
      kedalaman: (json['Kedalaman'] ?? '-').toString(),
      wilayah: (json['Wilayah'] ?? 'Tidak diketahui').toString(),
      potensi: (json['Potensi'] ?? '-').toString(),
      dirasakan: json['Dirasakan']?.toString(),
    );
  }
}
