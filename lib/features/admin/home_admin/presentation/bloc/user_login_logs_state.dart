import 'package:smart_emission_tracker/imports.dart';

import '../../domain/models/login_log_entity.dart';

part 'user_login_logs_state.freezed.dart';

@freezed
abstract class UserLoginLogsState with _$UserLoginLogsState {
  const factory UserLoginLogsState({
    @Default(false) bool isLoading,
    String? errorMessage,
    required LoginLogPageEntity page,
  }) = _UserLoginLogsState;

  factory UserLoginLogsState.initial() =>
      UserLoginLogsState(page: LoginLogPageEntity.empty());
}
