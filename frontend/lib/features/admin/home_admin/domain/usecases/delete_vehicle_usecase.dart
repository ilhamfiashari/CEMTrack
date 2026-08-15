import 'package:fpdart/fpdart.dart';

import '../../../../../core/error/failures.dart';
import '../models/admin_vehicle_response_model.dart';
import '../repositories/admin_repository.dart';

class DeleteAdminVehicleUseCase {
  final AdminRepository _repository;

  DeleteAdminVehicleUseCase(this._repository);

  Future<Either<Failure, AdminVehicleResponseModel>> call({required int id}) {
    return _repository.deleteVehicle(id: id);
  }
}
