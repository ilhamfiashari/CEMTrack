import '../../../../imports.dart';

part 'vehicle_trip_history_event.freezed.dart';

@freezed
abstract class VehicleTripHistoryEvent with _$VehicleTripHistoryEvent {
  const factory VehicleTripHistoryEvent.fetch({
    required String vehicleId,
    @Default(1) int page,
  }) = _Fetch;

  const factory VehicleTripHistoryEvent.search({
    required String vehicleId,
    required String query,
  }) = _Search;

  const factory VehicleTripHistoryEvent.filterDate({
    required String vehicleId,
    DateTime? startDate,
    DateTime? endDate,
  }) = _FilterDate;

  const factory VehicleTripHistoryEvent.clearFilters({
    required String vehicleId,
  }) = _ClearFilters;
}
