import 'package:flutter/material.dart';
import 'package:fp_pbb/model/earthquake_model.dart';
import 'package:fp_pbb/model/report_model.dart';
import 'package:fp_pbb/model/weather_model.dart';
import 'package:fp_pbb/screens/map_screen.dart';
import 'package:fp_pbb/service/bmkg_service.dart';
import 'package:fp_pbb/service/report_service.dart';
import 'package:fp_pbb/theme/app_theme.dart';
import 'package:fp_pbb/utils/format.dart';
import 'package:fp_pbb/widgets/earthquake_widgets.dart';
import 'package:fp_pbb/widgets/report_card.dart';

class AlertScreen extends StatefulWidget {
  const AlertScreen({super.key});

  @override
  State<AlertScreen> createState() => _AlertScreenState();
}

class _AlertScreenState extends State<AlertScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 3, vsync: this);

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: AppColors.surface,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Peringatan Bencana',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Peta sebaran',
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MapScreen()),
                      ),
                      icon: const Icon(Icons.map_outlined),
                      color: AppColors.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                TabBar(
                  controller: _tab,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.textMuted,
                  indicatorColor: AppColors.primary,
                  indicatorSize: TabBarIndicatorSize.label,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                  tabs: const [
                    Tab(text: 'Gempa'),
                    Tab(text: 'Cuaca'),
                    Tab(text: 'Laporan Warga'),
                  ],
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tab,
            children: const [
              _QuakeTab(),
              _WeatherTab(),
              _VerifiedReportsTab(),
            ],
          ),
        ),
      ],
    );
  }
}

enum _QuakeSource {
  major('Terkini', 'Gempa signifikan terkini, M ≥ 5.0 (sumber: BMKG).'),
  felt(
    'Dirasakan',
    'Gempa yang dilaporkan dirasakan masyarakat ke BMKG (sumber: BMKG).',
  );

  final String label;
  final String caption;
  const _QuakeSource(this.label, this.caption);
}

/// Tab gempa dengan pilihan sumber (terkini / dirasakan warga).
class _QuakeTab extends StatefulWidget {
  const _QuakeTab();

  @override
  State<_QuakeTab> createState() => _QuakeTabState();
}

class _QuakeTabState extends State<_QuakeTab>
    with AutomaticKeepAliveClientMixin {
  _QuakeSource _source = _QuakeSource.major;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            children: [
              _SegmentedToggle(
                selected: _source,
                onChanged: (s) => setState(() => _source = s),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _source.caption,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: _QuakeList(key: ValueKey(_source), source: _source),
        ),
      ],
    );
  }
}

class _SegmentedToggle extends StatelessWidget {
  final _QuakeSource selected;
  final ValueChanged<_QuakeSource> onChanged;
  const _SegmentedToggle({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: _QuakeSource.values.map((s) {
          final active = s == selected;
          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(9),
              onTap: () => onChanged(s),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 9),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  s.label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: active ? Colors.white : AppColors.textMuted,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _QuakeList extends StatefulWidget {
  final _QuakeSource source;
  const _QuakeList({super.key, required this.source});

  @override
  State<_QuakeList> createState() => _QuakeListState();
}

class _QuakeListState extends State<_QuakeList>
    with AutomaticKeepAliveClientMixin {
  final _service = BmkgService();
  late Future<List<Earthquake>> _future;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  Future<List<Earthquake>> _fetch() => widget.source == _QuakeSource.major
      ? _service.majorRecent()
      : _service.felt();

  Future<void> _refresh() async {
    setState(() => _future = _fetch());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RefreshIndicator(
      onRefresh: _refresh,
      color: AppColors.primary,
      child: FutureBuilder<List<Earthquake>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return _ErrorState(onRetry: _refresh);
          }
          final quakes = snap.data ?? const <Earthquake>[];
          if (quakes.isEmpty) {
            return ListView(
              children: const [
                SizedBox(height: 120),
                Center(
                  child: Text(
                    'Tidak ada data gempa.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ),
              ],
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: quakes.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) => EarthquakeTile(quake: quakes[i]),
          );
        },
      ),
    );
  }
}

class _WeatherTab extends StatefulWidget {
  const _WeatherTab();

  @override
  State<_WeatherTab> createState() => _WeatherTabState();
}

class _WeatherTabState extends State<_WeatherTab>
    with AutomaticKeepAliveClientMixin {
  final _service = BmkgService();
  WeatherCity _city = WeatherCity.all.first;
  late Future<WeatherResult> _future;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _future = _service.weather(_city.adm4);
  }

  void _changeCity(WeatherCity c) {
    setState(() {
      _city = c;
      _future = _service.weather(c.adm4);
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.place, size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                const Text(
                  'Wilayah',
                  style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                ),
                const Spacer(),
                DropdownButtonHideUnderline(
                  child: DropdownButton<WeatherCity>(
                    value: _city,
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                    items: WeatherCity.all
                        .map(
                          (c) =>
                              DropdownMenuItem(value: c, child: Text(c.name)),
                        )
                        .toList(),
                    onChanged: (c) => c == null ? null : _changeCity(c),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<WeatherResult>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError || snap.data == null) {
                return _ErrorState(
                  onRetry: () => _changeCity(_city),
                );
              }
              final w = snap.data!;
              final forecasts = w.forecasts;
              if (forecasts.isEmpty) {
                return const Center(
                  child: Text(
                    'Data cuaca tidak tersedia.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                );
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
                children: [
                  Text(
                    '${w.kecamatan}, ${w.kotkab}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...forecasts.map((f) => _ForecastTile(forecast: f)),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ForecastTile extends StatelessWidget {
  final WeatherForecast forecast;
  const _ForecastTile({required this.forecast});

  @override
  Widget build(BuildContext context) {
    final dt = forecast.localDateTime;
    final when = dt == null
        ? '-'
        : '${dayName(dt)}, ${clock(dt)}';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(forecast.icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  when,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  forecast.description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${forecast.temperature.round()}°C',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              Text(
                '💧 ${forecast.humidity}%',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VerifiedReportsTab extends StatelessWidget {
  const _VerifiedReportsTab();

  @override
  Widget build(BuildContext context) {
    final service = ReportService();
    return StreamBuilder<List<DisasterReport>>(
      stream: service.watchVerified(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final reports = snap.data ?? const <DisasterReport>[];
        if (reports.isEmpty) {
          return ListView(
            children: const [
              SizedBox(height: 100),
              Icon(
                Icons.fact_check_outlined,
                size: 44,
                color: AppColors.textMuted,
              ),
              SizedBox(height: 12),
              Center(
                child: Text(
                  'Belum ada laporan warga\nyang terverifikasi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            ],
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          itemCount: reports.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, i) => ReportCard(
            report: reports[i],
            isAdmin: false,
            isOwner: false,
            service: service,
            readOnly: true,
          ),
        );
      },
    );
  }
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 100),
        const Icon(Icons.cloud_off, size: 44, color: AppColors.textMuted),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'Gagal memuat data BMKG.\nPeriksa koneksi internet Anda.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: SizedBox(
            width: 160,
            child: ElevatedButton(
              onPressed: onRetry,
              child: const Text('Coba Lagi'),
            ),
          ),
        ),
      ],
    );
  }
}
