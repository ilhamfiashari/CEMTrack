import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/otp_request_result.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login({
    required String email,
    String? password,
    required String authType,
    String? idToken,
    String? provider,
    String? providerId,
    String? name,
    String? userName,
  });

  /// Registrasi tidak lagi mengembalikan UserEntity/token - akun baru harus
  /// verifikasi email dulu (klik link yang dikirim) sebelum bisa login.
  /// Nilai balik adalah pesan sukses dari server untuk ditampilkan ke
  /// pengguna.
  Future<Either<Failure, String>> register({
    required String name,
    required String userName,
    required String email,
    required String password,
  });

  Future<Either<Failure, OtpRequestResult>> requestOtp({required String email});

  Future<Either<Failure, String>> resendVerificationEmail({
    required String email,
  });

  /// Mengembalikan token reset sekali pakai untuk [changePassword].
  Future<Either<Failure, String>> submitOtp({
    required String email,
    required String otp,
  });

  Future<Either<Failure, String>> changePassword({
    required String email,
    required String resetToken,
    required String password,
    required String confirmPassword,
  });

  Future<Either<Failure, Unit>> logout();

  Future<Either<Failure, String>> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  });
}
