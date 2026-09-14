import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/emission_insight_entity.dart';

abstract class EmissionInsightRepository {
  Future<Either<Failure, List<EmissionInsightEntity>>> getInsights();

  Future<Either<Failure, List<EmissionInsightEntity>>> getAdminInsights();

  Future<Either<Failure, EmissionInsightEntity>> createInsight({
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  });

  Future<Either<Failure, EmissionInsightEntity>> updateInsight({
    required int id,
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  });

  Future<Either<Failure, void>> deleteInsight(int id);
}
