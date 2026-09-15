import 'dart:async';

import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_vehicle_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import '../../../../../imports.dart';
import '../bloc/home_admin_state.dart';
import 'header/admin_page_header.dart';
import 'users/user_colors.dart';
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
          .where((v) =>
              v.fuelType.toLowerCase() == selectedFuelFilter.toLowerCase())
          .toList();
    }

    if (selectedSort == 'Kendaraan Terbaru') {
      // Kendaraan tanpa created_at (seharusnya tidak terjadi di data nyata)
      // ditaruh paling belakang, bukan disamakan sebagai "0" yang salah
      // kaprah dianggap paling baru.
      result = [...result]..sort((a, b) {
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
    final Color bgScaffold = UserColors.background;
    final Color textPrimary = UserColors.textPrimary;
    final Color textSecondary = UserColors.textSecondary;
    const Color bluePrimary = Color(0xFF3B41E3);
    const Color activeGreen = Color(0xFF00B050);
    const Color inactiveRed = Color(0xFFFF3B30);
    const Color metricPurple = Color(0xFF673AB7);

    return Scaffold(
      backgroundColor: bgScaffold,
      body: SafeArea(
        child: Padding(
          // Sama persis dengan padding luar Dashboard/Manajemen User/
          // Laporan AI dan sisi User - sebelumnya cuma horizontal 20.
          padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
          child: BlocBuilder<HomeAdminBloc, HomeAdminState>(
            builder: (context, state) {
              final vehicleData = state.vehicleData?.data;
              double totalDistanceKm = vehicleData?.fold(
                      0, (sum, v) => (sum ?? 0) + v.metrics.distanceKm) ??
                  0;

              return ListView(
                children: [
                  AdminPageHeader(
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
                    Builder(builder: (context) {
                      final trends = state.dashboardData?.summaryTrends;
                      final totalVehicles = vehicleData?.length ?? 0;
                      final activeCount = vehicleData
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
                      return MiniStatCardGrid(cards: [
                        MiniStatCard(
                          icon: Icons.directions_car,
                          iconColor: bluePrimary,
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
                          icon: Icons.check_circle_outline,
                          iconColor: activeGreen,
                          label: l10n.adminActiveVehicles,
                          value: '$activeCount',
                          trendChangeValue: activePct,
                          trendFormatChange: (c) => '${c.toStringAsFixed(0)}%',
                          trendLabel: l10n.adminPctOfTotalVehicles,
                        ),
                        MiniStatCard(
                          icon: Icons.do_not_disturb_alt,
                          iconColor: inactiveRed,
                          label: l10n.adminInactiveVehicles,
                          value: '$inactiveCount',
                          trendChangeValue: inactivePct,
                          trendFormatChange: (c) => '${c.toStringAsFixed(0)}%',
                          trendLabel: l10n.adminPctOfTotalVehicles,
                        ),
                        MiniStatCard(
                          icon: Icons.route,
                          iconColor: metricPurple,
                          label: l10n.overviewDistanceLabel,
                          value: totalDistanceKm.toStringAsFixed(1),
                          unit: 'km',
                          trendChangeValue:
                              trends?['total_distance_km']?.change,
                          trendFormatChange: (c) =>
                              '${c > 0 ? '+' : c < 0 ? '-' : ''}${c.abs().toStringAsFixed(1)} km',
                          trendLabel: l10n.adminTrendVsLastWeek,
                        ),
                      ]);
                    }),
                    const SizedBox(height: 24),

                    // Search & Filter Section
                    // Satu ikon kaca pembesar saja - lihat penjelasan yang
                    // sama di UsersWidget (sebelumnya dobel: dekoratif +
                    // tombol persegi terpisah).
                    Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: UserColors.cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: _submitSearch,
                            child: const Icon(Icons.search,
                                color: UserColors.bluePrimary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              onChanged: _onSearchChanged,
                              onSubmitted: (_) => _submitSearch(),
                              decoration: InputDecoration(
                                hintText: l10n.adminVehiclesSearchHint,
                                hintStyle: TextStyle(
                                    color: textSecondary, fontSize: 14),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Text(
                            l10n.adminFilterStatusLabel,
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: UserColors.textPrimary),
                          ),
                          Container(
                            height: 48,
                            margin: const EdgeInsets.only(left: 16),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: UserColors.cardBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedFilter,
                                isExpanded: false,
                                icon: Icon(Icons.keyboard_arrow_down,
                                    color: textSecondary),
                                items: ['Semua Status', 'Aktif', 'Nonaktif']
                                    .map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(_statusLabel(l10n, value),
                                        style: TextStyle(
                                            fontSize: 13, color: textPrimary)),
                                  );
                                }).toList(),
                                onChanged: (newValue) {
                                  setState(() {
                                    if (newValue != null) {
                                      selectedFilter = newValue;
                                      _currentPage = 0;

                                      setState(() {});

                                      _fetchVehicles();
                                    }
                                  });
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            l10n.adminFilterFuelLabel,
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: UserColors.textPrimary),
                          ),
                          Container(
                            height: 48,
                            margin: const EdgeInsets.only(left: 16),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: UserColors.cardBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedFuelFilter,
                                isExpanded: false,
                                icon: Icon(Icons.keyboard_arrow_down,
                                    color: textSecondary),
                                items: _fuelFilterOptions.map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(_fuelLabel(l10n, value),
                                        style: TextStyle(
                                            fontSize: 13, color: textPrimary)),
                                  );
                                }).toList(),
                                onChanged: (newValue) {
                                  if (newValue != null) {
                                    setState(() {
                                      selectedFuelFilter = newValue;
                                      _currentPage = 0;
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            l10n.adminFilterSortLabel,
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: UserColors.textPrimary),
                          ),
                          Container(
                            height: 48,
                            margin: const EdgeInsets.only(left: 16),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: UserColors.cardBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedSort,
                                isExpanded: false,
                                icon: Icon(Icons.keyboard_arrow_down,
                                    color: textSecondary),
                                items: _sortOptions.map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(_sortLabel(l10n, value),
                                        style: TextStyle(
                                            fontSize: 13, color: textPrimary)),
                                  );
                                }).toList(),
                                onChanged: (newValue) {
                                  if (newValue != null) {
                                    setState(() {
                                      selectedSort = newValue;
                                      _currentPage = 0;
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Skeleton loading DIBATASI ke daftar hasil saja - lihat
                    // penjelasan yang sama di UsersWidget (kolom pencarian
                    // & kartu ringkasan sengaja TIDAK ikut ke-skeleton
                    // supaya tidak "macet" setiap kali pencarian jalan).
                    Skeletonizer(
                      enabled: state.isLoadingVehicle,
                      child: Builder(builder: (_) {
                        final displayVehicles =
                            _applyFuelFilterAndSort(vehicleData ?? []);

                        // totalPages minimal 1 - lihat penjelasan yang sama
                        // di UsersWidget.
                        final totalPages = displayVehicles.isEmpty
                            ? 1
                            : (displayVehicles.length / _pageSize).ceil();
                        final page = _currentPage.clamp(0, totalPages - 1);
                        final pagedVehicles = displayVehicles
                            .skip(page * _pageSize)
                            .take(_pageSize)
                            .toList();

                        return Column(
                          children: [
                            ListView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemCount: pagedVehicles.length,
                              itemBuilder: (_, index) {
                                final vehicle = pagedVehicles[index];

                                return VehicleListItemWidget(
                                  vehicle: vehicle,
                                  onImageUpdated: () {
                                    _fetchVehicles();
                                  },
                                  onStatusChanged: (newStatus, id) {
                                    setState(() {
                                      context.read<HomeAdminBloc>().add(
                                            HomeAdminEvent.changeStatusVehicle(
                                              id: id,
                                              isActive: newStatus,
                                            ),
                                          );
                                    });
                                  },
                                );
                              },
                            ),
                            if (displayVehicles.length > _pageSize) ...[
                              const SizedBox(height: 16),
                              _buildPager(
                                  context: context,
                                  currentPage: page,
                                  totalPages: totalPages),
                            ],
                          ],
                        );
                      }),
                    ),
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

  /// Kendali halaman sederhana (prev/next + "Halaman X dari Y") - sama
  /// persis polanya dengan UsersWidget._buildPager, dipasang hanya kalau
  /// jumlah kendaraan melebihi [_pageSize].
  Widget _buildPager({
    required BuildContext context,
    required int currentPage,
    required int totalPages,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: currentPage > 0
                ? () => setState(() => _currentPage = currentPage - 1)
                : null,
            icon: const Icon(Icons.chevron_left),
            color: UserColors.textPrimary,
            disabledColor: UserColors.textSecondary.withAlpha(80),
          ),
          const SizedBox(width: 8),
          Text(
            AppLocalizations.of(context)!
                .adminPageOf(currentPage + 1, totalPages),
            style: TextStyle(fontSize: 13, color: UserColors.textPrimary),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: currentPage < totalPages - 1
                ? () => setState(() => _currentPage = currentPage + 1)
                : null,
            icon: const Icon(Icons.chevron_right),
            color: UserColors.textPrimary,
            disabledColor: UserColors.textSecondary.withAlpha(80),
          ),
        ],
      ),
    );
  }
}
