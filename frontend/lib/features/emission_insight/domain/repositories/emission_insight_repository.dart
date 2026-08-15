import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/emission_insight_entity.dart';

abstract class EmissionInsightRepository {
  Future<Either<Failure, EmissionInsightEntity>> getInsight();

  Future<Either<Failure, EmissionInsightEntity>> updateInsight({
    required String title,
    required String description,
  });
}
