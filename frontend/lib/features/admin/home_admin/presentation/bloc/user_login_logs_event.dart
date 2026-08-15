import 'package:smart_emission_tracker/imports.dart';

part 'user_login_logs_event.freezed.dart';

@freezed
abstract class UserLoginLogsEvent with _$UserLoginLogsEvent {
  const factory UserLoginLogsEvent.fetch({
    required int userId,
    @Default(1) int page,
  }) = _Fetch;
}
