import 'package:flutter/material.dart';
import '../../domain/entities/vehicle_history_summary_entity.dart';

class EmissionDetailSection extends StatelessWidget {
  final EmissionSummaryEntity emissions;

  const EmissionDetailSection({
    super.key,
    required this.emissions,
  });

  @override
  Widget build(BuildContext context) {
    final total =
        emissions.co2.value + emissions.ch4.value + emissions.n2o.value;

    final co2Percent = total == 0 ? 0.0 : emissions.co2.value / total;

    final ch4Percent = total == 0 ? 0.0 : emissions.ch4.value / total;

    final n2oPercent = total == 0 ? 0.0 : emissions.n2o.value / total;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.black.withOpacity(.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.pie_chart_outline_rounded, size: 18, color: Color(0xFF2336D6)),
              SizedBox(width: 8),
              Text(
                'Rincian Emisi',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Rata-rata harian berdasarkan periode yang dipilih',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 20),
          _buildItem(
            title: 'Karbon Dioksida (CO₂)',
            value:
                '${emissions.co2.value.toStringAsFixed(2)} ${emissions.co2.unit}/hari',
            percentage: co2Percent,
            color: const Color(0xFF4CAF50),
          ),
          const SizedBox(height: 20),
          _buildItem(
            title: 'Metana (CH₄)',
            value:
                '${emissions.ch4.value.toStringAsFixed(4)} ${emissions.ch4.unit}/hari',
            percentage: ch4Percent,
            color: const Color(0xFF2196F3),
          ),
          const SizedBox(height: 20),
          _buildItem(
            title: 'Dinitrogen Oksida (N₂O)',
            value:
                '${emissions.n2o.value.toStringAsFixed(4)} ${emissions.n2o.unit}/hari',
            percentage: n2oPercent,
            color: const Color(0xFF7E57C2),
          ),
        ],
      ),
    );
  }

  Widget _buildItem({
    required String title,
    required String value,
    required double percentage,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF111827),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            minHeight: 10,
            value: percentage.clamp(0, 1),
            backgroundColor: const Color(0xFFE5E7EB),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            '${(percentage * 100).toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
