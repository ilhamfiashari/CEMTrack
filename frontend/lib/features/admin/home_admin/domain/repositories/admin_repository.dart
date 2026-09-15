import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_vehicle_response_model.dart';
import 'package:smart_emission_tracker/imports.dart';
import '../../../../../core/error/failures.dart';
import '../models/admin_dashboard_response_model.dart';
import '../models/admin_user_response_model.dart';
import '../models/ai_report_model.dart';
import '../models/login_log_entity.dart';
import '../models/user_trip_entity.dart';

abstract class AdminRepository {
  Future<Either<Failure, AdminDashboardResponse>> getDashboardData({
    String? period,
    int? vehicleId,
  });

  Future<Either<Failure, UserManagementResponse>> getUsers({
    String? period,
    int? vehicleId,
    int? page,
    int? perPage,
  });

  Future<Either<Failure, UserManagementResponse>> searchUsers({
    required String query,
    String? period,
    int? vehicleId,
    CancelToken? cancelToken,
  });

  Future<Either<Failure, bool>> updateStatus({
    required int id,
    required bool isActive,
  });

  Future<Either<Failure, bool>> updateUserRole({
    required int id,
    required String role,
  });

  Future<Either<Failure, bool>> deleteUser({required int id});

  Future<Either<Failure, LoginLogPageEntity>> getUserLoginLogs({
    required int id,
    int? page,
  });

  Future<Either<Failure, List<UserTripEntity>>> getUserTrips({
    required int id,
  });

  Future<Either<Failure, List<UserTripEntity>>> getVehicleTrips({
    required int id,
  });

  Future<Either<Failure, AdminVehicleResponseModel>> getVehicles({
    required String? name,
    required String? status,
    CancelToken? cancelToken,
  });

  Future<Either<Failure, AdminVehicleResponseModel>> updateStatusVehicle({
    required int id,
    required bool isActive,
  });

  Future<Either<Failure, AdminVehicleResponseModel>> deleteVehicle(
      {required int id});

  Future<Either<Failure, AiReportModel>> getAiReport(
    String modelType, {
    String? period,
  });
}
