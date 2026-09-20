import 'package:url_launcher/url_launcher.dart';
import 'package:smart_emission_tracker/core/widgets/app_header_bar.dart';
import 'package:smart_emission_tracker/core/utils/pagination_items.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/features/eco_tips/presentation/widgets/eco_tip_carousel.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/trip_history_entity.dart';
import 'package:smart_emission_tracker/features/home/history/domain/usecases/get_trip_list_usecase.dart';
import 'package:smart_emission_tracker/features/trip_detail/presentation/cubit/trip_detail_cubit.dart';
import 'package:smart_emission_tracker/features/trip_detail/presentation/cubit/trip_detail_state.dart';
import 'package:smart_emission_tracker/features/trip_detail/presentation/widgets/route_preview_map.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../../../trip_detail/presentation/trip_detail_dialog.dart';
import '../trip_history_export.dart';

/// Riwayat desktop. Daftar perjalanan, paginasi, filter tanggal/kendaraan,
/// pencarian, dan urutan SEMUANYA menyaring lewat [GetTripListUseCase] di
/// server (bukan cuma menyaring 5 baris client-side seperti sebelumnya) -
/// supaya paginasi benar-benar menampilkan seluruh riwayat, bukan cuma
/// halaman pertama yang terus berulang.
class DesktopHistoryDashboard extends StatefulWidget {
  final HistoryRecapEntity? recap;
  final bool isLoading;
  final Future<void> Function() onRefresh;
  final VoidCallback onProfileTap;
  final VoidCallback onVehiclesTap;

  const DesktopHistoryDashboard({
    super.key,
    required this.recap,
    required this.isLoading,
    required this.onRefresh,
    required this.onProfileTap,
    required this.onVehiclesTap,
  });

  @override
  State<DesktopHistoryDashboard> createState() =>
      _DesktopHistoryDashboardState();
}

class _DesktopHistoryDashboardState extends State<DesktopHistoryDashboard> {
  static const _perPage = 5;

  String _query = '';
  int? _vehicleId;
  DateTimeRange? _dateRange;
  bool _newestFirst = true;
  int _page = 1;
  int? _selectedId;

  TripHistoryPageEntity _pageData = TripHistoryPageEntity.empty;
  bool _isLoadingTrips = true;
  bool _isExporting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _isLoadingTrips = true);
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
        _isLoadingTrips = false;
        _errorMessage = failure.message;
      }),
      (page) => setState(() {
        _isLoadingTrips = false;
        _errorMessage = null;
        _pageData = page;
        if (page.items.isEmpty) {
          _selectedId = null;
        } else if (_selectedId == null ||
            !page.items.any((t) => t.id == _selectedId)) {
          _selectedId = page.items.first.id;
        }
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
    if (picked != null) {
      _applyFilters(dateRange: picked, dateChanged: true);
    }
  }

  Future<void> _export() async {
    setState(() => _isExporting = true);
    final vehicles = widget.recap?.vehicles ?? const <VehicleRecapEntity>[];
    final vehicleLabel = _vehicleId == null
        ? null
        : vehicles.where((v) => v.id == _vehicleId).firstOrNull?.vehicleName;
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

  TripHistoryItemEntity? get _selectedTrip {
    final items = _pageData.items;
    if (items.isEmpty) return null;
    return items.firstWhere((t) => t.id == _selectedId,
        orElse: () => items.first);
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedTrip;
    return ColoredBox(
      color: DashboardColors.background,
      child: RefreshIndicator(
        onRefresh: () async {
          await widget.onRefresh();
          await _fetch();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppHeaderBar(
                title: AppLocalizations.of(context)!.historyTitle,
                subtitle: AppLocalizations.of(context)!.historySubtitle,
                totalTrips: widget.recap?.weeklyStats?.totalTrips.value.toInt(),
                vehicleCount: widget.recap?.vehicles.length,
                onProfileTap: widget.onProfileTap,
                onHistoryTap: () {},
                onVehiclesTap: widget.onVehiclesTap,
              ),
              const SizedBox(height: 22),
              _FilterRow(
                dateRange: _dateRange,
                onPickDateRange: _pickDateRange,
                vehicleId: _vehicleId,
                vehicles: widget.recap?.vehicles ?? const [],
                onVehicleChanged: (id) =>
                    _applyFilters(vehicleId: id, vehicleChanged: true),
                onSearchChanged: (value) => _applyFilters(query: value),
              ),
              const SizedBox(height: 18),
              _HistoryMetrics(totals: _pageData.totals),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final showDetail = constraints.maxWidth >= 1080;
                  final list = _TripList(
                    page: _pageData,
                    isLoading: _isLoadingTrips,
                    errorMessage: _errorMessage,
                    selectedId: selected?.id,
                    newestFirst: _newestFirst,
                    isExporting: _isExporting,
                    onExport: _export,
                    onSortChanged: () {
                      setState(() => _newestFirst = !_newestFirst);
                      _fetch();
                    },
                    onPageChanged: (value) {
                      setState(() => _page = value);
                      _fetch();
                    },
                    onSelected: (trip) => setState(() => _selectedId = trip.id),
                  );
                  if (!showDetail) {
                    return Column(
                      children: [
                        list,
                        const SizedBox(height: 18),
                        _TripDetail(trip: selected),
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: list),
                      const SizedBox(width: 18),
                      Expanded(flex: 2, child: _TripDetail(trip: selected)),
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),
              _RecentTripsTable(trips: _pageData.items),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  final String hint;
  final ValueChanged<String>? onChanged;
  const _SearchBox({required this.hint, this.onChanged});
  @override
  Widget build(BuildContext context) => Container(
        width: 285,
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: _card(radius: 11),
        child: Row(children: [
          Icon(Icons.search_rounded, color: _mutedColor(), size: 20),
          const SizedBox(width: 9),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              style: _muted(15),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: _muted(15),
              ),
            ),
          ),
        ]),
      );
}

class _FilterRow extends StatelessWidget {
  final DateTimeRange? dateRange;
  final VoidCallback onPickDateRange;
  final int? vehicleId;
  final List<VehicleRecapEntity> vehicles;
  final ValueChanged<int?> onVehicleChanged;
  final ValueChanged<String> onSearchChanged;
  const _FilterRow({
    required this.dateRange,
    required this.onPickDateRange,
    required this.vehicleId,
    required this.vehicles,
    required this.onVehicleChanged,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dateLabel = dateRange == null
        ? l10n.historyAllPeriods
        : '${DateFormat('d MMM yyyy').format(dateRange!.start)} - ${DateFormat('d MMM yyyy').format(dateRange!.end)}';

    return Row(children: [
      Expanded(
        child: _StaticFilter(
          icon: Icons.calendar_today_outlined,
          label: dateLabel,
          onTap: onPickDateRange,
        ),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: _VehicleFilter(
            vehicleId: vehicleId,
            vehicles: vehicles,
            onChanged: onVehicleChanged),
      ),
      const SizedBox(width: 14),
      // Setiap trip di riwayat cuma pernah masuk database SETELAH selesai
      // tersimpan - tidak ada status "berlangsung"/"batal" di data model
      // saat ini, jadi opsi selain "Semua Status"/"Selesai" belum berarti
      // apa-apa. Dropdown ini tetap dibuat benar-benar interaktif (bukan
      // kotak dekoratif) supaya siap dipakai begitu status lain ada nanti.
      const Expanded(child: _StatusFilter()),
      const SizedBox(width: 14),
      Expanded(
          child: _SearchBox(
              hint: l10n.historySearchRouteHint, onChanged: onSearchChanged)),
    ]);
  }
}

class _StaticFilter extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  const _StaticFilter({required this.icon, required this.label, this.onTap});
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

class _StatusFilter extends StatefulWidget {
  const _StatusFilter();
  @override
  State<_StatusFilter> createState() => _StatusFilterState();
}

class _StatusFilterState extends State<_StatusFilter> {
  String _value = 'Semua Status';

  String _label(AppLocalizations l10n, String value) => switch (value) {
        'Semua Status' => l10n.historyStatusAll,
        'Selesai' => l10n.historyStatusDone,
        _ => value,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      height: 52,
      padding: const EdgeInsets.only(left: 16, right: 8),
      decoration: _card(radius: 11),
      child: Row(children: [
        Icon(Icons.filter_alt_rounded, color: _mutedColor(), size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: _value,
              style: _body(14),
              items: ['Semua Status', 'Selesai']
                  .map((value) => DropdownMenuItem(
                      value: value,
                      child: Text(_label(l10n, value),
                          overflow: TextOverflow.ellipsis)))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _value = value);
              },
            ),
          ),
        ),
      ]),
    );
  }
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
                  DropdownMenuItem<int?>(
                      value: null,
                      child:
                          Text(AppLocalizations.of(context)!.adminAllVehicles)),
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

class _HistoryMetrics extends StatelessWidget {
  final TripHistoryTotalsEntity totals;
  const _HistoryMetrics({required this.totals});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MiniStatCardGrid(cards: [
      MiniStatCard(
          icon: Icons.alt_route_rounded,
          iconColor: const Color(0xFF4F46E5),
          label: l10n.overviewTripsLabel,
          value: '${totals.trips}',
          unit: l10n.overviewTripsUnit),
      MiniStatCard(
          icon: Icons.route_rounded,
          iconColor: const Color(0xFF64748B),
          label: l10n.overviewDistanceLabel,
          value: totals.distanceKm.toStringAsFixed(1),
          unit: 'km'),
      MiniStatCard(
          icon: Icons.timer_outlined,
          iconColor: const Color(0xFF0EA5E9),
          label: l10n.historyTotalDuration,
          value: l10n.historyDurationHoursMinutes(
              totals.durationMinutes ~/ 60, totals.durationMinutes % 60)),
      MiniStatCard(
          icon: Icons.eco_rounded,
          iconColor: colorSuccess,
          label: l10n.overviewEmissionLabel,
          value: (totals.emissionGram / 1000).toStringAsFixed(2),
          unit: 'kg'),
    ]);
  }
}

class _TripList extends StatelessWidget {
  final TripHistoryPageEntity page;
  final bool isLoading;
  final String? errorMessage;
  final int? selectedId;
  final bool newestFirst;
  final bool isExporting;
  final VoidCallback onExport;
  final VoidCallback onSortChanged;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<TripHistoryItemEntity> onSelected;
  const _TripList({
    required this.page,
    required this.isLoading,
    required this.errorMessage,
    required this.selectedId,
    required this.newestFirst,
    required this.isExporting,
    required this.onExport,
    required this.onSortChanged,
    required this.onPageChanged,
    required this.onSelected,
  });
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final start =
        page.total == 0 ? 0 : (page.currentPage - 1) * page.perPage + 1;
    final end = ((page.currentPage - 1) * page.perPage + page.items.length)
        .clamp(0, page.total);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _card(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const _SectionIcon(
              icon: Icons.history_rounded, color: Color(0xFF4F46E5)),
          const SizedBox(width: 9),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(l10n.historyListTitle, style: _sectionTitle()),
                Text(l10n.historyListSubtitle, style: _muted(13))
              ])),
          // Wrap: di kolom sempit tombol turun ke baris berikutnya, bukan
          // menyempitkan judul atau overflow.
          Flexible(
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton.icon(
                    onPressed: isExporting || page.total == 0 ? null : onExport,
                    icon: isExporting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.download_rounded, size: 17),
                    label: Text(l10n.historyExportPdf)),
                TextButton.icon(
                    onPressed: onSortChanged,
                    icon: const Icon(Icons.swap_vert_rounded, size: 17),
                    label: Text(newestFirst
                        ? l10n.historySortNewest
                        : l10n.historySortOldest)),
              ],
            ),
          ),
        ]),
        const SizedBox(height: 14),
        if (isLoading && page.items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(28),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (errorMessage != null)
          Padding(
            padding: const EdgeInsets.all(28),
            child: Center(
                child: Text(errorMessage!,
                    style: _muted(15), textAlign: TextAlign.center)),
          )
        else if (page.items.isEmpty)
          _EmptyState()
        else
          ...page.items.map((trip) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _TripRow(
                  trip: trip,
                  selected: trip.id == selectedId,
                  onTap: () => onSelected(trip)))),
        if (page.total > 0)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l10n.historyShowingRange(start, end, page.total),
              style: _muted(14),
            ),
          ),
        if (page.lastPage > 1)
          _Pager(
              page: page.currentPage - 1,
              pageCount: page.lastPage,
              onChanged: (index) => onPageChanged(index + 1)),
      ]),
    );
  }
}

class _TripRow extends StatelessWidget {
  /// Di bawah lebar ini baris disusun dua tingkat (info di atas, kendaraan dan
  /// aksi di bawah) - lebar kolom daftar ikut menyempit saat panel detail
  /// tampil berdampingan, dan susunan satu baris membuat teks meluap.
  static const double _wideMinWidth = 760;

  final TripHistoryItemEntity trip;
  final bool selected;
  final VoidCallback onTap;
  const _TripRow(
      {required this.trip, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final timeRange = trip.startTime != null && trip.endTime != null
        ? '${DateFormat('HH:mm').format(trip.startTime!)} - ${DateFormat('HH:mm').format(trip.endTime!)}'
        : null;

    final dateTile = _DateTile(
        label: trip.startTime != null
            ? DateFormat('d MMM yyyy').format(trip.startTime!)
            : '-');

    // Judul rute boleh membungkus (alamat panjang tidak lagi dipotong "...").
    final info =
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(_routeOf(l10n, trip), style: _body(14, weight: FontWeight.w700)),
      const SizedBox(height: 7),
      Wrap(spacing: 14, runSpacing: 4, children: [
        if (timeRange != null)
          _Inline(icon: Icons.access_time_rounded, text: timeRange),
        _Inline(
            icon: Icons.route_rounded,
            text: '${trip.distanceKm.toStringAsFixed(1)} km'),
        _Inline(
            icon: Icons.timer_outlined,
            text: _duration(l10n, trip.durationMinutes)),
        _Inline(
            icon: Icons.speed_rounded,
            text: '${trip.avgSpeedKmh.toStringAsFixed(0)} km/jam'),
      ]),
    ]);

    final vehicle = Wrap(spacing: 14, runSpacing: 6, children: [
      _Inline(
          icon: Icons.directions_car_filled_rounded,
          text: trip.vehicleName ?? l10n.adminVehicleLabel),
      _Inline(
          icon: Icons.eco_rounded,
          text: _mass(trip.totalEmissionGram),
          color: colorSuccess),
    ]);

    final actions = Row(mainAxisSize: MainAxisSize.min, children: [
      const _StatusPill(),
      const SizedBox(width: 5),
      IconButton(
        tooltip: l10n.historyViewDetailTooltip,
        icon: const Icon(Icons.visibility_outlined,
            color: kPrimaryColor, size: 20),
        onPressed: () => TripDetailDialog.show(context, tripId: trip.id),
      ),
      const Icon(Icons.chevron_right_rounded, color: kPrimaryColor),
    ]);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: selected
                ? kPrimaryColor.withAlpha(8)
                : DashboardColors.cardBackground,
            border: Border.all(
                color:
                    selected ? kPrimaryColor.withAlpha(130) : _borderColor()),
            borderRadius: BorderRadius.circular(11)),
        child: LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth >= _wideMinWidth) {
            return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  dateTile,
                  const SizedBox(width: 12),
                  Expanded(flex: 4, child: info),
                  Container(width: 1, height: 48, color: _borderColor()),
                  const SizedBox(width: 14),
                  Expanded(flex: 2, child: vehicle),
                  const SizedBox(width: 8),
                  actions,
                ]);
          }
          return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  dateTile,
                  const SizedBox(width: 12),
                  Expanded(child: info),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: vehicle),
                  const SizedBox(width: 8),
                  actions,
                ]),
              ]);
        }),
      ),
    );
  }
}

/// Panel "Detail Perjalanan" - ringkasan (jarak, durasi, kecepatan, waktu,
/// lokasi, emisi) diambil langsung dari [trip] (sudah tersedia dari daftar,
/// tidak perlu request lagi), sementara peta rute-nya diambil via
/// [TripDetailCubit] yang sama dipakai [TripDetailDialog] - jejak GPS ASLI,
/// bukan koordinat rekaan seperti sebelumnya.
class _TripDetail extends StatefulWidget {
  final TripHistoryItemEntity? trip;
  const _TripDetail({required this.trip});

  @override
  State<_TripDetail> createState() => _TripDetailState();
}

class _TripDetailState extends State<_TripDetail> {
  TripDetailCubit? _cubit;

  @override
  void initState() {
    super.initState();
    _syncTrip();
  }

  @override
  void didUpdateWidget(covariant _TripDetail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trip?.id != widget.trip?.id) _syncTrip();
  }

  @override
  void dispose() {
    _cubit?.close();
    super.dispose();
  }

  void _syncTrip() {
    final tripId = widget.trip?.id;
    if (tripId == null) return;
    _cubit ??= sl<TripDetailCubit>();
    _cubit!.fetchDetail(tripId);
  }

  Future<void> _openInMaps(TripDetailState state) async {
    final detail = state.detail;
    if (detail?.startLat == null ||
        detail?.startLng == null ||
        detail?.endLat == null ||
        detail?.endLng == null) {
      return;
    }
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&origin=${detail!.startLat},${detail.startLng}'
      '&destination=${detail.endLat},${detail.endLng}'
      '&travelmode=driving',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final trip = widget.trip;
    if (trip == null) {
      return Container(
          padding: const EdgeInsets.all(16),
          decoration: _card(),
          child: _EmptyState());
    }

    final cubit = _cubit;
    final timeFormat = DateFormat('HH:mm');

    return Container(
        padding: const EdgeInsets.all(16),
        decoration: _card(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const _SectionIcon(
                icon: Icons.map_rounded, color: Color(0xFF4F46E5)),
            const SizedBox(width: 9),
            Expanded(
                child: Text(l10n.historyDetailTitle, style: _sectionTitle())),
            const _StatusPill()
          ]),
          const SizedBox(height: 14),
          if (cubit != null)
            BlocProvider<TripDetailCubit>.value(
              value: cubit,
              child: BlocBuilder<TripDetailCubit, TripDetailState>(
                builder: (context, state) {
                  final detail = state.detail;
                  final hasCoords = detail != null &&
                      detail.startLat != null &&
                      detail.startLng != null &&
                      detail.endLat != null &&
                      detail.endLng != null;
                  return SizedBox(
                    height: 195,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: hasCoords
                              ? RoutePreviewMap(detail: detail)
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(11),
                                  child: Container(
                                    color: ThemeCubit.isDarkActive
                                        ? const Color(0xFF1B1D33)
                                        : Colors.grey.shade100,
                                    child: Center(
                                      child: detail == null
                                          ? const CircularProgressIndicator(
                                              strokeWidth: 2)
                                          : Text(
                                              l10n.historyRouteNotAvailable,
                                              style: _muted(14),
                                              textAlign: TextAlign.center,
                                            ),
                                    ),
                                  ),
                                ),
                        ),
                        if (state.detail?.startLat != null)
                          Positioned(
                            left: 10,
                            bottom: 10,
                            child: OutlinedButton.icon(
                              onPressed: () => _openInMaps(state),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: ThemeCubit.isDarkActive
                                    ? const Color(0xFF15172A)
                                    : Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 8),
                              ),
                              icon: const Icon(Icons.map_outlined, size: 15),
                              label: Text(l10n.historyViewInMaps,
                                  style: const TextStyle(fontSize: 13)),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 12),
          Text(_routeOf(l10n, trip),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _sectionTitle()),
          const SizedBox(height: 3),
          Text(
              trip.startTime != null
                  ? DateFormat(
                          'EEEE, d MMMM yyyy',
                          Localizations.localeOf(context).languageCode == 'en'
                              ? 'en_US'
                              : 'id_ID')
                      .format(trip.startTime!)
                  : '-',
              style: _muted(13)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
                child: _DetailMetric(
                    icon: Icons.route_rounded,
                    label: l10n.adminMetricDistanceLabel,
                    value: '${trip.distanceKm.toStringAsFixed(1)} km')),
            const SizedBox(width: 8),
            Expanded(
                child: _DetailMetric(
                    icon: Icons.timer_outlined,
                    label: l10n.measurementDurationLabel,
                    value: _duration(l10n, trip.durationMinutes))),
            const SizedBox(width: 8),
            Expanded(
                child: _DetailMetric(
                    icon: Icons.speed_rounded,
                    label: l10n.measurementAvgSpeedLabel,
                    value: '${trip.avgSpeedKmh.toStringAsFixed(0)} km/jam'))
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
                child: _InfoBox(
                    icon: Icons.directions_car_filled_rounded,
                    label: l10n.adminVehicleLabel,
                    value: [trip.vehicleName, trip.plateNumber]
                        .whereType<String>()
                        .join('\n'))),
            const SizedBox(width: 8),
            Expanded(
                child: _InfoBox(
                    icon: Icons.eco_rounded,
                    label: l10n.overviewEmissionLabel,
                    value: _mass(trip.totalEmissionGram))),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
                child: _InfoBox(
                    icon: Icons.play_circle_outline_rounded,
                    label: l10n.measurementStartTime,
                    value: trip.startTime != null
                        ? timeFormat.format(trip.startTime!)
                        : '-')),
            const SizedBox(width: 8),
            Expanded(
                child: _InfoBox(
                    icon: Icons.flag_outlined,
                    label: l10n.measurementEndTime,
                    value: trip.endTime != null
                        ? timeFormat.format(trip.endTime!)
                        : '-')),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
                child: _InfoBox(
                    icon: Icons.location_on_rounded,
                    label: l10n.overviewStartLocation,
                    labelColor: colorSuccess,
                    value: trip.startLocationName ?? '-')),
            const SizedBox(width: 8),
            Expanded(
                child: _InfoBox(
                    icon: Icons.location_on_rounded,
                    label: l10n.overviewEndLocation,
                    labelColor: colorDanger,
                    value: trip.endLocationName ?? '-'))
          ]),
          const SizedBox(height: 14),
          Text(l10n.historyGasBreakdownTitle, style: _sectionTitle()),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
                child: _GasTile(
                    label: 'CO₂', value: trip.co2Gram, color: colorSuccess)),
            const SizedBox(width: 8),
            Expanded(
                child: _GasTile(
                    label: 'CH₄',
                    value: trip.ch4Gram,
                    color: const Color(0xFF6D28D9))),
            const SizedBox(width: 8),
            Expanded(
                child: _GasTile(
                    label: 'N₂O',
                    value: trip.n2oGram,
                    color: const Color(0xFF2563EB))),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            const Icon(Icons.lightbulb_rounded, color: colorSuccess, size: 18),
            const SizedBox(width: 7),
            Text(l10n.overviewEcoTipsTitle, style: _sectionTitle()),
          ]),
          const SizedBox(height: 8),
          const EcoTipCarousel(),
        ]));
  }
}

class _GasTile extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  const _GasTile(
      {required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: color.withAlpha(10),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withAlpha(24))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: TextStyle(
                color: color, fontSize: 13, fontWeight: FontWeight.w800)),
        const SizedBox(height: 3),
        Text(_mass(value), style: _body(13, weight: FontWeight.w800)),
      ]));
}

class _DetailMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _DetailMetric(
      {required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          border: Border.all(color: _borderColor()),
          borderRadius: BorderRadius.circular(10)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: kPrimaryColor, size: 18),
        const SizedBox(height: 5),
        Text(label, style: _muted(12)),
        Text(value, style: _body(13, weight: FontWeight.w800))
      ]));
}

class _InfoBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? labelColor;
  const _InfoBox(
      {required this.icon,
      required this.label,
      required this.value,
      this.labelColor});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: kPrimaryColor.withAlpha(5),
          borderRadius: BorderRadius.circular(10)),
      child: Row(children: [
        Icon(icon, color: labelColor ?? kPrimaryColor, size: 20),
        const SizedBox(width: 8),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: TextStyle(
                  color: labelColor ?? _mutedColor(),
                  fontSize: 11,
                  fontWeight:
                      labelColor != null ? FontWeight.w700 : FontWeight.w400)),
          Text(value, style: _body(12, weight: FontWeight.w700))
        ]))
      ]));
}

class _DateTile extends StatelessWidget {
  final String label;
  const _DateTile({required this.label});
  @override
  Widget build(BuildContext context) => Container(
      width: 74,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 9),
      decoration: BoxDecoration(
          color: kPrimaryColor.withAlpha(7),
          borderRadius: BorderRadius.circular(10)),
      child: Text(label,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: _body(12, weight: FontWeight.w700)));
}

class _Inline extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;
  const _Inline({required this.icon, required this.text, this.color});
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: color ?? kPrimaryColor, size: 14),
        const SizedBox(width: 5),
        Flexible(
            child: Text(text,
                style: TextStyle(
                    color: color ?? _mutedColor(),
                    fontSize: 12,
                    fontWeight: FontWeight.w600)))
      ]);
}

class _StatusPill extends StatelessWidget {
  const _StatusPill();
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: colorSuccess.withAlpha(12),
          borderRadius: BorderRadius.circular(10)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.circle, color: colorSuccess, size: 7),
        const SizedBox(width: 4),
        Text(AppLocalizations.of(context)!.historyStatusDone,
            style: const TextStyle(
                color: colorSuccess, fontSize: 12, fontWeight: FontWeight.w700))
      ]));
}

class _Pager extends StatelessWidget {
  final int page;
  final int pageCount;
  final ValueChanged<int> onChanged;
  const _Pager(
      {required this.page, required this.pageCount, required this.onChanged});

  Widget _pageButton(int index) => FilledButton(
      onPressed: () => onChanged(index),
      style: FilledButton.styleFrom(
          minimumSize: const Size(34, 34),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          backgroundColor:
              index == page ? kPrimaryColor : DashboardColors.cardBackground,
          foregroundColor: index == page ? Colors.white : _textColor()),
      child: Text('${index + 1}'));

  @override
  Widget build(BuildContext context) {
    // Daftar ringkas (1 2 3 4 5 ... 27) supaya tidak melebar keluar kartu
    // walau halamannya puluhan; Wrap menjaga tetap muat di kolom sempit.
    final items = paginationItems(current: page + 1, total: pageCount);
    return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 6,
            children: [
              IconButton(
                  tooltip:
                      MaterialLocalizations.of(context).previousPageTooltip,
                  onPressed: page == 0 ? null : () => onChanged(page - 1),
                  icon: const Icon(Icons.chevron_left_rounded)),
              for (final item in items)
                if (item == null)
                  Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text('…', style: _muted(15)))
                else
                  _pageButton(item - 1),
              IconButton(
                  tooltip: MaterialLocalizations.of(context).nextPageTooltip,
                  onPressed:
                      page >= pageCount - 1 ? null : () => onChanged(page + 1),
                  icon: const Icon(Icons.chevron_right_rounded))
            ]));
  }
}

/// Tabel ringkas "Riwayat Perjalanan Terbaru" di bawah daftar utama -
/// menampilkan halaman yang sama yang sedang dilihat pengguna (tidak
/// melakukan request terpisah).
class _RecentTripsTable extends StatelessWidget {
  final List<TripHistoryItemEntity> trips;
  const _RecentTripsTable({required this.trips});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const _SectionIcon(
                icon: Icons.directions_car_filled_rounded,
                color: Color(0xFF4F46E5)),
            const SizedBox(width: 9),
            Expanded(
                child: Text(l10n.overviewLatestTripsTitle,
                    style: _sectionTitle())),
          ]),
          const SizedBox(height: 14),
          if (trips.isEmpty)
            _EmptyState()
          else ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: kPrimaryColor.withAlpha(8),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(children: [
                SizedBox(
                    width: 28,
                    child: Text(l10n.overviewTableNo, style: _muted(13))),
                Expanded(
                    flex: 2,
                    child: Text(l10n.overviewTableDate, style: _muted(13))),
                Expanded(
                    flex: 4,
                    child: Text(l10n.overviewTableRoute, style: _muted(13))),
                Expanded(
                    child: Text(l10n.overviewTableDistance, style: _muted(13))),
                Expanded(
                    child: Text(l10n.overviewTableDuration, style: _muted(13))),
                Expanded(
                    child:
                        Text(l10n.historyTableEmissionCo2e, style: _muted(13))),
                Expanded(
                    flex: 2,
                    child: Text(l10n.adminVehicleLabel, style: _muted(13))),
                Expanded(
                    child: Text(l10n.historyStatusDone, style: _muted(13))),
              ]),
            ),
            for (var i = 0; i < trips.length; i++)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: _borderColor())),
                ),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                          width: 28, child: Text('${i + 1}', style: _body(12))),
                      Expanded(
                          flex: 2,
                          child: Text(
                              trips[i].startTime != null
                                  ? DateFormat('d MMM yyyy')
                                      .format(trips[i].startTime!)
                                  : '-',
                              style: _body(12))),
                      Expanded(
                          flex: 4,
                          child:
                              Text(_routeOf(l10n, trips[i]), style: _body(12))),
                      Expanded(
                          child: Text(
                              '${trips[i].distanceKm.toStringAsFixed(1)} km',
                              style: _body(12))),
                      Expanded(
                          child: Text(_duration(l10n, trips[i].durationMinutes),
                              style: _body(12))),
                      Expanded(
                          child: Text(_mass(trips[i].totalEmissionGram),
                              style: _body(12))),
                      Expanded(
                          flex: 2,
                          child: Text(trips[i].vehicleName ?? '-',
                              style: _body(12))),
                      Expanded(
                          child: Text(l10n.historyStatusDone,
                              style: const TextStyle(
                                  color: colorSuccess,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700))),
                    ]),
              ),
          ],
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.all(28),
      child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.history_toggle_off_rounded, color: _mutedColor(), size: 32),
        const SizedBox(height: 8),
        Text(AppLocalizations.of(context)!.historyNoMatchingTrips,
            style: _muted(15))
      ])));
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

String _routeOf(AppLocalizations l10n, TripHistoryItemEntity trip) =>
    '${trip.startLocationName ?? l10n.historyStartLocationFallback} → '
    '${trip.endLocationName ?? l10n.historyEndLocationFallback}';
String _duration(AppLocalizations l10n, int minutes) => minutes >= 60
    ? l10n.historyDurationHoursMinutes(minutes ~/ 60, minutes % 60)
    : l10n.historyDurationMinutesOnly(minutes);
String _mass(double grams) => grams >= 1000
    ? '${(grams / 1000).toStringAsFixed(2)} kg'
    : '${grams.toStringAsFixed(2)} g';

BoxDecoration _card({double radius = 14}) => BoxDecoration(
    color: DashboardColors.cardBackground,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: _borderColor()),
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
TextStyle _muted(double size) =>
    TextStyle(color: _mutedColor(), fontSize: size);
TextStyle _body(double size, {FontWeight weight = FontWeight.w500}) =>
    TextStyle(color: _textColor(), fontSize: size, fontWeight: weight);
