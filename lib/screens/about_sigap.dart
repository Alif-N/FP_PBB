import 'package:flutter/material.dart';
import 'package:fp_pbb/theme/app_theme.dart';

class AboutSigapScreen extends StatelessWidget {
  const AboutSigapScreen({super.key});

  static const _features = <_Feature>[
    _Feature(
      Icons.crisis_alert,
      'Peringatan Bencana',
      'Info gempa & cuaca terkini langsung dari BMKG.',
    ),
    _Feature(
      Icons.campaign_outlined,
      'Laporan Warga',
      'Laporkan kondisi bencana di sekitar Anda untuk membantu warga lain.',
    ),
    _Feature(
      Icons.sos_rounded,
      'Tombol SOS',
      'Kirim permintaan bantuan darurat beserta lokasi Anda.',
    ),
    _Feature(
      Icons.menu_book_outlined,
      'Edukasi & Panduan',
      'Pelajari langkah mitigasi dan tips siaga bencana.',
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
          'Tentang SIGAP',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 8),
          Center(
            child: Container(
              width: 96,
              height: 96,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Image.asset(
                'assets/images/image 2.png',
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.shield_outlined,
                  color: AppColors.primary,
                  size: 48,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text(
              'SIGAP',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 26,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'Sistem Informasi Siaga Bencana',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Center(
            child: Text(
              'Versi 1.0.0',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
            ),
            child: const Text(
              'SIGAP membantu warga memantau potensi bencana, melaporkan '
              'kejadian di lapangan, dan meminta pertolongan darurat secara '
              'cepat. Data gempa dan cuaca bersumber dari BMKG.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textDark,
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'FITUR UTAMA',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          ..._features.map((f) => _FeatureTile(feature: f)),
          const SizedBox(height: 16),
          Center(
            child: Text(
              '© ${DateTime.now().year} SIGAP • Dibuat untuk Tugas Akhir PPB',
              style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class _Feature {
  final IconData icon;
  final String title;
  final String desc;
  const _Feature(this.icon, this.title, this.desc);
}

class _FeatureTile extends StatelessWidget {
  final _Feature feature;
  const _FeatureTile({required this.feature});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(feature.icon, color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feature.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  feature.desc,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
