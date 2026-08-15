import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/auth/domain/repositories/auth_repository.dart';

import '../../../../imports.dart';

class UpdatePasswordUsecase implements UseCase<String, UpdatePasswordParams> {
  final AuthRepository repository;

  const UpdatePasswordUsecase({required this.repository});

  @override
  Future<Either<Failure, String>> call(UpdatePasswordParams params) {
    return repository.updatePassword(
      currentPassword: params.currentPassword,
      newPassword: params.newPassword,
      confirmPassword: params.confirmPassword,
    );
  }
}

class UpdatePasswordParams {
  final String currentPassword;
  final String newPassword;
  final String confirmPassword;

  const UpdatePasswordParams({
    required this.currentPassword,
    required this.newPassword,
    required this.confirmPassword,
  });
}
