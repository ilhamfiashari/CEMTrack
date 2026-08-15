import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/auth/domain/repositories/auth_repository.dart';

import '../../../../imports.dart';

class SubmitOtpUsecase implements UseCase<String, SubmitOtpParams> {
  final AuthRepository repository;

  const SubmitOtpUsecase({required this.repository});

  @override
  Future<Either<Failure, String>> call(SubmitOtpParams params) {
    return repository.submitOtp(
      email: params.email,
      otp: params.otp,
    );
  }
}

class SubmitOtpParams {
  final String email;
  final String otp;

  const SubmitOtpParams({required this.email, required this.otp});
}
