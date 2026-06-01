import 'package:flutter/material.dart';
import 'package:fp_pbb/model/quick_tip_model.dart';
import 'package:fp_pbb/service/quick_tip_service.dart';
import 'package:fp_pbb/theme/app_theme.dart';

class TipFormScreen extends StatefulWidget {
  final QuickTip? existing;
  const TipFormScreen({super.key, this.existing});

  @override
  State<TipFormScreen> createState() => _TipFormScreenState();
}

class _TipFormScreenState extends State<TipFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = QuickTipService();

  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late TipIcon _icon;
  bool _isSaving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final t = widget.existing;
    _titleController = TextEditingController(text: t?.title ?? '');
    _descController = TextEditingController(text: t?.description ?? '');
    _icon = t?.icon ?? TipIcon.info;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      if (_isEdit) {
        await _service.update(
          widget.existing!.copyWith(
            title: _titleController.text.trim(),
            description: _descController.text.trim(),
            icon: _icon,
          ),
        );
      } else {
        await _service.create(
          QuickTip(
            id: '',
            title: _titleController.text.trim(),
            description: _descController.text.trim(),
            icon: _icon,
            createdAt: DateTime.now(),
          ),
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEdit ? 'Tips diperbarui.' : 'Tips ditambahkan.'),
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
        title: Text(_isEdit ? 'Edit Tips' : 'Tambah Tips'),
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
              const _Label('Ikon Tips'),
              DropdownButtonFormField<TipIcon>(
                initialValue: _icon,
                items: TipIcon.values
                    .map(
                      (i) => DropdownMenuItem(
                        value: i,
                        child: Row(
                          children: [
                            Icon(i.icon, size: 18, color: AppColors.primary),
                            const SizedBox(width: 10),
                            Text(i.label),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _icon = v ?? _icon),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.tag_outlined),
                ),
              ),
              const SizedBox(height: 16),

              const _Label('Judul'),
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  hintText: 'Contoh: P3K Dasar',
                  prefixIcon: Icon(Icons.title_outlined),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Judul wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),

              const _Label('Deskripsi'),
              TextFormField(
                controller: _descController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Penjelasan singkat tips ini...',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Deskripsi wajib diisi'
                    : null,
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
                    : Text(_isEdit ? 'Simpan Perubahan' : 'Tambah Tips'),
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