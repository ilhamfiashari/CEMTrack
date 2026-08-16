import 'package:flutter/material.dart';
import '../../../../domain/models/ai_report_model.dart';
import '../report_colors.dart';

class FuelPredictionDetailWidget extends StatefulWidget {
  final AiReportModel data;
  const FuelPredictionDetailWidget({super.key, required this.data});

  @override
  State<FuelPredictionDetailWidget> createState() =>
      _FuelPredictionDetailWidgetState();
}

class _FuelPredictionDetailWidgetState
    extends State<FuelPredictionDetailWidget> {
  String selectedGas = "CO₂";

  @override
  Widget build(BuildContext context) {
    final cardBg = ReportColors.cardBg;
    final cardBorder = ReportColors.border;
    final textPrimary = ReportColors.textPrimary;
    final textSecondary = ReportColors.textSecondary;
    final trackBg = ReportColors.chipBg;
    final dividerColor = ReportColors.divider;

    // Menghitung persentase dinamis berdasarkan data model
    double bensinPred = 0.0;
    double dieselPred = 0.0;

    if (selectedGas == "CO₂") {
      bensinPred = widget.data.bensinCo2Prediction;
      dieselPred = widget.data.dieselCo2Prediction;
    } else if (selectedGas == "CH₄") {
      bensinPred = widget.data.bensinCh4Prediction;
      dieselPred = widget.data.dieselCh4Prediction;
    } else {
      bensinPred = widget.data.bensinN2oPrediction;
      dieselPred = widget.data.dieselN2oPrediction;
    }

    double total = bensinPred + dieselPred;
    double bensinFactor = total > 0 ? bensinPred / total : 0.0;
    double dieselFactor = total > 0 ? dieselPred / total : 0.0;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Segmented Control
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cardBorder),
            ),
            child: Row(
              children: [
                _buildGasTab("CO₂", textSecondary),
                _buildGasTab("CH₄", textSecondary),
                _buildGasTab("N₂O", textSecondary),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "$selectedGas (Kg)",
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: ReportColors.iconBg(
                      const Color(0xFF10B981), const Color(0xFFECFDF5)),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.directions_car_filled,
                    size: 14, color: Color(0xFF10B981)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildFuelBar("Bensin", bensinPred, bensinFactor,
              const Color(0xFF10B981), textPrimary, trackBg),
          const SizedBox(height: 16),
          _buildFuelBar("Diesel", dieselPred, dieselFactor,
              const Color(0xFF10B981), textPrimary, trackBg),
          const SizedBox(height: 24),
          Divider(height: 1, color: dividerColor),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Total",
                style: TextStyle(
                  color: Color(0xFF10B981),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "${total.toStringAsFixed(2)} Kg",
                style: const TextStyle(
                  color: Color(0xFF10B981),
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGasTab(String title, Color inactiveColor) {
    bool isSelected = selectedGas == title;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedGas = title),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF10B981) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : inactiveColor,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFuelBar(String label, double value, double factor,
      Color color, Color textPrimary, Color trackBg) {
    return Row(
      children: [
        SizedBox(
          width: 60,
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
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: factor,
              minHeight: 8,
              backgroundColor: trackBg,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          "${value.toStringAsFixed(2)} Kg (${(factor * 100).toInt()}%)",
          style: TextStyle(
            color: textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
