import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/eco_tip_entity.dart';
import '../repositories/eco_tip_repository.dart';

class UpdateEcoTipParams {
  final int id;
  final String title;
  final String description;
  final int sortOrder;
  final bool isActive;

  UpdateEcoTipParams({
    required this.id,
    required this.title,
    required this.description,
    required this.sortOrder,
    required this.isActive,
  });
}

class UpdateEcoTipUseCase
    implements UseCase<EcoTipEntity, UpdateEcoTipParams> {
  final EcoTipRepository repository;

  UpdateEcoTipUseCase(this.repository);

  @override
  Future<Either<Failure, EcoTipEntity>> call(
      UpdateEcoTipParams params) async {
    return await repository.updateTip(
      id: params.id,
      title: params.title,
      description: params.description,
      sortOrder: params.sortOrder,
      isActive: params.isActive,
    );
  }
}
