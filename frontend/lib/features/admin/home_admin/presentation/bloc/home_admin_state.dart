import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_dashboard_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_user_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_vehicle_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/ai_report_model.dart';
import 'package:smart_emission_tracker/imports.dart';

part 'home_admin_state.freezed.dart';

@freezed
abstract class HomeAdminState with _$HomeAdminState {
  const HomeAdminState._();

  const factory HomeAdminState({
    @Default(false) bool isLoading,
    @Default(false) bool isLoadingUser,
    @Default(false) bool isLoadingVehicle,
    @Default(false) bool isLoadingAiReport,
    AdminDashboardResponse? dashboardData,
    UserManagementResponse? usersData,
    AdminVehicleResponseModel? vehicleData,
    AiReportModel? aiReportData,
    List<UserData>? searchResults,
    String? errorMessage,

    // UI Filters
    @Default('weekly') String selectedPeriod,
    @Default('LSTM') String selectedModelType,
    int? selectedVehicleId,
  }) = _HomeAdminState;

  static HomeAdminState initial() => const HomeAdminState();
}
