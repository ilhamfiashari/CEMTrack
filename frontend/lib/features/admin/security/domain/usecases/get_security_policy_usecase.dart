import 'package:fpdart/fpdart.dart';

import '../../../../../core/error/failures.dart';
import '../entities/security_policy_entity.dart';
import '../repositories/security_repository.dart';

class GetSecurityPolicyUseCase {
  final SecurityRepository repository;

  GetSecurityPolicyUseCase(this.repository);

  Future<Either<Failure, SecurityPolicyEntity>> call() {
    return repository.getPolicy();
  }
}
