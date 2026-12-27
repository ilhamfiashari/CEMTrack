import 'package:smart_emission_tracker/imports.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/entities/otp_request_result.dart';

part 'auth_state.freezed.dart';

@freezed
abstract class AuthState with _$AuthState {
  const factory AuthState({
    @Default(false) bool isLoading,
    @Default(false) bool requestOtpSuccess,
    OtpRequestResult? otpRequest,
    DateTime? otpRequestCooldownUntil,
    // Diisi setelah submitOtp() berhasil (kode OTP terverifikasi) - DIPISAH
    // dari requestOtpSuccess supaya tombol "Kirim ulang OTP" di layar
    // verifikasi (yang memanggil ULANG event requestOtp) tidak salah
    // ditangkap sebagai "OTP sudah diverifikasi" lalu memaksa pindah ke
    // layar password baru sebelum pengguna benar-benar submit OTP.
    @Default(false) bool otpVerifiedSuccess,
    // Token sekali pakai dari server, dibawa ke layar password baru.
    String? passwordResetToken,
    @Default(false) bool changePasswordSuccess,
    @Default(false) bool passwordUpdateSuccess,
    String? errorMessage,
    UserEntity? user,
    @Default(false) bool logoutSuccess,
    // Diisi setelah registrasi berhasil (bukan lagi auto-login) - berisi
    // pesan dari server yang memberi tahu pengguna untuk cek email.
    String? registerSuccessMessage,
    // Diisi setelah kirim ulang email verifikasi berhasil.
    String? resendVerificationMessage,
  }) = _AuthState;

  factory AuthState.initial() => const AuthState();
}
