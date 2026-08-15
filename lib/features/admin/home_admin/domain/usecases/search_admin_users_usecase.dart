import 'package:smart_emission_tracker/imports.dart';
import '../../../../../core/error/failures.dart';
import '../models/admin_user_response_model.dart';
import '../repositories/admin_repository.dart';

class SearchAdminUsersUseCase {
  final AdminRepository _repository;

  SearchAdminUsersUseCase(this._repository);

  Future<Either<Failure, UserManagementResponse>> call({
    required String query,
    String? period,
    int? vehicleId,
    CancelToken? cancelToken,
  }) {
    return _repository.searchUsers(
      query: query,
      period: period,
      vehicleId: vehicleId,
      cancelToken: cancelToken,
    );
  }
}
