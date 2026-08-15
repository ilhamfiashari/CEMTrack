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
        Row(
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
        const SizedBox(height: 12),
        Row(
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
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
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
          Text(label,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          const SizedBox(height: 2),
          Text(
            value,
            style: styleTextBlack(weight: FontWeight.bold, fontSize: 16),
          ),
          if (breakdown != null) ...[
            const SizedBox(height: 2),
            Text(
              breakdown!,
              style: TextStyle(fontSize: 9, color: Colors.grey.shade500),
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
