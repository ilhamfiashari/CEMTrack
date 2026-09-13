import 'package:smart_emission_tracker/core/widgets/app_header_bar.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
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
  static const _periods = [
    {'value': 'weekly', 'name': 'Mingguan'},
    {'value': 'monthly', 'name': 'Bulanan'},
    {'value': 'yearly', 'name': 'Tahunan'},
  ];

  String _period = 'weekly';
  int? _vehicleId;
  DateTimeRange? _dateRange;

  VehicleEmissionSummaryEntity _summary = VehicleEmissionSummaryEntity.empty;
  bool _isLoadingSummary = true;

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
      (_) => setState(() => _isLoadingSummary = false),
      (summary) => setState(() {
        _isLoadingSummary = false;
        _summary = summary;
      }),
    );
  }

  String get _periodLabel {
    if (_dateRange != null) {
      return '${DateFormat('d MMM yyyy').format(_dateRange!.start)} - '
          '${DateFormat('d MMM yyyy').format(_dateRange!.end)}';
    }
    final match = _periods.firstWhere((p) => p['value'] == _period,
        orElse: () => _periods.first);
    return match['name']!;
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
  Widget build(BuildContext context) => ColoredBox(
        color: DashboardColors.background,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppHeaderBar(
                title: 'Statistik',
                subtitle:
                    'Analisis pola perjalanan, jarak, kecepatan, dan emisi kendaraan Anda.',
                totalTrips: widget.recap?.weeklyStats?.totalTrips.value.toInt(),
                vehicleCount: widget.recap?.vehicles.length,
                onProfileTap: widget.onProfileTap,
                onHistoryTap: widget.onHistoryTap,
                onVehiclesTap: widget.onVehiclesTap,
              ),
              const SizedBox(height: 22),
              _FilterRow(
                dateRange: _dateRange,
                onPickDateRange: _pickDateRange,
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
              _Metrics(summary: _summary),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 1080;
                  final chart = TravelStatsSection(
                    showOwnFilters: false,
                    externalPeriod: _period,
                    externalVehicleId: _vehicleId?.toString() ?? 'all',
                    externalStartDate: _dateRange?.start,
                    externalEndDate: _dateRange?.end,
                  );
                  final panel = _EmissionSummaryPanel(
                    summary: _summary,
                    isLoading: _isLoadingSummary,
                  );
                  if (!wide) {
                    return Column(
                      children: [
                        chart,
                        const SizedBox(height: 18),
                        panel,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: chart),
                      const SizedBox(width: 18),
                      Expanded(flex: 2, child: panel),
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),
              _SummaryTable(
                summary: _summary,
                isLoading: _isLoadingSummary,
                periodLabel: _periodLabel,
              ),
            ],
          ),
        ),
      );
}

class _FilterRow extends StatelessWidget {
  final DateTimeRange? dateRange;
  final VoidCallback onPickDateRange;
  final int? vehicleId;
  final List<VehicleRecapEntity> vehicles;
  final ValueChanged<int?> onVehicleChanged;
  final String period;
  final ValueChanged<String> onPeriodChanged;

  const _FilterRow({
    required this.dateRange,
    required this.onPickDateRange,
    required this.vehicleId,
    required this.vehicles,
    required this.onVehicleChanged,
    required this.period,
    required this.onPeriodChanged,
  });

  @override
  Widget build(BuildContext context) {
    final dateLabel = dateRange == null
        ? 'Semua periode'
        : '${DateFormat('d MMM yyyy').format(dateRange!.start)} - ${DateFormat('d MMM yyyy').format(dateRange!.end)}';

    return LayoutBuilder(builder: (context, constraints) {
      final children = [
        _FilterBox(
          icon: Icons.calendar_today_outlined,
          label: dateLabel,
          onTap: onPickDateRange,
        ),
        _VehicleFilter(
            vehicleId: vehicleId,
            vehicles: vehicles,
            onChanged: onVehicleChanged),
        _PeriodFilter(period: period, onChanged: onPeriodChanged),
      ];
      final narrow = constraints.maxWidth < 760;
      if (narrow) {
        return Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              children[i],
            ],
          ],
        );
      }
      return Row(children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: 14),
          Expanded(child: children[i]),
        ],
      ]);
    });
  }
}

class _FilterBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  const _FilterBox({required this.icon, required this.label, this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: _card(radius: 11),
          child: Row(children: [
            Icon(icon, color: _mutedColor(), size: 20),
            const SizedBox(width: 10),
            Expanded(
                child: Text(label,
                    overflow: TextOverflow.ellipsis, style: _body(14))),
            Icon(Icons.keyboard_arrow_down_rounded,
                color: _mutedColor(), size: 20),
          ]),
        ),
      );
}

class _VehicleFilter extends StatelessWidget {
  final int? vehicleId;
  final List<VehicleRecapEntity> vehicles;
  final ValueChanged<int?> onChanged;
  const _VehicleFilter(
      {required this.vehicleId,
      required this.vehicles,
      required this.onChanged});
  @override
  Widget build(BuildContext context) => Container(
        height: 52,
        padding: const EdgeInsets.only(left: 16, right: 8),
        decoration: _card(radius: 11),
        child: Row(children: [
          Icon(Icons.directions_car_filled_rounded,
              color: _mutedColor(), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int?>(
                isExpanded: true,
                value: vehicleId,
                style: _body(14),
                items: [
                  const DropdownMenuItem<int?>(
                      value: null, child: Text('Semua Kendaraan')),
                  ...vehicles.map((vehicle) => DropdownMenuItem<int?>(
                      value: vehicle.id,
                      child: Text(vehicle.vehicleName,
                          overflow: TextOverflow.ellipsis))),
                ],
                onChanged: onChanged,
              ),
            ),
          ),
        ]),
      );
}

class _PeriodFilter extends StatelessWidget {
  final String period;
  final ValueChanged<String> onChanged;
  const _PeriodFilter({required this.period, required this.onChanged});
  @override
  Widget build(BuildContext context) => Container(
        height: 52,
        padding: const EdgeInsets.only(left: 16, right: 8),
        decoration: _card(radius: 11),
        child: Row(children: [
          Icon(Icons.bar_chart_rounded, color: _mutedColor(), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: period,
                style: _body(14),
                items: _DesktopStatisticsDashboardState._periods
                    .map((e) => DropdownMenuItem<String>(
                        value: e['value'], child: Text(e['name']!)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) onChanged(value);
                },
              ),
            ),
          ),
        ]),
      );
}

class _Metrics extends StatelessWidget {
  final VehicleEmissionSummaryEntity summary;
  const _Metrics({required this.summary});
  @override
  Widget build(BuildContext context) {
    return MiniStatCardGrid(cards: [
      MiniStatCard(
          icon: Icons.alt_route_rounded,
          iconColor: const Color(0xFF4F46E5),
          label: 'Total Perjalanan',
          value: '${summary.totalTrips}',
          unit: 'perjalanan'),
      MiniStatCard(
          icon: Icons.route_rounded,
          iconColor: const Color(0xFF64748B),
          label: 'Total Jarak',
          value: summary.totalDistanceKm.toStringAsFixed(1),
          unit: 'km'),
      MiniStatCard(
          icon: Icons.speed_rounded,
          iconColor: const Color(0xFF2563EB),
          label: 'Rata-rata Kecepatan',
          value: summary.avgSpeedKmh.toStringAsFixed(1),
          unit: 'km/jam'),
      MiniStatCard(
          icon: Icons.eco_rounded,
          iconColor: colorSuccess,
          label: 'Total Emisi CO₂e',
          value: (summary.totalEmissionGram / 1000).toStringAsFixed(2),
          unit: 'kg'),
    ]);
  }
}

/// Panel "Ringkasan Emisi Kendaraan" - satu kartu per kendaraan dengan
/// persentase kontribusi & tiga angka ringkas, plus kartu penyetaraan pohon
/// di bawahnya. Semua dari [VehicleEmissionSummaryEntity] (data asli), tidak
/// ada angka contoh.
class _EmissionSummaryPanel extends StatelessWidget {
  final VehicleEmissionSummaryEntity summary;
  final bool isLoading;
  const _EmissionSummaryPanel({required this.summary, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const _SectionIcon(icon: Icons.eco_rounded, color: colorSuccess),
            const SizedBox(width: 9),
            Expanded(
                child:
                    Text('Ringkasan Emisi Kendaraan', style: _sectionTitle())),
          ]),
          const SizedBox(height: 14),
          if (isLoading && summary.vehicles.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (summary.vehicles.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                  child: Text('Belum ada data emisi kendaraan.',
                      style: _muted(15))),
            )
          else
            ...summary.vehicles.map((v) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _VehicleEmissionCard(vehicle: v),
                )),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colorSuccess.withAlpha(12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.eco_rounded, color: colorSuccess, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: TextStyle(color: _textColor(), fontSize: 13),
                      children: [
                        TextSpan(
                          text:
                              'Total emisi ${(summary.totalEmissionGram / 1000).toStringAsFixed(1)} kg CO₂e. ',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        TextSpan(
                          // 1 pohon menyerap sekitar 21 kg CO2 per tahun -
                          // angka ballpark yang umum dipakai kalkulator jejak
                          // karbon sederhana (bukan hasil pengukuran spesies
                          // tertentu), dipakai di sini cuma untuk memberi
                          // gambaran kasar/analogi, bukan klaim ilmiah presisi.
                          text:
                              'Setara dengan penyerapan karbon oleh ${(summary.totalEmissionGram / 1000 / 21).toStringAsFixed(1)} pohon selama 1 tahun.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VehicleEmissionCard extends StatelessWidget {
  final VehicleEmissionItemEntity vehicle;
  const _VehicleEmissionCard({required this.vehicle});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: _borderColor()),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                  color: colorSuccess.withAlpha(18), shape: BoxShape.circle),
              child: const Icon(Icons.directions_car_filled_rounded,
                  color: colorSuccess, size: 18),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                vehicle.fuelType != null
                    ? '${vehicle.vehicleName} (${vehicle.fuelType})'
                    : vehicle.vehicleName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _body(15, weight: FontWeight.w700),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: colorSuccess.withAlpha(18),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('${vehicle.percentage.toStringAsFixed(0)}%',
                  style: const TextStyle(
                      color: colorSuccess,
                      fontSize: 13,
                      fontWeight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
                child: _MiniStat(
                    label: 'Total Jarak',
                    value: '${vehicle.distanceKm.toStringAsFixed(1)} km')),
            Expanded(
                child: _MiniStat(
                    label: 'Total Perjalanan',
                    value: '${vehicle.trips} perjalanan')),
            Expanded(
                child: _MiniStat(
                    label: 'Total Emisi CO₂e',
                    value: _mass(vehicle.emissionGram))),
          ]),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _muted(12)),
          const SizedBox(height: 2),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _body(13, weight: FontWeight.w700)),
        ],
      );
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
    try {
      await VehicleStatsPdfExporter.export(
        vehicles: _filteredVehicles,
        periodLabel: widget.periodLabel,
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = _filteredVehicles;
    final totalCo2 = vehicles.fold<double>(0, (s, v) => s + v.co2Gram);
    final totalCh4 = vehicles.fold<double>(0, (s, v) => s + v.ch4Gram);
    final totalN2o = vehicles.fold<double>(0, (s, v) => s + v.n2oGram);
    final totalTrips = vehicles.fold<int>(0, (s, v) => s + v.trips);
    final totalDistance = vehicles.fold<double>(0, (s, v) => s + v.distanceKm);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(builder: (context, constraints) {
            final titleRow = Row(children: [
              const _SectionIcon(
                  icon: Icons.table_chart_rounded, color: Color(0xFF4F46E5)),
              const SizedBox(width: 9),
              Expanded(
                  child: Text('Ringkasan Statistik Perjalanan',
                      style: _sectionTitle())),
            ]);
            final searchBox = SizedBox(
              width: 240,
              height: 40,
              child: TextField(
                controller: _searchCtrl,
                onChanged: (value) => setState(() => _query = value),
                style: _body(13),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Cari rute, lokasi, atau tanggal...',
                  hintStyle: _muted(12),
                  prefixIcon: Icon(Icons.search_rounded,
                      size: 18, color: _mutedColor()),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: _borderColor()),
                  ),
                ),
              ),
            );
            final exportButton = SizedBox(
              height: 40,
              child: OutlinedButton.icon(
                onPressed:
                    (_isExporting || vehicles.isEmpty) ? null : _export,
                icon: _isExporting
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.file_download_outlined, size: 18),
                label: const Text('Export'),
              ),
            );

            if (constraints.maxWidth < 640) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  titleRow,
                  const SizedBox(height: 10),
                  searchBox,
                  const SizedBox(height: 10),
                  SizedBox(width: double.infinity, child: exportButton),
                ],
              );
            }
            return Row(children: [
              Expanded(child: titleRow),
              const SizedBox(width: 12),
              searchBox,
              const SizedBox(width: 10),
              exportButton,
            ]);
          }),
          const SizedBox(height: 14),
          if (widget.isLoading && vehicles.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (vehicles.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                  child: Text(
                      _query.trim().isEmpty
                          ? 'Belum ada data perjalanan.'
                          : 'Tidak ada kendaraan yang cocok dengan pencarian.',
                      style: _muted(15))),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowHeight: 40,
                dataRowMinHeight: 44,
                dataRowMaxHeight: 44,
                columns: const [
                  DataColumn(label: Text('No')),
                  DataColumn(label: Text('Kendaraan')),
                  DataColumn(label: Text('Total Perjalanan')),
                  DataColumn(label: Text('Total Jarak (km)')),
                  DataColumn(label: Text('Kecepatan Rata-rata (km/jam)')),
                  DataColumn(label: Text('CO₂ (g)')),
                  DataColumn(label: Text('CH₄ (g)')),
                  DataColumn(label: Text('N₂O (g)')),
                ],
                rows: [
                  for (var i = 0; i < vehicles.length; i++)
                    DataRow(cells: [
                      DataCell(Text('${i + 1}', style: _body(13))),
                      DataCell(Text(vehicles[i].vehicleName, style: _body(13))),
                      DataCell(Text('${vehicles[i].trips}', style: _body(13))),
                      DataCell(Text(vehicles[i].distanceKm.toStringAsFixed(1),
                          style: _body(13))),
                      DataCell(Text(vehicles[i].avgSpeedKmh.toStringAsFixed(1),
                          style: _body(13))),
                      DataCell(Text(vehicles[i].co2Gram.toStringAsFixed(1),
                          style: _body(13))),
                      DataCell(Text(vehicles[i].ch4Gram.toStringAsFixed(1),
                          style: _body(13))),
                      DataCell(Text(vehicles[i].n2oGram.toStringAsFixed(1),
                          style: _body(13))),
                    ]),
                  DataRow(cells: [
                    const DataCell(SizedBox()),
                    DataCell(Text('Total',
                        style: _body(13, weight: FontWeight.w800))),
                    DataCell(Text('$totalTrips',
                        style: _body(13, weight: FontWeight.w800))),
                    DataCell(Text(totalDistance.toStringAsFixed(1),
                        style: _body(13, weight: FontWeight.w800))),
                    DataCell(Text(
                        (vehicles.isEmpty
                                ? 0.0
                                : vehicles
                                        .map((v) => v.avgSpeedKmh)
                                        .reduce((a, b) => a + b) /
                                    vehicles.length)
                            .toStringAsFixed(1),
                        style: _body(13, weight: FontWeight.w800))),
                    DataCell(Text(totalCo2.toStringAsFixed(1),
                        style: _body(13, weight: FontWeight.w800))),
                    DataCell(Text(totalCh4.toStringAsFixed(1),
                        style: _body(13, weight: FontWeight.w800))),
                    DataCell(Text(totalN2o.toStringAsFixed(1),
                        style: _body(13, weight: FontWeight.w800))),
                  ]),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _SectionIcon({required this.icon, required this.color});
  @override
  Widget build(BuildContext context) => Container(
      width: 34,
      height: 34,
      decoration:
          BoxDecoration(color: color.withAlpha(18), shape: BoxShape.circle),
      child: Icon(icon, color: color, size: 18));
}

String _mass(double grams) => grams >= 1000
    ? '${(grams / 1000).toStringAsFixed(2)} kg'
    : '${grams.toStringAsFixed(1)} g';

BoxDecoration _card({double radius = 14}) => BoxDecoration(
    color: DashboardColors.cardBackground,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: DashboardColors.border),
    boxShadow: ThemeCubit.isDarkActive
        ? null
        : const [
            BoxShadow(
                color: Color(0x0A0F172A), blurRadius: 18, offset: Offset(0, 5))
          ]);
Color _textColor() => DashboardColors.textPrimary;
Color _mutedColor() => DashboardColors.textSecondary;
Color _borderColor() => DashboardColors.border;
TextStyle _sectionTitle() =>
    TextStyle(color: _textColor(), fontSize: 16, fontWeight: FontWeight.w800);
TextStyle _muted(double s) => TextStyle(color: _mutedColor(), fontSize: s);
TextStyle _body(double s, {FontWeight weight = FontWeight.w500}) =>
    TextStyle(color: _textColor(), fontSize: s, fontWeight: weight);
