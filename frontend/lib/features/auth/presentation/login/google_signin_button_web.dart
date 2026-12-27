import 'dart:js_interop';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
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
          foregroundColor: isDark
              ? const Color(0xFFE5ECF8)
              : const Color(0xFF0C214C),
          side: BorderSide(
            color: isDark ? const Color(0xFF4B5E7A) : const Color(0xFFCFD9E8),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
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
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Browser di HP/tablet (Android, iOS). Popup Google sering gagal di sini
/// ("document is not focused" di Chrome Android, popup diblokir di Safari),
/// jadi wajib memakai alur redirect.
bool get _isMobileBrowser =>
    defaultTargetPlatform == TargetPlatform.android ||
    defaultTargetPlatform == TargetPlatform.iOS ||
    defaultTargetPlatform == TargetPlatform.fuchsia;

/// Tombol Google untuk halaman login/daftar, menyesuaikan perangkat:
///
/// - HP/tablet: tombol Flutter yang membuka popup berisi tombol Google resmi
///   dalam mode redirect ([buildGoogleRedirectWebButton]).
/// - Desktop: tombol Google resmi langsung di halaman, satu klik lalu
///   memilih akun di popup Google ([buildGoogleSignInWebButton]). Hasilnya
///   datang lewat `GoogleSignIn.instance.authenticationEvents`.
Widget buildGoogleWebButton({bool signUp = false, required String label}) {
  if (_isMobileBrowser) {
    return buildGoogleRedirectWebButton(signUp: signUp, label: label);
  }
  return LayoutBuilder(
    builder: (context, box) => _GoogleButton(
      signUp: signUp,
      dark: Theme.of(context).brightness == Brightness.dark,
      // Google draws it at most 400 px wide.
      width: box.maxWidth.clamp(200, 400).floorToDouble(),
    ),
  );
}

/// Tombol GIS popup standar (hasil lewat stream `google_sign_in_web`) untuk
/// re-autentikasi. Jangan dipakai di browser HP - lihat [buildGoogleWebButton].
Widget buildGoogleSignInWebButton({bool signUp = false}) => Builder(
  builder: (context) => _GoogleButton(
    signUp: signUp,
    dark: Theme.of(context).brightness == Brightness.dark,
    width: 280,
  ),
);

/// Google's button at a fixed size.
///
/// A visitor who is signed in to Google gets a larger one with their name and
/// address, some time after the first. The plugin keeps the size of the first,
/// which cut the second off; here the frame is as large as the larger one from
/// the start, and the configuration is kept, because the plugin builds a new
/// button for every new configuration object.
class _GoogleButton extends StatefulWidget {
  const _GoogleButton({
    required this.signUp,
    required this.dark,
    required this.width,
  });

  final bool signUp;
  final bool dark;
  final double width;

  @override
  State<_GoogleButton> createState() => _GoogleButtonState();
}

class _GoogleButtonState extends State<_GoogleButton> {
  late gis.GSIButtonConfiguration _configuration = _configure();

  gis.GSIButtonConfiguration _configure() => gis.GSIButtonConfiguration(
    type: gis.GSIButtonType.standard,
    theme: widget.dark
        ? gis.GSIButtonTheme.filledBlack
        : gis.GSIButtonTheme.outline,
    size: gis.GSIButtonSize.large,
    text: widget.signUp
        ? gis.GSIButtonText.signupWith
        : gis.GSIButtonText.signinWith,
    shape: gis.GSIButtonShape.rectangular,
    logoAlignment: gis.GSIButtonLogoAlignment.center,
    minimumWidth: widget.width,
  );

  @override
  void didUpdateWidget(_GoogleButton old) {
    super.didUpdateWidget(old);
    if (old.width != widget.width ||
        old.dark != widget.dark ||
        old.signUp != widget.signUp) {
      _configuration = _configure();
    }
  }

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: widget.width,
      height: 44,
      child: gis.renderButton(configuration: _configuration),
    ),
  );
}
