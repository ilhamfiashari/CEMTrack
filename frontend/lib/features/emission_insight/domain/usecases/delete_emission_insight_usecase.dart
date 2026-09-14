import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/emission_insight_repository.dart';

class DeleteEmissionInsightUseCase implements UseCase<void, int> {
  final EmissionInsightRepository repository;

  DeleteEmissionInsightUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(int id) async {
    return await repository.deleteInsight(id);
  }
}
