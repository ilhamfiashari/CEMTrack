import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/auth/domain/entities/otp_request_result.dart';
import 'package:smart_emission_tracker/features/auth/domain/repositories/auth_repository.dart';

import '../../../../imports.dart';

class RequestOtpUsecase implements UseCase<OtpRequestResult, String> {
  final AuthRepository repository;

  const RequestOtpUsecase({required this.repository});

  @override
  Future<Either<Failure, OtpRequestResult>> call(String params) {
    return repository.requestOtp(email: params);
  }
}
