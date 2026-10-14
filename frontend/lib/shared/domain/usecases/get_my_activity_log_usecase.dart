import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../entities/activity_log_entity.dart';
import '../repository/activity_log_repository.dart';

class GetMyActivityLogUseCase {
  final ActivityLogRepository repository;

  GetMyActivityLogUseCase(this.repository);

  Future<Either<Failure, ActivityLogPageEntity>> call({
    int? page,
    String? type,
    String? device,
    int? days,
    String? q,
  }) async {
    return await repository.getMyActivityLog(
      page: page,
      type: type,
      device: device,
      days: days,
      q: q,
    );
  }
}
