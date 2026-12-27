import '../widgets/auth_stage.dart';
import 'mfa_login_verification_dialog.dart';

/// Langkah kedua login untuk akun yang memakai OTP lewat email.
class EmailOtpLoginDialog {
  static Future<Map<String, dynamic>?> show({
    required String mfaToken,
    String? emailHint,
    int resendAfterSeconds = 60,
  }) => AuthStage.push<Map<String, dynamic>>(
    MfaLoginVerificationDialog(
      mfaToken: mfaToken,
      verificationEndpoint: '/mfa/email/verify',
      isAuthenticator: false,
      emailHint: emailHint,
      resendAfterSeconds: resendAfterSeconds,
    ),
  );
}
