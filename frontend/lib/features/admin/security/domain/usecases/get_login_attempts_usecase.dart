import 'package:fpdart/fpdart.dart';

import '../../../../../core/error/failures.dart';
import '../entities/login_attempt_entity.dart';
import '../repositories/security_repository.dart';

class GetLoginAttemptsUseCase {
  final SecurityRepository repository;

  GetLoginAttemptsUseCase(this.repository);

  Future<Either<Failure, LoginAttemptPageEntity>> call({
    int? page,
    bool? successful,
    int? days,
  }) {
    return repository.getLoginAttempts(
      page: page,
      successful: successful,
      days: days,
    );
  }
}
