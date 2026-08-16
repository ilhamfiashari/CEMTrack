import '../../../../../imports.dart';
import '../../domain/entities/history_recap_entity.dart';

/// Kartu "Insight Minggu Ini" - ringkasan naratif dari [InsightEntity] yang
/// dihitung backend (ChemTrackingController::dailyRecap()): perubahan emisi
/// CO2 dibanding minggu lalu, dan perjalanan dengan emisi tertinggi minggu
/// ini (kalau ada trip yang tercatat).
class InsightCard extends StatelessWidget {
  final InsightEntity? insight;
  final VoidCallback? onDetailTap;

  const InsightCard({super.key, this.insight, this.onDetailTap});

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1B33) : const Color(0xFFEEF2FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Insight Minggu Ini',
                  style:
                      styleTextPrimary(weight: FontWeight.w700, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text.rich(_buildInsightText(),
                    style:
                        styleTextGrey(fontSize: 13, weight: FontWeight.w400)),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: onDetailTap,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: kPrimaryColor),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  ),
                  child: Text('Lihat Detail',
                      style: styleTextPrimary(
                          weight: FontWeight.w600, fontSize: 12)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Opacity(
            opacity: 0.9,
            child: Image.asset(
              'assets/images/cars_insight.png',
              width: 110,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  TextSpan _buildInsightText() {
    final highlightStyle =
        styleTextPrimary(weight: FontWeight.w700, fontSize: 13);
    final normalStyle = TextStyle(
        fontSize: 13,
        color:
            ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1E232C));

    if (insight == null) {
      return TextSpan(
        text: 'Belum ada cukup data minggu ini untuk insight.',
        style: normalStyle,
      );
    }

    final co2Change = insight!.co2ChangePct;
    final isIncrease = co2Change > 0;
    final peakTrip = insight!.peakTrip;

    final spans = <TextSpan>[
      TextSpan(text: 'Emisi ', style: normalStyle),
      TextSpan(text: 'CO₂ ', style: highlightStyle),
      TextSpan(
          text: 'Anda ${isIncrease ? 'naik' : 'turun'} ', style: normalStyle),
      TextSpan(
          text: '${co2Change.abs().toStringAsFixed(0)}% ',
          style: highlightStyle.copyWith(
              color: isIncrease ? colorDanger : colorSuccess)),
      TextSpan(text: 'dibanding minggu lalu.', style: normalStyle),
    ];

    if (peakTrip != null) {
      spans.addAll([
        TextSpan(
            text: ' Perjalanan dengan emisi tertinggi terjadi pada ',
            style: normalStyle),
        TextSpan(text: peakTrip.dayName, style: highlightStyle),
        TextSpan(text: ' ${peakTrip.timeOfDay} pukul ', style: normalStyle),
        TextSpan(text: peakTrip.time, style: highlightStyle),
        TextSpan(text: '.', style: normalStyle),
      ]);
    }

    return TextSpan(children: spans);
  }
}
