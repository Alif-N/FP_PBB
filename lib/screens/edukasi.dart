import 'package:flutter/material.dart';
import 'package:fp_pbb/model/disaster_guide_model.dart';
import 'package:fp_pbb/model/quick_tip_model.dart';
import 'package:fp_pbb/screens/guide_form.dart';
import 'package:fp_pbb/screens/tips_cepat_list.dart';
import 'package:fp_pbb/service/disaster_guide_service.dart';
import 'package:fp_pbb/service/quick_tip_service.dart';
import 'package:fp_pbb/theme/app_theme.dart';
import 'package:fp_pbb/utils/auth_helper.dart';
import 'package:fp_pbb/widgets/draggable_fab.dart';
import 'package:fp_pbb/widgets/guide_detail_modal.dart';

class EdukasiScreen extends StatefulWidget {
  const EdukasiScreen({super.key});

  @override
  State<EdukasiScreen> createState() => _EdukasiScreenState();
}

class _EdukasiScreenState extends State<EdukasiScreen> {
  final _guideService = DisasterGuideService();
  final _tipService = QuickTipService();
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(DisasterGuide g) {
    if (_query.isEmpty) return true;
    final q = _query.toLowerCase();
    return g.title.toLowerCase().contains(q) ||
        g.content.toLowerCase().contains(q);
  }

  void _openAddForm() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const GuideFormScreen()),
    );
  }

  void _openEditForm(DisasterGuide guide) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GuideFormScreen(existing: guide)),
    );
  }

  Future<void> _confirmDelete(DisasterGuide guide) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus panduan?'),
        content: Text('Panduan "${guide.title}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await _guideService.delete(guide.id);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Panduan dihapus.')));
  }

  void _openGuide(DisasterGuide guide, bool isAdmin) {
    showGuideDetailModal(
      context,
      guide: guide,
      isAdmin: isAdmin,
      onEdit: () => _openEditForm(guide),
      onDelete: () => _confirmDelete(guide),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: Stack(
        children: [
          StreamBuilder<bool>(
            stream: AuthHelper.isAdminStream(),
            builder: (context, adminSnap) {
              final isAdmin = adminSnap.data == true;
              return _Content(
                guideService: _guideService,
                tipService: _tipService,
                searchController: _searchController,
                onSearchChanged: (v) => setState(() => _query = v.trim()),
                matchesQuery: _matches,
                onOpenGuide: (g) => _openGuide(g, isAdmin),
              );
            },
          ),
          StreamBuilder<bool>(
            stream: AuthHelper.isAdminStream(),
            builder: (context, snap) {
              if (snap.data != true) return const SizedBox.shrink();
              return DraggableFab(
                onPressed: _openAddForm,
                icon: Icons.add,
                tooltip: 'Tambah Panduan',
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  final DisasterGuideService guideService;
  final QuickTipService tipService;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final bool Function(DisasterGuide) matchesQuery;
  final ValueChanged<DisasterGuide> onOpenGuide;

  const _Content({
    required this.guideService,
    required this.tipService,
    required this.searchController,
    required this.onSearchChanged,
    required this.matchesQuery,
    required this.onOpenGuide,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DisasterGuide>>(
      stream: guideService.watchAll(),
      builder: (context, snap) {
        final all = snap.data ?? const <DisasterGuide>[];
        final filtered = all.where(matchesQuery).toList();
        final loading = snap.connectionState == ConnectionState.waiting;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
          children: [
            const Text(
              'Pusat Edukasi',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pelajari langkah-langkah keselamatan sebelum, saat, dan sesudah bencana',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),

            TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              decoration: const InputDecoration(
                hintText: 'Cari panduan keselamatan...',
                prefixIcon: Icon(Icons.search, color: AppColors.textMuted),
              ),
            ),
            const SizedBox(height: 20),

            if (loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (all.isEmpty)
              const _EmptyGuides()
            else if (filtered.isEmpty)
              const _EmptySearchState()
            else
              ...filtered.map(
                (g) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _GuideCard(guide: g, onTap: () => onOpenGuide(g)),
                ),
              ),

            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Tips Cepat',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TipsCepatListScreen(),
                    ),
                  ),
                  child: const Text(
                    'Lihat Semua',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            StreamBuilder<List<QuickTip>>(
              stream: tipService.watchAll(),
              builder: (context, tipSnap) {
                final tips = tipSnap.data ?? const <QuickTip>[];
                if (tips.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.border.withValues(alpha: 0.6),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          color: AppColors.textMuted,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Belum ada tips cepat. Admin dapat menambahkan dari halaman Lihat Semua.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textMuted,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                final preview = tips.take(5).toList();
                return SizedBox(
                  height: 134,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: preview.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => _TipsCard(tip: preview[i]),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _GuideCard extends StatelessWidget {
  final DisasterGuide guide;
  final VoidCallback onTap;
  const _GuideCard({required this.guide, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final url = guide.imageUrl?.trim();
    final hasUrl = url != null && url.isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            height: 160,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (hasUrl)
                  Image.network(
                    url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const _CardFallback(),
                    loadingBuilder: (ctx, child, progress) {
                      if (progress == null) return child;
                      return const _CardFallback();
                    },
                  )
                else
                  const _CardFallback(),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x00000000),
                        Color(0x55000000),
                        Color(0xCC000000),
                      ],
                      stops: [0.0, 0.55, 1.0],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        guide.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              color: Color(0x99000000),
                              blurRadius: 6,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _SeverityBadge(severity: guide.severity),
                          const SizedBox(width: 10),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white70,
                            size: 18,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CardFallback extends StatelessWidget {
  const _CardFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1F2937), Color(0xFF111827)],
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.warning_amber_rounded,
          color: Colors.white24,
          size: 64,
        ),
      ),
    );
  }
}

class _SeverityBadge extends StatelessWidget {
  final GuideSeverity severity;
  const _SeverityBadge({required this.severity});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: severity.color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        severity.label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _TipsCard extends StatelessWidget {
  final QuickTip tip;
  const _TipsCard({required this.tip});

  void _showTipDetail(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(tip.icon.icon, size: 22, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Tips Cepat',
                style: TextStyle(fontSize: 14, color: AppColors.textMuted),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tip.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              tip.description,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textDark,
                height: 1.5,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showTipDetail(context), // <--- KLIK UNTUK LIHAT UTUH
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 200,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(tip.icon.icon, size: 20, color: AppColors.primary),
              ),
              const SizedBox(height: 10),
              Text(
                tip.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  tip.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyGuides extends StatelessWidget {
  const _EmptyGuides();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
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
              Icons.menu_book_outlined,
              size: 40,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Belum ada panduan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Admin dapat menambahkan panduan baru lewat tombol +.',
            textAlign: TextAlign.center,
            style: TextStyle(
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

class _EmptySearchState extends StatelessWidget {
  const _EmptySearchState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
      ),
      child: const Column(
        children: [
          Icon(Icons.search_off, color: AppColors.textMuted, size: 36),
          SizedBox(height: 8),
          Text(
            'Tidak ada panduan yang cocok',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
