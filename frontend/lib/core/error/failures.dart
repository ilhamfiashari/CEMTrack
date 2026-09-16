abstract class Failure {
  final String message;
  Failure(this.message);
}

class ServerFailure extends Failure {
  ServerFailure(super.message);
}

/// Error khusus saat jatah permintaan OTP sudah habis. Waktu ini berasal dari
/// backend sehingga countdown tombol kirim ulang tidak memakai tebakan klien.
class OtpRequestLimitFailure extends ServerFailure {
  OtpRequestLimitFailure({
    required String message,
    required this.retryAfterSeconds,
  }) : super(message);

  final int retryAfterSeconds;
}

class CacheFailure extends Failure {
  CacheFailure(super.message);
}
