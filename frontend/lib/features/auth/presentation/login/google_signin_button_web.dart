import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:google_sign_in_web/web_only.dart' as gis;

@JS('cemtrackStartGoogleRedirect')
external void _startGoogleRedirect(JSBoolean signUp);

/// Tombol Google resmi dalam mode redirect.
///
/// Tidak menggunakan popup/FedCM yang dapat gagal dengan `NotAllowedError:
/// The document is not focused` pada Chrome mobile. Google mengembalikan
/// credential ke endpoint same-origin, lalu aplikasi menerima kode satu kali
/// pakai yang aman di URL. Tombolnya murni widget Flutter, bukan HtmlElementView
/// - elemen DOM yang ditumpangkan CanvasKit dapat hilang di Chrome Android dan
/// meninggalkan bidang abu-abu pada halaman setelah navigasi.
Widget buildGoogleRedirectWebButton({
  bool signUp = false,
  required String label,
}) {
  return Builder(
    builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return OutlinedButton(
        onPressed: () => _startGoogleRedirect(signUp.toJS),
        style: OutlinedButton.styleFrom(
          foregroundColor:
              isDark ? const Color(0xFFE5ECF8) : const Color(0xFF0C214C),
          side: BorderSide(
            color: isDark ? const Color(0xFF4B5E7A) : const Color(0xFFCFD9E8),
          ),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/google.webp', height: 23),
            const SizedBox(width: 14),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Tombol GIS popup standar, hanya untuk re-autentikasi passkey yang masih
/// memakai stream `google_sign_in_web`. Login/daftar publik wajib memakai
/// [buildGoogleRedirectWebButton] agar tidak terikat status focus browser.
Widget buildGoogleSignInWebButton({bool signUp = false}) {
  return gis.renderButton(
    configuration: gis.GSIButtonConfiguration(
      type: gis.GSIButtonType.standard,
      theme: gis.GSIButtonTheme.outline,
      size: gis.GSIButtonSize.large,
      text:
          signUp ? gis.GSIButtonText.signupWith : gis.GSIButtonText.signinWith,
      shape: gis.GSIButtonShape.pill,
    ),
  );
}
