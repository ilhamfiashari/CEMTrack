import 'package:flutter/material.dart';
import '../../../../domain/models/ai_report_model.dart';
import '../report_colors.dart';

class XaiPredictionDetailWidget extends StatefulWidget {
  final AiReportModel data;
  const XaiPredictionDetailWidget({super.key, required this.data});

  @override
  State<XaiPredictionDetailWidget> createState() =>
      _XaiPredictionDetailWidgetState();
}

class _XaiPredictionDetailWidgetState extends State<XaiPredictionDetailWidget> {
  @override
  Widget build(BuildContext context) {
    final textPrimary = ReportColors.textPrimary;
    final trackBg = ReportColors.chipBg;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Segmented Control (Tabs)
          /*
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                _buildGasTab("CO₂"),
                const SizedBox(width: 8),
                _buildGasTab("CH₄"),
                const SizedBox(width: 8),
                _buildGasTab("N₂O"),
              ],
            ),
          ),
          const SizedBox(height: 24),
          */

          // --- Section Kendaraan Bensin ---
          Text(
            "Tipe BBM: Bensin",
            style: TextStyle(
              color: textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...widget.data.xaiBensin.map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildFactorRow(f.feature, f.impact,
                    const Color(0xFF10B981), textPrimary, trackBg),
              )),

          const SizedBox(height: 32),

          // --- Section Kendaraan Diesel ---
          Text(
            "Tipe BBM: Diesel",
            style: TextStyle(
              color: textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...widget.data.xaiDiesel.map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildFactorRow(f.feature, f.impact,
                    const Color(0xFF10B981), textPrimary, trackBg),
              )),

          const SizedBox(height: 24),

          // Footer Link
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: ReportColors.iconBg(
                  const Color(0xFF4F46E5), const Color(0xFFF8F9FB)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.description_outlined,
                    size: 18, color: Color(0xFF4F46E5)),
                SizedBox(width: 12),
                Text(
                  "Lihat analisis SHAP Value",
                  style: TextStyle(
                    color: Color(0xFF4F46E5),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFactorRow(String label, double value, Color color,
      Color textPrimary, Color trackBg) {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Text(
            label,
            style: TextStyle(
              color: textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 6,
          child: Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 8,
                    backgroundColor: trackBg,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 35,
                child: Text(
                  "${(value * 100).toInt()}%",
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
