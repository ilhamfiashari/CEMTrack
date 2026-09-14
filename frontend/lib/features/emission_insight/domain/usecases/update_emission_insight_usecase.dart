import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/emission_insight_entity.dart';
import '../repositories/emission_insight_repository.dart';

class UpdateEmissionInsightParams {
  final int id;
  final String title;
  final String description;
  final int sortOrder;
  final bool isActive;

  UpdateEmissionInsightParams({
    required this.id,
    required this.title,
    required this.description,
    required this.sortOrder,
    required this.isActive,
  });
}

class UpdateEmissionInsightUseCase
    implements UseCase<EmissionInsightEntity, UpdateEmissionInsightParams> {
  final EmissionInsightRepository repository;

  UpdateEmissionInsightUseCase(this.repository);

  @override
  Future<Either<Failure, EmissionInsightEntity>> call(
      UpdateEmissionInsightParams params) async {
    return await repository.updateInsight(
      id: params.id,
      title: params.title,
      description: params.description,
      sortOrder: params.sortOrder,
      isActive: params.isActive,
    );
  }
}
