import 'package:flutter/material.dart';
import '../../../../domain/models/ai_report_model.dart';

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
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                _buildGasTab("CO₂"),
                _buildGasTab("CH₄"),
                _buildGasTab("N₂O"),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "$selectedGas (Kg)",
                style: const TextStyle(
                  color: Color(0xFF1E2661),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Color(0xFFECFDF5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.directions_car_filled,
                    size: 14, color: Color(0xFF10B981)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildFuelBar(
              "Bensin", bensinPred, bensinFactor, const Color(0xFF10B981)),
          const SizedBox(height: 16),
          _buildFuelBar(
              "Diesel", dieselPred, dieselFactor, const Color(0xFF10B981)),
          const SizedBox(height: 24),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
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

  Widget _buildGasTab(String title) {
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
              color: isSelected ? Colors.white : const Color(0xFF5A607F),
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFuelBar(String label, double value, double factor, Color color) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF1E2661),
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
              backgroundColor: const Color(0xFFF1F5F9),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          "${value.toStringAsFixed(2)} Kg (${(factor * 100).toInt()}%)",
          style: const TextStyle(
            color: Color(0xFF1E2661),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
