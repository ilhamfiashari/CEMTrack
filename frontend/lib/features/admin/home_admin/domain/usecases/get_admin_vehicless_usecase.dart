import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_vehicle_response_model.dart';
import 'package:smart_emission_tracker/imports.dart';
import '../../../../../core/error/failures.dart';
import '../repositories/admin_repository.dart';

class GetAdminVehiclesUseCase {
  final AdminRepository _repository;

  GetAdminVehiclesUseCase(this._repository);

  Future<Either<Failure, AdminVehicleResponseModel>> call({
    String? name,
    String? status,
    CancelToken? cancelToken,
  }) {
    return _repository.getVehicles(
      name: name,
      status: status,
      cancelToken: cancelToken,
    );
  }
}
