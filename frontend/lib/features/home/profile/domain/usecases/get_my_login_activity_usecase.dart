import 'package:fpdart/fpdart.dart';
import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/entities/login_activity_entity.dart';
import 'package:smart_emission_tracker/shared/domain/repository/profile_repository.dart';

class GetMyLoginActivityUseCase
    implements UseCase<LoginActivityEntity?, NoParams> {
  final ProfileRepository repository;

  GetMyLoginActivityUseCase(this.repository);

  @override
  Future<Either<Failure, LoginActivityEntity?>> call(NoParams params) async {
    return await repository.getMyLoginActivity();
  }
}
