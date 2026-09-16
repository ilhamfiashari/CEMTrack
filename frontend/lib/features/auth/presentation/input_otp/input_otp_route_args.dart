import 'package:smart_emission_tracker/features/auth/domain/entities/otp_request_result.dart';

/// Data yang wajib dibawa dari tahap minta OTP ke tahap verifikasi.
class InputOtpRouteArgs {
  const InputOtpRouteArgs({required this.email, required this.otpRequest});

  final String email;
  final OtpRequestResult otpRequest;
}
