import 'package:fpdart/fpdart.dart';
import 'package:image_picker/image_picker.dart';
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
      photo: params.photo,
      phone: params.phone,
      dateOfBirth: params.dateOfBirth,
      gender: params.gender,
      address: params.address,
    );
  }
}

class UpdateProfileParam {
  final String name;
  final XFile? photo;
  final String? phone;
  final String? dateOfBirth;
  final String? gender;
  final String? address;

  const UpdateProfileParam({
    required this.name,
    this.photo,
    this.phone,
    this.dateOfBirth,
    this.gender,
    this.address,
  });
}
