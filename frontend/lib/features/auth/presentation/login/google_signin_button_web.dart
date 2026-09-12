import 'package:flutter/widgets.dart';
import 'package:google_sign_in_web/web_only.dart' as web;

/// Tombol Google Sign-In resmi (GIS) untuk web - wajib dipakai karena
/// google_sign_in_web tidak mendukung alur authenticate() imperatif dari
/// tombol kustom (kebijakan anti-abuse Google).
Widget buildGoogleSignInWebButton({bool signUp = false}) {
  return web.renderButton(
    configuration: web.GSIButtonConfiguration(
      type: web.GSIButtonType.standard,
      theme: web.GSIButtonTheme.outline,
      size: web.GSIButtonSize.large,
      text:
          signUp ? web.GSIButtonText.signupWith : web.GSIButtonText.signinWith,
      shape: web.GSIButtonShape.pill,
    ),
  );
}
