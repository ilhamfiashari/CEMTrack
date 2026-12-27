import 'package:smart_emission_tracker/imports.dart';

import '../../../trip_detail/presentation/trip_detail_dialog.dart';
import '../../domain/entities/vehicle_trip_history_entity.dart';
import '../bloc/vehicle_trip_history_bloc.dart';
import '../bloc/vehicle_trip_history_event.dart';
import '../bloc/vehicle_trip_history_state.dart';

/// Perjalanan satu kendaraan; satu baris membuka detail rutenya.
class TripHistoryTableSection extends StatefulWidget {
  const TripHistoryTableSection({super.key, required this.vehicleId});

  final String vehicleId;

  @override
  State<TripHistoryTableSection> createState() =>
      _TripHistoryTableSectionState();
}

class _TripHistoryTableSectionState extends State<TripHistoryTableSection> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetch(1);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _add(VehicleTripHistoryEvent event) =>
      context.read<VehicleTripHistoryBloc>().add(event);

  void _fetch(int page) => _add(
    VehicleTripHistoryEvent.fetch(vehicleId: widget.vehicleId, page: page),
  );

  Future<void> _pickRange(DateTimeRange? current) async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 3),
      lastDate: now,
      initialDateRange: current,
    );
    if (range == null || !mounted) return;
    _add(
      VehicleTripHistoryEvent.filterDate(
        vehicleId: widget.vehicleId,
        startDate: range.start,
        endDate: range.end,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    return BlocBuilder<VehicleTripHistoryBloc, VehicleTripHistoryState>(
      builder: (context, state) {
        final page = state.page;
        final start = state.startDate;
        final end = state.endDate;
        final range = start == null || end == null
            ? null
            : DateTimeRange(start: start, end: end);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.historyTitle, style: appPanelTitleStyle(p)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                SizedBox(
                  width: 260,
                  child: AppSearchField(
                    controller: _search,
                    hint: l10n.tripSearchDateHint,
                    onSubmitted: (value) => _add(
                      VehicleTripHistoryEvent.search(
                        vehicleId: widget.vehicleId,
                        query: value.trim(),
                      ),
                    ),
                  ),
                ),
                AppDateRangeButton(
                  range: range,
                  emptyLabel: l10n.adminAllDates,
                  onPick: () => _pickRange(range),
                  onClear: () => _add(
                    VehicleTripHistoryEvent.filterDate(
                      vehicleId: widget.vehicleId,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            AppListBody(
              isLoading: state.isLoading && page.items.isEmpty,
              hasError: state.errorMessage != null,
              isEmpty: page.items.isEmpty,
              emptyText: l10n.tripNoDataInRange,
              onRetry: () => _fetch(page.currentPage),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 150),
                opacity: state.isLoading ? .45 : 1,
                child: Column(
                  children: [
                    for (final (i, trip) in page.items.indexed) ...[
                      if (i > 0) const Divider(),
                      _TripRow(trip: trip),
                    ],
                  ],
                ),
              ),
            ),
            if (page.lastPage > 1)
              AppPager(
                page: page.currentPage,
                lastPage: page.lastPage,
                onChanged: _fetch,
              ),
          ],
        );
      },
    );
  }
}

class _TripRow extends StatelessWidget {
  const _TripRow({required this.trip});

  final VehicleTripEntity trip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final small = TextStyle(
      color: p.inkSoft,
      fontSize: 13,
      height: 1.5,
      fontFeatures: AppPalette.figures,
    );
    final strong = small.copyWith(
      color: p.ink,
      fontSize: 14,
      fontWeight: FontWeight.w600,
    );
    final time = trip.startTime != null && trip.endTime != null
        ? '${trip.startTime}–${trip.endTime}'
        : l10n.tripRecordedAt(trip.recordedTime);
    final hasRoute =
        trip.startLocationName != null || trip.endLocationName != null;
    final traffic = switch (trip.trafficCondition) {
      'Macet Parah' => l10n.measurementTrafficHeavy,
      'Macet Sedang' => l10n.measurementTrafficMedium,
      'Macet Rendah' => l10n.measurementTrafficLow,
      'Tidak Macet' => l10n.measurementTrafficNone,
      final other => other,
    };
    return InkWell(
      onTap: () => TripDetailDialog.show(context, tripId: trip.id),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${trip.dateLabel}, $time', style: strong),
                  if (hasRoute)
                    Text(
                      '${trip.startLocationName ?? '-'} → '
                      '${trip.endLocationName ?? '-'}',
                      style: small,
                    ),
                  Text(
                    'CO₂ ${formatMass(trip.co2)} · CH₄ ${formatMass(trip.ch4)}'
                    ' · N₂O ${formatMass(trip.n2o)}',
                    style: small.copyWith(color: p.inkFaint),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(formatMass(trip.totalEmission), style: strong),
                Text(
                  '${trip.distanceKm.toStringAsFixed(2)} km · '
                  '${trip.avgSpeedKmh.toStringAsFixed(0)} '
                  '${l10n.speedUnitShort}',
                  style: small,
                ),
                Text(traffic, style: small.copyWith(color: p.inkFaint)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
