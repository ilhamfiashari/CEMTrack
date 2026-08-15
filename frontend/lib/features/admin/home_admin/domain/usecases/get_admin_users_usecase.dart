import 'package:smart_emission_tracker/imports.dart';
import '../../../../../core/error/failures.dart';
import '../models/admin_user_response_model.dart';
import '../repositories/admin_repository.dart';

class GetAdminUsersUseCase {
  final AdminRepository _repository;

  GetAdminUsersUseCase(this._repository);

  Future<Either<Failure, UserManagementResponse>> call({
    String? period,
    int? vehicleId,
    int? page,
    int? perPage,
  }) {
    return _repository.getUsers(
      period: period,
      vehicleId: vehicleId,
      page: page,
      perPage: perPage,
    );
  }
}
