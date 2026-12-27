import '../widgets/auth_stage.dart';
import 'mfa_login_verification_dialog.dart';

/// Langkah kedua login untuk akun yang memakai aplikasi autentikator (TOTP).
class TotpLoginDialog {
  static Future<Map<String, dynamic>?> show({required String mfaToken}) =>
      AuthStage.push<Map<String, dynamic>>(
        MfaLoginVerificationDialog(
          mfaToken: mfaToken,
          verificationEndpoint: '/mfa/totp/verify',
          isAuthenticator: true,
        ),
      );
}
