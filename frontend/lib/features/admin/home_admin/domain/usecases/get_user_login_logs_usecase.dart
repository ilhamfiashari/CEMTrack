import 'package:fpdart/fpdart.dart';

import '../../../../../core/error/failures.dart';
import '../models/login_log_entity.dart';
import '../repositories/admin_repository.dart';

class GetUserLoginLogsUseCase {
  final AdminRepository _repository;

  GetUserLoginLogsUseCase(this._repository);

  Future<Either<Failure, LoginLogPageEntity>> call({
    required int id,
    int? page,
  }) {
    return _repository.getUserLoginLogs(id: id, page: page);
  }
}
