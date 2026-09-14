import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/emission_insight_entity.dart';
import '../repositories/emission_insight_repository.dart';

class GetEmissionInsightsUseCase
    implements UseCase<List<EmissionInsightEntity>, NoParams> {
  final EmissionInsightRepository repository;

  GetEmissionInsightsUseCase(this.repository);

  @override
  Future<Either<Failure, List<EmissionInsightEntity>>> call(
      NoParams params) async {
    return await repository.getInsights();
  }
}
