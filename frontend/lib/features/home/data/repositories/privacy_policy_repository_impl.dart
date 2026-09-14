import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../privacy_policy/domain/entities/privacy_policy_entity.dart';
import '../../../privacy_policy/domain/repositories/privacy_policy_repository.dart';
import '../datasources/privacy_policy_remote_datasource.dart';

class PrivacyPolicyRepositoryImpl implements PrivacyPolicyRepository {
  final PrivacyPolicyRemoteDataSource remoteDataSource;

  PrivacyPolicyRepositoryImpl(this.remoteDataSource);

  PrivacyPolicyEntity _toEntity(dynamic json) {
    final map = json as Map<String, dynamic>;
    return PrivacyPolicyEntity(
      id: map['id'] as int,
      content: map['content'] as String? ?? '',
    );
  }

  @override
  Future<Either<Failure, PrivacyPolicyEntity>> getPolicy() async {
    try {
      final response = await remoteDataSource.getPolicy();
      if (response == null) {
        return Left(ServerFailure('Kebijakan privasi belum tersedia.'));
      }
      return Right(_toEntity(response));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PrivacyPolicyEntity>> updatePolicy({
    required String content,
  }) async {
    try {
      final response = await remoteDataSource.updatePolicy(content: content);
      return Right(_toEntity(response));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
