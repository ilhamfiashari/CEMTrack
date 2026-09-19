import 'package:smart_emission_tracker/imports.dart';

import '../../domain/models/login_log_entity.dart';

part 'login_log_response_model.freezed.dart';
part 'login_log_response_model.g.dart';

@freezed
abstract class LoginLogModel with _$LoginLogModel {
  const LoginLogModel._();

  const factory LoginLogModel({
    required int id,
    @JsonKey(name: 'ip_address') String? ipAddress,
    String? location,
    @JsonKey(name: 'user_agent') String? userAgent,
    @JsonKey(name: 'logged_in_at_label') required String loggedInAtLabel,
  }) = _LoginLogModel;

  factory LoginLogModel.fromJson(Map<String, dynamic> json) =>
      _$LoginLogModelFromJson(json);

  LoginLogEntity toEntity() => LoginLogEntity(
        id: id,
        ipAddress: ipAddress,
        location: location,
        userAgent: userAgent,
        loggedInAtLabel: loggedInAtLabel,
      );
}

@freezed
abstract class LoginLogUserModel with _$LoginLogUserModel {
  const factory LoginLogUserModel({
    required int id,
    required String name,
    required String email,
  }) = _LoginLogUserModel;

  factory LoginLogUserModel.fromJson(Map<String, dynamic> json) =>
      _$LoginLogUserModelFromJson(json);
}

@freezed
abstract class LoginLogPaginationModel with _$LoginLogPaginationModel {
  const factory LoginLogPaginationModel({
    @JsonKey(name: 'current_page') required int currentPage,
    @JsonKey(name: 'per_page') required int perPage,
    required int total,
    @JsonKey(name: 'last_page') required int lastPage,
  }) = _LoginLogPaginationModel;

  factory LoginLogPaginationModel.fromJson(Map<String, dynamic> json) =>
      _$LoginLogPaginationModelFromJson(json);
}

@freezed
abstract class LoginLogPageModel with _$LoginLogPageModel {
  const LoginLogPageModel._();

  const factory LoginLogPageModel({
    required LoginLogUserModel user,
    required List<LoginLogModel> data,
    required LoginLogPaginationModel pagination,
  }) = _LoginLogPageModel;

  factory LoginLogPageModel.fromJson(Map<String, dynamic> json) =>
      _$LoginLogPageModelFromJson(json);

  LoginLogPageEntity toEntity() => LoginLogPageEntity(
        userName: user.name,
        userEmail: user.email,
        items: data.map((e) => e.toEntity()).toList(),
        currentPage: pagination.currentPage,
        lastPage: pagination.lastPage,
        total: pagination.total,
      );
}
