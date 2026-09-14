import 'package:fpdart/fpdart.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../../../history/domain/repositories/history_repository.dart';
import '../entities/vehicle_emission_summary_entity.dart';

class GetVehicleEmissionSummaryParams {
  final String? vehicleId;
  final String? startDate;
  final String? endDate;

  GetVehicleEmissionSummaryParams({
    this.vehicleId,
    this.startDate,
    this.endDate,
  });
}

class GetVehicleEmissionSummaryUseCase
    implements
        UseCase<VehicleEmissionSummaryEntity, GetVehicleEmissionSummaryParams> {
  final HistoryRepository repository;

  GetVehicleEmissionSummaryUseCase(this.repository);

  @override
  Future<Either<Failure, VehicleEmissionSummaryEntity>> call(
      GetVehicleEmissionSummaryParams params) async {
    return await repository.getVehicleEmissionSummary(
      vehicleId: params.vehicleId,
      startDate: params.startDate,
      endDate: params.endDate,
    );
  }
}
