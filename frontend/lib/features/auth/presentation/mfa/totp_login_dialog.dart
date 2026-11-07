import 'package:smart_emission_tracker/imports.dart';

import 'mfa_login_verification_dialog.dart';

/// Langkah kedua login untuk akun yang memakai aplikasi autentikator (TOTP).
class TotpLoginDialog {
  static Future<Map<String, dynamic>?> show({required String mfaToken}) {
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
              verificationEndpoint: '/mfa/totp/verify',
              isAuthenticator: true,
            ),
        transitionsBuilder: (_, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }
}
