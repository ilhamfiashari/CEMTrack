import '../../../../imports.dart';
import '../../domain/entities/vehicle_history_summary_entity.dart';

part 'vehicle_history_state.freezed.dart';

@freezed
abstract class VehicleHistoryState with _$VehicleHistoryState {
  const factory VehicleHistoryState({
    @Default(false) bool isLoading,
    @Default(false) bool isLoadingFilter,
    @Default('weekly') String selectedPeriod,
    @Default(null) String? startDate,
    @Default(null) String? endDate,
    required VehicleHistorySummaryEntity summaryData,
    String? errorMessage,
  }) = _VehicleHistoryState;

  factory VehicleHistoryState.initial() => VehicleHistoryState(
        isLoading: false,
        isLoadingFilter: false,
        summaryData: VehicleHistorySummaryEntity.empty(),
        errorMessage: null,
      );
}
