import '../../../../imports.dart';
import '../../domain/entities/vehicle_trip_history_entity.dart';

part 'vehicle_trip_history_state.freezed.dart';

@freezed
abstract class VehicleTripHistoryState with _$VehicleTripHistoryState {
  const factory VehicleTripHistoryState({
    @Default(false) bool isLoading,
    @Default('') String search,
    DateTime? startDate,
    DateTime? endDate,
    required VehicleTripHistoryPageEntity page,
    String? errorMessage,
  }) = _VehicleTripHistoryState;

  factory VehicleTripHistoryState.initial() => VehicleTripHistoryState(
        page: VehicleTripHistoryPageEntity.empty(),
      );
}
