import '../../../../../../core/widgets/mini_stat_card.dart';
import '../../../../../../imports.dart';
import '../../../domain/models/admin_dashboard_response_model.dart';
import '../../bloc/home_admin_bloc.dart';
import '../../bloc/home_admin_state.dart';

/// Key summary_trends yang backend isi dengan $trendPeriodLabel (mis.
/// "minggu ini") - lihat AdminController::getDashboardStats. Key lain di
/// luar daftar ini dapat $trendCompareLabel (mis. "dibanding 7 hari lalu").
const _periodLabelKeys = {'total_user', 'total_vehicle', 'total_trips'};

/// Delapan angka utama dalam satu panel: empat jumlah, lalu empat rata-rata.
class SummarySection extends StatelessWidget {
  final AdminDashboardResponse data;

  const SummarySection({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<HomeAdminBloc, HomeAdminState>(
      builder: (context, state) {
        final data = state.dashboardData ?? this.data;
        final trends = data.summaryTrends;
        final cards = data.summaryCards;

        num? changeOf(String key) => trends[key]?.change;
        // trend.label mentah dari API adalah teks Bahasa Indonesia tetap
        // (lihat AdminController::getDashboardStats -> $trendPeriodLabel/
        // $trendCompareLabel) yang tidak ikut berubah walau locale aplikasi
        // Inggris - dipetakan ulang ke terjemahan lokal di sini, sama
        // seperti pola yang sudah dipakai recent_activity_widget.dart.
        // Key mana yang termasuk "label periode" (mis. "minggu ini") vs
        // "label perbandingan" (mis. "dibanding 7 hari lalu") mengikuti
        // persis pemetaan backend.
        String labelOf(String key) => _periodLabelKeys.contains(key)
            ? l10n.adminTrendThisWeek
            : l10n.adminTrendVsLastWeek;

        return MiniStatCardGrid(
          cards: [
            MiniStatCard(
              label: l10n.adminTotalUsers,
              value: (cards['total_user'] ?? 0).toInt().toString(),
              trendChangeValue: changeOf('total_user'),
              trendFormatChange: (c) => '${c > 0 ? '+' : ''}${c.toInt()}',
              trendLabel: labelOf('total_user'),
            ),
            MiniStatCard(
              label: l10n.overviewTripsLabel,
              value: (cards['total_trips'] ?? 0).toInt().toString(),
              unit: l10n.overviewTripsUnit,
              trendChangeValue: changeOf('total_trips'),
              trendFormatChange: (c) =>
                  '${c > 0
                      ? '+'
                      : c < 0
                      ? '-'
                      : ''}${c.abs().toInt()}',
              trendLabel: labelOf('total_trips'),
            ),
            MiniStatCard(
              label: l10n.overviewDistanceLabel,
              value: (cards['total_distance_km'] ?? 0).toStringAsFixed(1),
              unit: 'km',
              trendChangeValue: changeOf('total_distance_km'),
              trendFormatChange: (c) =>
                  '${c > 0
                      ? '+'
                      : c < 0
                      ? '-'
                      : ''}${c.abs().toStringAsFixed(1)} km',
              trendLabel: labelOf('total_distance_km'),
            ),
            MiniStatCard(
              label: l10n.adminTotalVehicles,
              value: (cards['total_vehicle'] ?? 0).toInt().toString(),
              trendChangeValue: changeOf('total_vehicle'),
              trendFormatChange: (c) => '${c > 0 ? '+' : ''}${c.toInt()}',
              trendLabel: labelOf('total_vehicle'),
            ),
            MiniStatCard(
              label: l10n.adminAvgGas('CO₂'),
              value: (cards['avg_co2_kg'] ?? 0).toStringAsFixed(2),
              unit: 'kg',
              trendChangePct: changeOf('avg_co2_kg')?.toDouble(),
              trendGoodWhenUp: false,
              trendLabel: labelOf('avg_co2_kg'),
            ),
            MiniStatCard(
              label: l10n.adminAvgGas('CH₄'),
              value: (cards['avg_ch4_kg'] ?? 0).toStringAsFixed(2),
              unit: 'kg',
              trendChangePct: changeOf('avg_ch4_kg')?.toDouble(),
              trendGoodWhenUp: false,
              trendLabel: labelOf('avg_ch4_kg'),
            ),
            MiniStatCard(
              label: l10n.adminAvgGas('N₂O'),
              value: (cards['avg_n2o_kg'] ?? 0).toStringAsFixed(2),
              unit: 'kg',
              trendChangePct: changeOf('avg_n2o_kg')?.toDouble(),
              trendGoodWhenUp: false,
              trendLabel: labelOf('avg_n2o_kg'),
            ),
            MiniStatCard(
              label: l10n.adminAvgEcoScore,
              value: (cards['avg_eco_score_pct'] ?? 0).toStringAsFixed(0),
              unit: '%',
              trendChangeValue: changeOf('avg_eco_score_pct'),
              trendFormatChange: (c) =>
                  '${c > 0
                      ? '+'
                      : c < 0
                      ? '-'
                      : ''}${c.abs().toStringAsFixed(0)} ${l10n.adminPointsUnit}',
              trendLabel: labelOf('avg_eco_score_pct'),
            ),
          ],
        );
      },
    );
  }
}
