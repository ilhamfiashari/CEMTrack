import 'package:smart_emission_tracker/imports.dart';

part 'home_admin_event.freezed.dart';

@freezed
abstract class HomeAdminEvent with _$HomeAdminEvent {
  const factory HomeAdminEvent.getDashboardData({int? vehicleId}) =
      GetDashboardData;

  const factory HomeAdminEvent.getUsers({
    String? period,
    int? vehicleId,
    int? page,
  }) = GetUsers;

  const factory HomeAdminEvent.searchUsers({
    required String query,
    String? period,
    int? vehicleId,
  }) = SearchUsers;

  const factory HomeAdminEvent.changePeriod({required String period}) =
      ChangePeriod;

  const factory HomeAdminEvent.changeStatus({
    required int id,
    required bool isActive,
  }) = ChangeStatus;

  const factory HomeAdminEvent.deleteUser({required int id}) = DeleteUser;

  const factory HomeAdminEvent.changeUserRole({
    required int id,
    required String role,
  }) = ChangeUserRole;

  const factory HomeAdminEvent.getVehicles({String? name, String? status}) =
      GetVehicle;

  const factory HomeAdminEvent.changeStatusVehicle({
    required int id,
    required bool isActive,
  }) = ChangeStatusVehicle;

  const factory HomeAdminEvent.deleteVehicle({required int id}) = DeleteVehicle;

  const factory HomeAdminEvent.fetchAiReport({
    @Default('LSTM') String modelType,
  }) = FetchAiReport;
}
