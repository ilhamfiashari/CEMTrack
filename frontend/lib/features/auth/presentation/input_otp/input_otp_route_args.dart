import 'package:smart_emission_tracker/features/auth/domain/entities/otp_request_result.dart';

/// Data yang wajib dibawa dari tahap minta OTP ke tahap verifikasi.
class InputOtpRouteArgs {
  const InputOtpRouteArgs({required this.email, required this.otpRequest});

  final String email;
  final OtpRequestResult otpRequest;
}

/// Data yang wajib dibawa dari tahap verifikasi ke tahap password baru.
class ChangePasswordRouteArgs {
  const ChangePasswordRouteArgs({
    required this.email,
    required this.resetToken,
  });

  final String email;

  /// Bukti dari server bahwa perangkat ini yang memasukkan kode OTP.
  final String resetToken;
}
