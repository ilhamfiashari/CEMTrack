import 'package:fpdart/fpdart.dart';
import 'package:smart_emission_tracker/shared/domain/repository/profile_repository.dart';
import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../../features/auth/domain/entities/user_entity.dart';

class UpdateProfileUsecase implements UseCase<UserEntity, UpdateProfileParam> {
  final ProfileRepository repository;

  UpdateProfileUsecase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(UpdateProfileParam params) async {
    return await repository.updateProfile(
      name: params.name,
      photoPath: params.photoPath,
    );
  }
}

class UpdateProfileParam {
  final String name;
  final String? photoPath;

  const UpdateProfileParam({
    required this.name,
    this.photoPath,
  });
}
