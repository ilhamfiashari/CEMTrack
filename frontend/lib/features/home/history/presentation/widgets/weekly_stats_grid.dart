import '../../../../../imports.dart';
import '../../domain/entities/history_recap_entity.dart';

/// Grid 2x2 berisi Total Emisi, Total Perjalanan, Total Jarak, dan
/// Rata-rata Emisi/km minggu ini, masing-masing dibandingkan dengan minggu
/// lalu (dihitung backend di ChemTrackingController::dailyRecap()).
class WeeklyStatsGrid extends StatelessWidget {
  final WeeklyStatsEntity? stats;

  const WeeklyStatsGrid({super.key, this.stats});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // IntrinsicHeight + stretch supaya "Total Emisi" (4 baris - ada
        // baris breakdown CO2/CH4/N2O tambahan) dan "Total Perjalanan" (3
        // baris) tingginya tetap sama, bukan Total Perjalanan jadi lebih
        // pendek gara-gara kontennya lebih sedikit.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.cloud_outlined,
                  iconColor: kPrimaryColor,
                  label: 'Total Emisi',
                  value: stats == null
                      ? '-'
                      : '${stats!.totalEmission.value.toStringAsFixed(1)} g CO₂e',
                  metric: stats?.totalEmission,
                  breakdown: stats == null
                      ? null
                      : 'CO₂ ${stats!.totalEmissionCo2Gram.toStringAsFixed(1)}g  '
                          'CH₄ ${stats!.totalEmissionCh4Gram.toStringAsFixed(1)}g  '
                          'N₂O ${stats!.totalEmissionN2oGram.toStringAsFixed(1)}g',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.directions_car_filled_rounded,
                  iconColor: kPrimaryColor,
                  label: 'Total Perjalanan',
                  value: stats == null
                      ? '-'
                      : '${stats!.totalTrips.value.toInt()} perjalanan',
                  metric: stats?.totalTrips,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.location_on_outlined,
                  iconColor: kPrimaryColor,
                  label: 'Total Jarak',
                  value: stats == null
                      ? '-'
                      : '${stats!.totalDistance.value.toStringAsFixed(0)} km',
                  metric: stats?.totalDistance,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.speed_rounded,
                  iconColor: kPrimaryColor,
                  label: 'Rata-rata Emisi/km',
                  value: stats == null
                      ? '-'
                      : '${stats!.avgEmissionPerKm.value.toStringAsFixed(1)} g/km',
                  metric: stats?.avgEmissionPerKm,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final StatMetricEntity? metric;
  final String? breakdown;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.metric,
    this.breakdown,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade600;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14162A) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: isDark ? Colors.white12 : Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(height: 10),
          Text(label, style: TextStyle(fontSize: 12, color: greyColor)),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 16, color: textColor),
          ),
          if (breakdown != null) ...[
            const SizedBox(height: 2),
            Text(
              breakdown!,
              style: TextStyle(fontSize: 9, color: greyColor),
            ),
          ],
          if (metric != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  metric!.isIncrease
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  size: 12,
                  color: metric!.isIncrease ? colorDanger : colorSuccess,
                ),
                const SizedBox(width: 2),
                Expanded(
                  child: Text(
                    '${metric!.changePct.abs().toStringAsFixed(1)}% dari minggu lalu',
                    style: TextStyle(
                      fontSize: 10,
                      color: metric!.isIncrease ? colorDanger : colorSuccess,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
