import '../../../../../../core/widgets/charts/small_charts.dart';
import '../../../../../../core/widgets/metric_tile.dart';
import '../../../../../../core/widgets/mini_stat_card.dart';
import '../../../../../../core/widgets/scene_hero.dart';
import '../../../../../../imports.dart';
import '../../../domain/models/admin_dashboard_response_model.dart';
import '../../../../../auth/presentation/widgets/living_landscape.dart';

/// Key summary_trends yang backend isi dengan $trendPeriodLabel (mis.
/// "minggu ini") - lihat AdminController::dashboard. Key lain di luar daftar
/// ini dapat $trendCompareLabel (mis. "dibanding 7 hari lalu"). Label mentah
/// dari API selalu berbahasa Indonesia, jadi dipetakan ke terjemahan di sini.
const _periodLabelKeys = {'total_user', 'total_vehicle', 'total_trips'};

String _trendLabel(AppLocalizations l10n, String key) =>
    _periodLabelKeys.contains(key)
    ? l10n.adminTrendThisWeek
    : l10n.adminTrendVsLastWeek;

String _signed(num change, {int decimals = 0, String unit = ''}) {
  final sign = change > 0
      ? '+'
      : change < 0
      ? '-'
      : '';
  return '$sign${change.abs().toStringAsFixed(decimals)}$unit';
}

/// Pembuka beranda admin: jumlah perjalanan di atas pemandangan danau, dengan
/// skor eko sebagai meter di sampingnya.
class AdminHero extends StatelessWidget {
  final AdminDashboardResponse? data;

  const AdminHero({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = this.data;
    final change = data?.summaryTrends['total_trips']?.change;
    return SceneHero(
      scene: AuthLandscapeScene.resetLake,
      alignment: const Alignment(0, .3),
      aside: data == null ? null : EcoScoreCard(data: data),
      child: SceneHeroText(
        greeting: greetingFor(l10n, DateTime.now()),
        label: l10n.overviewTripsLabel,
        value: data == null
            ? '-'
            : NumberFormat.decimalPattern(
                Localizations.localeOf(context).toString(),
              ).format((data.summaryCards['total_trips'] ?? 0).toInt()),
        unit: data == null ? '' : l10n.overviewTripsUnit,
        note: change == null
            ? null
            : '${_signed(change)} ${l10n.adminTrendThisWeek}',
        noteIcon: change == null || change == 0
            ? null
            : change > 0
            ? AppIcons.trendUp
            : AppIcons.trendDown,
      ),
    );
  }
}

/// Skor eko rata-rata, 0 sampai 100 persen.
class EcoScoreCard extends StatelessWidget {
  final AdminDashboardResponse data;

  /// Meter di samping teks, untuk kartu selebar halaman.
  final bool row;

  const EcoScoreCard({super.key, required this.data, this.row = false});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final score = data.summaryCards['avg_eco_score_pct'] ?? 0;
    final change = data.summaryTrends['avg_eco_score_pct']?.change;
    final gauge = ArcGauge(
      value: score / 100,
      color: p.co2,
      size: row ? 108 : 138,
      stroke: row ? 10 : 12,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '${score.toStringAsFixed(0)}%',
          style: TextStyle(
            color: p.ink,
            fontSize: row ? 24 : 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -.8,
            fontFeatures: AppPalette.figures,
          ),
        ),
      ),
    );
    final align = row ? TextAlign.start : TextAlign.center;
    final title = Text(
      l10n.adminAvgEcoScore,
      textAlign: align,
      style: appPanelTitleStyle(p).copyWith(fontSize: 15),
    );
    final note = Text(
      l10n.adminEcoScoreNote,
      textAlign: align,
      style: TextStyle(color: p.inkSoft, fontSize: 13, height: 1.45),
    );
    final trend = change == null
        ? null
        : Text(
            '${_signed(change)} ${l10n.adminPointsUnit} '
            '${l10n.adminTrendVsLastWeek}',
            textAlign: align,
            style: TextStyle(
              color: change < 0 ? p.danger : p.accent,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          );
    return AppPanel(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: row
          ? Row(
              children: [
                gauge,
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      title,
                      const SizedBox(height: 4),
                      ?trend,
                      const SizedBox(height: 4),
                      note,
                    ],
                  ),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                title,
                const SizedBox(height: 14),
                gauge,
                ?trend,
                const SizedBox(height: 4),
                note,
              ],
            ),
    );
  }
}

/// Empat angka utama dengan jalannya selama periode yang dipilih.
class SummarySection extends StatelessWidget {
  final AdminDashboardResponse data;

  const SummarySection({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final cards = data.summaryCards;
    final number = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    );

    TrendNote? trend(
      String key,
      String Function(num change) text, {
      bool goodWhenUp = true,
    }) => switch (data.summaryTrends[key]?.change) {
      final num change => TrendNote(
        change: change,
        text: text(change),
        goodWhenUp: goodWhenUp,
        label: _trendLabel(l10n, key),
      ),
      null => null,
    };

    return MetricTileGrid(
      tiles: [
        MetricTile(
          icon: AppDuotone.usersThree,
          label: l10n.adminTotalUsers,
          value: number.format((cards['total_user'] ?? 0).toInt()),
          trend: trend('total_user', _signed),
          series: data.summarySeries['total_user'] ?? const [],
        ),
        MetricTile(
          icon: AppDuotone.carProfile,
          label: l10n.adminTotalVehicles,
          value: number.format((cards['total_vehicle'] ?? 0).toInt()),
          trend: trend('total_vehicle', _signed),
          series: data.summarySeries['total_vehicle'] ?? const [],
          color: p.ch4,
        ),
        MetricTile(
          icon: AppDuotone.roadHorizon,
          label: l10n.overviewDistanceLabel,
          value: number.format(
            double.parse((cards['total_distance_km'] ?? 0).toStringAsFixed(1)),
          ),
          unit: 'km',
          trend: trend(
            'total_distance_km',
            (c) => _signed(c, decimals: 1, unit: ' km'),
          ),
          series: data.summarySeries['total_distance_km'] ?? const [],
          color: p.n2o,
        ),
        MetricTile(
          icon: AppDuotone.cloud,
          label: l10n.adminAvgGas('CO₂'),
          value: (cards['avg_co2_kg'] ?? 0).toStringAsFixed(2),
          unit: 'kg',
          trend: trend(
            'avg_co2_kg',
            (c) => '${c.abs().toStringAsFixed(1)}%',
            goodWhenUp: false,
          ),
          series: data.summarySeries['avg_co2_kg'] ?? const [],
        ),
      ],
    );
  }
}
