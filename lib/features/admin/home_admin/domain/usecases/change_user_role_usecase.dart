import 'package:smart_emission_tracker/imports.dart';
import '../../../../../core/error/failures.dart';
import '../repositories/admin_repository.dart';

class ChangeUserRoleUseCase {
  final AdminRepository _repository;

  ChangeUserRoleUseCase(this._repository);

  Future<Either<Failure, bool>> call({
    required int id,
    required String role,
  }) {
    return _repository.updateUserRole(id: id, role: role);
  }
}
