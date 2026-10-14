import 'package:fpdart/fpdart.dart';

import '../../../../../core/error/failures.dart';
import '../entities/security_policy_entity.dart';
import '../repositories/security_repository.dart';

class UpdateSecurityPolicyUseCase {
  final SecurityRepository repository;

  UpdateSecurityPolicyUseCase(this.repository);

  Future<Either<Failure, SecurityPolicyEntity>> call(
    SecurityPolicyEntity policy,
  ) {
    return repository.updatePolicy(policy);
  }
}
