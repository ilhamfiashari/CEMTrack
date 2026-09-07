import 'package:fpdart/fpdart.dart';
import 'package:smart_emission_tracker/features/home/data/models/history_recap_response_model.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import '../../../../core/error/failures.dart';
import '../../history/domain/entities/history_entity.dart';
import '../../history/domain/repositories/history_repository.dart';
import '../datasources/history_remote_datasource.dart';
import '../models/history_response_model.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  final HistoryRemoteDataSource remoteDataSource;

  HistoryRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, HistoryEntity>> getHistory({
    required String period,
    String? date,
  }) async {
    try {
      final response = await remoteDataSource.getHistory(
        period: period,
        date: date,
      );
      return Right(HistoryResponseModel.fromJson(response).toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, HistoryRecapEntity>> fetchRecap({
    required String period,
    required String vehicleId,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final response = await remoteDataSource.fetchRecap(
        period: period,
        vehicleId: vehicleId,
        startDate: startDate,
        endDate: endDate,
      );

      return Right(HistoryRecapResponseModel.fromJson(response).toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteVehicle({required int vehicleId}) async {
    try {
      await remoteDataSource.deleteVehicle(vehicleId: vehicleId);

      return const Right(true);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
