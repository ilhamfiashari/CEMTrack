import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/vehicle_history/domain/entities/vehicle_trip_history_entity.dart';
import 'package:smart_emission_tracker/features/vehicle_history/domain/repositories/vehicle_history_repository.dart';

import '../../../../imports.dart';

class FetchVehicleHistoryDetailUsecase
    implements
        UseCase<VehicleTripHistoryPageEntity, FetchVehicleHistoryDetailParam> {
  final VehicleHistoryRepository repository;

  const FetchVehicleHistoryDetailUsecase({required this.repository});

  @override
  Future<Either<Failure, VehicleTripHistoryPageEntity>> call(
      FetchVehicleHistoryDetailParam params) {
    return repository.fetchVehicleHistoryDetail(
      vehicleId: params.vehicleId,
      page: params.page,
      perPage: params.perPage,
      search: params.search,
      startDate: params.startDate,
      endDate: params.endDate,
    );
  }
}

class FetchVehicleHistoryDetailParam {
  final String vehicleId;
  final int page;
  final int perPage;
  final String? search;
  final String? startDate;
  final String? endDate;

  const FetchVehicleHistoryDetailParam({
    required this.vehicleId,
    this.page = 1,
    this.perPage = 10,
    this.search,
    this.startDate,
    this.endDate,
  });
}
