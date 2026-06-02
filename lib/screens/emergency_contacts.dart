import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fp_pbb/theme/app_theme.dart';

class _Contact {
  final IconData icon;
  final String name;
  final String number;
  final Color color;
  const _Contact(this.icon, this.name, this.number, this.color);
}

class EmergencyContactsScreen extends StatelessWidget {
  const EmergencyContactsScreen({super.key});

  static const _contacts = <_Contact>[
    _Contact(
      Icons.emergency_share,
      'Panggilan Darurat Nasional',
      '112',
      AppColors.error,
    ),
    _Contact(Icons.local_police_outlined, 'Polisi', '110', AppColors.primary),
    _Contact(
      Icons.local_fire_department_outlined,
      'Pemadam Kebakaran',
      '113',
      Color(0xFFEA580C),
    ),
    _Contact(
      Icons.medical_services_outlined,
      'Ambulans / Gawat Darurat',
      '119',
      AppColors.success,
    ),
    _Contact(
      Icons.sailing_outlined,
      'Basarnas (SAR)',
      '115',
      AppColors.info,
    ),
    _Contact(
      Icons.crisis_alert_outlined,
      'BNPB (Penanggulangan Bencana)',
      '129',
      AppColors.navy,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Kontak Darurat',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.primary, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Saat keadaan darurat, hubungi 112 — nomor panggilan '
                    'darurat terpadu yang berlaku di seluruh Indonesia.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textDark,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ..._contacts.map((c) => _ContactTile(contact: c)),
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final _Contact contact;
  const _ContactTile({required this.contact});

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: contact.number));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Nomor ${contact.name} (${contact.number}) disalin.'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: contact.color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(contact.icon, color: contact.color),
        ),
        title: Text(
          contact.name,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        subtitle: Text(
          contact.number,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: contact.color,
          ),
        ),
        trailing: IconButton(
          tooltip: 'Salin nomor',
          onPressed: () => _copy(context),
          icon: const Icon(Icons.copy_rounded, color: AppColors.textMuted),
        ),
        onTap: () => _copy(context),
      ),
    );
  }
}
