import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/vehicle_history/domain/entities/vehicle_history_summary_entity.dart';
import 'package:smart_emission_tracker/features/vehicle_history/domain/repositories/vehicle_history_repository.dart';

import '../../../../imports.dart';

class FetchVehicleHistoryUsecase
    implements UseCase<VehicleHistorySummaryEntity, FetchVehicleHistoryParam> {
  final VehicleHistoryRepository repository;

  const FetchVehicleHistoryUsecase({required this.repository});

  @override
  Future<Either<Failure, VehicleHistorySummaryEntity>> call(
      FetchVehicleHistoryParam params) {
    return repository.fetchVehicleHistory(
      vehicleId: params.vehicleId,
      period: params.period,
      startDate: params.startDate,
      endDate: params.endDate,
    );
  }
}

class FetchVehicleHistoryParam {
  final String vehicleId;
  final String period;
  final String? startDate;
  final String? endDate;

  const FetchVehicleHistoryParam({
    required this.vehicleId,
    required this.period,
    this.startDate,
    this.endDate,
  });
}
