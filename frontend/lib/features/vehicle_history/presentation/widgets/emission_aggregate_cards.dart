// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/theme/theme_cubit.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/vehicle_history_summary_entity.dart';

class EmissionAggregateCards extends StatelessWidget {
  final EmissionSummaryEntity emissions;

  const EmissionAggregateCards({
    super.key,
    required this.emissions,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final totalEmission =
        emissions.co2.value + emissions.ch4.value + emissions.n2o.value;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1F2937);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14162A) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.summarize_outlined,
                  size: 18, color: Color(0xFF2336D6)),
              const SizedBox(width: 8),
              Text(
                l10n.vehicleHistorySummaryTitle,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 8,
            children: [
              _buildCard(
                title: l10n.vehicleHistoryTotalEmission,
                value: totalEmission.toStringAsFixed(2),
                unit: l10n.vehiclePerDayUnit,
                color: const Color(0xFF2336D6),
                icon: Icons.analytics_outlined,
              ),
              _buildCard(
                title: 'CO₂',
                value: emissions.co2.value.toStringAsFixed(2),
                unit: l10n.vehiclePerDayUnit,
                color: const Color(0xFF4CAF50),
                icon: Icons.cloud_outlined,
              ),
              _buildCard(
                title: 'CH₄',
                value: emissions.ch4.value.toStringAsFixed(2),
                unit: l10n.vehiclePerDayUnit,
                color: const Color(0xFF2196F3),
                icon: Icons.eco_outlined,
              ),
              _buildCard(
                title: 'N₂O',
                value: emissions.n2o.value.toStringAsFixed(2),
                unit: l10n.vehiclePerDayUnit,
                color: const Color(0xFF7E57C2),
                icon: Icons.science_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required String value,
    required String unit,
    required Color color,
    required IconData icon,
  }) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF374151);
    final valueColor = isDark ? Colors.white : const Color(0xFF111827);
    final greyColor = isDark ? Colors.white60 : const Color(0xFF9CA3AF);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(
              color: isDark ? Colors.white12 : Colors.black12, width: 1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 15, color: color),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: valueColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              unit,
              style: TextStyle(
                fontSize: 11,
                color: greyColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
