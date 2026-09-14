import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_event.dart';

import '../../../../../imports.dart';
import '../../domain/entities/history_recap_entity.dart';
import '../bloc/history_bloc.dart';
import '../bloc/history_state.dart';
import 'stacked_vehicle_bar_chart.dart';

/// Section "Statistik Perjalanan" di tab Riwayat - jarak, kecepatan
/// rata-rata, emisi (CO2/CH4/N2O), dan efisiensi kendaraan, dinavigasi
/// lewat tab pill (Ringkasan/Jarak/Kecepatan/Emisi). Semua chart tetap
/// digambar dengan [StackedVehicleBarChart] (stacked per kendaraan).
class TravelStatsSection extends StatefulWidget {
  /// Sembunyikan tab pill+dropdown periode+tombol rentang tanggal bawaan
  /// widget ini - dipakai layar Statistik desktop yang sudah punya filter
  /// sendiri di level halaman (lihat DesktopStatisticsDashboard), supaya
  /// tidak ada dua set kontrol filter yang tumpang tindih. Default true
  /// (tidak berubah) untuk pemakaian lain (mis. tab Riwayat mobile).
  final bool showOwnFilters;

  /// Kalau [showOwnFilters] false, nilai-nilai ini (dikendalikan pemanggil)
  /// dipakai untuk fetch trend alih-alih state internal widget.
  final String? externalPeriod;
  final String? externalVehicleId;
  final DateTime? externalStartDate;
  final DateTime? externalEndDate;

  const TravelStatsSection({
    super.key,
    this.showOwnFilters = true,
    this.externalPeriod,
    this.externalVehicleId,
    this.externalStartDate,
    this.externalEndDate,
  });

  @override
  State<TravelStatsSection> createState() => _TravelStatsSectionState();
}

enum _StatTab { ringkasan, jarak, kecepatan, emisi }

class _TravelStatsSectionState extends State<TravelStatsSection> {
  static const _periodValues = ['weekly', 'monthly', 'yearly'];

  /// Nilai identifier periode tetap Bahasa Inggris - lihat penjelasan yang
  /// sama di DesktopStatisticsDashboard.periodLabel.
  String _periodLabel(AppLocalizations l10n, String value) => switch (value) {
        'weekly' => l10n.statisticsPeriodWeekly,
        'monthly' => l10n.statisticsPeriodMonthly,
        'yearly' => l10n.statisticsPeriodYearly,
        _ => value,
      };

  String _selectedPeriod = 'weekly';
  _StatTab _selectedTab = _StatTab.ringkasan;

  // Hanya diisi kalau pengguna secara eksplisit memilih rentang lewat date
  // picker - selama masih null, filterTrend dikirim tanpa startDate/endDate
  // supaya backend memakai rentang default sesuai periode (mis. 4 minggu
  // dari bulan berjalan), sama seperti pola di TrendChartFilterSection.
  DateTime? _customStartDate;
  DateTime? _customEndDate;

  @override
  void initState() {
    super.initState();
    if (!widget.showOwnFilters) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _dispatchFilterTrend());
    }
  }

  @override
  void didUpdateWidget(covariant TravelStatsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showOwnFilters) return;
    final changed = oldWidget.externalPeriod != widget.externalPeriod ||
        oldWidget.externalVehicleId != widget.externalVehicleId ||
        oldWidget.externalStartDate != widget.externalStartDate ||
        oldWidget.externalEndDate != widget.externalEndDate;
    if (changed) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _dispatchFilterTrend());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);

    return BlocBuilder<HistoryBloc, HistoryState>(
      builder: (context, state) {
        final vehicleNames = (state.trends?.co2.first.breakdown ?? [])
            .map((e) => '${e.vehicleName} (${e.fuelType})')
            .toList();
        final periodLabels =
            (state.trends?.co2 ?? []).map((e) => e.label).toList();

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF14162A) : Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B14B7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(Icons.bar_chart,
                        color: Colors.white, size: 16),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.statisticsTravelStatsTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: textColor),
                    ),
                  ),
                  if (widget.showOwnFilters) ...[
                    const SizedBox(width: 8),
                    _buildDateRangeButton(l10n),
                    const SizedBox(width: 8),
                    _buildPeriodDropdown(l10n),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              _buildTabPills(l10n),
              const SizedBox(height: 20),
              // Legend warna kendaraan - satu legend berlaku untuk semua
              // chart di bawahnya, karena urutan & warna kendaraan per
              // chart selalu sama (mengikuti urutan breakdown dari
              // backend). Ditaruh di sini (atas, sebelum chart pertama)
              // biar arti warnanya jelas sebelum lihat grafiknya.
              if (vehicleNames.isNotEmpty) ...[
                _buildLegend(vehicleNames),
                const SizedBox(height: 20),
              ],
              if (_selectedTab == _StatTab.ringkasan ||
                  _selectedTab == _StatTab.jarak) ...[
                _buildChartGroupTitle(l10n.statisticsChartDistanceKm),
                const SizedBox(height: 12),
                StackedVehicleBarChart(
                  chartId: 'travel_distance',
                  vehicleNames: vehicleNames,
                  unit: 'km',
                  label: periodLabels,
                  weeksData: [
                    ...(state.trends?.distance ?? []).map(
                      (e) => _getTrendValue(data: e),
                    )
                  ],
                ),
                const SizedBox(height: 24),
              ],
              if (_selectedTab == _StatTab.ringkasan ||
                  _selectedTab == _StatTab.kecepatan) ...[
                _buildChartGroupTitle(l10n.statisticsChartAvgSpeed),
                const SizedBox(height: 12),
                StackedVehicleBarChart(
                  chartId: 'travel_speed',
                  vehicleNames: vehicleNames,
                  unit: l10n.overviewSpeedUnit,
                  label: periodLabels,
                  weeksData: [
                    ...(state.trends?.avgSpeed ?? []).map(
                      (e) => _getTrendValue(data: e),
                    )
                  ],
                ),
                const SizedBox(height: 24),
              ],
              if (_selectedTab == _StatTab.ringkasan ||
                  _selectedTab == _StatTab.emisi) ...[
                _buildChartGroupTitle(l10n.adminMetricCo2),
                const SizedBox(height: 12),
                StackedVehicleBarChart(
                  chartId: 'travel_co2',
                  vehicleNames: vehicleNames,
                  label: periodLabels,
                  weeksData: [
                    ...(state.trends?.co2 ?? []).map(
                      (e) => _getTrendValue(data: e),
                    )
                  ],
                ),
                const SizedBox(height: 24),
                _buildChartGroupTitle(l10n.adminMetricCh4),
                const SizedBox(height: 12),
                StackedVehicleBarChart(
                  chartId: 'travel_ch4',
                  vehicleNames: vehicleNames,
                  label: periodLabels,
                  weeksData: [
                    ...(state.trends?.ch4 ?? []).map(
                      (e) => _getTrendValue(data: e),
                    )
                  ],
                ),
                const SizedBox(height: 24),
                _buildChartGroupTitle(l10n.adminMetricN2o),
                const SizedBox(height: 12),
                StackedVehicleBarChart(
                  chartId: 'travel_n2o',
                  vehicleNames: vehicleNames,
                  label: periodLabels,
                  weeksData: [
                    ...(state.trends?.n2o ?? []).map(
                      (e) => _getTrendValue(data: e),
                    )
                  ],
                ),
                const SizedBox(height: 24),
              ],
              if (_selectedTab == _StatTab.ringkasan) ...[
                // Efisiensi Kendaraan (skor 1-5) - stacked per kendaraan.
                // Skor dihitung backend dari g CO2e/km, diadaptasi dari
                // band label CO2 UE/UK VCA (Directive 1999/94/EC): band A
                // (<100 g/km) = skor 5 (paling efisien) s.d. band G
                // (>225 g/km) = skor 1. Skor 0 berarti belum ada data
                // jarak di periode tsb, bukan efisiensi buruk. Versi
                // ringkasnya (rata-rata) ada di tile "Skor Eco Rata-rata"
                // - lihat EcoSpeedStatTiles di atas VehicleListSection.
                _buildChartGroupTitle(l10n.statisticsChartEfficiency),
                const SizedBox(height: 12),
                StackedVehicleBarChart(
                  chartId: 'travel_efficiency_score',
                  vehicleNames: vehicleNames,
                  unit: '',
                  label: periodLabels,
                  weeksData: [
                    ...(state.trends?.efficiencyScore ?? []).map(
                      (e) => _getTrendValue(data: e),
                    )
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  List<double> _getTrendValue({required TrendItemEntity data}) {
    final values = <double>[];

    for (var element in data.breakdown) {
      values.add(element.value);
    }

    values.add(data.total);

    return values;
  }

  Widget _buildPeriodDropdown(AppLocalizations l10n) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1D33) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(6),
        border:
            Border.all(color: isDark ? Colors.white24 : Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedPeriod,
          padding: EdgeInsets.zero,
          isDense: true,
          dropdownColor: isDark ? const Color(0xFF14162A) : null,
          style: TextStyle(fontSize: 14, color: textColor),
          items: _periodValues
              .map(
                (value) => DropdownMenuItem<String>(
                    value: value, child: Text(_periodLabel(l10n, value))),
              )
              .toList(),
          onChanged: (value) {
            if (value == null) return;

            setState(() => _selectedPeriod = value);
            _dispatchFilterTrend();
          },
        ),
      ),
    );
  }

  /// Tombol filter kalender custom (dari-sampai), pola & gaya sama seperti
  /// [TrendChartFilterSection] di layar riwayat per-kendaraan - dipasang di
  /// sini juga supaya "Statistik Perjalanan" di tab Riwayat utama bisa
  /// dibatasi ke rentang tanggal tertentu, bukan cuma preset
  /// mingguan/bulanan/tahunan yang selalu berpatokan ke hari ini.
  Widget _buildDateRangeButton(AppLocalizations l10n) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final hasCustomRange = _customStartDate != null && _customEndDate != null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1D33) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(6),
        border:
            Border.all(color: isDark ? Colors.white24 : Colors.grey.shade300),
      ),
      child: InkWell(
        onTap: _pickDateRange,
        borderRadius: BorderRadius.circular(6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.date_range_outlined, size: 14, color: textColor),
            const SizedBox(width: 6),
            Text(
              hasCustomRange
                  ? '${UtilsDate.formatFromDate(date: _customStartDate!, pattern: 'dd/MM/yy')} - '
                      '${UtilsDate.formatFromDate(date: _customEndDate!, pattern: 'dd/MM/yy')}'
                  : l10n.adminAllDates,
              style: TextStyle(fontSize: 14, color: textColor),
            ),
            if (hasCustomRange) ...[
              const SizedBox(width: 4),
              GestureDetector(
                onTap: _clearDateRange,
                child: Icon(Icons.close, size: 14, color: textColor),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final dates = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      initialDateRange: _customStartDate != null && _customEndDate != null
          ? DateTimeRange(start: _customStartDate!, end: _customEndDate!)
          : null,
    );
    if (dates == null) return;

    setState(() {
      _customStartDate = dates.start;
      _customEndDate = dates.end;
    });
    _dispatchFilterTrend();
  }

  void _clearDateRange() {
    setState(() {
      _customStartDate = null;
      _customEndDate = null;
    });
    _dispatchFilterTrend();
  }

  void _dispatchFilterTrend() {
    if (!mounted) return;
    final period = widget.showOwnFilters
        ? _selectedPeriod
        : (widget.externalPeriod ?? _selectedPeriod);
    final vehicleId =
        widget.showOwnFilters ? 'all' : (widget.externalVehicleId ?? 'all');
    final startDate =
        widget.showOwnFilters ? _customStartDate : widget.externalStartDate;
    final endDate =
        widget.showOwnFilters ? _customEndDate : widget.externalEndDate;

    context.read<HistoryBloc>().add(
          HistoryEvent.filterTrend(
            period: period,
            vehicleId: vehicleId,
            startDate: startDate != null
                ? UtilsDate.formatFromDate(
                    date: startDate, pattern: 'yyyy-MM-dd')
                : null,
            endDate: endDate != null
                ? UtilsDate.formatFromDate(date: endDate, pattern: 'yyyy-MM-dd')
                : null,
          ),
        );
  }

  Widget _buildTabPills(AppLocalizations l10n) {
    final isDark = ThemeCubit.isDarkActive;
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade600;

    final tabs = {
      _StatTab.ringkasan: l10n.statisticsTabSummary,
      _StatTab.jarak: l10n.statisticsTabDistance,
      _StatTab.kecepatan: l10n.statisticsTabSpeed,
      _StatTab.emisi: l10n.statisticsTabEmission,
    };

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1D33) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: tabs.entries.map((entry) {
          final isSelected = _selectedTab == entry.key;

          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTab = entry.key),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF3B14B7) : null,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  entry.value,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : greyColor,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  /// Legend warna -> kendaraan, size besar biar jelas dibaca (bukan versi
  /// mini 8px yang sebelumnya dipakai).
  Widget _buildLegend(List<String> vehicleNames) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);

    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: List.generate(vehicleNames.length, (index) {
        final color = index < StackedVehicleBarChart.defaultPalette.length
            ? StackedVehicleBarChart.defaultPalette[index]
            : Colors.grey;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              vehicleNames[index],
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildChartGroupTitle(String title) {
    return Text(
      title,
      style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: ThemeCubit.isDarkActive
              ? const Color(0xFF7C9BFF)
              : const Color(0xFF0A369D)),
    );
  }
}
