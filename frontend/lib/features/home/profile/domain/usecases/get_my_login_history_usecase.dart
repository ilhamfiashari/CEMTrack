import 'package:fpdart/fpdart.dart';
import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/entities/login_history_entity.dart';
import 'package:smart_emission_tracker/shared/domain/repository/profile_repository.dart';

class GetMyLoginHistoryUseCase {
  final ProfileRepository repository;

  GetMyLoginHistoryUseCase(this.repository);

  Future<Either<Failure, LoginHistoryPageEntity>> call({int? page}) async {
    return await repository.getMyLoginHistory(page: page);
  }
}
