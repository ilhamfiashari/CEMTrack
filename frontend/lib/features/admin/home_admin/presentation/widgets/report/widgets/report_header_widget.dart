import 'package:flutter/material.dart';
import '../report_colors.dart';

class ReportHeaderWidget extends StatelessWidget {
  const ReportHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final textPrimary = ReportColors.textPrimary;
    final textSecondary = ReportColors.textSecondary;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1024;

        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            isDesktop ? 36 : 24,
            20,
            isDesktop ? 24 : 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Laporan Prediksi Emisi",
                style: TextStyle(
                  color: textPrimary,
                  fontSize: isDesktop ? 30 : 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.7,
                ),
              ),
              SizedBox(height: isDesktop ? 8 : 4),
              Text(
                "Analisis AI berbasis LSTM, N-BEATS & XAI",
                style: TextStyle(
                  color: textSecondary,
                  fontSize: isDesktop ? 16 : 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
