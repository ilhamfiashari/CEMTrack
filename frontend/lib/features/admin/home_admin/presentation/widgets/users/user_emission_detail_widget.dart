// ignore_for_file: deprecated_member_use

import '../../../../../../imports.dart';
import '../../../../../trip_detail/presentation/cubit/trip_detail_cubit.dart';
import '../../../../../trip_detail/presentation/cubit/trip_detail_state.dart';
import '../../../../../trip_detail/presentation/trip_detail_dialog.dart';
import '../../../../../trip_detail/presentation/widgets/trip_detail_panel.dart';
import '../../../domain/models/admin_user_response_model.dart';
import '../../../domain/models/user_trip_entity.dart';
import '../../../domain/usecases/get_user_trips_usecase.dart';
import 'user_colors.dart';

/// Detail emisi satu user, ditampilkan di bawah kartu daftar user saat
/// namanya di-tap - HANYA untuk role "user" biasa (admin/superadmin tidak
/// punya riwayat perjalanan pribadi yang relevan untuk ditampilkan di sini).
///
/// Layout 2 kolom (lebar >= 900px): kolom kiri berisi riwayat perjalanan
/// (pencarian, filter, tabel, paginasi), kolom kanan berisi "Distribusi
/// Emisi" + "Detail Rute" (peta rute perjalanan yang sedang dipilih) -
/// menyamai posisi/urutan panel di Manajemen Kendaraan supaya kedua menu
/// terasa satu keluarga.
class UserEmissionDetailWidget extends StatefulWidget {
  final UserData user;

  const UserEmissionDetailWidget({super.key, required this.user});

  @override
  State<UserEmissionDetailWidget> createState() =>
      _UserEmissionDetailWidgetState();
}

class _UserEmissionDetailWidgetState extends State<UserEmissionDetailWidget> {
  static const int _pageSize = 5;

  bool _isLoading = true;
  String? _errorMessage;
  List<UserTripEntity> _trips = [];

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _vehicleFilter;
  DateTime? _startDate;
  DateTime? _endDate;
  int _currentPage = 0;

  /// Cubit lokal (bukan sl<TripDetailCubit>() dipakai ulang antar widget -
  /// didaftarkan sebagai registerFactory jadi tiap panggilan sl() memang
  /// dapat instance baru) - dipakai untuk mengambil detail rute (koordinat,
  /// route_points) trip yang sedang dipilih di panel "Detail Rute" sebelah
  /// kanan, TANPA membuka popup seperti [TripDetailDialog].
  late final TripDetailCubit _tripDetailCubit;
  int? _selectedTripId;

  @override
  void initState() {
    super.initState();
    _tripDetailCubit = sl<TripDetailCubit>();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tripDetailCubit.close();
    super.dispose();
  }

  Future<void> _load() async {
    final result = await sl<GetUserTripsUseCase>().call(id: widget.user.id);
    if (!mounted) return;

    result.fold(
      (failure) => setState(() {
        _isLoading = false;
        _errorMessage = failure.message;
      }),
      (trips) => setState(() {
        _isLoading = false;
        _trips = trips;
        if (trips.isNotEmpty) _selectTrip(trips.first.id);
      }),
    );
  }

  void _selectTrip(int tripId) {
    setState(() => _selectedTripId = tripId);
    _tripDetailCubit.fetchDetail(tripId, asAdmin: true);
  }

  /// [TripDetailEntity] (dari [_tripDetailCubit]) tidak membawa nama
  /// kendaraan/emisi trip itu sendiri - datanya sudah ada di [_trips]
  /// (hasil GetUserTripsUseCase), jadi diambil dari situ untuk melengkapi
  /// baris "Kendaraan"/"Emisi" di bawah peta, alih-alih menambah field baru
  /// ke endpoint detail trip.
  UserTripEntity? get _selectedTrip {
    for (final trip in _trips) {
      if (trip.id == _selectedTripId) return trip;
    }
    return null;
  }

  /// Trip yang sudah disaring lewat pencarian (rute/kendaraan), filter
  /// kendaraan, dan rentang tanggal - jadi dasar untuk tabel, total, dan
  /// pagination di bawah. Semua filter di sini murni sisi klien (trip
  /// sudah lengkap sekali ambil dari GetUserTripsUseCase), sama seperti
  /// filter kendaraan/pencarian yang sudah ada sebelumnya.
  List<UserTripEntity> get _filteredTrips {
    final query = _searchQuery.trim().toLowerCase();

    return _trips.where((trip) {
      if (_vehicleFilter != null && trip.vehicleName != _vehicleFilter) {
        return false;
      }

      if (_startDate != null || _endDate != null) {
        final tripDate =
            trip.date != null ? DateTime.tryParse(trip.date!) : null;
        if (tripDate == null) return false;

        if (_startDate != null && tripDate.isBefore(_startDate!)) {
          return false;
        }
        // endOfDay supaya tanggal akhir yang dipilih ikut termasuk
        // (tripDate biasanya cuma tanggal tanpa jam, jadi dibandingkan
        // "kurang dari hari SETELAH endDate" alih-alih "endDate persis").
        if (_endDate != null &&
            !tripDate.isBefore(_endDate!.add(const Duration(days: 1)))) {
          return false;
        }
      }

      if (query.isNotEmpty) {
        final matchesRoute = trip.route.toLowerCase().contains(query);
        final matchesVehicle =
            (trip.vehicleName ?? '').toLowerCase().contains(query);
        if (!matchesRoute && !matchesVehicle) return false;
      }

      return true;
    }).toList();
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final result = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );
    if (result == null) return;

    setState(() {
      _startDate = result.start;
      _endDate = result.end;
      _currentPage = 0;
    });
  }

  void _clearDateRange() {
    setState(() {
      _startDate = null;
      _endDate = null;
      _currentPage = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: UserColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: UserColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          final sidePanel = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDistributionCard(l10n, widget.user.stats),
              const SizedBox(height: 12),
              _buildRouteDetailCard(l10n),
            ],
          );
          final tripsSection = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.adminTripHistoryTitle,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: UserColors.textPrimary),
              ),
              const SizedBox(height: 10),
              _buildTripsSection(l10n),
            ],
          );

          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: tripsSection),
                const SizedBox(width: 16),
                SizedBox(width: 320, child: sidePanel),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sidePanel,
              const SizedBox(height: 16),
              tripsSection,
            ],
          );
        },
      ),
    );
  }

  Widget _buildDistributionCard(AppLocalizations l10n, UserStats stats) {
    final total = stats.co2Kg + stats.ch4Kg + stats.n2oKg;
    final items = [
      ('CO₂', stats.co2Kg, UserColors.co2Green),
      ('CH₄', stats.ch4Kg, UserColors.ch4Blue),
      ('N₂O', stats.n2oKg, UserColors.n2oPurple),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: UserColors.cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: UserColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.adminEmissionDistribution,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 16),
          ...items.map((item) {
            final (label, value, color) = item;
            final pct = total > 0 ? (value / total) * 100 : 0.0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  SizedBox(
                    width: 38,
                    child: Text(label,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600)),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pct / 100,
                        minHeight: 10,
                        backgroundColor: UserColors.border,
                        color: color,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 50,
                    child: Text('${pct.toStringAsFixed(1)}%',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  /// Panel "Detail Rute" - menampilkan peta rute + timeline + statistik trip
  /// yang SEDANG DIPILIH (defaultnya trip terbaru, bisa diganti lewat ikon
  /// mata di tabel di bawah). Memakai [TripDetailPanel] yang sama dengan
  /// [TripDetailDialog] (peta interaktif flutter_map, bukan gambar statis).
  Widget _buildRouteDetailCard(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: UserColors.cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: UserColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.adminUserRouteDetailTitle,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 12),
          if (_selectedTripId == null)
            Text(l10n.adminSelectTripHint,
                style: TextStyle(color: UserColors.textSecondary, fontSize: 12))
          else
            BlocBuilder<TripDetailCubit, TripDetailState>(
              bloc: _tripDetailCubit,
              builder: (context, state) {
                if (state.isLoading && state.detail == null) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (state.errorMessage != null && state.detail == null) {
                  return Text(state.errorMessage!,
                      style: const TextStyle(
                          color: UserColors.inactiveRed, fontSize: 12));
                }
                if (state.detail == null) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TripDetailPanel(
                      detail: state.detail!,
                      mapAspectRatio: 4 / 3,
                    ),
                    if (_selectedTrip != null) ...[
                      const SizedBox(height: 12),
                      _buildExtraTripInfoRow(l10n, _selectedTrip!),
                    ],
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  /// Baris tambahan "Kendaraan" + "Emisi" di bawah peta rute - gaya kotak
  /// abu-abunya sengaja disamakan dengan _StatTile di TripDetailPanel
  /// (Jarak/Durasi/Kecepatan) supaya terlihat sebagai satu keluarga kartu
  /// statistik, bukan tempelan gaya lain.
  Widget _buildExtraTripInfoRow(AppLocalizations l10n, UserTripEntity trip) {
    return Row(
      children: [
        Expanded(
          child: TripInfoTile(
            icon: Icons.directions_car_filled_rounded,
            label: l10n.adminVehicleLabel,
            value: trip.vehicleName ?? '-',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TripInfoTile(
            icon: Icons.eco_rounded,
            label: l10n.adminEmissionGasBreakdownLabel,
            value: '${trip.co2Gram.toStringAsFixed(2)} g | '
                '${trip.ch4Gram.toStringAsFixed(2)} g | '
                '${trip.n2oGram.toStringAsFixed(2)} g',
          ),
        ),
      ],
    );
  }

  Widget _buildTripsSection(AppLocalizations l10n) {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(_errorMessage!,
            style: const TextStyle(color: UserColors.inactiveRed)),
      );
    }

    if (_trips.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(l10n.adminNoTripHistory,
            style: TextStyle(color: UserColors.textSecondary, fontSize: 12)),
      );
    }

    final filtered = _filteredTrips;
    final totalPages =
        filtered.isEmpty ? 1 : (filtered.length / _pageSize).ceil();
    final safePage = _currentPage >= totalPages ? totalPages - 1 : _currentPage;
    final startIndex = safePage * _pageSize;
    final endIndex = (startIndex + _pageSize) > filtered.length
        ? filtered.length
        : startIndex + _pageSize;
    final pageItems = filtered.sublist(startIndex, endIndex);

    final totalDistance = filtered.fold<double>(0, (s, t) => s + t.distanceKm);
    final totalCo2 = filtered.fold<double>(0, (s, t) => s + t.co2Gram);
    final totalCh4 = filtered.fold<double>(0, (s, t) => s + t.ch4Gram);
    final totalN2o = filtered.fold<double>(0, (s, t) => s + t.n2oGram);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Tabel 7 kolom terlalu sempit untuk layar mobile (teks jadi
        // saling tumpang tindih/wrap aneh) - di bawah breakpoint ini
        // ditampilkan sebagai daftar kartu per perjalanan sebagai
        // gantinya.
        final isNarrow = constraints.maxWidth < 700;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSearchAndFilter(l10n, isNarrow: isNarrow),
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: UserColors.cardBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: UserColors.border),
                ),
                child: Text(
                  l10n.adminNoMatchingTrips,
                  style: styleTextGrey(fontSize: 12),
                ),
              )
            else if (isNarrow) ...[
              ...pageItems.map((t) => _buildTripCardMobile(l10n, t)),
              _buildTotalCardMobile(
                  l10n, totalDistance, totalCo2, totalCh4, totalN2o),
              if (totalPages > 1) ...[
                const SizedBox(height: 8),
                _buildPagination(l10n,
                    startIndex: startIndex,
                    endIndex: endIndex,
                    total: filtered.length,
                    currentPage: safePage,
                    totalPages: totalPages,
                    standalone: true),
              ],
            ] else
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: UserColors.cardBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: UserColors.border),
                ),
                // Tabel kustom (bukan DataTable) supaya setiap kolom
                // benar-benar meregang mengisi lebar penuh kartu via
                // Expanded/flex - DataTable bawaan cuma selebar konten
                // aslinya, jadi sisa lebar kosong kalau teksnya pendek
                // (itu yang bikin tampak "separo").
                child: Column(
                  children: [
                    _buildTableHeader(l10n),
                    ...List.generate(
                      pageItems.length,
                      (i) => _buildTripRow(pageItems[i], isEven: i.isEven),
                    ),
                    _buildTotalRow(
                        l10n, totalDistance, totalCo2, totalCh4, totalN2o),
                    if (totalPages > 1)
                      _buildPagination(l10n,
                          startIndex: startIndex,
                          endIndex: endIndex,
                          total: filtered.length,
                          currentPage: safePage,
                          totalPages: totalPages),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildSearchAndFilter(AppLocalizations l10n,
      {required bool isNarrow}) {
    final vehicleNames = _trips
        .map((t) => t.vehicleName)
        .whereType<String>()
        .toSet()
        .toList()
      ..sort();

    final searchField = TextField(
      controller: _searchController,
      onChanged: (value) => setState(() {
        _searchQuery = value;
        _currentPage = 0;
      }),
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        isDense: true,
        hintText: l10n.adminSearchRouteOrVehicleHint,
        hintStyle: const TextStyle(fontSize: 13),
        prefixIcon:
            Icon(Icons.search, size: 18, color: UserColors.textSecondary),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: UserColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: UserColors.border),
        ),
      ),
    );

    final filterDropdown = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      height: 40,
      width: isNarrow ? double.infinity : null,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: UserColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          value: _vehicleFilter,
          isDense: true,
          isExpanded: isNarrow,
          icon: const Icon(Icons.keyboard_arrow_down, size: 18),
          style: TextStyle(fontSize: 13, color: UserColors.textPrimary),
          hint:
              Text(l10n.adminAllVehicles, style: const TextStyle(fontSize: 13)),
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(l10n.adminAllVehicles,
                  style: const TextStyle(fontSize: 13)),
            ),
            ...vehicleNames.map(
              (v) => DropdownMenuItem<String?>(
                value: v,
                child: Text(v, style: const TextStyle(fontSize: 13)),
              ),
            ),
          ],
          onChanged: (value) => setState(() {
            _vehicleFilter = value;
            _currentPage = 0;
          }),
        ),
      ),
    );

    final hasDateRange = _startDate != null && _endDate != null;
    final dateRangeButton = InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: _pickDateRange,
      child: Container(
        height: 40,
        width: isNarrow ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: hasDateRange ? kPrimaryColor.withAlpha(20) : null,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: hasDateRange ? kPrimaryColor : UserColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: isNarrow ? MainAxisSize.max : MainAxisSize.min,
          children: [
            Icon(Icons.date_range_outlined,
                size: 16,
                color: hasDateRange ? kPrimaryColor : UserColors.textSecondary),
            const SizedBox(width: 6),
            Text(
              hasDateRange
                  ? '${DateFormat('d/M/yy').format(_startDate!)} - '
                      '${DateFormat('d/M/yy').format(_endDate!)}'
                  : l10n.adminAllDates,
              style: TextStyle(
                fontSize: 13,
                color: hasDateRange ? kPrimaryColor : UserColors.textPrimary,
              ),
            ),
            if (hasDateRange) ...[
              const SizedBox(width: 6),
              GestureDetector(
                onTap: _clearDateRange,
                child: const Icon(Icons.close, size: 14, color: kPrimaryColor),
              ),
            ],
          ],
        ),
      ),
    );

    if (isNarrow) {
      return Column(
        children: [
          searchField,
          const SizedBox(height: 10),
          filterDropdown,
          const SizedBox(height: 10),
          dateRangeButton,
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: searchField),
        const SizedBox(width: 10),
        filterDropdown,
        const SizedBox(width: 10),
        dateRangeButton,
      ],
    );
  }

  /// Kartu satu perjalanan untuk layar sempit - dipakai sebagai pengganti
  /// baris tabel (7 kolom tidak muat di lebar mobile tanpa teks
  /// tumpang tindih/wrap berantakan). Tetap lewat [TripDetailDialog] (bukan
  /// panel sisi) karena di lebar ini panel "Detail Rute" sudah ditumpuk di
  /// ATAS sebagai satu kolom, bukan di samping.
  Widget _buildTripCardMobile(AppLocalizations l10n, UserTripEntity trip) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: UserColors.cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: UserColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(trip.date ?? '-',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: UserColors.textSecondary)),
              Flexible(
                child: Text(trip.vehicleName ?? '-',
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: UserColors.textPrimary)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(trip.route,
              style: TextStyle(fontSize: 13, color: UserColors.textPrimary)),
          const SizedBox(height: 12),
          Row(
            children: [
              _mobileStat(
                  l10n.adminMetricDistanceLabel,
                  '${trip.distanceKm.toStringAsFixed(1)} km',
                  UserColors.textPrimary),
              _mobileStat(l10n.adminMetricCo2, trip.co2Gram.toStringAsFixed(2),
                  UserColors.co2Green),
              _mobileStat(l10n.adminMetricCh4, trip.ch4Gram.toStringAsFixed(2),
                  UserColors.ch4Blue),
              _mobileStat(l10n.adminMetricN2o, trip.n2oGram.toStringAsFixed(2),
                  UserColors.n2oPurple),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => TripDetailDialog.show(context,
                    tripId: trip.id, asAdmin: true),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: kPrimaryColor.withAlpha(25),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.visibility_outlined,
                    size: 15,
                    color: kPrimaryColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTotalCardMobile(
    AppLocalizations l10n,
    double totalDistance,
    double totalCo2,
    double totalCh4,
    double totalN2o,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: UserColors.activeGreen.withOpacity(0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: UserColors.activeGreen.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.adminTotalLabel,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 10),
          Row(
            children: [
              _mobileStat(
                  l10n.adminMetricDistanceLabel,
                  '${totalDistance.toStringAsFixed(1)} km',
                  UserColors.textPrimary),
              _mobileStat(l10n.adminMetricCo2, totalCo2.toStringAsFixed(2),
                  UserColors.co2Green),
              _mobileStat(l10n.adminMetricCh4, totalCh4.toStringAsFixed(2),
                  UserColors.ch4Blue),
              _mobileStat(l10n.adminMetricN2o, totalN2o.toStringAsFixed(2),
                  UserColors.n2oPurple),
            ],
          ),
        ],
      ),
    );
  }

  Widget _mobileStat(String label, String value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(fontSize: 10, color: UserColors.textSecondary)),
          const SizedBox(height: 2),
          Text(value,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }

  Widget _buildTableHeader(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: UserColors.background,
        border: Border(bottom: BorderSide(color: UserColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
              flex: 2,
              child: Text(l10n.overviewTableDate, style: _headerStyle)),
          Expanded(
              flex: 3, child: Text(l10n.adminRouteLabel, style: _headerStyle)),
          Expanded(
              flex: 2,
              child: Text(l10n.adminVehicleLabel, style: _headerStyle)),
          Expanded(
            flex: 1,
            child: Text(l10n.adminMetricDistanceLabel,
                style: _headerStyle, textAlign: TextAlign.right),
          ),
          Expanded(
            flex: 1,
            child: Text(l10n.adminMetricCo2,
                style: _headerStyle, textAlign: TextAlign.right),
          ),
          Expanded(
            flex: 1,
            child: Text(l10n.adminMetricCh4,
                style: _headerStyle, textAlign: TextAlign.right),
          ),
          Expanded(
            flex: 1,
            child: Text(l10n.adminMetricN2o,
                style: _headerStyle, textAlign: TextAlign.right),
          ),
          SizedBox(
            width: 44,
            child: Text(l10n.overviewTableAction,
                style: _headerStyle, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }

  Widget _buildTripRow(UserTripEntity trip, {required bool isEven}) {
    final isSelected = trip.id == _selectedTripId;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isSelected
            ? kPrimaryColor.withAlpha(14)
            : (isEven ? UserColors.background : UserColors.cardBg),
        border: Border(bottom: BorderSide(color: UserColors.border)),
      ),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(trip.date ?? '-', style: _cellStyle)),
          Expanded(
            flex: 3,
            child: Text(trip.route, style: _cellStyle),
          ),
          Expanded(
            flex: 2,
            child: Text(trip.vehicleName ?? '-',
                style: _cellStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ),
          Expanded(
            flex: 1,
            child: Text('${trip.distanceKm.toStringAsFixed(1)} km',
                style: _cellStyle, textAlign: TextAlign.right),
          ),
          Expanded(
            flex: 1,
            child: Text(trip.co2Gram.toStringAsFixed(2),
                style: _cellStyle.copyWith(
                    color: UserColors.co2Green, fontWeight: FontWeight.w600),
                textAlign: TextAlign.right),
          ),
          Expanded(
            flex: 1,
            child: Text(trip.ch4Gram.toStringAsFixed(2),
                style: _cellStyle.copyWith(
                    color: UserColors.ch4Blue, fontWeight: FontWeight.w600),
                textAlign: TextAlign.right),
          ),
          Expanded(
            flex: 1,
            child: Text(trip.n2oGram.toStringAsFixed(2),
                style: _cellStyle.copyWith(
                    color: UserColors.n2oPurple, fontWeight: FontWeight.w600),
                textAlign: TextAlign.right),
          ),
          SizedBox(
            width: 44,
            child: Center(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _selectTrip(trip.id),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? kPrimaryColor
                        : kPrimaryColor.withAlpha(25),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.visibility_outlined,
                    size: 15,
                    color: isSelected ? Colors.white : kPrimaryColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow(
    AppLocalizations l10n,
    double totalDistance,
    double totalCo2,
    double totalCh4,
    double totalN2o,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      color: UserColors.activeGreen.withOpacity(0.06),
      child: Row(
        children: [
          Expanded(
            flex: 7,
            child: Text(l10n.adminTotalLabel,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ),
          Expanded(
            flex: 1,
            child: Text('${totalDistance.toStringAsFixed(1)} km',
                textAlign: TextAlign.right,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ),
          Expanded(
            flex: 1,
            child: Text(totalCo2.toStringAsFixed(2),
                textAlign: TextAlign.right,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: UserColors.co2Green)),
          ),
          Expanded(
            flex: 1,
            child: Text(totalCh4.toStringAsFixed(2),
                textAlign: TextAlign.right,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: UserColors.ch4Blue)),
          ),
          Expanded(
            flex: 1,
            child: Text(totalN2o.toStringAsFixed(2),
                textAlign: TextAlign.right,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: UserColors.n2oPurple)),
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }

  Widget _buildPagination(
    AppLocalizations l10n, {
    required int startIndex,
    required int endIndex,
    required int total,
    required int currentPage,
    required int totalPages,
    bool standalone = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: standalone
          ? BoxDecoration(
              color: UserColors.cardBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: UserColors.border),
            )
          : BoxDecoration(
              border: Border(top: BorderSide(color: UserColors.border)),
            ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            l10n.adminShowingRange(startIndex + 1, endIndex, total),
            style: TextStyle(fontSize: 12, color: UserColors.textSecondary),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, size: 20),
                visualDensity: VisualDensity.compact,
                color: UserColors.textPrimary,
                onPressed: currentPage > 0
                    ? () => setState(() => _currentPage = currentPage - 1)
                    : null,
              ),
              for (final entry in _paginationWindow(currentPage, totalPages))
                entry == null
                    ? const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Text('…', style: TextStyle(fontSize: 12)),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(6),
                          onTap: () => setState(() => _currentPage = entry),
                          child: Container(
                            width: 26,
                            height: 26,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: entry == currentPage
                                  ? kPrimaryColor
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${entry + 1}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: entry == currentPage
                                    ? Colors.white
                                    : UserColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
              IconButton(
                icon: const Icon(Icons.chevron_right, size: 20),
                visualDensity: VisualDensity.compact,
                color: UserColors.textPrimary,
                onPressed: currentPage < totalPages - 1
                    ? () => setState(() => _currentPage = currentPage + 1)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Daftar nomor halaman yang ditampilkan di pager, dipersempit (dengan
  /// "…" sebagai jeda) kalau [totalPages] banyak - supaya baris pager tidak
  /// meluber ke luar kartu saat trip-nya ratusan (mis. 40 halaman).
  /// null di dalam list berarti "…".
  List<int?> _paginationWindow(int currentPage, int totalPages) {
    const maxVisible = 7;
    if (totalPages <= maxVisible) {
      return List.generate(totalPages, (i) => i);
    }

    final pages = <int>{
      0,
      totalPages - 1,
      for (var i = currentPage - 1; i <= currentPage + 1; i++)
        if (i >= 0 && i < totalPages) i,
    }.toList()
      ..sort();

    final result = <int?>[];
    for (var i = 0; i < pages.length; i++) {
      if (i > 0 && pages[i] - pages[i - 1] > 1) result.add(null);
      result.add(pages[i]);
    }
    return result;
  }
}

final _headerStyle = TextStyle(
    fontSize: 12, fontWeight: FontWeight.bold, color: UserColors.textPrimary);
final _cellStyle = TextStyle(fontSize: 12, color: UserColors.textPrimary);
