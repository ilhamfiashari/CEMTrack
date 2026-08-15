import 'package:smart_emission_tracker/imports.dart';

part 'weekly_event.freezed.dart';

@freezed
abstract class WeeklyEvent with _$WeeklyEvent {
  const factory WeeklyEvent.getReport({
    @Default('weekly') String period,
    String? date,
  }) = _GetReport;
}
