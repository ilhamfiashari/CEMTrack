import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../../../core/core_imports.dart';
import '../../../domain/models/admin_dashboard_response_model.dart';
import '../../dashboard_colors.dart';

class DistributionAndTopVehiclesSection extends StatefulWidget {
  final AdminDashboardResponse data;

  const DistributionAndTopVehiclesSection({super.key, required this.data});

  @override
  State<DistributionAndTopVehiclesSection> createState() =>
      _DistributionAndTopVehiclesSectionState();
}

class _DistributionAndTopVehiclesSectionState
    extends State<DistributionAndTopVehiclesSection> {
  int _touchedGasIndex = -1;

  /// Gas yang sedang dipakai untuk mengurutkan "Top Kendaraan".
  /// 'total' = gabungan CO2+CH4+N2O seperti sebelumnya.
  String _selectedRankGas = 'total';

  static const Map<String, String> _rankGasLabels = {
    'total': 'Total Emisi',
    'co2': 'CO₂',
    'ch4': 'CH₄',
    'n2o': 'N₂O',
  };

  double _valueFor(TopVehicle vehicle) {
    switch (_selectedRankGas) {
      case 'co2':
        return vehicle.co2Kg.toDouble();
      case 'ch4':
        return vehicle.ch4Kg.toDouble();
      case 'n2o':
        return vehicle.n2oKg.toDouble();
      default:
        return vehicle.totalEmissionKg.toDouble();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Pie Chart Section
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: DashboardColors.cardBackground,
              borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Distribusi Emisi per Gas',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: DashboardColors.textPrimary)),
              const SizedBox(height: 20),
              SizedBox(
                height: 150,
                child: Row(
                  children: [
                    Expanded(
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 30,
                          pieTouchData: PieTouchData(
                            touchCallback: (event, response) {
                              setState(() {
                                if (!event.isInterestedForInteractions ||
                                    response == null ||
                                    response.touchedSection == null) {
                                  _touchedGasIndex = -1;
                                  return;
                                }
                                _touchedGasIndex = response
                                    .touchedSection!.touchedSectionIndex;
                              });
                            },
                          ),
                          sections: _buildGasSections(),
                        ),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLegend(
                            'CO₂',
                            '${widget.data.distributionPerGasKg['co2']}' ' Kg',
                            DashboardColors.co2Green),
                        _buildLegend(
                            'CH₄',
                            '${widget.data.distributionPerGasKg['ch4']}' ' Kg',
                            DashboardColors.ch4Blue),
                        _buildLegend(
                            'N₂O',
                            '${widget.data.distributionPerGasKg['n2o']}' ' Kg',
                            DashboardColors.n2oPurple),
                      ],
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        // Top Vehicles Section
        Container(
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
                      'Top Kendaraan Berdasarkan '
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
                      color: isDark
                          ? const Color(0xFF14162A)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color:
                              isDark ? Colors.white24 : Colors.grey.shade300),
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
              ..._buildRankedVehicleItems(),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildRankedVehicleItems() {
    final vehicles = [...widget.data.topVehicles]
      ..sort((a, b) => _valueFor(b).compareTo(_valueFor(a)));
    final top5 = vehicles.take(5).toList();

    final scale = vehicles.fold<double>(0, (sum, v) => sum + _valueFor(v));

    return top5.map((vehicle) => _buildVehicleItem(vehicle, scale)).toList();
  }

  List<PieChartSectionData> _buildGasSections() {
    final co2 = widget.data.distributionPerGasKg['co2']?.toDouble() ?? 0.0;
    final ch4 = widget.data.distributionPerGasKg['ch4']?.toDouble() ?? 0.0;
    final n2o = widget.data.distributionPerGasKg['n2o']?.toDouble() ?? 0.0;
    final total = co2 + ch4 + n2o;

    final values = [co2, ch4, n2o];
    final colors = [
      DashboardColors.co2Green,
      DashboardColors.ch4Blue,
      DashboardColors.n2oPurple,
    ];

    return List.generate(values.length, (index) {
      final isTouched = index == _touchedGasIndex;
      final percentage = total > 0 ? (values[index] / total) * 100 : 0.0;

      return PieChartSectionData(
        value: values[index],
        color: colors[index],
        radius: isTouched ? 46 : 40,
        showTitle: isTouched,
        title: '${percentage.toStringAsFixed(1)}%',
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    });
  }

  Widget _buildLegend(String title, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                  color: color, borderRadius: BorderRadius.circular(4))),
          const SizedBox(width: 8),
          Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(width: 16),
          Text(value, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildVehicleItem(TopVehicle vehicle, double scale) {
    final value = _valueFor(vehicle);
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
              imageUrl: vehicle.photo,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(vehicle.name,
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
              color: DashboardColors.n2oPurple,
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
