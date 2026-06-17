import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fp_pbb/model/report_model.dart';
import 'package:fp_pbb/service/location_service.dart';
import 'package:fp_pbb/service/report_service.dart';
import 'package:fp_pbb/theme/app_theme.dart';

Future<void> showReportForm(BuildContext context, {DisasterReport? existing}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => ReportFormSheet(existing: existing),
  );
}

class ReportFormSheet extends StatefulWidget {
  final DisasterReport? existing;
  const ReportFormSheet({super.key, this.existing});

  @override
  State<ReportFormSheet> createState() => _ReportFormSheetState();
}

class _ReportFormSheetState extends State<ReportFormSheet> {
  final _service = ReportService();
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _descController = TextEditingController();
  final _picker = ImagePicker();

  late DisasterType _type;
  bool _submitting = false;
  bool _locating = true;
  Position? _position;
  double? _existingLat;
  double? _existingLng;
  String? _photoBase64;
  String? _address;
  bool _geocoding = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?.type ?? DisasterType.banjir;
    if (e != null) {
      _locationController.text = e.locationText;
      _descController.text = e.description;
      _existingLat = e.latitude;
      _existingLng = e.longitude;
      _photoBase64 = e.photoBase64;
      _locating = false; // pakai lokasi lama, deteksi ulang opsional
      if (e.latitude != null && e.longitude != null) {
        _reverseGeocodeExisting(e.latitude!, e.longitude!);
      }
    } else {
      _locate();
    }
  }

  Future<void> _reverseGeocodeExisting(double lat, double lng) async {
    setState(() => _geocoding = true);
    final address = await LocationService.reverseGeocode(lat, lng);
    if (!mounted) return;
    setState(() {
      _address = address;
      _geocoding = false;
    });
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
      final address = await LocationService.reverseGeocode(pos.latitude, pos.longitude);
      if (!mounted) return;
      setState(() {
        _address = address;
        _geocoding = false;
        if (address != null && _locationController.text.isEmpty) {
          _locationController.text = address;
        }
      });
    }
  }

  @override
  void dispose() {
    _locationController.dispose();
    _descController.dispose();
    super.dispose();
  }

  double? get _lat => _position?.latitude ?? _existingLat;
  double? get _lng => _position?.longitude ?? _existingLng;

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 45,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _photoBase64 = base64Encode(bytes));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Gagal mengambil foto.')));
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.primary),
              title: const Text('Ambil dari Kamera'),
              onTap: () {
                Navigator.pop(ctx);
                _pickPhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library,
                color: AppColors.primary,
              ),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.pop(ctx);
                _pickPhoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _submitting = true);
    try {
      if (_isEdit) {
        final e = widget.existing!;
        await _service.update(
          DisasterReport(
            id: e.id,
            userId: e.userId,
            userName: e.userName,
            type: _type,
            locationText: _locationController.text.trim(),
            description: _descController.text.trim(),
            latitude: _lat,
            longitude: _lng,
            photoBase64: _photoBase64,
            adminNote: e.adminNote,
            status: e.status,
            createdAt: e.createdAt,
          ),
        );
      } else {
        await _service.create(
          DisasterReport(
            id: '',
            userId: user.uid,
            userName:
                user.displayName ?? user.email?.split('@').first ?? 'Warga',
            type: _type,
            locationText: _locationController.text.trim(),
            description: _descController.text.trim(),
            latitude: _lat,
            longitude: _lng,
            photoBase64: _photoBase64,
            createdAt: DateTime.now(),
          ),
        );
      }
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEdit ? 'Laporan diperbarui.' : 'Laporan terkirim. Terima kasih!',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan laporan. Coba lagi.'),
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
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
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
              const SizedBox(height: 12),
              Row(
                children: [
                  IconButton(
                    onPressed: _submitting
                        ? null
                        : () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    color: AppColors.textDark,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: 'Kembali',
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _isEdit ? 'Edit Laporan Bencana' : 'Buat Laporan Bencana',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const _Label('Jenis Bencana'),
              const SizedBox(height: 10),
              DropdownButtonFormField<DisasterType>(
                initialValue: _type,
                isExpanded: true,
                decoration: const InputDecoration(
                  prefixIcon: Icon(
                    Icons.category_outlined,
                    color: AppColors.textMuted,
                  ),
                ),
                items: DisasterType.values
                    .map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Row(
                          children: [
                            Icon(t.icon, size: 18, color: AppColors.primary),
                            const SizedBox(width: 10),
                            Text(t.label),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (t) => t == null ? null : setState(() => _type = t),
              ),
              const SizedBox(height: 18),
              const _Label('Foto Bukti (opsional)'),
              const SizedBox(height: 8),
              _PhotoPicker(
                base64: _photoBase64,
                onTap: _showPhotoOptions,
                onRemove: () => setState(() => _photoBase64 = null),
              ),
              const SizedBox(height: 18),
              const _Label('Lokasi'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _locationController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'Mis. Jl. Merdeka, Kel. Sukajadi',
                  prefixIcon: Icon(
                    Icons.place_outlined,
                    color: AppColors.textMuted,
                  ),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Lokasi wajib diisi'
                    : null,
              ),
              const SizedBox(height: 8),
              _GpsStatus(
                locating: _locating,
                lat: _lat,
                lng: _lng,
                address: _address,
                geocoding: _geocoding,
                onRetry: () {
                  setState(() {
                    _locating = true;
                    _address = null;
                  });
                  _locate();
                },
              ),
              const SizedBox(height: 14),
              const _Label('Deskripsi'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descController,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Jelaskan kondisi di lapangan...',
                  alignLabelWithHint: true,
                ),
                validator: (v) => (v == null || v.trim().length < 10)
                    ? 'Deskripsi minimal 10 karakter'
                    : null,
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Text(_isEdit ? 'Simpan Perubahan' : 'Kirim Laporan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
      ),
    );
  }
}

class _PhotoPicker extends StatelessWidget {
  final String? base64;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  const _PhotoPicker({
    required this.base64,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    if (base64 == null || base64!.isEmpty) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 110,
          decoration: BoxDecoration(
            color: AppColors.fieldFill,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.border,
              style: BorderStyle.solid,
            ),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_a_photo_outlined, color: AppColors.textMuted),
              SizedBox(height: 6),
              Text(
                'Ketuk untuk ambil foto / pilih galeri',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      );
    }
    Uint8List bytes;
    try {
      bytes = base64Decode(base64!);
    } catch (_) {
      return const SizedBox.shrink();
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          Image.memory(
            bytes,
            height: 160,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Row(
              children: [
                _MiniButton(icon: Icons.edit, onTap: onTap),
                const SizedBox(width: 6),
                _MiniButton(icon: Icons.close, onTap: onRemove),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _MiniButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.55),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 16),
      ),
    );
  }
}

class _GpsStatus extends StatelessWidget {
  final bool locating;
  final double? lat;
  final double? lng;
  final String? address;
  final bool geocoding;
  final VoidCallback onRetry;
  const _GpsStatus({
    required this.locating,
    required this.lat,
    required this.lng,
    this.address,
    this.geocoding = false,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final Color color;
    final Widget leading;
    final String text;
    final bool showRetry;

    if (locating) {
      color = AppColors.info;
      leading = SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2, color: color),
      );
      text = 'Mendeteksi titik lokasi GPS...';
      showRetry = false;
    } else if (lat != null && lng != null) {
      color = AppColors.success;
      leading = Icon(Icons.location_on, color: color, size: 18);
      if (geocoding) {
        text = 'Menerjemahkan alamat jalan...';
      } else if (address != null) {
        text = 'Titik GPS: $address (${lat!.toStringAsFixed(4)}, ${lng!.toStringAsFixed(4)})';
      } else {
        text =
            'Titik GPS dilampirkan '
            '(${lat!.toStringAsFixed(4)}, ${lng!.toStringAsFixed(4)})';
      }
      showRetry = false;
    } else {
      color = AppColors.warning;
      leading = Icon(Icons.location_off, color: color, size: 18);
      text = 'Titik GPS belum ada.';
      showRetry = true;
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 11.5,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (showRetry)
            GestureDetector(
              onTap: onRetry,
              child: Text(
                'Coba lagi',
                style: TextStyle(
                  fontSize: 11.5,
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
