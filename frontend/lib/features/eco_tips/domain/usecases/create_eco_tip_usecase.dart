import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/eco_tip_entity.dart';
import '../repositories/eco_tip_repository.dart';

class CreateEcoTipParams {
  final String title;
  final String description;
  final int sortOrder;
  final bool isActive;

  CreateEcoTipParams({
    required this.title,
    required this.description,
    this.sortOrder = 0,
    this.isActive = true,
  });
}

class CreateEcoTipUseCase
    implements UseCase<EcoTipEntity, CreateEcoTipParams> {
  final EcoTipRepository repository;

  CreateEcoTipUseCase(this.repository);

  @override
  Future<Either<Failure, EcoTipEntity>> call(
      CreateEcoTipParams params) async {
    return await repository.createTip(
      title: params.title,
      description: params.description,
      sortOrder: params.sortOrder,
      isActive: params.isActive,
    );
  }
}
