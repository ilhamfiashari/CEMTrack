import 'package:flutter/material.dart';

import '../../dashboard_colors.dart';

class EmissionGasCardWidget extends StatelessWidget {
  final String title;
  final String total;
  final String dieselValue;
  final String bensinValue;
  final Color mainColor;
  final Color bgColor;

  const EmissionGasCardWidget({
    super.key,
    required this.title,
    required this.total,
    required this.dieselValue,
    required this.bensinValue,
    required this.mainColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashboardColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: mainColor),
              ),
              Icon(Icons.cloud_outlined, color: mainColor),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            total,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Diesel',
                        style: TextStyle(fontWeight: FontWeight.w500)),
                    Text(dieselValue,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Bensin',
                        style: TextStyle(fontWeight: FontWeight.w500)),
                    Text(bensinValue,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
