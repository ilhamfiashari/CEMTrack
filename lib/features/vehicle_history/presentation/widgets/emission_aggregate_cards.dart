// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../domain/entities/vehicle_history_summary_entity.dart';

class EmissionAggregateCards extends StatelessWidget {
  final EmissionSummaryEntity emissions;

  const EmissionAggregateCards({
    super.key,
    required this.emissions,
  });

  @override
  Widget build(BuildContext context) {
    final totalEmission =
        emissions.co2.value + emissions.ch4.value + emissions.n2o.value;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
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
          const Row(
            children: [
              Icon(Icons.summarize_outlined, size: 18, color: Color(0xFF2336D6)),
              SizedBox(width: 8),
              Text(
                'Ringkasan Rata-rata Harian',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 8,
            children: [
              _buildCard(
                title: 'Total Emisi',
                value: totalEmission.toStringAsFixed(2),
                unit: 'g/hari',
                color: const Color(0xFF2336D6),
                icon: Icons.analytics_outlined,
              ),
              _buildCard(
                title: 'CO₂',
                value: emissions.co2.value.toStringAsFixed(2),
                unit: 'g/hari',
                color: const Color(0xFF4CAF50),
                icon: Icons.cloud_outlined,
              ),
              _buildCard(
                title: 'CH₄',
                value: emissions.ch4.value.toStringAsFixed(2),
                unit: 'g/hari',
                color: const Color(0xFF2196F3),
                icon: Icons.eco_outlined,
              ),
              _buildCard(
                title: 'N₂O',
                value: emissions.n2o.value.toStringAsFixed(2),
                unit: 'g/hari',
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
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black12, width: 1),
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
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              unit,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF9CA3AF),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
