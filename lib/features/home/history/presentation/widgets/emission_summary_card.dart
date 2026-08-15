// ignore_for_file: deprecated_member_use

import '../../../../../imports.dart';

class EmissionSummaryCard extends StatelessWidget {
  final bool isDiesel;
  final String title;
  final String totalEmission;
  final String co2;
  final String ch4;
  final String n2o;
  final Color iconColor;
  final Color textColor;

  const EmissionSummaryCard({
    super.key,
    required this.isDiesel,
    required this.title,
    required this.totalEmission,
    required this.co2,
    required this.ch4,
    required this.n2o,
    required this.iconColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.local_gas_station, color: iconColor, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                Text(
                  'Rata-rata Harian',
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                ),
                Row(
                  textBaseline: TextBaseline.alphabetic,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  children: [
                    Text(
                      totalEmission,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      'g/hari',
                      style:
                          TextStyle(fontSize: 10, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildGasMetric('CO₂', co2, textColor),
                _buildGasMetric('CH₄', ch4, textColor),
                _buildGasMetric('N₂O', n2o, textColor),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGasMetric(String formula, String value, Color valueColor) {
    return Column(
      children: [
        Text(
          formula,
          style: const TextStyle(
              fontSize: 10, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.bold, color: valueColor),
        ),
        Text(
          'g/hari',
          style: TextStyle(fontSize: 8, color: Colors.grey.shade500),
        ),
      ],
    );
  }
}
