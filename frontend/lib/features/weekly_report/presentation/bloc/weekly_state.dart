import 'package:smart_emission_tracker/features/home/history/domain/entities/history_entity.dart';
import 'package:smart_emission_tracker/imports.dart';

part 'weekly_state.freezed.dart';

@freezed
abstract class WeeklyState with _$WeeklyState {
  const factory WeeklyState({
    @Default(false) bool isLoading,
    HistoryEntity? history,
    String? errorMessage,
  }) = _WeeklyState;

  factory WeeklyState.initial() => const WeeklyState();
}
