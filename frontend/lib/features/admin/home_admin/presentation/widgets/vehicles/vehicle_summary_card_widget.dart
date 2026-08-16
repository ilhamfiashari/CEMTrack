// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../users/user_colors.dart';

class VehicleSummaryCardWidget extends StatelessWidget {
  final String value;
  final String title;
  final Color mainColor;
  final IconData icon;

  const VehicleSummaryCardWidget({
    super.key,
    required this.value,
    required this.title,
    required this.mainColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: UserColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 20, // Sedikit diperkecil agar pas untuk 4 card
                fontWeight: FontWeight.bold,
                color: mainColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: UserColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: mainColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: mainColor, size: 20),
            )
          ],
        ),
      ),
    );
  }
}
