import 'package:smart_emission_tracker/imports.dart';

import 'mfa_login_verification_dialog.dart';

/// Langkah kedua login untuk akun yang memakai aplikasi autentikator (TOTP).
class TotpLoginDialog {
  static Future<Map<String, dynamic>?> show({required String mfaToken}) {
    final context = rootNavigatorKey.currentState?.overlay?.context;
    if (context == null) return Future.value(null);

    return showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => MfaLoginVerificationDialog(
        mfaToken: mfaToken,
        verificationEndpoint: '/mfa/totp/verify',
        isAuthenticator: true,
      ),
    );
  }
}
