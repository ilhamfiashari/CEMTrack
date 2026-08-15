import 'package:smart_emission_tracker/imports.dart';
import '../../../../../core/error/failures.dart';
import '../repositories/admin_repository.dart';

class ChangeStatusUsersUseCase {
  final AdminRepository _repository;

  ChangeStatusUsersUseCase(this._repository);

  Future<Either<Failure, bool>> call({
    required int id,
    required bool isActive,
  }) {
    return _repository.updateStatus(id: id, isActive: isActive);
  }
}
