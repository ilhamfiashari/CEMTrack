import 'package:smart_emission_tracker/imports.dart';
import '../../domain/entities/user_entity.dart';

part 'auth_state.freezed.dart';

@freezed
abstract class AuthState with _$AuthState {
  const factory AuthState({
    @Default(false) bool isLoading,
    @Default(false) bool requestOtpSuccess,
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
