import 'package:smart_emission_tracker/features/vehicle_history/domain/entities/vehicle_history_summary_entity.dart';
import 'package:smart_emission_tracker/features/vehicle_history/domain/entities/vehicle_trip_history_entity.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../../../core/error/failures.dart';

abstract class VehicleHistoryRepository {
  Future<Either<Failure, VehicleHistorySummaryEntity>> fetchVehicleHistory({
    required String vehicleId,
    required String period,
    String? startDate,
    String? endDate,
  });

  Future<Either<Failure, VehicleTripHistoryPageEntity>>
      fetchVehicleHistoryDetail({
    required String vehicleId,
    required int page,
    int perPage = 10,
    String? search,
    String? startDate,
    String? endDate,
  });
}
