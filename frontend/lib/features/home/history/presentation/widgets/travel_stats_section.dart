import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_event.dart';

import '../../../../../imports.dart';
import '../../domain/entities/history_recap_entity.dart';
import '../bloc/history_bloc.dart';
import '../bloc/history_state.dart';
import 'stacked_vehicle_bar_chart.dart';

/// Panel "Statistik Perjalanan": jarak, kecepatan rata-rata, emisi
/// (CO₂/CH₄/N₂O) dan efisiensi per kendaraan. Periode, kendaraan dan rentang
/// tanggal dikendalikan oleh filter halaman yang memakainya.
class TravelStatsSection extends StatefulWidget {
  final String period;
  final String vehicleId;
  final DateTime? startDate;
  final DateTime? endDate;

  const TravelStatsSection({
    super.key,
    required this.period,
    this.vehicleId = 'all',
    this.startDate,
    this.endDate,
  });

  @override
  State<TravelStatsSection> createState() => _TravelStatsSectionState();
}

enum _StatTab { summary, distance, speed, emission }

class _TravelStatsSectionState extends State<TravelStatsSection> {
  _StatTab _tab = _StatTab.summary;

  @override
  void initState() {
    super.initState();
    _scheduleFetch();
  }

  @override
  void didUpdateWidget(covariant TravelStatsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period ||
        oldWidget.vehicleId != widget.vehicleId ||
        oldWidget.startDate != widget.startDate ||
        oldWidget.endDate != widget.endDate) {
      _scheduleFetch();
    }
  }

  void _scheduleFetch() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _fetch());

  void _fetch() {
    if (!mounted) return;
    String? format(DateTime? date) => date == null
        ? null
        : UtilsDate.formatFromDate(date: date, pattern: 'yyyy-MM-dd');
    context.read<HistoryBloc>().add(
      HistoryEvent.filterTrend(
        period: widget.period,
        vehicleId: widget.vehicleId,
        startDate: format(widget.startDate),
        endDate: format(widget.endDate),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<HistoryBloc, HistoryState>(
      builder: (context, state) {
        final trends = state.trends;
        if (trends == null &&
            state.errorMessage != null &&
            !state.isLoadingFilter) {
          return AppPanel(
            icon: AppDuotone.chartBar,
            title: l10n.statisticsTravelStatsTitle,
            child: AppLoadFailed(onRetry: _fetch),
          );
        }
        final co2 = trends?.co2 ?? const <TrendItemEntity>[];
        final vehicleNames = [
          for (final item in co2.firstOrNull?.breakdown ?? const [])
            '${item.vehicleName} (${item.fuelType})',
        ];
        final periodLabels = [for (final item in co2) item.label];

        Widget chart(
          String id,
          String title,
          List<TrendItemEntity>? data, {
          String unit = 'g',
          bool stacked = true,
        }) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: TextStyle(
                color: p.ink,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            StackedVehicleBarChart(
              chartId: id,
              vehicleNames: vehicleNames,
              unit: unit,
              stacked: stacked,
              label: periodLabels,
              weeksData: [
                for (final item in data ?? const <TrendItemEntity>[])
                  [for (final part in item.breakdown) part.value, item.total],
              ],
            ),
          ],
        );

        bool shows(_StatTab tab) => _tab == _StatTab.summary || _tab == tab;
        final charts = [
          if (shows(_StatTab.distance))
            chart(
              'travel_distance',
              l10n.statisticsChartDistanceKm,
              trends?.distance,
              unit: 'km',
            ),
          if (shows(_StatTab.speed))
            chart(
              'travel_speed',
              l10n.statisticsChartAvgSpeed,
              trends?.avgSpeed,
              unit: l10n.overviewSpeedUnit,
              stacked: false,
            ),
          if (shows(_StatTab.emission)) ...[
            chart('travel_co2', l10n.adminMetricCo2, trends?.co2),
            chart('travel_ch4', l10n.adminMetricCh4, trends?.ch4),
            chart('travel_n2o', l10n.adminMetricN2o, trends?.n2o),
          ],
          // Skor 1-5 dihitung backend dari g CO2e/km (band label CO2 UE/UK,
          // Directive 1999/94/EC): 5 paling efisien, 0 berarti belum ada
          // data jarak di periode itu, bukan efisiensi buruk.
          if (_tab == _StatTab.summary)
            chart(
              'travel_efficiency_score',
              l10n.statisticsChartEfficiency,
              trends?.efficiencyScore,
              unit: '',
              stacked: false,
            ),
        ];

        return AppPanel(
          icon: AppDuotone.chartBar,
          title: l10n.statisticsTravelStatsTitle,
          trailing: AppSegmented<_StatTab>(
            options: {
              _StatTab.summary: l10n.statisticsTabSummary,
              _StatTab.distance: l10n.statisticsTabDistance,
              _StatTab.speed: l10n.statisticsTabSpeed,
              _StatTab.emission: l10n.statisticsTabEmission,
            },
            selected: _tab,
            onChanged: (tab) => setState(() => _tab = tab),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Satu legenda untuk semua grafik: urutan dan warna kendaraan
              // selalu sama.
              if (vehicleNames.isNotEmpty) ...[
                Wrap(
                  spacing: 18,
                  runSpacing: 8,
                  children: [
                    for (final (i, name) in vehicleNames.indexed)
                      AppLegend(
                        color: StackedVehicleBarChart.seriesColor(context, i),
                        label: name,
                      ),
                  ],
                ),
                const SizedBox(height: 22),
              ],
              LayoutBuilder(
                builder: (context, constraints) {
                  // Dua grafik per baris bila cukup lebar.
                  const gap = 32.0;
                  final columns =
                      constraints.maxWidth >= 720 && charts.length > 1 ? 2 : 1;
                  final width =
                      (constraints.maxWidth - gap * (columns - 1)) / columns;
                  return Wrap(
                    spacing: gap,
                    runSpacing: 28,
                    children: [
                      for (final chart in charts)
                        SizedBox(width: width.floorToDouble(), child: chart),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
