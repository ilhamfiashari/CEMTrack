import 'package:smart_emission_tracker/imports.dart';
import '../../../../../core/error/failures.dart';
import '../models/admin_vehicle_response_model.dart';
import '../repositories/admin_repository.dart';

class ChangeStatusVehicleUseCase {
  final AdminRepository _repository;

  ChangeStatusVehicleUseCase(this._repository);

  Future<Either<Failure, AdminVehicleResponseModel>> call({
    required int id,
    required bool isActive,
  }) {
    return _repository.updateStatusVehicle(id: id, isActive: isActive);
  }
}
