import 'package:flutter/material.dart';

class ReportHeaderWidget extends StatelessWidget {
  const ReportHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Laporan Prediksi Emisi",
                style: TextStyle(
                  color: Color(0xFF1E2661),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: 4),
              Text(
                "Analisis AI berbasis LSTM, N-BEATS & XAI",
                style: TextStyle(
                  color: Color(0xFF5A607F),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          // Container(
          //   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          //   decoration: BoxDecoration(
          //     color: const Color(0xFFFFFFFF),
          //     borderRadius: BorderRadius.circular(12),
          //     border: Border.all(color: const Color(0xFFE2E8F0)),
          //   ),
          //   child: const Row(
          //     children: [
          //       Icon(Icons.description_outlined, size: 18, color: Color(0xFF4F46E5)),
          //       SizedBox(width: 8),
          //       Text(
          //         "Export PDF",
          //         style: TextStyle(
          //           color: Color(0xFF1A1A24),
          //           fontSize: 12,
          //           fontWeight: FontWeight.bold,
          //         ),
          //       ),
          //     ],
          //   ),
          // ),
        ],
      ),
    );
  }
}
