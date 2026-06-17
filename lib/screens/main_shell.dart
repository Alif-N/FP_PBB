import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fp_pbb/model/broadcast_model.dart';
import 'package:fp_pbb/screens/alert.dart';
import 'package:fp_pbb/screens/edukasi.dart';
import 'package:fp_pbb/screens/home.dart';
import 'package:fp_pbb/screens/laporan.dart';
import 'package:fp_pbb/screens/login.dart';
import 'package:fp_pbb/screens/profile.dart';
import 'package:fp_pbb/service/broadcast_service.dart';
import 'package:fp_pbb/service/notification_service.dart';
import 'package:fp_pbb/service/proximity_alert_service.dart';
import 'package:fp_pbb/theme/app_theme.dart';
import 'package:fp_pbb/widgets/app_bottom_nav.dart';
import 'package:fp_pbb/widgets/app_top_bar.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  // Pemicu modal peringatan real-time.
  final _broadcastService = BroadcastService();
  StreamSubscription<AlertBroadcast?>? _broadcastSub;
  late final DateTime _startTime;
  String? _lastBroadcastId;
  bool _dialogOpen = false;

  // Notifikasi bencana terdekat (laporan warga + gempa BMKG).
  final _proximityService = ProximityAlertService();

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _broadcastSub = _broadcastService.watchLatest().listen(
      _onBroadcast,
      onError: (_) {/* abaikan error stream (mis. izin saat logout) */},
    );
    _proximityService.start();
  }

  @override
  void dispose() {
    _broadcastSub?.cancel();
    _proximityService.dispose();
    super.dispose();
  }

  void _onBroadcast(AlertBroadcast? b) {
    if (b == null) return;
    // Lewati broadcast lama (sebelum app dibuka) & yang sudah ditampilkan.
    if (b.id == _lastBroadcastId) return;
    if (b.createdAt.isBefore(_startTime)) {
      _lastBroadcastId = b.id;
      return;
    }
    _lastBroadcastId = b.id;

    NotificationService.instance.showAlert(title: b.title, body: b.message);
    if (!mounted || _dialogOpen) return;
    _dialogOpen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _showAlertDialog(b);
      _dialogOpen = false;
    });
  }

  Future<void> _showAlertDialog(AlertBroadcast b) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                color: b.level.color,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  Icon(b.level.icon, color: Colors.white, size: 40),
                  const SizedBox(height: 6),
                  Text(
                    b.level.label.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    b.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    b.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textMuted,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '— ${b.adminName}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: b.level.color,
                      ),
                      child: const Text('Saya Mengerti'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _goToTab(int i) => setState(() => _currentIndex = i);

  List<Widget> get _screens => [
    HomeScreen(onNavigateTab: _goToTab),
    const AlertScreen(),
    const EdukasiScreen(),
    const LaporanScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AppColors.scaffold,
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (!snap.hasData) {
          return const LoginScreen();
        }
        return Scaffold(
          backgroundColor: AppColors.scaffold,
          appBar: AppTopBar(
            onNotificationTap: () => _goToTab(1),
            onProfileTap: () => _goToTab(4),
          ),
          body: IndexedStack(index: _currentIndex, children: _screens),
          bottomNavigationBar: AppBottomNav(
            currentIndex: _currentIndex,
            onChanged: _goToTab,
          ),
        );
      },
    );
  }
}
