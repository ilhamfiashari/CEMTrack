import 'package:fpdart/fpdart.dart';

import '../../../../../core/error/failures.dart';
import '../entities/security_stats_entity.dart';
import '../repositories/security_repository.dart';

class GetSecurityStatsUseCase {
  final SecurityRepository repository;

  GetSecurityStatsUseCase(this.repository);

  Future<Either<Failure, SecurityStatsEntity>> call() {
    return repository.getStats();
  }
}
