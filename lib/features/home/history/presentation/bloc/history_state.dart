import 'package:smart_emission_tracker/features/home/history/domain/entities/history_entity.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import 'package:smart_emission_tracker/imports.dart';

part 'history_state.freezed.dart';

@freezed
abstract class HistoryState with _$HistoryState {
  const factory HistoryState({
    @Default(false) bool isLoading,
    @Default(false) bool isLoadingFilter,
    @Default(false) bool isDeleteSuccess,
    HistoryEntity? history,
    HistoryRecapEntity? recap,
    List<VehicleRecapEntity>? vehicles,
    TrendRecapEntity? trends,
    String? errorMessage,
  }) = _HistoryState;

  factory HistoryState.initial() => const HistoryState();
}
