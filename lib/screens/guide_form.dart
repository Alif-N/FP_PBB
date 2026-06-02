import 'package:flutter/material.dart';
import 'package:fp_pbb/model/disaster_guide_model.dart';
import 'package:fp_pbb/service/disaster_guide_service.dart';
import 'package:fp_pbb/theme/app_theme.dart';

class GuideFormScreen extends StatefulWidget {
  final DisasterGuide? existing;

  const GuideFormScreen({super.key, this.existing});

  @override
  State<GuideFormScreen> createState() => _GuideFormScreenState();
}

class _GuideFormScreenState extends State<GuideFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = DisasterGuideService();

  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late final TextEditingController _imageUrlController;
  late final TextEditingController _stepsController;
  late GuideSeverity _severity;

  bool _isSaving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final g = widget.existing;
    _titleController = TextEditingController(text: g?.title ?? '');
    _contentController = TextEditingController(text: g?.content ?? '');
    _imageUrlController = TextEditingController(text: g?.imageUrl ?? '');
    _stepsController = TextEditingController(text: g?.steps.join('\n') ?? '');
    _severity = g?.severity ?? GuideSeverity.lowRisk;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _imageUrlController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  List<String> _parseSteps(String text) {
    return text
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final steps = _parseSteps(_stepsController.text);
      final imageUrl = _imageUrlController.text.trim();
      if (_isEdit) {
        await _service.update(
          widget.existing!.copyWith(
            title: _titleController.text.trim(),
            content: _contentController.text.trim(),
            imageUrl: imageUrl.isEmpty ? null : imageUrl,
            severity: _severity,
            steps: steps,
          ),
        );
      } else {
        await _service.create(
          DisasterGuide(
            id: '',
            title: _titleController.text.trim(),
            content: _contentController.text.trim(),
            imageUrl: imageUrl.isEmpty ? null : imageUrl,
            severity: _severity,
            steps: steps,
            createdAt: DateTime.now(),
          ),
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEdit ? 'Panduan diperbarui.' : 'Panduan ditambahkan.',
          ),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Panduan' : 'Tambah Panduan'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Label('Nama Bencana'),
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Gempa Bumi, Tanah Longsor, dll.',
                  prefixIcon: Icon(Icons.title_outlined),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Nama bencana wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),

              const _Label('Tingkat Risiko'),
              DropdownButtonFormField<GuideSeverity>(
                initialValue: _severity,
                items: GuideSeverity.values
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: s.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(s.label),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _severity = v ?? _severity),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.shield_outlined),
                ),
              ),
              const SizedBox(height: 16),

              const _Label('Image URL (Backdrop Card)'),
              const Padding(
                padding: EdgeInsets.only(bottom: 6, left: 4),
                child: Text(
                  'Tempel URL gambar (opsional). Jika kosong, dipakai warna default.',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ),
              TextFormField(
                controller: _imageUrlController,
                keyboardType: TextInputType.url,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'https://...',
                  prefixIcon: Icon(Icons.image_outlined),
                ),
              ),
              if (_imageUrlController.text.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      _imageUrlController.text.trim(),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: AppColors.fieldFill,
                        child: const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.broken_image_outlined,
                                color: AppColors.textMuted,
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Gambar gagal dimuat',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),

              const _Label('Deskripsi Singkat'),
              TextFormField(
                controller: _contentController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Ringkasan singkat tentang bencana ini...',
                ),
              ),
              const SizedBox(height: 16),

              const _Label('Langkah Mitigasi'),
              const Padding(
                padding: EdgeInsets.only(bottom: 6, left: 4),
                child: Text(
                  'Tulis satu langkah per baris. Akan ditampilkan sebagai poin-poin di modal.',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ),
              TextFormField(
                controller: _stepsController,
                maxLines: 8,
                decoration: const InputDecoration(
                  hintText:
                      'Tundukkan tubuh dan lindungi kepala\nMencari tempat berlindung yang kokoh\nMenjauh dari kaca dan jendela',
                ),
                validator: (v) {
                  if (v == null || _parseSteps(v).isEmpty) {
                    return 'Minimal satu langkah mitigasi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Text(_isEdit ? 'Simpan Perubahan' : 'Tambah Panduan'),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
      ),
    );
  }
}
