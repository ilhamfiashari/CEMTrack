import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/eco_tip_entity.dart';
import '../repositories/eco_tip_repository.dart';

class GetAdminEcoTipsUseCase
    implements UseCase<List<EcoTipEntity>, NoParams> {
  final EcoTipRepository repository;

  GetAdminEcoTipsUseCase(this.repository);

  @override
  Future<Either<Failure, List<EcoTipEntity>>> call(NoParams params) async {
    return await repository.getAdminTips();
  }
}
