import 'package:flutter/material.dart';

import '../../../domain/models/admin_dashboard_response_model.dart';
import '../../dashboard_colors.dart';

class SummaryCardWidget extends StatelessWidget {
  final String title;
  final String value;
  final IconData iconData;
  final Color iconColor;
  final bool iconCircle;
  final SummaryTrend? trend;
  final String Function(num change)? formatChange;
  final bool favorableWhenUp;
  final bool highlighted;

  const SummaryCardWidget({
    super.key,
    required this.title,
    required this.value,
    required this.iconData,
    required this.iconColor,
    this.iconCircle = false,
    this.trend,
    this.formatChange,
    this.favorableWhenUp = true,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlighted ? DashboardColors.co2Green : Colors.grey.shade200,
          width: highlighted ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor,
              shape: iconCircle ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: iconCircle ? null : BorderRadius.circular(8),
            ),
            child: Icon(iconData, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
                fontSize: 12, color: DashboardColors.textSecondary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: DashboardColors.textPrimary,
              ),
            ),
          ),
          if (trend != null) ...[
            const SizedBox(height: 6),
            _buildTrendRow(trend!),
          ],
        ],
      ),
    );
  }

  Widget _buildTrendRow(SummaryTrend trend) {
    final change = trend.change;
    final isFlat = change == 0;
    final isUp = change > 0;

    final bool isFavorable = isFlat ? true : (isUp == favorableWhenUp);
    final Color color = isFlat
        ? DashboardColors.textSecondary
        : (isFavorable ? DashboardColors.co2Green : Colors.redAccent);

    final IconData arrowIcon = isFlat
        ? Icons.remove
        : (isUp ? Icons.arrow_upward : Icons.arrow_downward);

    final String changeText =
        formatChange?.call(change) ?? _defaultFormatChange(change);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(arrowIcon, size: 12, color: color),
        const SizedBox(width: 2),
        Flexible(
          child: Text(
            '$changeText ${trend.label}',
            style: TextStyle(
                fontSize: 11, color: color, fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  String _defaultFormatChange(num change) {
    final sign = change > 0 ? '+' : (change < 0 ? '-' : '');
    return '$sign${change.abs().toStringAsFixed(1)}%';
  }
}
