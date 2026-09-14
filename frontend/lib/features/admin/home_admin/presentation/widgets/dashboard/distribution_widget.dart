import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../../../core/core_imports.dart';
import '../../../../../../l10n/generated/app_localizations.dart';
import '../../../domain/models/admin_dashboard_response_model.dart';
import '../../dashboard_colors.dart';

/// Kartu donut "Distribusi Emisi per Gas" - dipisah dari kartu "Top
/// Kendaraan" (lihat [TopVehiclesRankCard]) supaya keduanya bisa ditaruh di
/// baris grafik yang sama dengan grafik tren (sejajar 3 kolom seperti
/// mockup), alih-alih ditumpuk vertikal seperti sebelumnya.
class EmissionDistributionPieCard extends StatefulWidget {
  final AdminDashboardResponse data;

  const EmissionDistributionPieCard({super.key, required this.data});

  @override
  State<EmissionDistributionPieCard> createState() =>
      _EmissionDistributionPieCardState();
}

class _EmissionDistributionPieCardState
    extends State<EmissionDistributionPieCard> {
  int _touchedGasIndex = -1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final co2 = widget.data.distributionPerGasKg['co2']?.toDouble() ?? 0.0;
    final ch4 = widget.data.distributionPerGasKg['ch4']?.toDouble() ?? 0.0;
    final n2o = widget.data.distributionPerGasKg['n2o']?.toDouble() ?? 0.0;
    final total = co2 + ch4 + n2o;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashboardColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.adminEmissionDistributionPerGas,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: DashboardColors.textPrimary)),
          const SizedBox(height: 16),
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 46,
                    pieTouchData: PieTouchData(
                      touchCallback: (event, response) {
                        setState(() {
                          if (!event.isInterestedForInteractions ||
                              response == null ||
                              response.touchedSection == null) {
                            _touchedGasIndex = -1;
                            return;
                          }
                          _touchedGasIndex =
                              response.touchedSection!.touchedSectionIndex;
                        });
                      },
                    ),
                    sections: _buildGasSections(co2, ch4, n2o, total),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.statisticsTotalRowLabel,
                        style: TextStyle(
                            fontSize: 12,
                            color: DashboardColors.textSecondary)),
                    Text('${total.toStringAsFixed(1)} kg',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: DashboardColors.textPrimary)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildLegend('CO₂', co2, total, DashboardColors.co2Green),
          _buildLegend('CH₄', ch4, total, DashboardColors.ch4Blue),
          _buildLegend('N₂O', n2o, total, DashboardColors.n2oPurple),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildGasSections(
      double co2, double ch4, double n2o, double total) {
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
        radius: isTouched ? 32 : 28,
        showTitle: isTouched,
        title: '${percentage.toStringAsFixed(1)}%',
        titleStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    });
  }

  Widget _buildLegend(String label, double value, double total, Color color) {
    final pct = total > 0 ? (value / total) * 100 : 0.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                  color: color, borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 8),
          Expanded(
            child: Text(label,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: DashboardColors.textPrimary)),
          ),
          Text('${value.toStringAsFixed(1)} kg',
              style: TextStyle(
                  fontSize: 11, color: DashboardColors.textSecondary)),
          const SizedBox(width: 6),
          Text('${pct.toStringAsFixed(1)}%',
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}

/// Kartu "Top Kendaraan Berdasarkan ..." - lihat penjelasan pemisahan di
/// [EmissionDistributionPieCard].
class TopVehiclesRankCard extends StatefulWidget {
  final AdminDashboardResponse data;

  const TopVehiclesRankCard({super.key, required this.data});

  @override
  State<TopVehiclesRankCard> createState() => _TopVehiclesRankCardState();
}

class _TopVehiclesRankCardState extends State<TopVehiclesRankCard> {
  /// Gas yang sedang dipakai untuk mengurutkan "Top Kendaraan".
  /// 'total' = gabungan CO2+CH4+N2O seperti sebelumnya.
  String _selectedRankGas = 'total';

  static const List<String> _rankGasValues = ['total', 'co2', 'ch4', 'n2o'];

  String _rankGasLabel(AppLocalizations l10n, String value) => switch (value) {
        'total' => l10n.adminSortTotalEmission,
        'co2' => 'CO₂',
        'ch4' => 'CH₄',
        'n2o' => 'N₂O',
        _ => value,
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
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: DashboardColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: DashboardColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  l10n.adminTopVehiclesByGas(
                      _rankGasLabel(l10n, _selectedRankGas)),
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
                    items: _rankGasValues
                        .map((value) => DropdownMenuItem<String>(
                              value: value,
                              child: Text(_rankGasLabel(l10n, value),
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
    );
  }

  List<Widget> _buildRankedVehicleItems() {
    final vehicles = [...widget.data.topVehicles]
      ..sort((a, b) => _valueFor(b).compareTo(_valueFor(a)));
    final top5 = vehicles.take(5).toList();

    final scale = vehicles.fold<double>(0, (sum, v) => sum + _valueFor(v));

    return top5.map((vehicle) => _buildVehicleItem(vehicle, scale)).toList();
  }

  Widget _buildVehicleItem(TopVehicle vehicle, double scale) {
    final value = _valueFor(vehicle);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadiusGeometry.circular(99),
            child: WidgetNetworkImage(
              width: 40,
              height: 40,
              imageUrl: vehicle.photo,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: Text(vehicle.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: LinearProgressIndicator(
              value: scale > 0 ? value / scale : 0,
              backgroundColor: DashboardColors.gridLine,
              color: DashboardColors.n2oPurple,
              minHeight: 6,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
          Text('${value.toStringAsFixed(1)} Kg',
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
        ],
      ),
    );
  }
}
