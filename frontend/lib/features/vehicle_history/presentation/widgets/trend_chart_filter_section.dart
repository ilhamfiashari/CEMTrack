import 'package:smart_emission_tracker/features/home/history/presentation/widgets/stacked_vehicle_bar_chart.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../domain/entities/vehicle_history_summary_entity.dart';
import '../bloc/vehicle_history_bloc.dart';
import '../bloc/vehicle_history_event.dart';

/// Tren emisi satu kendaraan, satu gas setiap kali: CH₄ dan N₂O terlalu kecil
/// untuk terlihat di samping CO₂.
class TrendChartFilterSection extends StatefulWidget {
  const TrendChartFilterSection({
    super.key,
    required this.trendChart,
    required this.isLoading,
    required this.onFilterChanged,
  });

  final TrendChartEntity trendChart;
  final bool isLoading;
  final VoidCallback onFilterChanged;

  @override
  State<TrendChartFilterSection> createState() =>
      _TrendChartFilterSectionState();
}

class _TrendChartFilterSectionState extends State<TrendChartFilterSection> {
  static const _gases = ['CO₂', 'CH₄', 'N₂O'];

  /// Null selama belum dipilih: backend lalu memakai rentang bawaannya
  /// menurut periode (lihat ChemTrackingController::getVehicleHistorySummary).
  DateTimeRange? _range;
  String _period = 'weekly';

  /// Indeks di [TrendChartItemEntity.breakdown].
  int _gas = 0;

  void _apply() {
    String? day(DateTime? date) =>
        date == null ? null : DateFormat('yyyy-MM-dd').format(date);
    context.read<VehicleHistoryBloc>().add(
      VehicleHistoryEvent.setFilter(
        period: _period,
        startDate: day(_range?.start),
        endDate: day(_range?.end),
      ),
    );
    widget.onFilterChanged();
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2026),
      lastDate: now,
      initialDateRange: _range,
    );
    if (range == null || !mounted) return;
    setState(() => _range = range);
    _apply();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final items = widget.trendChart.data;
    final hasData = items.any((item) => item.total > 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.vehicleEmissionTrendTitle, style: appPanelTitleStyle(p)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            AppSegmented<int>(
              options: _gases.asMap(),
              selected: _gas,
              onChanged: (gas) => setState(() => _gas = gas),
            ),
            AppSegmented<String>(
              options: {
                'weekly': l10n.adminPeriodTabWeek,
                'monthly': l10n.adminPeriodTabMonth,
                'yearly': l10n.adminPeriodTabYear,
              },
              selected: _period,
              onChanged: (period) {
                setState(() => _period = period);
                _apply();
              },
            ),
            AppDateRangeButton(
              range: _range,
              emptyLabel: switch (_period) {
                'monthly' => l10n.vehicleLast6MonthsLabel,
                'yearly' => l10n.vehicleLast3YearsLabel,
                _ => l10n.vehicleLast4WeeksLabel,
              },
              onPick: _pickRange,
              onClear: () {
                setState(() => _range = null);
                _apply();
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: widget.isLoading ? .45 : 1,
          child: hasData
              ? StackedVehicleBarChart(
                  chartId: 'vehicle-trend-$_gas',
                  vehicleNames: [_gases[_gas]],
                  label: [for (final item in items) item.label],
                  weeksData: [
                    for (final item in items)
                      [
                        for (var i = 0; i < 2; i++)
                          item.breakdown.elementAtOrNull(_gas) ?? 0.0,
                      ],
                  ],
                )
              : AppMessage(text: l10n.vehicleNoEmissionDataYet),
        ),
      ],
    );
  }
}
