// ignore_for_file: deprecated_member_use

import '../../../../../../imports.dart';
import '../../../domain/models/admin_vehicle_response_model.dart';
import '../../../domain/models/user_trip_entity.dart';
import '../../../domain/usecases/get_vehicle_trips_usecase.dart';
import '../users/user_colors.dart';

/// Detail emisi satu kendaraan, ditampilkan di bawah kartu daftar
/// kendaraan saat plat nomornya di-tap - pola & gaya sengaja disamakan
/// dengan detail emisi user (kartu gas, distribusi, statistik, riwayat
/// perjalanan yang bisa dicari & dipaginasi) supaya konsisten.
class VehicleEmissionDetailWidget extends StatefulWidget {
  final VehicleData vehicle;

  const VehicleEmissionDetailWidget({super.key, required this.vehicle});

  @override
  State<VehicleEmissionDetailWidget> createState() =>
      _VehicleEmissionDetailWidgetState();
}

class _VehicleEmissionDetailWidgetState
    extends State<VehicleEmissionDetailWidget> {
  static const int _pageSize = 10;

  bool _isLoading = true;
  String? _errorMessage;
  List<UserTripEntity> _trips = [];

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final result =
        await sl<GetVehicleTripsUseCase>().call(id: widget.vehicle.id);
    if (!mounted) return;

    result.fold(
      (failure) => setState(() {
        _isLoading = false;
        _errorMessage = failure.message;
      }),
      (trips) => setState(() {
        _isLoading = false;
        _trips = trips;
      }),
    );
  }

  List<UserTripEntity> get _filteredTrips {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _trips;

    return _trips.where((trip) {
      return trip.route.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final metrics = widget.vehicle.metrics;

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: UserColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Detail Emisi Kendaraan',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: UserColors.textPrimary),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 480;
              final cards = [
                _buildStatCard('CO₂ (g)', metrics.co2Kg, Icons.cloud_outlined,
                    UserColors.co2Green),
                _buildStatCard('CH₄ (g)', metrics.ch4Kg,
                    Icons.local_fire_department_outlined, UserColors.ch4Blue),
                _buildStatCard('N₂O (g)', metrics.n2oKg, Icons.eco_outlined,
                    UserColors.n2oPurple),
              ];

              if (isNarrow) {
                return Column(
                  children: cards
                      .map((c) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: c,
                          ))
                      .toList(),
                );
              }

              return Row(
                children: cards
                    .map((c) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: c,
                          ),
                        ))
                    .toList(),
              );
            },
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 640;
              final distribution = _buildDistributionCard(metrics);
              final stats = _buildVehicleStatsCard(metrics);

              if (isNarrow) {
                return Column(
                  children: [
                    distribution,
                    const SizedBox(height: 12),
                    stats,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: distribution),
                  const SizedBox(width: 12),
                  Expanded(child: stats),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'Riwayat Emisi Perjalanan',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: UserColors.textPrimary),
          ),
          const SizedBox(height: 10),
          _buildTripsSection(),
        ],
      ),
    );
  }

  Widget _buildStatCard(
      String label, double valueGram, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: UserColors.cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 12, color: UserColors.textSecondary)),
                const SizedBox(height: 2),
                Text(
                  valueGram.toStringAsFixed(1),
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold, color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDistributionCard(VehicleMetrics metrics) {
    final total = metrics.co2Kg + metrics.ch4Kg + metrics.n2oKg;
    final items = [
      ('CO₂', metrics.co2Kg, UserColors.co2Green),
      ('CH₄', metrics.ch4Kg, UserColors.ch4Blue),
      ('N₂O', metrics.n2oKg, UserColors.n2oPurple),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: UserColors.cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Distribusi Emisi',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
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
                        backgroundColor: Colors.grey.shade200,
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

  Widget _buildVehicleStatsCard(VehicleMetrics metrics) {
    final avgCo2PerTrip =
        metrics.tripCount > 0 ? metrics.co2Kg / metrics.tripCount : 0.0;

    final entries = [
      (
        'Total Jarak',
        '${metrics.distanceKm.toStringAsFixed(1)} km',
        Icons.location_on_outlined,
        UserColors.distanceOrange
      ),
      (
        'Total Perjalanan',
        '${metrics.tripCount}',
        Icons.route_outlined,
        UserColors.bluePrimary
      ),
      (
        'Jenis BBM',
        widget.vehicle.fuelType,
        Icons.local_gas_station_outlined,
        UserColors.n2oPurple
      ),
      (
        'Rata-rata CO₂/Trip',
        '${avgCo2PerTrip.toStringAsFixed(1)} g',
        Icons.eco_outlined,
        UserColors.activeGreen
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: UserColors.cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Statistik Kendaraan',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 12),
          ...entries.map((e) {
            final (label, value, icon, color) = e;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 16, color: color),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(label,
                        style: const TextStyle(
                            fontSize: 13, color: UserColors.textSecondary)),
                  ),
                  Text(value,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: color)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTripsSection() {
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
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('Belum ada riwayat perjalanan.',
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
        final isNarrow = constraints.maxWidth < 600;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSearchField(),
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: UserColors.cardBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Text(
                  'Tidak ada perjalanan yang cocok dengan pencarian.',
                  style: styleTextGrey(fontSize: 12),
                ),
              )
            else if (isNarrow) ...[
              ...pageItems.map(_buildTripCardMobile),
              _buildTotalCardMobile(
                  totalDistance, totalCo2, totalCh4, totalN2o),
              if (totalPages > 1) ...[
                const SizedBox(height: 8),
                _buildPagination(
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
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    _buildTableHeader(),
                    ...List.generate(
                      pageItems.length,
                      (i) => _buildTripRow(pageItems[i], isEven: i.isEven),
                    ),
                    _buildTotalRow(totalDistance, totalCo2, totalCh4, totalN2o),
                    if (totalPages > 1)
                      _buildPagination(
                          currentPage: safePage, totalPages: totalPages),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() {
        _searchQuery = value;
        _currentPage = 0;
      }),
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        isDense: true,
        hintText: 'Cari rute...',
        hintStyle: const TextStyle(fontSize: 13),
        prefixIcon:
            const Icon(Icons.search, size: 18, color: UserColors.textSecondary),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }

  Widget _buildTripCardMobile(UserTripEntity trip) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: UserColors.cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(trip.date ?? '-',
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: UserColors.textSecondary)),
          const SizedBox(height: 6),
          Text(trip.route,
              style:
                  const TextStyle(fontSize: 13, color: UserColors.textPrimary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 12),
          Row(
            children: [
              _mobileStat('Jarak', '${trip.distanceKm.toStringAsFixed(1)} km',
                  UserColors.textPrimary),
              _mobileStat('CO₂ (g)', trip.co2Gram.toStringAsFixed(2),
                  UserColors.co2Green),
              _mobileStat('CH₄ (g)', trip.ch4Gram.toStringAsFixed(2),
                  UserColors.ch4Blue),
              _mobileStat('N₂O (g)', trip.n2oGram.toStringAsFixed(2),
                  UserColors.n2oPurple),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTotalCardMobile(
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
          const Text('TOTAL',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 10),
          Row(
            children: [
              _mobileStat('Jarak', '${totalDistance.toStringAsFixed(1)} km',
                  UserColors.textPrimary),
              _mobileStat(
                  'CO₂ (g)', totalCo2.toStringAsFixed(2), UserColors.co2Green),
              _mobileStat(
                  'CH₄ (g)', totalCh4.toStringAsFixed(2), UserColors.ch4Blue),
              _mobileStat(
                  'N₂O (g)', totalN2o.toStringAsFixed(2), UserColors.n2oPurple),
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
              style: const TextStyle(
                  fontSize: 10, color: UserColors.textSecondary)),
          const SizedBox(height: 2),
          Text(value,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: const Row(
        children: [
          Expanded(flex: 2, child: Text('Tanggal', style: _headerStyle)),
          Expanded(flex: 4, child: Text('Rute', style: _headerStyle)),
          Expanded(
            flex: 1,
            child:
                Text('Jarak', style: _headerStyle, textAlign: TextAlign.right),
          ),
          Expanded(
            flex: 1,
            child: Text('CO₂ (g)',
                style: _headerStyle, textAlign: TextAlign.right),
          ),
          Expanded(
            flex: 1,
            child: Text('CH₄ (g)',
                style: _headerStyle, textAlign: TextAlign.right),
          ),
          Expanded(
            flex: 1,
            child: Text('N₂O (g)',
                style: _headerStyle, textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }

  Widget _buildTripRow(UserTripEntity trip, {required bool isEven}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isEven ? Colors.grey.shade50 : UserColors.cardBg,
        border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
      ),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(trip.date ?? '-', style: _cellStyle)),
          Expanded(
            flex: 4,
            child: Text(trip.route,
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
        ],
      ),
    );
  }

  Widget _buildTotalRow(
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
          const Expanded(
            flex: 6,
            child: Text('TOTAL',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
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
        ],
      ),
    );
  }

  Widget _buildPagination({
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
              border: Border.all(color: Colors.grey.shade200),
            )
          : BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Halaman ${currentPage + 1} dari $totalPages',
            style:
                const TextStyle(fontSize: 12, color: UserColors.textSecondary),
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
}

const _headerStyle = TextStyle(
    fontSize: 12, fontWeight: FontWeight.bold, color: UserColors.textPrimary);
const _cellStyle = TextStyle(fontSize: 12, color: UserColors.textPrimary);
