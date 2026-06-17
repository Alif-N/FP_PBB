import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:fp_pbb/model/earthquake_model.dart';
import 'package:fp_pbb/model/report_model.dart';
import 'package:fp_pbb/service/bmkg_service.dart';
import 'package:fp_pbb/service/location_service.dart';
import 'package:fp_pbb/service/notification_service.dart';
import 'package:fp_pbb/service/report_service.dart';

/// Memantau bencana di sekitar lokasi pengguna dan memunculkan notifikasi lokal
/// saat ada kejadian dalam radius "bahaya".
///
/// Dua sumber:
/// 1. Laporan warga **terverifikasi** (Firestore, real-time) — radius per jenis.
/// 2. Gempa **BMKG** (REST, di-poll berkala) — radius menyesuaikan magnitudo.
///
/// Catatan: hanya aktif selama aplikasi terbuka (notifikasi lokal, bukan push
/// server). Untuk alert saat app tertutup butuh FCM + Cloud Functions.
class ProximityAlertService {
  ProximityAlertService({
    ReportService? reportService,
    BmkgService? bmkgService,
    Duration quakePollInterval = const Duration(minutes: 3),
  }) : _reports = reportService ?? ReportService(),
       _bmkg = bmkgService ?? BmkgService(),
       _quakePollInterval = quakePollInterval;

  final ReportService _reports;
  final BmkgService _bmkg;
  final Duration _quakePollInterval;

  Position? _userPos;
  StreamSubscription<List<DisasterReport>>? _reportSub;
  Timer? _quakeTimer;
  bool _firstReportSnapshot = true;

  final Set<String> _notifiedReportIds = {};
  final Set<String> _notifiedQuakeKeys = {};

  /// Radius bahaya laporan warga (meter) berdasarkan jenis bencana.
  /// Dampak kebakaran sangat lokal; gempa/erupsi terasa lebih luas.
  static double reportRadiusMeters(DisasterType type) {
    switch (type) {
      case DisasterType.kebakaran:
        return 3000; // 3 km
      case DisasterType.banjir:
      case DisasterType.longsor:
      case DisasterType.angin:
        return 5000; // 5 km
      case DisasterType.gempa:
      case DisasterType.gunung:
      case DisasterType.lainnya:
        return 20000; // 20 km
    }
  }

  /// Radius gempa BMKG (meter) — makin besar magnitudo, makin jauh terasa
  /// (mengacu pada prinsip "felt radius").
  static double earthquakeRadiusMeters(double magnitude) {
    if (magnitude >= 6.0) return 300000; // 300 km
    if (magnitude >= 5.0) return 150000; // 150 km
    if (magnitude >= 4.0) return 80000; // 80 km
    return 30000; // 30 km
  }

  /// Mulai memantau. Tanpa izin lokasi, fitur dimatikan diam-diam.
  Future<void> start() async {
    _userPos = await LocationService.current();
    if (_userPos == null) return;

    _reportSub = _reports.watchVerified().listen(
      _onReports,
      onError: (_) {/* abaikan (mis. izin saat logout) */},
    );

    _checkEarthquakes();
    _quakeTimer = Timer.periodic(_quakePollInterval, (_) => _checkEarthquakes());
  }

  void dispose() {
    _reportSub?.cancel();
    _quakeTimer?.cancel();
  }

  double _distanceTo(double lat, double lng) => Geolocator.distanceBetween(
    _userPos!.latitude,
    _userPos!.longitude,
    lat,
    lng,
  );

  String _km(double meters) => (meters / 1000).toStringAsFixed(1);

  void _onReports(List<DisasterReport> reports) {
    // Snapshot pertama hanya menandai laporan lama sebagai "sudah dilihat"
    // agar tidak membanjiri notifikasi saat aplikasi baru dibuka.
    if (_firstReportSnapshot) {
      _firstReportSnapshot = false;
      _notifiedReportIds.addAll(reports.map((r) => r.id));
      return;
    }

    for (final r in reports) {
      if (_notifiedReportIds.contains(r.id) || !r.hasLocation) continue;
      _notifiedReportIds.add(r.id);

      final dist = _distanceTo(r.latitude!, r.longitude!);
      if (dist > reportRadiusMeters(r.type)) continue;

      NotificationService.instance.showAlert(
        title: '⚠️ ${r.type.label} ${_km(dist)} km dari Anda',
        body: '${r.locationText}\n${r.description}',
      );
    }
  }

  Future<void> _checkEarthquakes() async {
    if (_userPos == null) return;
    try {
      final quakes = <Earthquake>[
        await _bmkg.latest(),
        ...await _bmkg.majorRecent(),
      ];
      for (final q in quakes) {
        _evaluateQuake(q);
      }
    } catch (_) {
      /* abaikan kegagalan poll (offline / BMKG down) */
    }
  }

  void _evaluateQuake(Earthquake q) {
    final key = '${q.dateTime?.toIso8601String() ?? q.tanggal}|${q.wilayah}';
    if (_notifiedQuakeKeys.contains(key)) return;

    // Hanya gempa yang masih relevan (≤ 1 jam terakhir) agar tidak
    // memunculkan notifikasi kejadian basi saat aplikasi dibuka.
    final dt = q.dateTime;
    if (dt != null && DateTime.now().difference(dt) > const Duration(hours: 1)) {
      _notifiedQuakeKeys.add(key);
      return;
    }

    final dist = _distanceTo(q.latitude, q.longitude);
    if (dist > earthquakeRadiusMeters(q.magnitude)) {
      _notifiedQuakeKeys.add(key);
      return;
    }

    _notifiedQuakeKeys.add(key);
    final tsunami = q.tsunamiRisk
        ? '\n🌊 Berpotensi tsunami — ikuti arahan evakuasi resmi.'
        : '';
    NotificationService.instance.showAlert(
      title: 'Gempa M${q.magnitude} • ${_km(dist)} km dari Anda',
      body: '${q.wilayah}\nKedalaman ${q.kedalaman}$tsunami',
    );
  }
}
