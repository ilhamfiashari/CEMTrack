import 'package:flutter/material.dart';
import '../../../domain/models/admin_dashboard_response_model.dart';
import '../../dashboard_colors.dart';
import 'emission_gas_card_widget.dart';

class TotalEmissionsSection extends StatelessWidget {
  final AdminDashboardResponse data;

  const TotalEmissionsSection({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total Emisi (Kg)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          EmissionGasCardWidget(
            title: 'CO₂',
            total: '${data.totalEmissionsKg['co2']?.total ?? 0}',
            dieselValue: '${data.totalEmissionsKg['co2']?.diesel ?? 0}',
            bensinValue: '${data.totalEmissionsKg['co2']?.bensin ?? 0}',
            mainColor: DashboardColors.co2Green,
            bgColor: DashboardColors.lightGreenBg,
          ),
          const SizedBox(height: 12),
          EmissionGasCardWidget(
            title: 'CH₄',
            total: '${data.totalEmissionsKg['ch4']?.total ?? 0}',
            dieselValue: '${data.totalEmissionsKg['ch4']?.diesel ?? 0}',
            bensinValue: '${data.totalEmissionsKg['ch4']?.bensin ?? 0}',
            mainColor: DashboardColors.ch4Blue,
            bgColor: DashboardColors.lightBlueBg,
          ),
          const SizedBox(height: 12),
          EmissionGasCardWidget(
            title: 'N₂O',
            total: '${data.totalEmissionsKg['n2o']?.total}',
            dieselValue: '${data.totalEmissionsKg['n2o']?.diesel ?? 0}',
            bensinValue: '${data.totalEmissionsKg['n2o']?.bensin ?? 0}',
            mainColor: DashboardColors.n2oPurple,
            bgColor: DashboardColors.lightPurpleBg,
          ),
        ],
      ),
    );
  }
}
