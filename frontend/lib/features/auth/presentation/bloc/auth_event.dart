import 'package:smart_emission_tracker/imports.dart';

part 'auth_event.freezed.dart';

// Jangan generate toString(): event login membawa Google ID token dan tidak
// boleh membocorkannya ke BlocObserver, crash report, atau debug log.
@Freezed(toStringOverride: false)
class AuthEvent with _$AuthEvent {
  const factory AuthEvent.login({
    required String email,
    String? password,
    required String authType,
    String? idToken,
    String? provider,
    String? providerId,
    String? name,
    String? userName,
  }) = _Login;

  const factory AuthEvent.register({
    required String name,
    required String userName,
    required String email,
    required String password,
  }) = _Register;

  const factory AuthEvent.requestOtp({required String email}) = _RequestOtp;

  const factory AuthEvent.resendVerification({required String email}) =
      _ResendVerification;

  const factory AuthEvent.submitOtp(
      {required String email, required String otp}) = _SubmitOtp;

  const factory AuthEvent.changePassword(
      {required String email,
      required String resetToken,
      required String newPassword,
      required String confirmPassword}) = _ChangePassword;

  const factory AuthEvent.logout() = _Logout;

  const factory AuthEvent.updatePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) = _UpdatePassword;
}
