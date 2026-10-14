import 'package:fpdart/fpdart.dart';
import 'package:smart_emission_tracker/shared/domain/entities/activity_log_entity.dart';

import '../../../../../core/error/failures.dart';
import '../repositories/security_repository.dart';

class GetSecurityActivityUseCase {
  final SecurityRepository repository;

  GetSecurityActivityUseCase(this.repository);

  Future<Either<Failure, ActivityLogPageEntity>> call({int? page}) {
    return repository.getSecurityActivity(page: page);
  }
}
