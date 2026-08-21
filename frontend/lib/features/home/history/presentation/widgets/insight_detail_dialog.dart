import '../../../../../imports.dart';
import '../../domain/entities/history_recap_entity.dart';

/// Popup "Lihat Detail" dari [InsightCard] - merinci angka-angka di balik
/// insight satu-kalimat yang sudah tampil di kartu (breakdown emisi minggu
/// ini vs minggu lalu, plus info trip dengan emisi tertinggi), pakai data
/// yang sudah ada di [WeeklyStatsEntity]/[InsightEntity] tanpa perlu
/// endpoint baru.
class InsightDetailDialog extends StatelessWidget {
  final InsightEntity? insight;
  final WeeklyStatsEntity? weeklyStats;

  const InsightDetailDialog({super.key, this.insight, this.weeklyStats});

  static void show(
    BuildContext context, {
    InsightEntity? insight,
    WeeklyStatsEntity? weeklyStats,
  }) {
    showDialog(
      context: context,
      builder: (_) =>
          InsightDetailDialog(insight: insight, weeklyStats: weeklyStats),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade600;

    return Dialog(
      backgroundColor: isDark ? const Color(0xFF14162A) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Detail Insight Minggu Ini',
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: textColor),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close, color: greyColor, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (weeklyStats == null && insight == null)
              Text(
                'Belum ada cukup data minggu ini untuk insight.',
                style: TextStyle(color: greyColor),
              )
            else ...[
              if (weeklyStats != null) ...[
                _row(
                  'Total Emisi Minggu Ini',
                  '${weeklyStats!.totalEmission.value.toStringAsFixed(1)} g CO₂e',
                  weeklyStats!.totalEmission,
                  textColor,
                  greyColor,
                ),
                const SizedBox(height: 10),
                _row(
                  'CO₂',
                  '${weeklyStats!.totalEmissionCo2Gram.toStringAsFixed(1)} g',
                  null,
                  textColor,
                  greyColor,
                ),
                const SizedBox(height: 6),
                _row(
                  'CH₄',
                  '${weeklyStats!.totalEmissionCh4Gram.toStringAsFixed(1)} g',
                  null,
                  textColor,
                  greyColor,
                ),
                const SizedBox(height: 6),
                _row(
                  'N₂O',
                  '${weeklyStats!.totalEmissionN2oGram.toStringAsFixed(1)} g',
                  null,
                  textColor,
                  greyColor,
                ),
                const SizedBox(height: 10),
                Divider(color: isDark ? Colors.white12 : Colors.grey.shade200),
                const SizedBox(height: 10),
                _row(
                  'Total Jarak',
                  '${weeklyStats!.totalDistance.value.toStringAsFixed(1)} km',
                  weeklyStats!.totalDistance,
                  textColor,
                  greyColor,
                ),
                const SizedBox(height: 10),
                _row(
                  'Total Perjalanan',
                  '${weeklyStats!.totalTrips.value.toInt()} perjalanan',
                  weeklyStats!.totalTrips,
                  textColor,
                  greyColor,
                ),
              ],
              if (insight?.peakTrip != null) ...[
                const SizedBox(height: 10),
                Divider(color: isDark ? Colors.white12 : Colors.grey.shade200),
                const SizedBox(height: 10),
                Text('Trip dengan Emisi Tertinggi',
                    style: TextStyle(fontSize: 12, color: greyColor)),
                const SizedBox(height: 2),
                Text(
                  '${insight!.peakTrip!.dayName} ${insight!.peakTrip!.timeOfDay}, '
                  'pukul ${insight!.peakTrip!.time}',
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: textColor),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(
    String label,
    String value,
    StatMetricEntity? metric,
    Color textColor,
    Color greyColor,
  ) {
    return Row(
      children: [
        Expanded(
          child: Text(label,
              style: TextStyle(fontSize: 13, color: greyColor)),
        ),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.w600, fontSize: 13, color: textColor)),
        if (metric != null) ...[
          const SizedBox(width: 6),
          Icon(
            metric.isIncrease
                ? Icons.arrow_upward_rounded
                : Icons.arrow_downward_rounded,
            size: 12,
            color: metric.isIncrease ? colorDanger : colorSuccess,
          ),
          Text(
            '${metric.changePct.abs().toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: 11,
              color: metric.isIncrease ? colorDanger : colorSuccess,
            ),
          ),
        ],
      ],
    );
  }
}
