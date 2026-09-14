import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/privacy_policy_entity.dart';
import '../repositories/privacy_policy_repository.dart';

class GetPrivacyPolicyUseCase
    implements UseCase<PrivacyPolicyEntity, NoParams> {
  final PrivacyPolicyRepository repository;

  GetPrivacyPolicyUseCase(this.repository);

  @override
  Future<Either<Failure, PrivacyPolicyEntity>> call(NoParams params) async {
    return await repository.getPolicy();
  }
}
