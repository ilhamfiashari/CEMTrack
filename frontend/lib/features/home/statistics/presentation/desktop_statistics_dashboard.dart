import 'package:smart_emission_tracker/core/widgets/app_header_bar.dart';
import 'package:smart_emission_tracker/core/widgets/charts/small_charts.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/widgets/travel_stats_section.dart';
import 'package:smart_emission_tracker/features/home/statistics/data/vehicle_stats_pdf_exporter.dart';
import 'package:smart_emission_tracker/features/home/statistics/domain/entities/vehicle_emission_summary_entity.dart';
import 'package:smart_emission_tracker/features/home/statistics/domain/usecases/get_vehicle_emission_summary_usecase.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Statistik. Filter tanggal/kendaraan/pengelompokan di atas mengendalikan
/// baik chart "Statistik Perjalanan per Kendaraan" ([TravelStatsSection],
/// trend asli dari HistoryBloc) maupun ringkasan per-kendaraan di bawahnya
/// ([GetVehicleEmissionSummaryUseCase], jumlah & persentase asli - bukan
/// data contoh).
class DesktopStatisticsDashboard extends StatefulWidget {
  final HistoryRecapEntity? recap;
  final VoidCallback onProfileTap;
  final VoidCallback onHistoryTap;
  final VoidCallback onVehiclesTap;

  const DesktopStatisticsDashboard({
    super.key,
    required this.recap,
    required this.onProfileTap,
    required this.onHistoryTap,
    required this.onVehiclesTap,
  });

  @override
  State<DesktopStatisticsDashboard> createState() =>
      _DesktopStatisticsDashboardState();
}

class _DesktopStatisticsDashboardState
    extends State<DesktopStatisticsDashboard> {
  static const _periodValues = ['weekly', 'monthly', 'yearly'];

  /// Nilai identifier periode tetap Bahasa Inggris ('weekly'/'monthly'/
  /// 'yearly') - dipakai sebagai state internal & dikirim ke backend -
  /// hanya LABEL yang ditampilkan yang diterjemahkan lewat fungsi ini.
  static String periodLabel(AppLocalizations l10n, String value) =>
      switch (value) {
        'weekly' => l10n.statisticsPeriodWeekly,
        'monthly' => l10n.statisticsPeriodMonthly,
        'yearly' => l10n.statisticsPeriodYearly,
        _ => value,
      };

  String _period = 'weekly';
  int? _vehicleId;
  DateTimeRange? _dateRange;

  VehicleEmissionSummaryEntity _summary = VehicleEmissionSummaryEntity.empty;
  bool _isLoadingSummary = true;
  bool _summaryFailed = false;

  @override
  void initState() {
    super.initState();
    _fetchSummary();
  }

  Future<void> _fetchSummary() async {
    setState(() => _isLoadingSummary = true);
    final result = await sl<GetVehicleEmissionSummaryUseCase>().call(
      GetVehicleEmissionSummaryParams(
        vehicleId: _vehicleId?.toString(),
        startDate: _dateRange != null
            ? DateFormat('yyyy-MM-dd').format(_dateRange!.start)
            : null,
        endDate: _dateRange != null
            ? DateFormat('yyyy-MM-dd').format(_dateRange!.end)
            : null,
      ),
    );
    if (!mounted) return;
    result.fold(
      (_) => setState(() {
        _isLoadingSummary = false;
        _summaryFailed = true;
        // Ringkasan lama milik filter sebelumnya, jangan ditampilkan.
        _summary = VehicleEmissionSummaryEntity.empty;
      }),
      (summary) => setState(() {
        _summaryFailed = false;
        _isLoadingSummary = false;
        _summary = summary;
      }),
    );
  }

  String _periodLabel(AppLocalizations l10n) {
    if (_dateRange != null) {
      return '${DateFormat('d MMM yyyy').format(_dateRange!.start)} - '
          '${DateFormat('d MMM yyyy').format(_dateRange!.end)}';
    }
    return periodLabel(l10n, _period);
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 3),
      lastDate: now,
      initialDateRange: _dateRange,
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
      _fetchSummary();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ColoredBox(
      color: AppPalette.of(context).ground,
      child: SingleChildScrollView(
        padding: AppPanel.pagePadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeaderBar(
              title: l10n.statisticsTitle,
              subtitle: l10n.statisticsSubtitle,
              onProfileTap: widget.onProfileTap,
              onHistoryTap: widget.onHistoryTap,
              onVehiclesTap: widget.onVehiclesTap,
            ),
            const SizedBox(height: 22),
            _FilterRow(
              dateRange: _dateRange,
              onPickDateRange: _pickDateRange,
              onClearDateRange: () {
                setState(() => _dateRange = null);
                _fetchSummary();
              },
              vehicleId: _vehicleId,
              vehicles: widget.recap?.vehicles ?? const [],
              onVehicleChanged: (id) {
                setState(() => _vehicleId = id);
                _fetchSummary();
              },
              period: _period,
              onPeriodChanged: (value) => setState(() => _period = value),
            ),
            const SizedBox(height: 18),
            _Metrics(summary: _summaryFailed ? null : _summary),
            const SizedBox(height: 18),
            TravelStatsSection(
              period: _period,
              vehicleId: _vehicleId?.toString() ?? 'all',
              startDate: _dateRange?.start,
              endDate: _dateRange?.end,
            ),
            const SizedBox(height: 18),
            if (_summaryFailed && !_isLoadingSummary)
              AppPanel(
                icon: AppDuotone.cloud,
                title: l10n.statisticsEmissionSummaryTitle,
                child: AppLoadFailed(onRetry: _fetchSummary),
              )
            else ...[
              _EmissionSummaryPanel(
                summary: _summary,
                isLoading: _isLoadingSummary,
              ),
              const SizedBox(height: 18),
              _SummaryTable(
                summary: _summary,
                isLoading: _isLoadingSummary,
                periodLabel: _periodLabel(l10n),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  final DateTimeRange? dateRange;
  final VoidCallback onPickDateRange;
  final VoidCallback onClearDateRange;
  final int? vehicleId;
  final List<VehicleRecapEntity> vehicles;
  final ValueChanged<int?> onVehicleChanged;
  final String period;
  final ValueChanged<String> onPeriodChanged;

  const _FilterRow({
    required this.dateRange,
    required this.onPickDateRange,
    required this.onClearDateRange,
    required this.vehicleId,
    required this.vehicles,
    required this.onVehicleChanged,
    required this.period,
    required this.onPeriodChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        AppSegmented<String>(
          options: {
            for (final value in _DesktopStatisticsDashboardState._periodValues)
              value: _DesktopStatisticsDashboardState.periodLabel(l10n, value),
          },
          selected: period,
          onChanged: onPeriodChanged,
        ),
        AppSelect<int?>(
          options: {
            null: l10n.adminAllVehicles,
            for (final vehicle in vehicles) vehicle.id: vehicle.vehicleName,
          },
          selected: vehicleId,
          onChanged: onVehicleChanged,
        ),
        AppDateRangeButton(
          range: dateRange,
          emptyLabel: l10n.historyAllPeriods,
          onPick: onPickDateRange,
          onClear: onClearDateRange,
        ),
      ],
    );
  }
}

class _Metrics extends StatelessWidget {
  /// Null bila data gagal dimuat.
  final VehicleEmissionSummaryEntity? summary;
  const _Metrics({required this.summary});
  @override
  Widget build(BuildContext context) {
    final summary = this.summary;
    final l10n = AppLocalizations.of(context)!;
    return MiniStatCardGrid(
      cards: [
        MiniStatCard(
          icon: AppDuotone.path,
          label: l10n.overviewTripsLabel,
          value: summary == null ? '-' : '${summary.totalTrips}',
          unit: l10n.overviewTripsUnit,
        ),
        MiniStatCard(
          icon: AppDuotone.roadHorizon,
          label: l10n.overviewDistanceLabel,
          value: summary?.totalDistanceKm.toStringAsFixed(1) ?? '-',
          unit: 'km',
        ),
        MiniStatCard(
          icon: AppDuotone.speedometer,
          label: l10n.overviewSpeedLabel,
          value: summary?.avgSpeedKmh.toStringAsFixed(1) ?? '-',
          unit: l10n.overviewSpeedUnit,
        ),
        MiniStatCard(
          icon: AppDuotone.cloud,
          label: l10n.overviewEmissionLabel,
          value: summary == null
              ? '-'
              : (summary.totalEmissionGram / 1000).toStringAsFixed(2),
          unit: 'kg',
        ),
      ],
    );
  }
}

/// Kontribusi emisi tiap kendaraan sebagai batang, dari yang terbesar.
class _EmissionSummaryPanel extends StatelessWidget {
  final VehicleEmissionSummaryEntity summary;
  final bool isLoading;
  const _EmissionSummaryPanel({required this.summary, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final vehicles = [...summary.vehicles]
      ..sort((a, b) => b.emissionGram.compareTo(a.emissionGram));
    final kg = summary.totalEmissionGram / 1000;
    return AppPanel(
      icon: AppDuotone.cloud,
      title: l10n.statisticsEmissionSummaryTitle,
      // 1 pohon menyerap sekitar 21 kg CO2 per tahun - angka kasar yang umum
      // dipakai kalkulator jejak karbon, sekadar pembanding.
      subtitle: vehicles.isEmpty
          ? null
          : l10n.statisticsTotalEmissionText(kg.toStringAsFixed(1)) +
                l10n.statisticsTreeEquivalentText((kg / 21).toStringAsFixed(1)),
      child: vehicles.isEmpty
          ? isLoading
                ? const Center(child: CircularProgressIndicator())
                : AppMessage(text: l10n.statisticsNoEmissionData)
          : Column(
              children: [
                for (final (i, vehicle) in vehicles.indexed) ...[
                  if (i > 0) const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          [
                            vehicle.vehicleName,
                            if (vehicle.fuelType != null)
                              '(${vehicle.fuelType})',
                          ].join(' '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.ink, fontSize: 14),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        formatMass(vehicle.emissionGram),
                        style: TextStyle(
                          color: p.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontFeatures: AppPalette.figures,
                        ),
                      ),
                      SizedBox(
                        width: 52,
                        child: Text(
                          '${vehicle.percentage.toStringAsFixed(0)}%',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: p.inkSoft,
                            fontSize: 14,
                            fontFeatures: AppPalette.figures,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  ShareBar(share: vehicle.percentage / 100, color: p.co2),
                ],
              ],
            ),
    );
  }
}

/// Tabel "Ringkasan Statistik Perjalanan" - sama datanya dengan panel di
/// atas, ditampilkan sebagai tabel penuh (semua kendaraan + baris Total).
class _SummaryTable extends StatefulWidget {
  final VehicleEmissionSummaryEntity summary;
  final bool isLoading;
  final String periodLabel;
  const _SummaryTable({
    required this.summary,
    required this.isLoading,
    required this.periodLabel,
  });

  @override
  State<_SummaryTable> createState() => _SummaryTableState();
}

class _SummaryTableState extends State<_SummaryTable> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  bool _isExporting = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<VehicleEmissionItemEntity> get _filteredVehicles {
    final term = _query.trim().toLowerCase();
    if (term.isEmpty) return widget.summary.vehicles;
    return widget.summary.vehicles
        .where((v) => v.vehicleName.toLowerCase().contains(term))
        .toList();
  }

  Future<void> _export() async {
    setState(() => _isExporting = true);
    var exported = false;
    try {
      exported = await VehicleStatsPdfExporter.export(
        vehicles: _filteredVehicles,
        periodLabel: widget.periodLabel,
      );
    } catch (error, stackTrace) {
      // Catat penyebab aslinya; pesan ke pengguna sengaja generik.
      debugPrint('Ekspor PDF statistik gagal: $error\n$stackTrace');
      exported = false;
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
        CommonUtils.showSnackbar(
          context: context,
          content: exported
              ? 'PDF ringkasan statistik sedang diunduh.'
              : 'Gagal mengekspor PDF. Silakan coba lagi.',
          bgColor: exported ? colorSuccess : colorDanger,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final vehicles = _filteredVehicles;
    final totalCo2 = vehicles.fold<double>(0, (s, v) => s + v.co2Gram);
    final totalCh4 = vehicles.fold<double>(0, (s, v) => s + v.ch4Gram);
    final totalN2o = vehicles.fold<double>(0, (s, v) => s + v.n2oGram);
    final totalTrips = vehicles.fold<int>(0, (s, v) => s + v.trips);
    final totalDistance = vehicles.fold<double>(0, (s, v) => s + v.distanceKm);

    String one(double value) => value.toStringAsFixed(1);
    final avgSpeed = vehicles.isEmpty
        ? 0.0
        : vehicles.fold<double>(0, (s, v) => s + v.avgSpeedKmh) /
              vehicles.length;

    return AppPanel(
      icon: AppDuotone.clipboardText,
      title: l10n.statisticsSummaryTableTitle,
      trailing: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          SizedBox(
            width: 220,
            child: AppSearchField(
              controller: _searchCtrl,
              hint: l10n.statisticsSearchHint,
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          OutlinedButton(
            onPressed: (_isExporting || vehicles.isEmpty) ? null : _export,
            child: Text(l10n.statisticsExportButton),
          ),
        ],
      ),
      child: widget.isLoading && vehicles.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : vehicles.isEmpty
          ? AppMessage(
              text: _query.trim().isEmpty
                  ? l10n.statisticsNoTripData
                  : l10n.statisticsNoMatchingVehicles,
            )
          : AppTable(
              minWidth: 900,
              columns: [
                AppColumn(l10n.adminVehicleLabel, flex: 3),
                AppColumn(l10n.overviewTripsLabel, numeric: true),
                AppColumn(l10n.statisticsColDistanceKm, numeric: true),
                AppColumn(l10n.statisticsColAvgSpeed, flex: 3, numeric: true),
                AppColumn(l10n.adminMetricCo2, numeric: true),
                AppColumn(l10n.adminMetricCh4, numeric: true),
                AppColumn(l10n.adminMetricN2o, numeric: true),
              ],
              rows: [
                for (final v in vehicles)
                  AppTableRow([
                    v.vehicleName,
                    '${v.trips}',
                    one(v.distanceKm),
                    one(v.avgSpeedKmh),
                    one(v.co2Gram),
                    one(v.ch4Gram),
                    one(v.n2oGram),
                  ]),
                AppTableRow([
                  l10n.statisticsTotalRowLabel,
                  '$totalTrips',
                  one(totalDistance),
                  one(avgSpeed),
                  one(totalCo2),
                  one(totalCh4),
                  one(totalN2o),
                ], strong: true),
              ],
            ),
    );
  }
}
