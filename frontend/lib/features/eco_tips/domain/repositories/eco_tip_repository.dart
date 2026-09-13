import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/eco_tip_entity.dart';

abstract class EcoTipRepository {
  Future<Either<Failure, List<EcoTipEntity>>> getTips();

  Future<Either<Failure, List<EcoTipEntity>>> getAdminTips();

  Future<Either<Failure, EcoTipEntity>> createTip({
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  });

  Future<Either<Failure, EcoTipEntity>> updateTip({
    required int id,
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  });

  Future<Either<Failure, void>> deleteTip(int id);
}
