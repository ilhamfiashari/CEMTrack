import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/eco_tip_repository.dart';

class DeleteEcoTipUseCase implements UseCase<void, int> {
  final EcoTipRepository repository;

  DeleteEcoTipUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(int id) async {
    return await repository.deleteTip(id);
  }
}
