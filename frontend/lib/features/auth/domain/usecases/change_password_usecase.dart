import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/auth/domain/repositories/auth_repository.dart';

import '../../../../imports.dart';

class ChangePasswordUsecase implements UseCase<String, ChangePasswordParams> {
  final AuthRepository repository;

  const ChangePasswordUsecase({required this.repository});

  @override
  Future<Either<Failure, String>> call(ChangePasswordParams params) {
    return repository.changePassword(
      email: params.email,
      resetToken: params.resetToken,
      password: params.password,
      confirmPassword: params.confirmPassword,
    );
  }
}

class ChangePasswordParams {
  final String email;
  final String resetToken;
  final String password;
  final String confirmPassword;

  const ChangePasswordParams({
    required this.email,
    required this.resetToken,
    required this.password,
    required this.confirmPassword,
  });
}
