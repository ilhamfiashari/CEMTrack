import 'package:flutter/material.dart';
import '../../../../../../core/core_imports.dart';
import '../../../domain/models/admin_dashboard_response_model.dart';
import '../../dashboard_colors.dart';

class TopUsersSection extends StatefulWidget {
  final AdminDashboardResponse data;

  const TopUsersSection({super.key, required this.data});

  @override
  State<TopUsersSection> createState() => _TopUsersSectionState();
}

class _TopUsersSectionState extends State<TopUsersSection> {
  String _selectedRankGas = 'total';

  static const Map<String, String> _rankGasLabels = {
    'total': 'Total Emisi',
    'co2': 'CO₂',
    'ch4': 'CH₄',
    'n2o': 'N₂O',
  };

  double _valueFor(TopUser user) {
    switch (_selectedRankGas) {
      case 'co2':
        return user.co2Kg.toDouble();
      case 'ch4':
        return user.ch4Kg.toDouble();
      case 'n2o':
        return user.n2oKg.toDouble();
      default:
        return user.totalEmissionKg.toDouble();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: DashboardColors.cardBackground,
          borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Top User Berdasarkan '
                  '${_rankGasLabels[_selectedRankGas]} (Kg)',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: DashboardColors.textPrimary),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color:
                      isDark ? const Color(0xFF14162A) : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: isDark ? Colors.white24 : Colors.grey.shade300),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedRankGas,
                    isDense: true,
                    dropdownColor: isDark ? const Color(0xFF14162A) : null,
                    icon: Icon(Icons.keyboard_arrow_down,
                        size: 18, color: DashboardColors.textPrimary),
                    items: _rankGasLabels.entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value,
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: DashboardColors.textPrimary)),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _selectedRankGas = value;
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._buildRankedUserItems(),
        ],
      ),
    );
  }

  List<Widget> _buildRankedUserItems() {
    final users = [...widget.data.topUsers]
      ..sort((a, b) => _valueFor(b).compareTo(_valueFor(a)));
    final top5 = users.take(5).toList();

    final scale = users.fold<double>(0, (sum, u) => sum + _valueFor(u));

    if (top5.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text('Belum ada data user.',
              style: TextStyle(
                  color: DashboardColors.textSecondary, fontSize: 12)),
        ),
      ];
    }

    return top5.map((user) => _buildUserItem(user, scale)).toList();
  }

  Widget _buildUserItem(TopUser user, double scale) {
    final value = _valueFor(user);
    final gasLabel = _rankGasLabels[_selectedRankGas] ?? 'Total Emisi';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadiusGeometry.circular(99),
            child: WidgetNetworkImage(
              width: 56,
              height: 56,
              imageUrl: user.photo,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 12)),
                Text(gasLabel,
                    style: TextStyle(
                        color: DashboardColors.textSecondary, fontSize: 10)),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: LinearProgressIndicator(
              value: scale > 0 ? value / scale : 0,
              backgroundColor: DashboardColors.gridLine,
              color: DashboardColors.co2Green,
              minHeight: 6,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Text('${value.toStringAsFixed(2)} Kg',
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }
}
