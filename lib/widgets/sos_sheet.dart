import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:fp_pbb/model/sos_model.dart';
import 'package:fp_pbb/service/location_service.dart';
import 'package:fp_pbb/service/sos_service.dart';
import 'package:fp_pbb/service/user_service.dart';
import 'package:fp_pbb/theme/app_theme.dart';

class _LocationStatus extends StatelessWidget {
  final bool locating;
  final Position? position;
  final String? address;
  final bool geocoding;
  const _LocationStatus({
    required this.locating,
    required this.position,
    this.address,
    this.geocoding = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color color;
    final IconData icon;
    final String text;
    if (locating) {
      color = AppColors.info;
      icon = Icons.my_location;
      text = 'Mendeteksi lokasi Anda...';
    } else if (position != null) {
      color = AppColors.success;
      icon = Icons.location_on;
      if (geocoding) {
        text = 'Menerjemahkan alamat jalan...';
      } else if (address != null) {
        text =
            'Alamat: $address '
            '(${position!.latitude.toStringAsFixed(4)}, '
            '${position!.longitude.toStringAsFixed(4)})';
      } else {
        text =
            'Lokasi terdeteksi & akan dikirim ke admin '
            '(${position!.latitude.toStringAsFixed(4)}, '
            '${position!.longitude.toStringAsFixed(4)})';
      }
    } else {
      color = AppColors.warning;
      icon = Icons.location_off;
      text = 'Lokasi tidak tersedia — SOS tetap dikirim tanpa titik peta.';
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          if (locating)
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: color),
            )
          else
            Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 11.5,
                color: color,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Menampilkan sheet konfirmasi SOS "Safe Me!".
Future<void> showSosSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _SosSheet(),
  );
}

class _SosSheet extends StatefulWidget {
  const _SosSheet();

  @override
  State<_SosSheet> createState() => _SosSheetState();
}

class _SosSheetState extends State<_SosSheet> {
  final _service = SosService();
  final _noteController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _sending = false;
  bool _loadingProfile = true;
  bool _locating = true;
  Position? _position;
  String? _address;
  bool _geocoding = false;

  @override
  void initState() {
    super.initState();
    _prefill();
    _locate();
  }

  Future<void> _prefill() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final profile = await UserService().getUser(user.uid);
      if (mounted && profile?.phoneNumber != null) {
        _phoneController.text = profile!.phoneNumber!;
      }
    }
    if (mounted) setState(() => _loadingProfile = false);
  }

  Future<void> _locate() async {
    final pos = await LocationService.current();
    if (!mounted) return;
    setState(() {
      _position = pos;
      _locating = false;
    });
    if (pos != null) {
      setState(() => _geocoding = true);
      final addr = await LocationService.reverseGeocode(pos.latitude, pos.longitude);
      if (!mounted) return;
      setState(() {
        _address = addr;
        _geocoding = false;
      });
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() => _sending = true);
    try {
      await _service.send(
        SosRequest(
          id: '',
          userId: user.uid,
          userName: user.displayName ?? user.email?.split('@').first ?? 'Warga',
          phone: _phoneController.text.trim().isEmpty
              ? '-'
              : _phoneController.text.trim(),
          note: _noteController.text.trim(),
          latitude: _position?.latitude,
          longitude: _position?.longitude,
          address: _address,
          createdAt: DateTime.now(),
        ),
      );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sinyal SOS terkirim! Admin akan segera menghubungi.'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal mengirim SOS. Periksa koneksi & coba lagi.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.sos_rounded,
                  color: AppColors.error,
                  size: 38,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Kirim Sinyal SOS',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Sinyal ini memberi tahu admin bahwa Anda membutuhkan '
              'pertolongan atau evakuasi. Gunakan hanya dalam keadaan darurat.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                hintText: _loadingProfile
                    ? 'Memuat nomor...'
                    : 'Nomor telepon yang bisa dihubungi',
                prefixIcon: const Icon(
                  Icons.phone_outlined,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Keterangan singkat (lokasi/kondisi)...',
              ),
            ),
            const SizedBox(height: 12),
             _LocationStatus(
               locating: _locating,
               position: _position,
               address: _address,
               geocoding: _geocoding,
             ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _sending ? null : _send,
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              icon: _sending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Icon(Icons.send_rounded, size: 20),
              label: Text(_sending ? 'Mengirim...' : 'KIRIM SOS SEKARANG'),
            ),
          ],
        ),
      ),
    );
  }
}
