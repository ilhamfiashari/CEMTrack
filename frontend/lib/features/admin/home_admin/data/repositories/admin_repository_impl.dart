import 'package:smart_emission_tracker/features/admin/home_admin/data/datasources/admin_remote_data_source.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_dashboard_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_user_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_vehicle_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/ai_report_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/login_log_entity.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/user_trip_entity.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/data/models/login_log_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/repositories/admin_repository.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../../../../core/error/failures.dart';

class AdminRepositoryImpl implements AdminRepository {
  final AdminRemoteDataSource _remoteDataSource;

  AdminRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, AdminDashboardResponse>> getDashboardData({
    String? period,
    int? vehicleId,
  }) async {
    try {
      final response = await _remoteDataSource.getDashboardData(
        period: period,
        vehicleId: vehicleId,
      );
      return Right(AdminDashboardResponse.fromJson(response));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserManagementResponse>> getUsers({
    String? period,
    int? vehicleId,
    int? page,
    int? perPage,
  }) async {
    try {
      final response = await _remoteDataSource.getUsers(
        period: period,
        vehicleId: vehicleId,
        page: page,
        perPage: perPage,
      );
      return Right(UserManagementResponse.fromJson(response));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserManagementResponse>> searchUsers({
    required String query,
    String? period,
    int? vehicleId,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _remoteDataSource.searchUsers(
        query: query,
        period: period,
        vehicleId: vehicleId,
        cancelToken: cancelToken,
      );
      return Right(UserManagementResponse.fromJson(response));
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> updateStatus(
      {required int id, required bool isActive}) async {
    try {
      await _remoteDataSource.updateStatus(id: id, isActive: isActive);
      return const Right(true);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> updateUserRole(
      {required int id, required String role}) async {
    try {
      await _remoteDataSource.updateUserRole(id: id, role: role);
      return const Right(true);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteUser({required int id}) async {
    try {
      await _remoteDataSource.deleteUser(id: id);
      return const Right(true);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, LoginLogPageEntity>> getUserLoginLogs({
    required int id,
    int? page,
  }) async {
    try {
      final response =
          await _remoteDataSource.getUserLoginLogs(id: id, page: page);
      final model = LoginLogPageModel.fromJson(response);
      return Right(model.toEntity());
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<UserTripEntity>>> getUserTrips({
    required int id,
  }) async {
    try {
      final response = await _remoteDataSource.getUserTrips(id: id);
      final list = (response['data'] as List<dynamic>? ?? []).map((json) {
        final map = json as Map<String, dynamic>;
        return UserTripEntity(
          id: map['id'] as int,
          date: map['date'] as String?,
          startLocationName: map['start_location_name'] as String?,
          endLocationName: map['end_location_name'] as String?,
          vehicleName: map['vehicle_name'] as String?,
          distanceKm: (map['distance_km'] as num?)?.toDouble() ?? 0.0,
          co2Gram: (map['co2_g'] as num?)?.toDouble() ?? 0.0,
          ch4Gram: (map['ch4_g'] as num?)?.toDouble() ?? 0.0,
          n2oGram: (map['n2o_g'] as num?)?.toDouble() ?? 0.0,
        );
      }).toList();
      return Right(list);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<UserTripEntity>>> getVehicleTrips({
    required int id,
  }) async {
    try {
      final response = await _remoteDataSource.getVehicleTrips(id: id);
      final list = (response['data'] as List<dynamic>? ?? []).map((json) {
        final map = json as Map<String, dynamic>;
        return UserTripEntity(
          id: map['id'] as int,
          date: map['date'] as String?,
          startLocationName: map['start_location_name'] as String?,
          endLocationName: map['end_location_name'] as String?,
          distanceKm: (map['distance_km'] as num?)?.toDouble() ?? 0.0,
          co2Gram: (map['co2_g'] as num?)?.toDouble() ?? 0.0,
          ch4Gram: (map['ch4_g'] as num?)?.toDouble() ?? 0.0,
          n2oGram: (map['n2o_g'] as num?)?.toDouble() ?? 0.0,
        );
      }).toList();
      return Right(list);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AdminVehicleResponseModel>> getVehicles({
    required String? name,
    required String? status,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _remoteDataSource.getVehicles(
        name: name,
        status: status,
        cancelToken: cancelToken,
      );
      return Right(AdminVehicleResponseModel.fromJson(response));
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AdminVehicleResponseModel>> updateStatusVehicle(
      {required int id, required bool isActive}) async {
    try {
      final response = await _remoteDataSource.updateStatusVehicle(
          id: id, isActive: isActive);
      return Right(AdminVehicleResponseModel.fromJson(response));
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AdminVehicleResponseModel>> deleteVehicle(
      {required int id}) async {
    try {
      final response = await _remoteDataSource.deleteVehicle(id: id);
      return Right(AdminVehicleResponseModel.fromJson(response));
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        rethrow;
      }
      return Left(ServerFailure(e.toString()));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AiReportModel>> getAiReport(
    String modelType, {
    String? period,
  }) async {
    try {
      // Web, Android, dan iOS memakai satu jalur inferensi yang sama.
      // Aplikasi hanya mengirim token login admin ke Laravel; token internal
      // FastAPI tidak pernah disimpan atau dikirim ke perangkat pengguna.
      final report = await _remoteDataSource.getAiReport(
        modelType: modelType,
        period: period,
      );
      return Right(AiReportModel.fromJson(report));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
