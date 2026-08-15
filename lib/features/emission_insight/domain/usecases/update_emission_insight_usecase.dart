import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/emission_insight_entity.dart';
import '../repositories/emission_insight_repository.dart';

class UpdateEmissionInsightParams {
  final String title;
  final String description;

  UpdateEmissionInsightParams({required this.title, required this.description});
}

class UpdateEmissionInsightUseCase
    implements UseCase<EmissionInsightEntity, UpdateEmissionInsightParams> {
  final EmissionInsightRepository repository;

  UpdateEmissionInsightUseCase(this.repository);

  @override
  Future<Either<Failure, EmissionInsightEntity>> call(
      UpdateEmissionInsightParams params) async {
    return await repository.updateInsight(
      title: params.title,
      description: params.description,
    );
  }
}
