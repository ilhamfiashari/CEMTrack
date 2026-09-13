import 'package:fpdart/fpdart.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import '../../../../../core/error/failures.dart';
import '../entities/history_entity.dart';
import '../entities/trip_history_entity.dart';
import '../../../statistics/domain/entities/vehicle_emission_summary_entity.dart';

abstract class HistoryRepository {
  Future<Either<Failure, HistoryEntity>> getHistory({
    required String period,
    String? date,
  });

  Future<Either<Failure, HistoryRecapEntity>> fetchRecap({
    required String period,
    required String vehicleId,
    String? startDate,
    String? endDate,
  });

  Future<Either<Failure, bool>> deleteVehicle({required int vehicleId});

  Future<Either<Failure, TripHistoryPageEntity>> getTripList({
    required int page,
    required int perPage,
    required String sort,
    String? vehicleId,
    String? startDate,
    String? endDate,
    String? query,
  });

  Future<Either<Failure, VehicleEmissionSummaryEntity>>
      getVehicleEmissionSummary({
    String? vehicleId,
    String? startDate,
    String? endDate,
  });
}
