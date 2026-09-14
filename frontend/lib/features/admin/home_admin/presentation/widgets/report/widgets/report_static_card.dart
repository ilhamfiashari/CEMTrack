import 'package:flutter/material.dart';

import '../report_colors.dart';

/// Kartu judul+ikon polos (SELALU tampil, tanpa accordion) untuk "Prediksi
/// Berdasarkan Gas"/"Prediksi Berdasarkan Bahan Bakar"/"Faktor Paling
/// Berpengaruh (XAI)" - sebelumnya ketiganya dibungkus [ExpansionTile]
/// tertutup (harus di-tap satu per satu untuk melihat isinya), padahal
/// mockup menampilkan semuanya langsung terbuka berdampingan di grid 2
/// kolom. Dipakai sebagai pengganti pola accordion itu.
class ReportStaticCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget child;

  const ReportStaticCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = ReportColors.cardBg;
    final cardBorder = ReportColors.border;
    final textPrimary = ReportColors.textPrimary;
    final textSecondary = ReportColors.textSecondary;
    final iconBg = ReportColors.iconBg(iconColor, iconColor.withAlpha(24));

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 420;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(isDesktop ? 20 : 16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(isDesktop ? 8 : 6),
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child:
                        Icon(icon, color: iconColor, size: isDesktop ? 20 : 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: isDesktop ? 16 : 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Icon(Icons.info_outline,
                      size: isDesktop ? 19 : 16, color: textSecondary),
                ],
              ),
              const SizedBox(height: 12),
              child,
            ],
          ),
        );
      },
    );
  }
}
