import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fp_pbb/model/report_model.dart';
import 'package:fp_pbb/service/report_service.dart';
import 'package:fp_pbb/theme/app_theme.dart';
import 'package:fp_pbb/utils/auth_helper.dart';
import 'package:fp_pbb/widgets/report_card.dart';
import 'package:fp_pbb/widgets/report_form_sheet.dart';

class LaporanScreen extends StatelessWidget {
  const LaporanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: AuthHelper.isAdminStream(),
      builder: (context, snap) {
        final isAdmin = snap.data == true;
        return _LaporanView(isAdmin: isAdmin);
      },
    );
  }
}

class _LaporanView extends StatelessWidget {
  final bool isAdmin;
  const _LaporanView({required this.isAdmin});

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  Widget build(BuildContext context) {
    final service = ReportService();
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showReportForm(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Buat Laporan'),
      ),
      body: StreamBuilder<List<DisasterReport>>(
        stream: isAdmin ? service.watchAll() : service.watchByUser(_uid),
        builder: (context, snap) {
          final reports = snap.data ?? const <DisasterReport>[];
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
            children: [
              Text(
                isAdmin ? 'Kelola Laporan Warga' : 'Laporan Saya',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isAdmin
                    ? 'Verifikasi, beri catatan, atau hapus laporan dari warga.'
                    : 'Laporkan kondisi bencana di sekitar Anda untuk membantu warga lain',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              if (snap.connectionState == ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 50),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (reports.isEmpty)
                _EmptyReports(isAdmin: isAdmin)
              else
                ...reports.map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ReportCard(
                      report: r,
                      isAdmin: isAdmin,
                      isOwner: r.userId == _uid,
                      service: service,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyReports extends StatelessWidget {
  final bool isAdmin;
  const _EmptyReports({required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.campaign_outlined,
              size: 40,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isAdmin ? 'Belum ada laporan masuk' : 'Belum ada laporan',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isAdmin
                ? 'Laporan dari warga akan muncul di sini.'
                : 'Tekan tombol "Buat Laporan" untuk melaporkan bencana di sekitar Anda.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textMuted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
