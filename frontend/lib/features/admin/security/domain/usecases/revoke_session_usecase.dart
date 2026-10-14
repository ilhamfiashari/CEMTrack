import 'package:fpdart/fpdart.dart';

import '../../../../../core/error/failures.dart';
import '../repositories/security_repository.dart';

class RevokeSessionUseCase {
  final SecurityRepository repository;

  RevokeSessionUseCase(this.repository);

  Future<Either<Failure, void>> call(int loginLogId) {
    return repository.revokeSession(loginLogId);
  }
}
