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
      id: map['id'] as int,
      title: map['title'] as String? ?? 'Tahukah Anda?',
      description: map['description'] as String? ?? '',
      sortOrder: (map['sort_order'] as num?)?.toInt() ?? 0,
      isActive: map['is_active'] as bool? ?? true,
    );
  }

  List<EmissionInsightEntity> _toEntityList(dynamic json) {
    final list = json as List<dynamic>? ?? const [];
    return list.map(_toEntity).toList();
  }

  @override
  Future<Either<Failure, List<EmissionInsightEntity>>> getInsights() async {
    try {
      final response = await remoteDataSource.getInsights();
      return Right(_toEntityList(response));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<EmissionInsightEntity>>>
      getAdminInsights() async {
    try {
      final response = await remoteDataSource.getAdminInsights();
      return Right(_toEntityList(response));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, EmissionInsightEntity>> createInsight({
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  }) async {
    try {
      final response = await remoteDataSource.createInsight(
        title: title,
        description: description,
        sortOrder: sortOrder,
        isActive: isActive,
      );
      return Right(_toEntity(response));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, EmissionInsightEntity>> updateInsight({
    required int id,
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  }) async {
    try {
      final response = await remoteDataSource.updateInsight(
        id: id,
        title: title,
        description: description,
        sortOrder: sortOrder,
        isActive: isActive,
      );
      return Right(_toEntity(response));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteInsight(int id) async {
    try {
      await remoteDataSource.deleteInsight(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
