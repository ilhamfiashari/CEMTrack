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

    return Navigator.of(
      context,
      rootNavigator: true,
    ).push<Map<String, dynamic>>(
      PageRouteBuilder<Map<String, dynamic>>(
        opaque: false,
        barrierDismissible: false,
        barrierColor: Colors.transparent,
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 160),
        pageBuilder: (_, animation, secondaryAnimation) =>
            MfaLoginVerificationDialog(
              mfaToken: mfaToken,
              verificationEndpoint: '/mfa/email/verify',
              isAuthenticator: false,
              emailHint: emailHint,
              resendAfterSeconds: resendAfterSeconds,
            ),
        transitionsBuilder: (_, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }
}
