import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/emission_insight_entity.dart';
import '../repositories/emission_insight_repository.dart';

class CreateEmissionInsightParams {
  final String title;
  final String description;
  final int sortOrder;
  final bool isActive;

  CreateEmissionInsightParams({
    required this.title,
    required this.description,
    this.sortOrder = 0,
    this.isActive = true,
  });
}

class CreateEmissionInsightUseCase
    implements UseCase<EmissionInsightEntity, CreateEmissionInsightParams> {
  final EmissionInsightRepository repository;

  CreateEmissionInsightUseCase(this.repository);

  @override
  Future<Either<Failure, EmissionInsightEntity>> call(
      CreateEmissionInsightParams params) async {
    return await repository.createInsight(
      title: params.title,
      description: params.description,
      sortOrder: params.sortOrder,
      isActive: params.isActive,
    );
  }
}
