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

  static const List<String> _fuelFilterOptions = [
    'Semua BBM',
    'Bensin',
    'Solar',
  ];

  static const List<String> _sortOptions = [
    'Tidak Diurutkan',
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
    const Color bgScaffold = Color(0xFFF8F9FB);
    const Color textPrimary = Color(0xFF1A1A24);
    const Color textSecondary = Color(0xFF6B7280);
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
                    const Text('Manajemen Kendaraan',
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: textPrimary)),
                    const SizedBox(height: 4),
                    const Text('Kelola semua kendaraan yang terdaftar',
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
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.search, color: textSecondary),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: _controller,
                                    decoration: const InputDecoration(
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
                            _fetchVehicles();
                          },
                          child: Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              color: Colors.white,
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
                            style: styleTextBlack(weight: FontWeight.bold),
                          ),
                          Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedFilter,
                                isExpanded: false,
                                icon: const Icon(Icons.keyboard_arrow_down,
                                    color: textSecondary),
                                items: ['Semua Status', 'Aktif', 'Nonaktif']
                                    .map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value,
                                        style: const TextStyle(
                                            fontSize: 13, color: textPrimary)),
                                  );
                                }).toList(),
                                onChanged: (newValue) {
                                  setState(() {
                                    if (newValue != null) {
                                      selectedFilter = newValue;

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
                            style: styleTextBlack(weight: FontWeight.bold),
                          ),
                          Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedFuelFilter,
                                isExpanded: false,
                                icon: const Icon(Icons.keyboard_arrow_down,
                                    color: textSecondary),
                                items: _fuelFilterOptions.map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value,
                                        style: const TextStyle(
                                            fontSize: 13, color: textPrimary)),
                                  );
                                }).toList(),
                                onChanged: (newValue) {
                                  if (newValue != null) {
                                    setState(() {
                                      selectedFuelFilter = newValue;
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            'Urutkan ',
                            style: styleTextBlack(weight: FontWeight.bold),
                          ),
                          Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedSort,
                                isExpanded: false,
                                icon: const Icon(Icons.keyboard_arrow_down,
                                    color: textSecondary),
                                items: _sortOptions.map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value,
                                        style: const TextStyle(
                                            fontSize: 13, color: textPrimary)),
                                  );
                                }).toList(),
                                onChanged: (newValue) {
                                  if (newValue != null) {
                                    setState(() {
                                      selectedSort = newValue;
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

                      return ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: displayVehicles.length,
                        itemBuilder: (_, index) {
                          final vehicle = displayVehicles[index];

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
}
