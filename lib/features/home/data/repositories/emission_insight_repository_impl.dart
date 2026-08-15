import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../emission_insight/domain/entities/emission_insight_entity.dart';
import '../../../emission_insight/domain/repositories/emission_insight_repository.dart';
import '../datasources/emission_insight_remote_datasource.dart';

class EmissionInsightRepositoryImpl implements EmissionInsightRepository {
  final EmissionInsightRemoteDataSource remoteDataSource;

  EmissionInsightRepositoryImpl(this.remoteDataSource);

  EmissionInsightEntity _toEntity(dynamic json) {
    final map = json as Map<String, dynamic>;
    return EmissionInsightEntity(
      title: map['title'] as String? ?? 'Tahukah Anda?',
      description: map['description'] as String? ?? '',
    );
  }

  @override
  Future<Either<Failure, EmissionInsightEntity>> getInsight() async {
    try {
      final response = await remoteDataSource.getInsight();
      if (response == null) {
        return Left(ServerFailure('Insight belum tersedia.'));
      }
      return Right(_toEntity(response));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, EmissionInsightEntity>> updateInsight({
    required String title,
    required String description,
  }) async {
    try {
      final response = await remoteDataSource.updateInsight(
        title: title,
        description: description,
      );
      return Right(_toEntity(response));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
