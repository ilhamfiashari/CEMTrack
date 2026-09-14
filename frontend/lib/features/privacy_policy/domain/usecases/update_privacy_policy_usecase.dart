import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/privacy_policy_entity.dart';
import '../repositories/privacy_policy_repository.dart';

class UpdatePrivacyPolicyParams {
  final String content;

  UpdatePrivacyPolicyParams({required this.content});
}

class UpdatePrivacyPolicyUseCase
    implements UseCase<PrivacyPolicyEntity, UpdatePrivacyPolicyParams> {
  final PrivacyPolicyRepository repository;

  UpdatePrivacyPolicyUseCase(this.repository);

  @override
  Future<Either<Failure, PrivacyPolicyEntity>> call(
      UpdatePrivacyPolicyParams params) async {
    return await repository.updatePolicy(content: params.content);
  }
}
