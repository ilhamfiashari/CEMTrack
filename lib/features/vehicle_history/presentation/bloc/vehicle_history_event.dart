import '../../../../imports.dart';

part 'vehicle_history_event.freezed.dart';

@freezed
abstract class VehicleHistoryEvent with _$VehicleHistoryEvent {
  const factory VehicleHistoryEvent.getVehicleHistory({
    required String vehicleId,
    @Default('weekly') String period,
  }) = _GetVehicleHistory;

  const factory VehicleHistoryEvent.filterPeriod({
    required String vehicleId,
  }) = _FilterPeriod;

  const factory VehicleHistoryEvent.setFilter({
    required String period,
    String? startDate,
    String? endDate,
  }) = _SetFilter;
}
