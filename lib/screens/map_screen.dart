import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:fp_pbb/model/earthquake_model.dart';
import 'package:fp_pbb/service/bmkg_service.dart';
import 'package:fp_pbb/theme/app_theme.dart';
import 'package:fp_pbb/widgets/earthquake_widgets.dart';

/// Peta sebaran gempa BMKG di atas tile OpenStreetMap (tanpa API key).
class MapScreen extends StatefulWidget {
  /// Jika diisi, peta langsung fokus & menyorot gempa ini.
  final Earthquake? focus;
  const MapScreen({super.key, this.focus});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _service = BmkgService();
  final _mapController = MapController();

  static final LatLng _indonesia = const LatLng(-2.5, 118.0);

  List<Earthquake> _quakes = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _service.latest(),
        _service.majorRecent(),
        _service.felt(),
      ]);
      final latest = results[0] as Earthquake;
      final major = results[1] as List<Earthquake>;
      final felt = results[2] as List<Earthquake>;

      // Gabung & buang duplikat berdasarkan waktu+wilayah.
      final map = <String, Earthquake>{};
      for (final q in [latest, ...major, ...felt]) {
        map['${q.dateTime?.toIso8601String()}_${q.wilayah}'] = q;
      }
      if (!mounted) return;
      setState(() {
        _quakes = map.values.toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat data gempa. Periksa koneksi internet.';
        _loading = false;
      });
    }
  }

  List<Marker> _markers() {
    return _quakes
        .where((q) => q.latitude != 0 || q.longitude != 0)
        .map(
          (q) => Marker(
            point: LatLng(q.latitude, q.longitude),
            width: 46,
            height: 46,
            child: GestureDetector(
              onTap: () => showEarthquakeDetail(context, q),
              child: _QuakeMarker(magnitude: q.magnitude),
            ),
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final focus = widget.focus;
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Peta Sebaran Gempa',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: focus != null
                  ? LatLng(focus.latitude, focus.longitude)
                  : _indonesia,
              initialZoom: focus != null ? 6.5 : 4.2,
              minZoom: 3,
              maxZoom: 12,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.fp_pbb',
              ),
              MarkerLayer(markers: _markers()),
              const RichAttributionWidget(
                attributions: [
                  TextSourceAttribution('© OpenStreetMap contributors'),
                ],
              ),
            ],
          ),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_error != null)
            Center(child: _ErrorCard(message: _error!, onRetry: _load))
          else
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: _Legend(count: _quakes.length),
            ),
        ],
      ),
    );
  }
}

class _QuakeMarker extends StatelessWidget {
  final double magnitude;
  const _QuakeMarker({required this.magnitude});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.magnitude(magnitude);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.5),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            magnitude.toStringAsFixed(1),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  final int count;
  const _Legend({required this.count});

  @override
  Widget build(BuildContext context) {
    Widget dot(Color c, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textDark),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Menampilkan $count titik gempa • ketuk untuk detail',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              dot(AppColors.magnitude(3), 'M < 4'),
              dot(AppColors.magnitude(4), 'M 4–5'),
              dot(AppColors.magnitude(5), 'M 5–6'),
              dot(AppColors.magnitude(6), 'M ≥ 6'),
            ],
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorCard({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off, size: 40, color: AppColors.textMuted),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: onRetry, child: const Text('Coba Lagi')),
        ],
      ),
    );
  }
}
