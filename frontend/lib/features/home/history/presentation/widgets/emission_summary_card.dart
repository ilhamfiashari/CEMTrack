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
    final isDark = ThemeCubit.isDarkActive;
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade500;
    final valueColor = isDark ? Colors.white : Colors.black;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14162A) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: isDark ? Colors.white12 : Colors.grey.shade200),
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
                  style: TextStyle(fontSize: 10, color: greyColor),
                ),
                Row(
                  textBaseline: TextBaseline.alphabetic,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  children: [
                    Flexible(
                      child: Text(
                        totalEmission,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: valueColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      'g/hari',
                      style: TextStyle(fontSize: 10, color: greyColor),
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
                // Masing-masing kolom gas dibungkus Flexible supaya ikut
                // menyusut kalau ruangnya kurang. Tanpa ini, ketiganya
                // memakai lebar alaminya dan barisnya meluber di layar
                // sempit - terukur 24px di lebar 320 dan 47px di 280,
                // yang tampil sebagai garis kuning-hitam overflow.
                Flexible(child: _buildGasMetric('CO₂', co2, textColor)),
                Flexible(child: _buildGasMetric('CH₄', ch4, textColor)),
                Flexible(child: _buildGasMetric('N₂O', n2o, textColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGasMetric(String formula, String value, Color valueColor) {
    final isDark = ThemeCubit.isDarkActive;

    return Column(
      children: [
        Text(
          formula,
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : Colors.black87),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              fontSize: 17, fontWeight: FontWeight.bold, color: valueColor),
        ),
        Text(
          'g/hari',
          style: TextStyle(
              fontSize: 10,
              color: isDark ? Colors.white60 : Colors.grey.shade500),
        ),
      ],
    );
  }
}
