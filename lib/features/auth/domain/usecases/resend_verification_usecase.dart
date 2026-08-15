import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/auth/domain/repositories/auth_repository.dart';

import '../../../../imports.dart';

class ResendVerificationUsecase implements UseCase<String, String> {
  final AuthRepository repository;

  const ResendVerificationUsecase({required this.repository});

  @override
  Future<Either<Failure, String>> call(String params) {
    return repository.resendVerificationEmail(email: params);
  }
}
