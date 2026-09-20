import '../../../../../imports.dart';
import '../../../../trip_detail/presentation/trip_detail_dialog.dart';
import '../../domain/entities/history_recap_entity.dart';
import '../../domain/entities/trip_history_entity.dart';
import '../../domain/usecases/get_trip_list_usecase.dart';
import '../trip_history_export.dart';

/// Pencarian/filter/daftar riwayat perjalanan bergaya kartu - versi mobile
/// dari isi [DesktopHistoryDashboard] (search box, filter tanggal/kendaraan/
/// urutan, ringkasan totals, daftar trip berpaginasi). Dipakai langsung
/// sebagai isi tab Riwayat di HP supaya kontennya SAMA dengan desktop (bukan
/// dashboard statistik terpisah seperti sebelumnya) - cuma tata letaknya
/// yang disesuaikan (kartu bertumpuk, bukan tabel/panel berdampingan) karena
/// lebar HP tidak cukup untuk itu.
///
/// Tap satu trip membuka [TripDetailDialog] yang sama seperti di desktop,
/// alih-alih panel detail di samping (tidak muat di layar sempit).
class TripHistoryExplorer extends StatefulWidget {
  final List<VehicleRecapEntity> vehicles;

  const TripHistoryExplorer({super.key, required this.vehicles});

  @override
  State<TripHistoryExplorer> createState() => TripHistoryExplorerState();
}

class TripHistoryExplorerState extends State<TripHistoryExplorer> {
  // Disamakan dengan DesktopHistoryDashboard._perPage supaya jumlah item per
  // halaman konsisten antara mobile & desktop.
  static const _perPage = 5;

  String _query = '';
  int? _vehicleId;
  DateTimeRange? _dateRange;
  bool _newestFirst = true;
  int _page = 1;

  TripHistoryPageEntity _pageData = TripHistoryPageEntity.empty;
  bool _isLoading = true;
  bool _isExporting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void didUpdateWidget(covariant TripHistoryExplorer oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Daftar kendaraan bisa berubah (mis. baru ditambahkan) tanpa widget ini
    // di-recreate - filter kendaraan yang sedang aktif harus tetap valid.
    if (_vehicleId != null && !widget.vehicles.any((v) => v.id == _vehicleId)) {
      _vehicleId = null;
    }
  }

  Future<void> _fetch() async {
    setState(() => _isLoading = true);
    final result = await sl<GetTripListUseCase>().call(GetTripListParams(
      page: _page,
      perPage: _perPage,
      sort: _newestFirst ? 'desc' : 'asc',
      vehicleId: _vehicleId?.toString(),
      startDate: _dateRange != null
          ? DateFormat('yyyy-MM-dd').format(_dateRange!.start)
          : null,
      endDate: _dateRange != null
          ? DateFormat('yyyy-MM-dd').format(_dateRange!.end)
          : null,
      query: _query.trim().isEmpty ? null : _query.trim(),
    ));
    if (!mounted) return;
    result.fold(
      (failure) => setState(() {
        _isLoading = false;
        _errorMessage = failure.message;
      }),
      (page) => setState(() {
        _isLoading = false;
        _errorMessage = null;
        _pageData = page;
      }),
    );
  }

  void _applyFilters({
    int? vehicleId,
    bool vehicleChanged = false,
    DateTimeRange? dateRange,
    bool dateChanged = false,
    String? query,
  }) {
    setState(() {
      if (vehicleChanged) _vehicleId = vehicleId;
      if (dateChanged) _dateRange = dateRange;
      if (query != null) _query = query;
      _page = 1;
    });
    _fetch();
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 3),
      lastDate: now,
      initialDateRange: _dateRange,
    );
    if (picked != null) _applyFilters(dateRange: picked, dateChanged: true);
  }

  Future<void> _export() async {
    setState(() => _isExporting = true);
    final vehicleLabel = _vehicleId == null
        ? null
        : widget.vehicles
            .where((v) => v.id == _vehicleId)
            .firstOrNull
            ?.vehicleName;
    await TripHistoryExport.run(
      context,
      newestFirst: _newestFirst,
      vehicleId: _vehicleId,
      vehicleLabel: vehicleLabel,
      dateRange: _dateRange,
      query: _query,
    );
    if (mounted) setState(() => _isExporting = false);
  }

  /// Dipanggil dari luar (mis. RefreshIndicator tab Riwayat) supaya daftar
  /// ikut segar tanpa widget ini perlu tahu soal HistoryBloc induknya.
  Future<void> refresh() => _fetch();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Wrap (bukan geser horizontal): semua chip, termasuk Export PDF, selalu
        // terlihat dan turun ke baris berikutnya di layar sempit.
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _FilterChip(
              icon: Icons.calendar_today_outlined,
              label: _dateRange == null
                  ? l10n.historyAllPeriods
                  : '${DateFormat('d MMM').format(_dateRange!.start)} - '
                      '${DateFormat('d MMM yyyy').format(_dateRange!.end)}',
              onTap: _pickDateRange,
            ),
            _VehicleFilterChip(
              vehicleId: _vehicleId,
              vehicles: widget.vehicles,
              onChanged: (id) =>
                  _applyFilters(vehicleId: id, vehicleChanged: true),
            ),
            _FilterChip(
              icon: _newestFirst
                  ? Icons.arrow_downward_rounded
                  : Icons.arrow_upward_rounded,
              label: _newestFirst
                  ? l10n.historySortNewest
                  : l10n.historySortOldest,
              onTap: () {
                setState(() {
                  _newestFirst = !_newestFirst;
                  _page = 1;
                });
                _fetch();
              },
            ),
            _FilterChip(
              icon: Icons.download_rounded,
              label: l10n.historyExportPdf,
              onTap: _isExporting || _pageData.total == 0 ? null : _export,
            ),
          ],
        ),
        const SizedBox(height: 14),
        _TotalsRow(l10n: l10n, totals: _pageData.totals),
        const SizedBox(height: 14),
        if (_isLoading && _pageData.items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(_errorMessage!, style: styleTextGrey()),
          )
        else if (_pageData.items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child:
                Text(l10n.historyNoMatchingTripsShort, style: styleTextGrey()),
          )
        else
          for (final trip in _pageData.items) _TripTile(l10n: l10n, trip: trip),
        const SizedBox(height: 12),
        if (_pageData.lastPage > 1)
          Center(
            child: _Pager(
              l10n: l10n,
              page: _pageData.currentPage,
              lastPage: _pageData.lastPage,
              onPrev: _pageData.currentPage > 1
                  ? () {
                      setState(() => _page = _pageData.currentPage - 1);
                      _fetch();
                    }
                  : null,
              onNext: _pageData.currentPage < _pageData.lastPage
                  ? () {
                      setState(() => _page = _pageData.currentPage + 1);
                      _fetch();
                    }
                  : null,
            ),
          ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final IconData icon;
  final String label;

  /// `null` kalau chip ini cuma dipakai sebagai TAMPILAN di dalam widget
  /// lain yang sudah punya penangan tap sendiri (mis. `PopupMenuButton.
  /// child` - lihat [_VehicleFilterChip]). Dulu selalu dibungkus `InkWell`
  /// sendiri (onTap no-op) di kasus itu, dan dua `InkWell` bertumpuk di
  /// posisi yang sama membuat `PopupMenuButton` KEHILANGAN gesture tap-nya
  /// ke `InkWell` dalam yang tidak melakukan apa-apa - menu jadi tidak
  /// pernah terbuka di HP (dropdown kendaraan terlihat diam saja).
  final VoidCallback? onTap;

  const _FilterChip({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14162A) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: isDark ? Colors.white12 : Colors.grey.shade300),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: kPrimaryColor),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );

    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: content,
    );
  }
}

class _VehicleFilterChip extends StatelessWidget {
  final int? vehicleId;
  final List<VehicleRecapEntity> vehicles;
  final ValueChanged<int?> onChanged;

  const _VehicleFilterChip({
    required this.vehicleId,
    required this.vehicles,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = vehicleId == null
        ? l10n.adminAllVehicles
        : vehicles
            .firstWhere((v) => v.id == vehicleId, orElse: () => vehicles.first)
            .vehicleName;

    return PopupMenuButton<int?>(
      onSelected: onChanged,
      itemBuilder: (context) => [
        PopupMenuItem<int?>(value: null, child: Text(l10n.adminAllVehicles)),
        ...vehicles.map(
          (vehicle) => PopupMenuItem<int?>(
            value: vehicle.id,
            child: Text(vehicle.vehicleName),
          ),
        ),
      ],
      child: _FilterChip(
        icon: Icons.directions_car_filled_rounded,
        label: label,
      ),
    );
  }
}

class _TotalsRow extends StatelessWidget {
  final AppLocalizations l10n;
  final TripHistoryTotalsEntity totals;

  const _TotalsRow({required this.l10n, required this.totals});

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);

    Widget stat(String label, String value) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: textColor)),
              Text(label, style: styleTextGrey(fontSize: 12)),
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14162A) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: isDark ? Colors.white12 : Colors.grey.shade200),
      ),
      child: Row(
        children: [
          stat(l10n.historyStatTrips, '${totals.trips}'),
          stat(l10n.adminMetricDistanceLabel,
              '${totals.distanceKm.toStringAsFixed(1)} km'),
          stat(l10n.measurementDurationLabel,
              '${totals.durationMinutes} ${l10n.overviewMinuteUnit}'),
          stat(l10n.overviewTableEmission,
              '${(totals.emissionGram / 1000).toStringAsFixed(1)} kg'),
        ],
      ),
    );
  }
}

class _TripTile extends StatelessWidget {
  final AppLocalizations l10n;
  final TripHistoryItemEntity trip;

  const _TripTile({required this.l10n, required this.trip});

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final cardColor = isDark ? const Color(0xFF14162A) : Colors.white;
    final borderColor = isDark ? Colors.white12 : Colors.grey.shade200;
    final dateLabel = trip.startTime != null
        ? DateFormat('d MMM yyyy, HH:mm').format(trip.startTime!.toLocal())
        : '-';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => TripDetailDialog.show(context, tripId: trip.id),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      '${trip.startLocationName ?? '-'} → ${trip.endLocationName ?? '-'}',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: textColor),
                    ),
                  ),
                  const Icon(Icons.visibility_outlined,
                      size: 16, color: kPrimaryColor),
                ],
              ),
              const SizedBox(height: 4),
              Text(dateLabel, style: styleTextGrey(fontSize: 12)),
              if (trip.vehicleName != null) ...[
                const SizedBox(height: 2),
                Text(trip.vehicleName!, style: styleTextGrey(fontSize: 12)),
              ],
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                      '${trip.distanceKm.toStringAsFixed(1)} km  •  '
                      '${trip.durationMinutes} ${l10n.historyMinutesWord}',
                      style: styleTextGrey(fontSize: 13)),
                  const Spacer(),
                  Text('CO2 ${trip.co2Gram.toStringAsFixed(1)}g',
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colorSuccess)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pager extends StatelessWidget {
  final AppLocalizations l10n;
  final int page;
  final int lastPage;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  const _Pager({
    required this.l10n,
    required this.page,
    required this.lastPage,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: onPrev,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Text(l10n.adminPageOf(page, lastPage),
            style: styleTextGrey(fontSize: 14)),
        IconButton(
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}
