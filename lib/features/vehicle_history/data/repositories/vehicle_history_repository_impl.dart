import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/features/vehicle_history/data/models/vehicle_history_summary_model.dart';
import 'package:smart_emission_tracker/features/vehicle_history/data/models/vehicle_trip_history_model.dart';
import 'package:smart_emission_tracker/features/vehicle_history/data/remote_datasource/vehicle_history_remote_datasource.dart';
import 'package:smart_emission_tracker/features/vehicle_history/domain/entities/vehicle_history_summary_entity.dart';
import 'package:smart_emission_tracker/features/vehicle_history/domain/entities/vehicle_trip_history_entity.dart';
import 'package:smart_emission_tracker/features/vehicle_history/domain/repositories/vehicle_history_repository.dart';
import 'package:smart_emission_tracker/imports.dart';

class VehicleHistoryRepositoryImpl implements VehicleHistoryRepository {
  final VehicleHistoryRemoteDatasource remoteDatasource;

  const VehicleHistoryRepositoryImpl({required this.remoteDatasource});

  @override
  Future<Either<Failure, VehicleHistorySummaryEntity>> fetchVehicleHistory(
      {required String vehicleId,
      required String period,
      String? startDate,
      String? endDate}) async {
    try {
      final response = await remoteDatasource.fetchVehicleHistory(
        vehicleId: vehicleId,
        period: period,
        startDate: startDate,
        endDate: endDate,
      );
      final responseModel = VehicleHistorySummaryModel.fromJson(response);

      return Right(responseModel.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, VehicleTripHistoryPageEntity>>
      fetchVehicleHistoryDetail({
    required String vehicleId,
    required int page,
    int perPage = 10,
    String? search,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final response = await remoteDatasource.fetchVehicleHistoryDetail(
        vehicleId: vehicleId,
        page: page,
        perPage: perPage,
        search: search,
        startDate: startDate,
        endDate: endDate,
      );
      final responseModel = VehicleTripHistoryPageModel.fromJson(response);

      return Right(responseModel.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
