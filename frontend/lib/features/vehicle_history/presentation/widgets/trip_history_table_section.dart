import 'package:smart_emission_tracker/imports.dart';

import '../bloc/vehicle_trip_history_bloc.dart';
import '../bloc/vehicle_trip_history_event.dart';
import '../bloc/vehicle_trip_history_state.dart';

class TripHistoryTableSection extends StatefulWidget {
  final String vehicleId;

  const TripHistoryTableSection({super.key, required this.vehicleId});

  @override
  State<TripHistoryTableSection> createState() =>
      _TripHistoryTableSectionState();
}

class _TripHistoryTableSectionState extends State<TripHistoryTableSection> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<VehicleTripHistoryBloc>().add(
          VehicleTripHistoryEvent.fetch(vehicleId: widget.vehicleId),
        );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange(BuildContext context) async {
    final now = DateTime.now();
    final result = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 3),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: kPrimaryColor,
                ),
          ),
          child: child!,
        );
      },
    );

    if (result != null && context.mounted) {
      context.read<VehicleTripHistoryBloc>().add(
            VehicleTripHistoryEvent.filterDate(
              vehicleId: widget.vehicleId,
              startDate: result.start,
              endDate: result.end,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VehicleTripHistoryBloc, VehicleTripHistoryState>(
      builder: (context, state) {
        final hasFilter = state.search.isNotEmpty ||
            state.startDate != null ||
            state.endDate != null;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: kPrimaryColor.withAlpha(25),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.receipt_long_outlined,
                        color: kPrimaryColor, size: 18),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Riwayat Perjalanan',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Jam mulai/selesai, jarak, dan emisi CO2/CH4/N2O per perjalanan',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
              const SizedBox(height: 12),

              // Search & date filter row
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F7FB),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search,
                              size: 18, color: Colors.grey.shade500),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _searchCtrl,
                              style: const TextStyle(fontSize: 12),
                              decoration: InputDecoration(
                                isCollapsed: true,
                                border: InputBorder.none,
                                hintText: 'Cari tanggal (mis. 2026-08)',
                                hintStyle: TextStyle(
                                    fontSize: 12, color: Colors.grey.shade400),
                              ),
                              onSubmitted: (value) {
                                context.read<VehicleTripHistoryBloc>().add(
                                      VehicleTripHistoryEvent.search(
                                        vehicleId: widget.vehicleId,
                                        query: value.trim(),
                                      ),
                                    );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _pickDateRange(context),
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: state.startDate != null
                            ? kPrimaryColor.withAlpha(25)
                            : const Color(0xFFF5F7FB),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: state.startDate != null
                              ? kPrimaryColor
                              : Colors.grey.shade200,
                        ),
                      ),
                      child: Icon(
                        Icons.date_range_outlined,
                        size: 18,
                        color: state.startDate != null
                            ? kPrimaryColor
                            : Colors.grey.shade500,
                      ),
                    ),
                  ),
                ],
              ),

              if (hasFilter) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (state.startDate != null && state.endDate != null)
                      Expanded(
                        child: Text(
                          '${DateFormat('d MMM yyyy').format(state.startDate!)}'
                          ' - '
                          '${DateFormat('d MMM yyyy').format(state.endDate!)}',
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey.shade600),
                        ),
                      )
                    else
                      const Spacer(),
                    InkWell(
                      onTap: () {
                        _searchCtrl.clear();
                        context.read<VehicleTripHistoryBloc>().add(
                              VehicleTripHistoryEvent.clearFilters(
                                vehicleId: widget.vehicleId,
                              ),
                            );
                      },
                      child: const Row(
                        children: [
                          Icon(Icons.close, size: 12, color: colorDanger),
                          SizedBox(width: 2),
                          Text('Hapus Filter',
                              style:
                                  TextStyle(fontSize: 11, color: colorDanger)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 16),

              // Table
              _buildTable(state),

              const SizedBox(height: 12),
              _buildPagination(state),
            ],
          ),
        );
      },
    );
  }

  static const Color _co2Color = Color(0xFF00B050);
  static const Color _ch4Color = Color(0xFF2D74FF);
  static const Color _n2oColor = Color(0xFF673AB7);

  Widget _buildTable(VehicleTripHistoryState state) {
    return Stack(
      children: [
        Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: kPrimaryColor.withAlpha(15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text('Tanggal & Waktu', style: _headerStyle()),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text('Jarak (Km)',
                        textAlign: TextAlign.right, style: _headerStyle()),
                  ),
                ],
              ),
            ),
            if (state.page.items.isEmpty && !state.isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    'Tidak ada data perjalanan pada rentang ini.',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ),
              )
            else
              ...state.page.items.asMap().entries.map((entry) {
                final index = entry.key;
                final trip = entry.value;
                final hasTimeRange =
                    trip.startTime != null && trip.endTime != null;

                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    color:
                        index.isEven ? Colors.white : const Color(0xFFF8F9FB),
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade100),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  trip.dateLabel,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  hasTimeRange
                                      ? '${trip.startTime} - ${trip.endTime}'
                                      : 'Dicatat ${trip.recordedTime}',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade500),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              trip.distanceKm.toStringAsFixed(2),
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade700),
                            ),
                          ),
                        ],
                      ),
                      if (trip.startLocationName != null || trip.endLocationName != null) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(Icons.route_outlined, size: 12, color: Colors.grey.shade500),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '${trip.startLocationName ?? '-'} → ${trip.endLocationName ?? '-'}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _gasBadge('CO₂', trip.co2, _co2Color),
                          const SizedBox(width: 6),
                          _gasBadge('CH₄', trip.ch4, _ch4Color),
                          const SizedBox(width: 6),
                          _gasBadge('N₂O', trip.n2o, _n2oColor),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.speed_rounded,
                              size: 13, color: Colors.grey.shade500),
                          const SizedBox(width: 3),
                          Text(
                            '${trip.avgSpeedKmh.toStringAsFixed(1)} km/j',
                            style: TextStyle(
                                fontSize: 11, color: Colors.grey.shade600),
                          ),
                          const SizedBox(width: 8),
                          _trafficBadge(trip.trafficCondition),
                        ],
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
        if (state.isLoading)
          Positioned.fill(
            child: Container(
              color: Colors.white.withValues(alpha: 0.6),
              child: const Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Color _trafficColor(String condition) {
    switch (condition) {
      case 'Macet Parah':
        return colorDanger;
      case 'Macet Sedang':
        return Colors.orange;
      case 'Macet Rendah':
        return Colors.amber.shade800;
      case 'Tidak Macet':
        return colorSuccess;
      default:
        return Colors.grey;
    }
  }

  Widget _trafficBadge(String condition) {
    final color = _trafficColor(condition);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        condition,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _gasBadge(String label, double value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$label ${_formatEmission(value)}g',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildPagination(VehicleTripHistoryState state) {
    final page = state.page;
    if (page.total == 0) return const SizedBox.shrink();

    final canPrev = page.currentPage > 1;
    final canNext = page.currentPage < page.lastPage;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '${page.total} data - Halaman ${page.currentPage}/${page.lastPage}',
          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
        ),
        Row(
          children: [
            _pageArrow(
              icon: Icons.chevron_left,
              enabled: canPrev,
              onTap: () => context.read<VehicleTripHistoryBloc>().add(
                    VehicleTripHistoryEvent.fetch(
                      vehicleId: widget.vehicleId,
                      page: page.currentPage - 1,
                    ),
                  ),
            ),
            const SizedBox(width: 8),
            _pageArrow(
              icon: Icons.chevron_right,
              enabled: canNext,
              onTap: () => context.read<VehicleTripHistoryBloc>().add(
                    VehicleTripHistoryEvent.fetch(
                      vehicleId: widget.vehicleId,
                      page: page.currentPage + 1,
                    ),
                  ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _pageArrow({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: enabled ? kPrimaryColor : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon,
            size: 18, color: enabled ? Colors.white : Colors.grey.shade400),
      ),
    );
  }

  TextStyle _headerStyle() => const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: kPrimaryColor,
      );

  String _formatEmission(double value) {
    if (value == 0) return '0.0';
    if (value.abs() < 0.01) return value.toStringAsFixed(4);
    if (value.abs() < 1) return value.toStringAsFixed(3);
    return value.toStringAsFixed(2);
  }
}
