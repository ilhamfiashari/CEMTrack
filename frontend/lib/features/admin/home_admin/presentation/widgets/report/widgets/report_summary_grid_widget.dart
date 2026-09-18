import '../../../../../../../imports.dart';
import '../../../../domain/models/ai_report_model.dart';
import '../report_colors.dart';

/// Kartu ringkasan gaya ASLI (ikon+judul berwarna+nilai+tren "0%" statis) -
/// TAPI tata letak & ukurannya disamakan persis dengan [MiniStatCard]
/// (dipakai Dashboard/Manajemen User/Kendaraan/Profil/Pengaturan): ikon di
/// kiri, judul+nilai+baris tren bertumpuk di kanan dalam SATU baris ikon,
/// bukan judul di baris sendiri di ATAS baris ikon seperti sebelumnya -
/// baris judul terpisah itulah yang bikin kartu ini selalu lebih tinggi
/// dari kartu lain walau paddingnya sudah dikecilkan. Grid pembungkusnya
/// juga memakai mekanisme Wrap self-sizing yang sama seperti
/// [MiniStatCardGrid] (bukan GridView.count(mainAxisExtent: ...) dengan
/// angka tinggi tetap yang harus ditebak manual) supaya tingginya otomatis
/// mengikuti isi, sama seperti kartu lain.
class ReportSummaryGridWidget extends StatelessWidget {
  final AiReportModel data;
  const ReportSummaryGridWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cardBg = ReportColors.cardBg;
    final cardBorder = ReportColors.border;
    final textPrimary = ReportColors.textPrimary;
    final textSecondary = ReportColors.textSecondary;

    final cards = [
      _buildSummaryCard(
        title: l10n.adminPredictionCo2Title,
        value: data.co2Prediction.toStringAsFixed(2),
        percentage: "0%",
        titleColor: const Color(0xFF10B981),
        icon: Icons.cloud_outlined,
        iconColor: const Color(0xFF10B981),
        iconBg: ReportColors.iconBg(
            const Color(0xFF10B981), const Color(0xFFECFDF5)),
        cardBg: cardBg,
        cardBorder: cardBorder,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
        vsLabel: l10n.adminVsPreviousPeriod,
      ),
      _buildSummaryCard(
        title: l10n.adminPredictionCh4Title,
        value: data.ch4Prediction.toStringAsFixed(2),
        percentage: "0%",
        titleColor: const Color(0xFF3B82F6),
        icon: Icons.cloud_outlined,
        iconColor: const Color(0xFF3B82F6),
        iconBg: ReportColors.iconBg(
            const Color(0xFF3B82F6), const Color(0xFFEFF6FF)),
        cardBg: cardBg,
        cardBorder: cardBorder,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
        vsLabel: l10n.adminVsPreviousPeriod,
      ),
      _buildSummaryCard(
        title: l10n.adminPredictionN2oTitle,
        value: data.n2oPrediction.toStringAsFixed(2),
        percentage: "0%",
        titleColor: const Color(0xFF6366F1),
        icon: Icons.cloud_outlined,
        iconColor: const Color(0xFF6366F1),
        iconBg: ReportColors.iconBg(
            const Color(0xFF6366F1), const Color(0xFFEEF2FF)),
        cardBg: cardBg,
        cardBorder: cardBorder,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
        vsLabel: l10n.adminVsPreviousPeriod,
      ),
      _buildSummaryCard(
        title: l10n.adminTotalPredictedEmission,
        value: data.totalPrediction.toStringAsFixed(2),
        percentage: "0%",
        titleColor: textPrimary,
        icon: Icons.pie_chart_outline,
        iconColor: const Color(0xFF4F46E5),
        iconBg: ReportColors.iconBg(
            const Color(0xFF4F46E5), const Color(0xFFEEF2FF)),
        cardBg: cardBg,
        cardBorder: cardBorder,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
        vsLabel: l10n.adminVsPreviousPeriod,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 560
                ? 2
                : 1;
        const gap = 14.0;
        final itemWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final card in cards) SizedBox(width: itemWidth, child: card),
          ],
        );
      },
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required String percentage,
    required Color titleColor,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color textSecondary,
    required String vsLabel,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                RichText(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: value,
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextSpan(
                        text: " kg",
                        style: TextStyle(
                          color: textSecondary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.arrow_upward_rounded,
                        color: Color(0xFF10B981), size: 15),
                    const SizedBox(width: 2),
                    Text(
                      '$percentage ',
                      style: const TextStyle(
                        color: Color(0xFF10B981),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        vsLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: textSecondary, fontSize: 11.5),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
