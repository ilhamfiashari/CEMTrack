import 'package:fpdart/fpdart.dart';

import '../../../../../core/error/failures.dart';
import '../repositories/admin_repository.dart';

class DeleteUsersUseCase {
  final AdminRepository _repository;

  DeleteUsersUseCase(this._repository);

  Future<Either<Failure, bool>> call({required int id}) {
    return _repository.deleteUser(id: id);
  }
}
