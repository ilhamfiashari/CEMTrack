import 'package:smart_emission_tracker/imports.dart';

part 'history_event.freezed.dart';

@freezed
abstract class HistoryEvent with _$HistoryEvent {
  const factory HistoryEvent.getHistory({
    @Default('daily') String period,
    String? date,
  }) = _GetHistory;

  const factory HistoryEvent.fetchRecap() = _FetchRecap;

  const factory HistoryEvent.filterTrend({
    required String period,
    required String vehicleId,
    String? startDate,
    String? endDate,
  }) = _FilterTrend;

  const factory HistoryEvent.deleteVehicle({required int vehicleId}) =
      _DeleteVehicle;
}
