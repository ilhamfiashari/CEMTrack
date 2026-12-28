import '../../../../../imports.dart';
import '../../../../trip_detail/presentation/trip_detail_dialog.dart';
import '../../domain/entities/history_recap_entity.dart';
import '../../domain/entities/trip_history_entity.dart';
import '../../domain/usecases/get_trip_list_usecase.dart';
import '../trip_history_export.dart';
import 'saved_trip_highlight.dart';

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

  final SavedTrip? savedTrip;

  const TripHistoryExplorer({
    super.key,
    required this.vehicles,
    this.savedTrip,
  });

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
  bool _failed = false;

  /// Nomor permintaan terakhir: jawaban yang lebih lama diabaikan.
  int _request = 0;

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
    final saved = widget.savedTrip;
    if (saved != null && !identical(saved, oldWidget.savedTrip)) {
      _showNewest();
    }
  }

  /// Filter yang sedang aktif bisa menyembunyikan perjalanan yang baru, jadi
  /// daftar dikembalikan ke halaman pertama urutan terbaru tanpa filter.
  void _showNewest() {
    _vehicleId = null;
    _dateRange = null;
    _query = '';
    _newestFirst = true;
    _page = 1;
    // Baris lama tidak boleh sempat ditandai sebagai yang baru.
    _pageData = TripHistoryPageEntity.empty;
    _fetch();
  }

  Future<void> _fetch() async {
    final request = ++_request;
    setState(() => _isLoading = true);
    final result = await sl<GetTripListUseCase>().call(
      GetTripListParams(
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
      ),
    );
    if (!mounted || request != _request) return;
    result.fold(
      (_) => setState(() {
        _isLoading = false;
        _failed = true;
        // Data lama milik filter/halaman sebelumnya, jangan ditampilkan.
        _pageData = TripHistoryPageEntity.empty;
      }),
      (page) => setState(() {
        _isLoading = false;
        _failed = false;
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
        // Wrap (bukan geser horizontal): semua kontrol, termasuk Ekspor PDF,
        // selalu terlihat dan turun ke baris berikutnya di layar sempit.
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppDateRangeButton(
              range: _dateRange,
              emptyLabel: l10n.historyAllPeriods,
              onPick: _pickDateRange,
              onClear: () => _applyFilters(dateRange: null, dateChanged: true),
            ),
            AppSelect<int?>(
              options: {
                null: l10n.adminAllVehicles,
                for (final vehicle in widget.vehicles)
                  vehicle.id: vehicle.vehicleName,
              },
              selected: _vehicleId,
              onChanged: (id) =>
                  _applyFilters(vehicleId: id, vehicleChanged: true),
            ),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _newestFirst = !_newestFirst;
                  _page = 1;
                });
                _fetch();
              },
              icon: const Icon(AppIcons.arrowsDownUp, size: 17),
              label: Text(
                _newestFirst ? l10n.historySortNewest : l10n.historySortOldest,
              ),
            ),
            OutlinedButton(
              onPressed: _isExporting || _pageData.total == 0 ? null : _export,
              child: Text(l10n.historyExportPdf),
            ),
          ],
        ),
        const SizedBox(height: 14),
        AppPanel(
          padding: const EdgeInsets.all(16),
          child: AppFigures(
            large: true,
            minCellWidth: 130,
            items: [
              (
                label: l10n.historyStatTrips,
                value: _failed ? '-' : '${_pageData.totals.trips}',
                color: null,
              ),
              (
                label: l10n.adminMetricDistanceLabel,
                value: _failed
                    ? '-'
                    : '${_pageData.totals.distanceKm.toStringAsFixed(1)} km',
                color: null,
              ),
              (
                label: l10n.measurementDurationLabel,
                value: _failed
                    ? '-'
                    : l10n.historyDurationHoursMinutes(
                        _pageData.totals.durationMinutes ~/ 60,
                        _pageData.totals.durationMinutes % 60,
                      ),
                color: null,
              ),
              (
                label: l10n.overviewTableEmission,
                value: _failed
                    ? '-'
                    : formatMass(_pageData.totals.emissionGram),
                color: null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          decoration: AppPanel.decoration(AppPalette.of(context)),
          clipBehavior: Clip.antiAlias,
          child: Material(
            type: MaterialType.transparency,
            child: _isLoading && _pageData.items.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : _failed
                ? AppLoadFailed(onRetry: _fetch)
                : _pageData.items.isEmpty
                ? AppMessage(text: l10n.historyNoMatchingTripsShort)
                : Column(
                    children: [
                      for (final (i, trip) in _pageData.items.indexed) ...[
                        if (i > 0) const Divider(),
                        SavedTripHighlight(
                          key: ValueKey(trip.id),
                          active:
                              _pageData.currentPage == 1 &&
                              (widget.savedTrip?.matches(
                                    trip.id,
                                    isFirst: i == 0,
                                  ) ??
                                  false),
                          child: _TripTile(l10n: l10n, trip: trip),
                        ),
                      ],
                      if (_pageData.lastPage > 1) ...[
                        const Divider(),
                        AppPager(
                          page: _pageData.currentPage,
                          lastPage: _pageData.lastPage,
                          padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
                          onChanged: (page) {
                            setState(() => _page = page);
                            _fetch();
                          },
                        ),
                      ],
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _TripTile extends StatelessWidget {
  final AppLocalizations l10n;
  final TripHistoryItemEntity trip;

  const _TripTile({required this.l10n, required this.trip});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return InkWell(
      onTap: () => TripDetailDialog.show(context, tripId: trip.id),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TripRoute(
                    from: trip.startLocationName ?? '-',
                    to: trip.endLocationName ?? '-',
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${trip.distanceKm.toStringAsFixed(1)} km',
                      style: TextStyle(
                        color: p.ink,
                        fontSize: 17,
                        height: 1.3,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.3,
                        fontFeatures: AppPalette.figures,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'CO₂ ${formatMass(trip.co2Gram)}',
                      style: TextStyle(
                        color: p.inkSoft,
                        fontSize: 12.5,
                        height: 1.4,
                        fontFeatures: AppPalette.figures,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                AppFact(
                  icon: AppIcons.calendarBlank,
                  text: trip.startTime != null
                      ? DateFormat(
                          'd MMM yyyy, HH:mm',
                        ).format(trip.startTime!.toLocal())
                      : '-',
                ),
                AppFact(
                  icon: AppIcons.timer,
                  text: '${trip.durationMinutes} ${l10n.historyMinutesWord}',
                ),
                if (trip.vehicleName case final name?)
                  AppFact(icon: vehicleIconOf(name), text: name),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
