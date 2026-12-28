import 'dart:async';

import 'package:url_launcher/url_launcher.dart';
import 'package:smart_emission_tracker/core/widgets/app_header_bar.dart';
import 'package:smart_emission_tracker/core/utils/pagination_items.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/trip_history_entity.dart';
import 'package:smart_emission_tracker/features/home/history/domain/usecases/get_trip_list_usecase.dart';
import 'package:smart_emission_tracker/features/trip_detail/presentation/cubit/trip_detail_cubit.dart';
import 'package:smart_emission_tracker/features/trip_detail/presentation/cubit/trip_detail_state.dart';
import 'package:smart_emission_tracker/features/trip_detail/presentation/widgets/route_preview_map.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../../../trip_detail/presentation/trip_detail_dialog.dart';
import '../trip_history_export.dart';
import 'saved_trip_highlight.dart';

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
  final SavedTrip? savedTrip;
  final VoidCallback? onSavedTripDismissed;

  const DesktopHistoryDashboard({
    super.key,
    required this.recap,
    required this.isLoading,
    required this.onRefresh,
    required this.onProfileTap,
    required this.onVehiclesTap,
    this.savedTrip,
    this.onSavedTripDismissed,
  });

  @override
  State<DesktopHistoryDashboard> createState() =>
      _DesktopHistoryDashboardState();
}

class _DesktopHistoryDashboardState extends State<DesktopHistoryDashboard> {
  static const _perPage = 8;

  final _searchCtrl = TextEditingController();
  Timer? _searchDelay;
  String _query = '';
  int? _vehicleId;
  DateTimeRange? _dateRange;
  bool _newestFirst = true;
  int _page = 1;
  int? _selectedId;

  TripHistoryPageEntity _pageData = TripHistoryPageEntity.empty;
  bool _isLoadingTrips = true;
  bool _isExporting = false;
  bool _failed = false;

  /// Nomor permintaan terakhir: jawaban yang lebih lama diabaikan.
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.savedTrip?.id;
    _fetch();
  }

  @override
  void didUpdateWidget(covariant DesktopHistoryDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final saved = widget.savedTrip;
    if (saved != null && !identical(saved, oldWidget.savedTrip)) {
      _showNewest(saved);
    }
  }

  /// Filter yang sedang aktif bisa menyembunyikan perjalanan yang baru, jadi
  /// daftar dikembalikan ke halaman pertama urutan terbaru tanpa filter, dan
  /// perjalanan itu yang dipilih di panel detail.
  void _showNewest(SavedTrip saved) {
    _searchDelay?.cancel();
    _searchCtrl.clear();
    _vehicleId = null;
    _dateRange = null;
    _query = '';
    _newestFirst = true;
    _page = 1;
    _selectedId = saved.id;
    _pageData = TripHistoryPageEntity.empty;
    _fetch();
  }

  @override
  void dispose() {
    _searchDelay?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Menunggu jeda mengetik, supaya tidak ada permintaan per huruf.
  void _onSearchChanged(String value) {
    _searchDelay?.cancel();
    _searchDelay = Timer(
      const Duration(milliseconds: 350),
      () => _applyFilters(query: value),
    );
  }

  Future<void> _fetch() async {
    final request = ++_request;
    setState(() => _isLoadingTrips = true);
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
        _isLoadingTrips = false;
        _failed = true;
        // Data lama milik filter/halaman sebelumnya, jangan ditampilkan.
        _pageData = TripHistoryPageEntity.empty;
      }),
      (page) => setState(() {
        _isLoadingTrips = false;
        _failed = false;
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
    return items.firstWhere(
      (t) => t.id == _selectedId,
      orElse: () => items.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedTrip;
    return ColoredBox(
      color: AppPalette.of(context).ground,
      child: RefreshIndicator(
        onRefresh: () async {
          await widget.onRefresh();
          await _fetch();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: AppPanel.pagePadding(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppHeaderBar(
                title: AppLocalizations.of(context)!.historyTitle,
                subtitle: AppLocalizations.of(context)!.historySubtitle,
                onProfileTap: widget.onProfileTap,
                onHistoryTap: () {},
                onVehiclesTap: widget.onVehiclesTap,
              ),
              const SizedBox(height: 22),
              if (widget.savedTrip != null) ...[
                SavedTripNoticeBar(
                  onDismiss: widget.onSavedTripDismissed ?? () {},
                ),
                const SizedBox(height: 14),
              ],
              _FilterRow(
                dateRange: _dateRange,
                onPickDateRange: _pickDateRange,
                vehicleId: _vehicleId,
                vehicles: widget.recap?.vehicles ?? const [],
                onVehicleChanged: (id) =>
                    _applyFilters(vehicleId: id, vehicleChanged: true),
                searchController: _searchCtrl,
                onSearchChanged: _onSearchChanged,
                onClearDateRange: () =>
                    _applyFilters(dateRange: null, dateChanged: true),
              ),
              const SizedBox(height: 18),
              _HistoryMetrics(totals: _failed ? null : _pageData.totals),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final showDetail = constraints.maxWidth >= 1080;
                  final list = _TripList(
                    page: _pageData,
                    isLoading: _isLoadingTrips,
                    failed: _failed,
                    onRetry: _fetch,
                    selectedId: selected?.id,
                    savedTrip: widget.savedTrip,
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
                  if (_failed) return list;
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
            ],
          ),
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
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  const _FilterRow({
    required this.dateRange,
    required this.onPickDateRange,
    required this.onClearDateRange,
    required this.vehicleId,
    required this.vehicles,
    required this.onVehicleChanged,
    required this.searchController,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 320,
          child: AppSearchField(
            controller: searchController,
            hint: l10n.historySearchRouteHint,
            onChanged: onSearchChanged,
          ),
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

class _HistoryMetrics extends StatelessWidget {
  /// Null bila data gagal dimuat.
  final TripHistoryTotalsEntity? totals;
  const _HistoryMetrics({required this.totals});
  @override
  Widget build(BuildContext context) {
    final totals = this.totals;
    final l10n = AppLocalizations.of(context)!;
    return MiniStatCardGrid(
      cards: [
        MiniStatCard(
          icon: AppDuotone.path,
          label: l10n.overviewTripsLabel,
          value: totals == null ? '-' : '${totals.trips}',
          unit: l10n.overviewTripsUnit,
        ),
        MiniStatCard(
          icon: AppDuotone.roadHorizon,
          label: l10n.overviewDistanceLabel,
          value: totals?.distanceKm.toStringAsFixed(1) ?? '-',
          unit: 'km',
        ),
        MiniStatCard(
          icon: AppDuotone.clock,
          label: l10n.historyTotalDuration,
          value: totals == null
              ? '-'
              : l10n.historyDurationHoursMinutes(
                  totals.durationMinutes ~/ 60,
                  totals.durationMinutes % 60,
                ),
        ),
        MiniStatCard(
          icon: AppDuotone.cloud,
          label: l10n.overviewEmissionLabel,
          value: totals == null
              ? '-'
              : (totals.emissionGram / 1000).toStringAsFixed(2),
          unit: 'kg',
        ),
      ],
    );
  }
}

class _TripList extends StatelessWidget {
  final TripHistoryPageEntity page;
  final bool isLoading;
  final bool failed;
  final VoidCallback onRetry;
  final int? selectedId;
  final SavedTrip? savedTrip;
  final bool newestFirst;
  final bool isExporting;
  final VoidCallback onExport;
  final VoidCallback onSortChanged;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<TripHistoryItemEntity> onSelected;
  const _TripList({
    required this.page,
    required this.isLoading,
    required this.failed,
    required this.onRetry,
    required this.selectedId,
    required this.savedTrip,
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
    final start = page.total == 0
        ? 0
        : (page.currentPage - 1) * page.perPage + 1;
    final end = ((page.currentPage - 1) * page.perPage + page.items.length)
        .clamp(0, page.total);

    return Container(
      decoration: AppPanel.decoration(AppPalette.of(context)),
      clipBehavior: Clip.antiAlias,
      // Material agar sorotan baris terlihat di atas warna panel.
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: AppPanelHeader(
                title: l10n.historyListTitle,
                subtitle: l10n.historyListSubtitle,
                trailing: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: onSortChanged,
                      icon: const Icon(AppIcons.arrowsDownUp, size: 17),
                      label: Text(
                        newestFirst
                            ? l10n.historySortNewest
                            : l10n.historySortOldest,
                      ),
                    ),
                    OutlinedButton(
                      onPressed: isExporting || page.total == 0
                          ? null
                          : onExport,
                      child: Text(l10n.historyExportPdf),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(),
            if (isLoading && page.items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (failed)
              AppLoadFailed(onRetry: onRetry)
            else if (page.items.isEmpty)
              AppMessage(text: l10n.historyNoMatchingTrips)
            else
              for (final (i, trip) in page.items.indexed) ...[
                if (i > 0) const Divider(),
                SavedTripHighlight(
                  key: ValueKey(trip.id),
                  active:
                      page.currentPage == 1 &&
                      (savedTrip?.matches(trip.id, isFirst: i == 0) ?? false),
                  child: _TripRow(
                    trip: trip,
                    selected: trip.id == selectedId,
                    onTap: () => onSelected(trip),
                  ),
                ),
              ],
            if (page.total > 0) ...[
              const Divider(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 6,
                  children: [
                    Text(
                      l10n.historyShowingRange(start, end, page.total),
                      style: TextStyle(
                        color: AppPalette.of(context).inkSoft,
                        fontSize: 13,
                      ),
                    ),
                    if (page.lastPage > 1)
                      _Pager(
                        page: page.currentPage - 1,
                        pageCount: page.lastPage,
                        onChanged: (index) => onPageChanged(index + 1),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TripRow extends StatelessWidget {
  final TripHistoryItemEntity trip;
  final bool selected;
  final VoidCallback onTap;

  const _TripRow({
    required this.trip,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final soft = TextStyle(
      color: p.inkSoft,
      fontSize: 13,
      height: 1.45,
      fontFeatures: AppPalette.figures,
    );
    final start = trip.startTime;
    return Semantics(
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          color: selected ? p.sunken : null,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 92,
                child: Text(
                  start == null
                      ? '-'
                      : '${DateFormat('d MMM yyyy').format(start)}\n${DateFormat('HH:mm').format(start)}',
                  style: soft,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Rute boleh membungkus: alamat panjang tidak dipotong.
                    Text(
                      _routeOf(l10n, trip),
                      style: TextStyle(
                        color: p.ink,
                        fontSize: 14,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        ?trip.vehicleName,
                        _duration(l10n, trip.durationMinutes),
                        '${trip.avgSpeedKmh.toStringAsFixed(0)} ${l10n.overviewSpeedUnit}',
                      ].join(' · '),
                      style: soft,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${trip.distanceKm.toStringAsFixed(1)} km',
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 14,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      fontFeatures: AppPalette.figures,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(formatMass(trip.totalEmissionGram), style: soft),
                ],
              ),
            ],
          ),
        ),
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
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final trip = widget.trip;
    if (trip == null) {
      return AppPanel(
        title: l10n.historyDetailTitle,
        child: AppMessage(text: l10n.historyNoMatchingTrips),
      );
    }

    final cubit = _cubit;
    String time(DateTime? value) =>
        value == null ? '-' : DateFormat('HH:mm').format(value);

    return AppPanel(
      title: l10n.historyDetailTitle,
      trailing: OutlinedButton(
        onPressed: () => TripDetailDialog.show(context, tripId: trip.id),
        child: Text(l10n.historyViewDetailTooltip),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (cubit != null)
            BlocProvider<TripDetailCubit>.value(
              value: cubit,
              child: BlocBuilder<TripDetailCubit, TripDetailState>(
                builder: (context, state) {
                  final detail = state.detail;
                  final hasCoords =
                      detail != null &&
                      detail.startLat != null &&
                      detail.startLng != null &&
                      detail.endLat != null &&
                      detail.endLng != null;
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      height: 220,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: hasCoords
                                ? RoutePreviewMap(detail: detail)
                                : ColoredBox(
                                    color: p.sunken,
                                    child: detail == null
                                        ? const Center(
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : AppMessage(
                                            text: l10n.historyRouteNotAvailable,
                                          ),
                                  ),
                          ),
                          if (hasCoords)
                            Positioned(
                              left: 10,
                              bottom: 10,
                              child: AppMapButton(
                                label: l10n.historyViewInMaps,
                                onTap: () => _openInMaps(state),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 16),
          Text(_routeOf(l10n, trip), style: appPanelTitleStyle(p)),
          const SizedBox(height: 3),
          Text(
            trip.startTime != null
                ? DateFormat(
                    'EEEE, d MMMM yyyy',
                    Localizations.localeOf(context).languageCode == 'en'
                        ? 'en_US'
                        : 'id_ID',
                  ).format(trip.startTime!)
                : '-',
            style: TextStyle(color: p.inkFaint, fontSize: 13),
          ),
          const SizedBox(height: 16),
          AppFigures(
            minCellWidth: 110,
            items: [
              (
                label: l10n.adminMetricDistanceLabel,
                value: '${trip.distanceKm.toStringAsFixed(1)} km',
                color: null,
              ),
              (
                label: l10n.measurementDurationLabel,
                value: _duration(l10n, trip.durationMinutes),
                color: null,
              ),
              (
                label: l10n.statisticsTabSpeed,
                value:
                    '${trip.avgSpeedKmh.toStringAsFixed(0)} ${l10n.overviewSpeedUnit}',
                color: null,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          AppDetailList(
            items: {
              l10n.adminVehicleLabel: [
                trip.vehicleName,
                trip.plateNumber,
              ].nonNulls.join(' · '),
              l10n.measurementStartTime: time(trip.startTime),
              l10n.measurementEndTime: time(trip.endTime),
              l10n.overviewStartLocation: trip.startLocationName ?? '-',
              l10n.overviewEndLocation: trip.endLocationName ?? '-',
              l10n.overviewEmissionLabel: formatMass(trip.totalEmissionGram),
            },
          ),
          const Divider(),
          const SizedBox(height: 16),
          Text(
            l10n.historyGasBreakdownTitle,
            style: TextStyle(
              color: p.ink,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          AppFigures(
            minCellWidth: 110,
            items: [
              (label: 'CO₂', value: formatMass(trip.co2Gram), color: p.co2),
              (label: 'CH₄', value: formatMass(trip.ch4Gram), color: p.ch4),
              (label: 'N₂O', value: formatMass(trip.n2oGram), color: p.n2o),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pager extends StatelessWidget {
  final int page;
  final int pageCount;
  final ValueChanged<int> onChanged;
  const _Pager({
    required this.page,
    required this.pageCount,
    required this.onChanged,
  });

  Widget _pageButton(AppPalette p, int index) {
    final current = index == page;
    return FilledButton(
      onPressed: () => onChanged(index),
      style: FilledButton.styleFrom(
        minimumSize: const Size(34, 34),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        elevation: 0,
        backgroundColor: current ? p.sunken : p.surface.withAlpha(0),
        foregroundColor: current ? p.ink : p.inkSoft,
      ),
      child: Text('${index + 1}'),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Daftar ringkas (1 2 3 4 5 ... 27) supaya tidak melebar keluar kartu
    // walau halamannya puluhan; Wrap menjaga tetap muat di kolom sempit.
    final items = paginationItems(current: page + 1, total: pageCount);
    return Padding(
      padding: EdgeInsets.zero,
      child: Wrap(
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        runSpacing: 6,
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).previousPageTooltip,
            onPressed: page == 0 ? null : () => onChanged(page - 1),
            icon: const Icon(AppIcons.caretLeft),
          ),
          for (final item in items)
            if (item == null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  '…',
                  style: TextStyle(color: AppPalette.of(context).inkFaint),
                ),
              )
            else
              _pageButton(AppPalette.of(context), item - 1),
          IconButton(
            tooltip: MaterialLocalizations.of(context).nextPageTooltip,
            onPressed: page >= pageCount - 1 ? null : () => onChanged(page + 1),
            icon: const Icon(AppIcons.caretRight),
          ),
        ],
      ),
    );
  }
}

String _routeOf(AppLocalizations l10n, TripHistoryItemEntity trip) =>
    '${trip.startLocationName ?? l10n.historyStartLocationFallback} → '
    '${trip.endLocationName ?? l10n.historyEndLocationFallback}';
String _duration(AppLocalizations l10n, int minutes) => minutes >= 60
    ? l10n.historyDurationHoursMinutes(minutes ~/ 60, minutes % 60)
    : l10n.historyDurationMinutesOnly(minutes);
