import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/privacy_policy_entity.dart';

abstract class PrivacyPolicyRepository {
  Future<Either<Failure, PrivacyPolicyEntity>> getPolicy();

  Future<Either<Failure, PrivacyPolicyEntity>> updatePolicy({
    required String content,
  });
}
