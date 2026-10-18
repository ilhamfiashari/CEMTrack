import 'package:smart_emission_tracker/imports.dart';

import 'mfa_login_verification_dialog.dart';

/// Langkah kedua login untuk akun yang memakai OTP lewat email.
class EmailOtpLoginDialog {
  static Future<Map<String, dynamic>?> show({
    required String mfaToken,
    String? emailHint,
    int resendAfterSeconds = 60,
  }) {
    final context = rootNavigatorKey.currentState?.overlay?.context;
    if (context == null) return Future.value(null);

    return showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => MfaLoginVerificationDialog(
        mfaToken: mfaToken,
        verificationEndpoint: '/mfa/email/verify',
        isAuthenticator: false,
        emailHint: emailHint,
        resendAfterSeconds: resendAfterSeconds,
      ),
    );
  }
}
