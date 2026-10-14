import 'package:fpdart/fpdart.dart';

import '../../../../../core/error/failures.dart';
import '../entities/active_session_entity.dart';
import '../repositories/security_repository.dart';

class GetActiveSessionsUseCase {
  final SecurityRepository repository;

  GetActiveSessionsUseCase(this.repository);

  Future<Either<Failure, ActiveSessionPageEntity>> call({
    int? page,
    int? userId,
  }) {
    return repository.getSessions(page: page, userId: userId);
  }
}
