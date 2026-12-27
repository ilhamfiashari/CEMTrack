import 'package:smart_emission_tracker/core/error/failures.dart';

import '../../../../../imports.dart';
import '../../../../trip_detail/presentation/cubit/trip_detail_cubit.dart';
import '../../../../trip_detail/presentation/cubit/trip_detail_state.dart';
import '../../../../trip_detail/presentation/trip_detail_dialog.dart';
import '../../../../trip_detail/presentation/widgets/trip_detail_panel.dart';
import '../../domain/models/user_trip_entity.dart';

/// Perjalanan milik satu pengguna atau satu kendaraan, di bawah barisnya
/// dalam daftar admin.
///
/// Di layar lebar rute perjalanan yang dipilih tampil di samping tabel; di
/// layar sempit rutenya dibuka sebagai popup.
class AdminTripsDetail extends StatefulWidget {
  const AdminTripsDetail({
    super.key,
    required this.co2Kg,
    required this.ch4Kg,
    required this.n2oKg,
    required this.loadTrips,
    required this.routeTitle,
    required this.searchHint,
    this.showVehicle = false,
  });

  final double co2Kg;
  final double ch4Kg;
  final double n2oKg;
  final Future<Either<Failure, List<UserTripEntity>>> Function() loadTrips;
  final String routeTitle;
  final String searchHint;

  /// Kolom dan filter kendaraan; tidak berguna kalau semua perjalanan memakai
  /// kendaraan yang sama.
  final bool showVehicle;

  @override
  State<AdminTripsDetail> createState() => _AdminTripsDetailState();
}

class _AdminTripsDetailState extends State<AdminTripsDetail> {
  static const _pageSize = 5;
  static const _wideBreakpoint = 900.0;

  final _search = TextEditingController();
  final _route = sl<TripDetailCubit>();
  bool _isLoading = true;
  bool _hasError = false;
  List<UserTripEntity> _trips = const [];
  String? _vehicle;
  DateTimeRange? _range;
  int _page = 0;
  int? _selectedId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    _route.close();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    final result = await widget.loadTrips();
    if (!mounted) return;
    result.fold(
      (_) => setState(() {
        _isLoading = false;
        _hasError = true;
      }),
      (trips) {
        setState(() {
          _isLoading = false;
          _trips = trips;
        });
        if (trips.isNotEmpty) _select(trips.first.id);
      },
    );
  }

  void _select(int id) {
    setState(() => _selectedId = id);
    _route.fetchDetail(id, asAdmin: true);
  }

  List<UserTripEntity> get _filtered {
    final query = _search.text.trim().toLowerCase();
    final range = _range;
    return _trips.where((trip) {
      if (_vehicle != null && trip.vehicleName != _vehicle) return false;
      if (range != null) {
        final date = DateTime.tryParse(trip.date ?? '');
        // Tanggal akhir ikut termasuk, sampai akhir harinya.
        if (date == null ||
            date.isBefore(range.start) ||
            !date.isBefore(range.end.add(const Duration(days: 1)))) {
          return false;
        }
      }
      return query.isEmpty ||
          trip.route.toLowerCase().contains(query) ||
          (widget.showVehicle &&
              (trip.vehicleName ?? '').toLowerCase().contains(query));
    }).toList();
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      initialDateRange: _range,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _range = picked;
      _page = 0;
    });
  }

  static String _date(UserTripEntity trip) {
    final date = DateTime.tryParse(trip.date ?? '');
    return date == null ? '-' : DateFormat('d MMM yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _wideBreakpoint;
        return Container(
          padding: const EdgeInsets.only(top: 18, bottom: 4),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: p.line)),
          ),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _tripsSection(p, wide: true)),
                    const SizedBox(width: 32),
                    SizedBox(
                      width: 320,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _distribution(p),
                          const SizedBox(height: 26),
                          _routeSection(p),
                        ],
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _distribution(p),
                    const SizedBox(height: 26),
                    _tripsSection(p, wide: false),
                  ],
                ),
        );
      },
    );
  }

  Widget _distribution(AppPalette p) {
    final total = widget.co2Kg + widget.ch4Kg + widget.n2oKg;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppLocalizations.of(context)!.adminEmissionDistribution,
          style: appPanelTitleStyle(p),
        ),
        const SizedBox(height: 12),
        for (final (label, value, color) in [
          ('CO₂', widget.co2Kg, p.co2),
          ('CH₄', widget.ch4Kg, p.ch4),
          ('N₂O', widget.n2oKg, p.n2o),
        ])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 34,
                  child: Text(
                    label,
                    style: TextStyle(color: p.inkSoft, fontSize: 13),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: total > 0 ? value / total : 0,
                      minHeight: 6,
                      color: color,
                      backgroundColor: p.sunken,
                    ),
                  ),
                ),
                SizedBox(
                  width: 84,
                  child: Text(
                    formatMass(value * 1000),
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      fontFeatures: AppPalette.figures,
                    ),
                  ),
                ),
                SizedBox(
                  width: 54,
                  child: Text(
                    '${total > 0 ? (value / total * 100).toStringAsFixed(1) : '0'}%',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: p.inkFaint,
                      fontSize: 13,
                      fontFeatures: AppPalette.figures,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _routeSection(AppPalette p) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(widget.routeTitle, style: appPanelTitleStyle(p)),
      const SizedBox(height: 12),
      if (_selectedId == null)
        Text(
          AppLocalizations.of(context)!.adminSelectTripHint,
          style: TextStyle(color: p.inkSoft, fontSize: 13.5, height: 1.5),
        )
      else
        BlocBuilder<TripDetailCubit, TripDetailState>(
          bloc: _route,
          builder: (context, state) {
            final detail = state.detail;
            return AppListBody(
              isLoading: detail == null && state.isLoading,
              hasError: detail == null,
              isEmpty: false,
              onRetry: () => _select(_selectedId!),
              child: detail == null
                  ? const SizedBox.shrink()
                  : TripDetailPanel(detail: detail, mapAspectRatio: 4 / 3),
            );
          },
        ),
    ],
  );

  Widget _tripsSection(AppPalette p, {required bool wide}) {
    final l10n = AppLocalizations.of(context)!;
    final trips = _filtered;
    final lastPage = trips.isEmpty ? 1 : (trips.length / _pageSize).ceil();
    final page = _page.clamp(0, lastPage - 1);
    final shown = trips.skip(page * _pageSize).take(_pageSize).toList();
    final vehicles = {for (final trip in _trips) ?trip.vehicleName}.toList()
      ..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.adminTripHistoryTitle, style: appPanelTitleStyle(p)),
        const SizedBox(height: 12),
        AppListBody(
          isLoading: _isLoading,
          hasError: _hasError,
          isEmpty: _trips.isEmpty,
          emptyText: l10n.adminNoTripHistory,
          onRetry: _load,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: wide ? 240 : double.infinity,
                    child: AppSearchField(
                      controller: _search,
                      hint: widget.searchHint,
                      onChanged: (_) => setState(() => _page = 0),
                    ),
                  ),
                  if (widget.showVehicle)
                    AppSelect<String?>(
                      options: {
                        null: l10n.adminAllVehicles,
                        for (final name in vehicles) name: name,
                      },
                      selected: _vehicle,
                      onChanged: (value) => setState(() {
                        _vehicle = value;
                        _page = 0;
                      }),
                    ),
                  AppDateRangeButton(
                    range: _range,
                    emptyLabel: l10n.adminAllDates,
                    onPick: _pickRange,
                    onClear: () => setState(() {
                      _range = null;
                      _page = 0;
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (trips.isEmpty)
                AppMessage(text: l10n.adminNoMatchingTrips)
              else if (wide)
                _table(l10n, shown, trips)
              else
                _compactRows(p, shown),
              if (lastPage > 1)
                AppPager(
                  page: page + 1,
                  lastPage: lastPage,
                  onChanged: (value) => setState(() => _page = value - 1),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _table(
    AppLocalizations l10n,
    List<UserTripEntity> shown,
    List<UserTripEntity> all,
  ) {
    double sum(double Function(UserTripEntity trip) of) =>
        all.fold(0, (total, trip) => total + of(trip));
    return AppTable(
      minWidth: 560,
      selectable: true,
      columns: [
        AppColumn(l10n.overviewTableDate, width: 92),
        AppColumn(l10n.adminRouteLabel, flex: 3),
        if (widget.showVehicle) AppColumn(l10n.adminVehicleLabel),
        AppColumn(l10n.adminMetricDistanceLabel, width: 68, numeric: true),
        const AppColumn('CO₂', width: 72, numeric: true),
        const AppColumn('CH₄', width: 62, numeric: true),
        const AppColumn('N₂O', width: 62, numeric: true),
      ],
      rows: [
        for (final trip in shown)
          AppTableRow(
            [
              _date(trip),
              trip.route,
              if (widget.showVehicle) trip.vehicleName ?? '-',
              '${trip.distanceKm.toStringAsFixed(1)} km',
              formatMass(trip.co2Gram),
              formatMass(trip.ch4Gram),
              formatMass(trip.n2oGram),
            ],
            selected: trip.id == _selectedId,
            onTap: () => _select(trip.id),
          ),
        AppTableRow([
          l10n.adminTotalLabel,
          '',
          if (widget.showVehicle) '',
          '${sum((t) => t.distanceKm).toStringAsFixed(1)} km',
          formatMass(sum((t) => t.co2Gram)),
          formatMass(sum((t) => t.ch4Gram)),
          formatMass(sum((t) => t.n2oGram)),
        ], strong: true),
      ],
    );
  }

  Widget _compactRows(AppPalette p, List<UserTripEntity> shown) => Column(
    children: [
      for (final (i, trip) in shown.indexed) ...[
        if (i > 0) const Divider(),
        InkWell(
          onTap: () =>
              TripDetailDialog.show(context, tripId: trip.id, asAdmin: true),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.route,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          _date(trip),
                          if (widget.showVehicle) ?trip.vehicleName,
                          '${trip.distanceKm.toStringAsFixed(1)} km',
                        ].join(' · '),
                        style: TextStyle(color: p.inkFaint, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatMass(trip.co2Gram),
                      style: TextStyle(
                        color: p.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFeatures: AppPalette.figures,
                      ),
                    ),
                    Text(
                      'CO₂',
                      style: TextStyle(color: p.inkFaint, fontSize: 12.5),
                    ),
                  ],
                ),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right_rounded, size: 20, color: p.inkFaint),
              ],
            ),
          ),
        ),
      ],
    ],
  );
}
