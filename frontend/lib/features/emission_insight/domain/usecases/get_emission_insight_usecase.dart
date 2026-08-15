import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/emission_insight_entity.dart';
import '../repositories/emission_insight_repository.dart';

class GetEmissionInsightUseCase
    implements UseCase<EmissionInsightEntity, NoParams> {
  final EmissionInsightRepository repository;

  GetEmissionInsightUseCase(this.repository);

  @override
  Future<Either<Failure, EmissionInsightEntity>> call(NoParams params) async {
    return await repository.getInsight();
  }
}
