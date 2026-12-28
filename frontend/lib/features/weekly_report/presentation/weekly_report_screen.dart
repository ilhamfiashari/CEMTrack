import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_entity.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/widgets/stacked_vehicle_bar_chart.dart';
import 'package:smart_emission_tracker/imports.dart';

import 'bloc/weekly_bloc.dart';
import 'bloc/weekly_event.dart';
import 'bloc/weekly_state.dart';

/// Laporan emisi per minggu, bulan, atau tahun: total, tren empat periode
/// terakhir, dan porsi tiap kendaraan.
class WeeklyReportScreen extends StatefulWidget {
  const WeeklyReportScreen({super.key});

  @override
  State<WeeklyReportScreen> createState() => _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends State<WeeklyReportScreen> {
  String _period = 'weekly';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => context.read<WeeklyBloc>().add(
    WeeklyEvent.getReport(
      period: _period,
      date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppPage(
      title: l10n.weeklyReportTitle,
      onBack: () =>
          context.canPop() ? context.pop() : context.go(Routes.splash),
      child: BlocBuilder<WeeklyBloc, WeeklyState>(
        builder: (context, state) {
          final report = state.history;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: AppSegmented<String>(
                  options: {
                    'weekly': l10n.statisticsPeriodWeekly,
                    'monthly': l10n.statisticsPeriodMonthly,
                    'yearly': l10n.statisticsPeriodYearly,
                  },
                  selected: _period,
                  onChanged: (period) {
                    setState(() => _period = period);
                    _load();
                  },
                ),
              ),
              const SizedBox(height: 16),
              if (report == null || state.errorMessage != null)
                AppPanel(
                  child: AppListBody(
                    isLoading: state.isLoading || state.errorMessage == null,
                    hasError: state.errorMessage != null,
                    isEmpty: false,
                    onRetry: _load,
                    child: const SizedBox.shrink(),
                  ),
                )
              else
                Opacity(
                  opacity: state.isLoading ? .5 : 1,
                  child: _Report(report: report),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Report extends StatelessWidget {
  const _Report({required this.report});

  final HistoryEntity report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = massParts(report.totalCo2 ?? 0);
    final average = massParts(report.avgCo2PerDay ?? 0);
    final trend = report.trendEmisiCo2 ?? const [];
    final inKg = trend.any((item) => item.value >= 1000);
    final scale = inKg ? 1000 : 1;
    final vehicles = report.emisiPerKendaraan ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MiniStatCardGrid(
          cards: [
            MiniStatCard(
              icon: AppDuotone.cloud,
              label: l10n.overviewEmissionLabel,
              value: total.value,
              unit: total.unit,
            ),
            MiniStatCard(
              icon: AppDuotone.calendarBlank,
              label: l10n.weeklyReportAverageDay,
              value: average.value,
              unit: average.unit,
            ),
            MiniStatCard(
              icon: AppDuotone.carProfile,
              label: l10n.weeklyReportActiveVehicles,
              value: '${report.activeVehicles ?? 0}',
            ),
          ],
        ),
        const SizedBox(height: 16),
        AppPanel(
          title: '${l10n.weeklyReportTrend} (${inKg ? 'kg' : 'g'})',
          child: StackedVehicleBarChart(
            // Pilihan batang tidak terbawa ke periode lain.
            key: ValueKey(report.period),
            chartId: 'report-${report.period}',
            vehicleNames: const ['CO₂'],
            weeksData: [
              for (final item in trend) [item.value / scale, item.value / scale],
            ],
            unit: inKg ? 'kg' : 'g',
            label: [for (final item in trend) item.label],
            emptyMessage: l10n.weeklyReportEmpty,
          ),
        ),
        const SizedBox(height: 16),
        AppPanel(
          icon: AppDuotone.carProfile,
          title: l10n.weeklyReportByVehicle,
          child: vehicles.isEmpty
              ? AppMessage(text: l10n.weeklyReportEmpty)
              : AppTable(
                  minWidth: 560,
                  columns: [
                    AppColumn(l10n.vehiclesTypeGeneric, flex: 3),
                    AppColumn(l10n.historyStatTrips, numeric: true),
                    AppColumn(l10n.overviewTableDistance, numeric: true),
                    AppColumn(l10n.overviewTableEmission, numeric: true),
                    AppColumn(l10n.weeklyReportShare, numeric: true),
                  ],
                  rows: [
                    for (final vehicle in vehicles)
                      AppTableRow([
                        vehicle.namaKendaraan,
                        '${vehicle.totalPerjalanan}',
                        '${vehicle.jarak.toStringAsFixed(1)} km',
                        formatMass(vehicle.totalCo2),
                        vehicle.persentase.endsWith('%')
                            ? vehicle.persentase
                            : '${vehicle.persentase}%',
                      ]),
                  ],
                ),
        ),
      ],
    );
  }
}
