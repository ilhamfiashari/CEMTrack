import 'dart:async';

import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_vehicle_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import '../../../../../imports.dart';
import '../bloc/home_admin_state.dart';
import 'header/admin_page_header.dart';
import 'users/admin_list_panel.dart';
import 'vehicles/vehicle_list_item_widget.dart';

class VehicleModel {
  final String id;
  final String name;
  final String category;
  final String fuelType;
  bool isActive;
  final double totalEmission;
  final double totalDistance;
  final double avgCo2;
  final int activeUsers;

  VehicleModel({
    required this.id,
    required this.name,
    required this.category,
    required this.fuelType,
    required this.isActive,
    required this.totalEmission,
    required this.totalDistance,
    required this.avgCo2,
    required this.activeUsers,
  });
}

class VehiclesWidget extends StatefulWidget {
  const VehiclesWidget({super.key});

  @override
  State<VehiclesWidget> createState() => _VehiclesWidgetState();
}

class _VehiclesWidgetState extends State<VehiclesWidget> {
  final _controller = TextEditingController();

  List<VehicleModel> allVehicles = [];

  String selectedFilter = 'Semua Status';
  String selectedFuelFilter = 'Semua BBM';
  String selectedSort = 'Tidak Diurutkan';

  /// Halaman aktif (dimulai dari 0) - lihat penjelasan yang sama di
  /// UsersWidget._currentPage.
  int _currentPage = 0;
  static const int _pageSize = 5;

  static const List<String> _fuelFilterOptions = [
    'Semua BBM',
    'Bensin',
    'Solar',
  ];

  static const List<String> _sortOptions = [
    'Tidak Diurutkan',
    'Kendaraan Terbaru',
    'Jarak Tempuh',
    'Total Emisi',
    'CO₂',
    'CH₄',
    'N₂O',
  ];

  /// Nilai identifier dropdown tetap Bahasa Indonesia - dipakai sebagai
  /// state internal, dibandingkan di _applyFuelFilterAndSort, dan dikirim
  /// langsung ke backend (lihat _fetchVehicles: status.toLowerCase()) -
  /// hanya LABEL yang ditampilkan yang diterjemahkan lewat fungsi ini.
  String _statusLabel(AppLocalizations l10n, String value) => switch (value) {
    'Semua Status' => l10n.adminStatusAll,
    'Aktif' => l10n.adminStatusActive,
    'Nonaktif' => l10n.adminStatusInactive,
    _ => value,
  };

  String _fuelLabel(AppLocalizations l10n, String value) => switch (value) {
    'Semua BBM' => l10n.adminFuelAll,
    'Bensin' => l10n.adminFuelGasoline,
    'Solar' => l10n.adminFuelDiesel,
    _ => value,
  };

  String _sortLabel(AppLocalizations l10n, String value) => switch (value) {
    'Tidak Diurutkan' => l10n.adminSortNone,
    'Kendaraan Terbaru' => l10n.adminSortNewestVehicle,
    'Jarak Tempuh' => l10n.adminSortDistance,
    'Total Emisi' => l10n.adminSortTotalEmission,
    _ => value,
  };

  @override
  void initState() {
    super.initState();

    _fetchVehicles();
  }

  Timer? _searchDebounce;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Dipanggil setiap keystroke - lihat penjelasan yang sama di
  /// UsersWidget._onSearchChanged.
  void _onSearchChanged(String _) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), _submitSearch);
  }

  void _submitSearch() {
    _searchDebounce?.cancel();
    setState(() => _currentPage = 0);
    _fetchVehicles();
  }

  /// Menerapkan filter jenis BBM dan pengurutan di sisi klien (data metrik
  /// sudah lengkap di setiap [VehicleData], jadi tidak perlu bolak-balik ke
  /// server). Filter status tetap di server seperti sebelumnya.
  List<VehicleData> _applyFuelFilterAndSort(List<VehicleData> vehicles) {
    var result = vehicles;

    if (selectedFuelFilter != 'Semua BBM') {
      result = result
          .where(
            (v) => v.fuelType.toLowerCase() == selectedFuelFilter.toLowerCase(),
          )
          .toList();
    }

    if (selectedSort == 'Kendaraan Terbaru') {
      // Kendaraan tanpa created_at (seharusnya tidak terjadi di data nyata)
      // ditaruh paling belakang, bukan disamakan sebagai "0" yang salah
      // kaprah dianggap paling baru.
      result = [...result]
        ..sort((a, b) {
          if (a.createdAt == null && b.createdAt == null) return 0;
          if (a.createdAt == null) return 1;
          if (b.createdAt == null) return -1;
          return b.createdAt!.compareTo(a.createdAt!);
        });
      return result;
    }

    double sortKey(VehicleData v) {
      switch (selectedSort) {
        case 'Jarak Tempuh':
          return v.metrics.distanceKm;
        case 'Total Emisi':
          return v.metrics.totalEmissionKg;
        case 'CO₂':
          return v.metrics.co2Kg;
        case 'CH₄':
          return v.metrics.ch4Kg;
        case 'N₂O':
          return v.metrics.n2oKg;
        default:
          return 0;
      }
    }

    if (selectedSort != 'Tidak Diurutkan') {
      result = [...result]..sort((a, b) => sortKey(b).compareTo(sortKey(a)));
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final Color bgScaffold = AppPalette.of(context).ground;

    return Scaffold(
      backgroundColor: bgScaffold,
      body: SafeArea(
        child: Padding(
          // Sama persis dengan padding luar Dashboard/Manajemen User/
          // Laporan AI dan sisi User - sebelumnya cuma horizontal 20.
          padding: EdgeInsets.zero,
          child: BlocBuilder<HomeAdminBloc, HomeAdminState>(
            builder: (context, state) {
              final vehicleData = state.vehicleData?.data;
              double totalDistanceKm =
                  vehicleData?.fold(
                    0,
                    (sum, v) => (sum ?? 0) + v.metrics.distanceKm,
                  ) ??
                  0;

              return ListView(
                padding: AppPanel.pagePadding(context),
                children: [
                  AdminPageHeader(
                    showPeriod: true,
                    title: l10n.adminVehiclesTitle,
                    subtitle: l10n.adminVehiclesSubtitle,
                  ),
                  const SizedBox(height: 24),

                  // --- Summary Cards Section --- (di atas pencarian,
                  // pakai MiniStatCard yang sama dengan Dashboard. Baris
                  // tren dipakai ulang dari data Dashboard yang sudah
                  // diambil oleh HomeAdminBloc yang sama. "Kendaraan
                  // Aktif"/"Kendaraan Nonaktif" tidak punya tren periode
                  // sebelumnya yang benar-benar ada, jadi diisi persentase
                  // dari total - data asli, bukan karangan - supaya
                  // kartunya tetap setinggi kartu lain di baris yang
                  // sama).
                  Builder(
                    builder: (context) {
                      final trends = state.dashboardData?.summaryTrends;
                      final totalVehicles = vehicleData?.length ?? 0;
                      final activeCount =
                          vehicleData
                              ?.where((e) => e.status == 'aktif')
                              .length ??
                          0;
                      final inactiveCount = totalVehicles - activeCount;
                      final activePct = totalVehicles > 0
                          ? activeCount / totalVehicles * 100
                          : 0.0;
                      final inactivePct = totalVehicles > 0
                          ? inactiveCount / totalVehicles * 100
                          : 0.0;
                      return MiniStatCardGrid(
                        cards: [
                          MiniStatCard(
                            icon: AppDuotone.carProfile,
                            label: l10n.adminTotalVehicles,
                            value: '$totalVehicles',
                            trendChangeValue: trends?['total_vehicle']?.change,
                            trendFormatChange: (c) =>
                                '${c > 0 ? '+' : ''}${c.toInt()}',
                            // trend.label mentah dari API Bahasa Indonesia
                            // tetap, tidak ikut locale - pakai terjemahan
                            // lokal langsung (lihat summary_widget.dart).
                            trendLabel: l10n.adminTrendThisWeek,
                          ),
                          MiniStatCard(
                            icon: AppDuotone.steeringWheel,
                            label: l10n.adminActiveVehicles,
                            value: '$activeCount',
                            subtitle:
                                '${activePct.toStringAsFixed(0)}% ${l10n.adminPctOfTotalVehicles}',
                          ),
                          MiniStatCard(
                            icon: AppDuotone.wrench,
                            label: l10n.adminInactiveVehicles,
                            value: '$inactiveCount',
                            subtitle:
                                '${inactivePct.toStringAsFixed(0)}% ${l10n.adminPctOfTotalVehicles}',
                          ),
                          MiniStatCard(
                            icon: AppDuotone.roadHorizon,
                            label: l10n.overviewDistanceLabel,
                            value: totalDistanceKm.toStringAsFixed(1),
                            unit: 'km',
                            trendChangeValue:
                                trends?['total_distance_km']?.change,
                            trendFormatChange: (c) =>
                                '${c > 0
                                    ? '+'
                                    : c < 0
                                    ? '-'
                                    : ''}${c.abs().toStringAsFixed(1)} km',
                            trendLabel: l10n.adminTrendVsLastWeek,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  _buildSearchAndTable(l10n, state),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  _fetchVehicles() {
    context.read<HomeAdminBloc>().add(
      HomeAdminEvent.getVehicles(
        name: _controller.text,
        status: selectedFilter.toLowerCase(),
      ),
    );
  }

  Widget _buildSearchAndTable(AppLocalizations l10n, HomeAdminState state) {
    final filtered = _applyFuelFilterAndSort(state.vehicleData?.data ?? []);
    final totalPages = (filtered.length / _pageSize).ceil().clamp(1, 1 << 30);
    final page = _currentPage.clamp(0, totalPages - 1);
    final vehicles = filtered.skip(page * _pageSize).take(_pageSize).toList();

    void refilter(VoidCallback change) => setState(() {
      change();
      _currentPage = 0;
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminListToolbar(
          controller: _controller,
          hint: l10n.adminVehiclesSearchHint,
          onChanged: _onSearchChanged,
          onSubmit: _submitSearch,
          filters: [
            AppSelect<String>(
              options: {
                for (final v in const ['Semua Status', 'Aktif', 'Nonaktif'])
                  v: _statusLabel(l10n, v),
              },
              selected: selectedFilter,
              onChanged: (v) {
                refilter(() => selectedFilter = v);
                _fetchVehicles();
              },
            ),
            AppSelect<String>(
              options: {
                for (final v in _fuelFilterOptions) v: _fuelLabel(l10n, v),
              },
              selected: selectedFuelFilter,
              onChanged: (v) => refilter(() => selectedFuelFilter = v),
            ),
            AppSelect<String>(
              options: {for (final v in _sortOptions) v: _sortLabel(l10n, v)},
              selected: selectedSort,
              onChanged: (v) => refilter(() => selectedSort = v),
            ),
          ],
        ),
        const SizedBox(height: 14),
        AdminListPanel(
          nameHeader: l10n.adminVehicleLabel,
          metricHeaders: [
            l10n.adminMetricCo2,
            l10n.adminMetricCh4,
            l10n.adminMetricN2o,
            l10n.adminMetricDistanceKm,
            l10n.adminFuelTypeLabel,
            l10n.adminMetricTripCount,
          ],
          statusHeader: l10n.securityAccessColumnStatus,
          itemCount: vehicles.length,
          loading: state.isLoadingVehicle,
          emptyText: l10n.adminVehiclesEmpty,
          page: page,
          totalPages: totalPages,
          onPageChanged: (value) => setState(() => _currentPage = value),
          rowBuilder: (context, index, wide) => VehicleListItemWidget(
            key: ValueKey(vehicles[index].id),
            vehicle: vehicles[index],
            wide: wide,
            onImageUpdated: _fetchVehicles,
            onStatusChanged: (isActive, id) =>
                context.read<HomeAdminBloc>().add(
                  HomeAdminEvent.changeStatusVehicle(
                    id: id,
                    isActive: isActive,
                  ),
                ),
          ),
        ),
      ],
    );
  }
}
