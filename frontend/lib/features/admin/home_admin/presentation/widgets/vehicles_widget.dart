import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_vehicle_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import '../../../../../imports.dart';
import '../bloc/home_admin_state.dart';
import 'users/user_colors.dart';
import 'vehicles/vehicle_list_item_widget.dart';
import 'vehicles/vehicle_summary_card_widget.dart';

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
  static const int _pageSize = 10;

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

  @override
  void initState() {
    super.initState();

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
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: BlocBuilder<HomeAdminBloc, HomeAdminState>(
            builder: (context, state) {
              final vehicleData = state.vehicleData?.data;
              double totalDistanceKm = vehicleData?.fold(
                      0, (sum, v) => (sum ?? 0) + v.metrics.distanceKm) ??
                  0;

              return Skeletonizer(
                enabled: state.isLoadingVehicle,
                child: ListView(
                  children: [
                    const SizedBox(height: 24),
                    Text('Manajemen Kendaraan',
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: textPrimary)),
                    const SizedBox(height: 4),
                    Text('Kelola semua kendaraan yang terdaftar',
                        style: TextStyle(fontSize: 14, color: textSecondary)),
                    const SizedBox(height: 24),

                    // Search & Filter Section
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: UserColors.cardBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.search, color: textSecondary),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: _controller,
                                    decoration: InputDecoration(
                                      hintText: 'Cari kendaraan...',
                                      hintStyle: TextStyle(
                                          color: textSecondary, fontSize: 14),
                                      border: InputBorder.none,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        InkWell(
                          onTap: () {
                            setState(() => _currentPage = 0);
                            _fetchVehicles();
                          },
                          child: Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              color: UserColors.cardBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.search,
                                color: UserColors.bluePrimary,
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Text(
                            'Status ',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: UserColors.textPrimary),
                          ),
                          Container(
                            height: 48,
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
                                    child: Text(value,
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
                            'BBM ',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: UserColors.textPrimary),
                          ),
                          Container(
                            height: 48,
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
                                    child: Text(value,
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
                            'Urutkan ',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: UserColors.textPrimary),
                          ),
                          Container(
                            height: 48,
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
                                    child: Text(value,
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
                    Column(
                      spacing: 8,
                      children: [
                        Row(
                          spacing: 8,
                          children: [
                            VehicleSummaryCardWidget(
                                value: (vehicleData?.length ?? 0).toString(),
                                title: 'Total Kendaraan',
                                mainColor: bluePrimary,
                                icon: Icons.directions_car),
                            VehicleSummaryCardWidget(
                                value: (vehicleData
                                            ?.where(
                                              (e) => e.status == 'aktif',
                                            )
                                            .length ??
                                        0)
                                    .toString(),
                                title: 'Kendaraan Aktif',
                                mainColor: activeGreen,
                                icon: Icons.check_circle_outline),
                          ],
                        ),
                        Row(
                          spacing: 8,
                          children: [
                            VehicleSummaryCardWidget(
                                value: (vehicleData
                                            ?.where(
                                              (e) => e.status != 'aktif',
                                            )
                                            .length ??
                                        0)
                                    .toString(),
                                title: 'Kendaraan Nonaktif',
                                mainColor: inactiveRed,
                                icon: Icons.do_not_disturb_alt),
                            VehicleSummaryCardWidget(
                                value: totalDistanceKm.toStringAsFixed(1),
                                title: 'Total Jarak (Km)',
                                mainColor: metricPurple,
                                icon: Icons.route),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Builder(builder: (_) {
                      final displayVehicles =
                          _applyFuelFilterAndSort(vehicleData ?? []);

                      // totalPages minimal 1 - lihat penjelasan yang sama di
                      // UsersWidget.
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
                            _buildPager(currentPage: page, totalPages: totalPages),
                          ],
                        ],
                      );
                    }),
                  ],
                ),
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
  Widget _buildPager({required int currentPage, required int totalPages}) {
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
            'Halaman ${currentPage + 1} dari $totalPages',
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
