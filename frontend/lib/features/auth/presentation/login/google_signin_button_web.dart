import 'dart:async';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:google_sign_in_web/web_only.dart' as gis;
import 'package:web/web.dart' as web;

@JS('cemtrackRenderGoogleRedirectButton')
external void _renderGoogleRedirectButton(JSString elementId, JSBoolean signUp);

/// Tombol Google resmi dalam mode redirect.
///
/// Tidak menggunakan popup/FedCM yang dapat gagal dengan `NotAllowedError:
/// The document is not focused` pada Chrome mobile. Google mengembalikan
/// credential ke endpoint same-origin, lalu aplikasi menerima kode satu kali
/// pakai yang aman di URL.
Widget buildGoogleRedirectWebButton({bool signUp = false}) {
  return _GoogleRedirectButton(signUp: signUp);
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

class _GoogleRedirectButton extends StatefulWidget {
  const _GoogleRedirectButton({required this.signUp});

  final bool signUp;

  @override
  State<_GoogleRedirectButton> createState() => _GoogleRedirectButtonState();
}

class _GoogleRedirectButtonState extends State<_GoogleRedirectButton> {
  static var _viewSequence = 0;
  late final String _viewType;

  @override
  void initState() {
    super.initState();
    _viewType = 'cemtrack-google-redirect-button-${_viewSequence++}';
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (viewId) {
      final element = web.HTMLDivElement()
        ..id = '$_viewType-$viewId'
        ..style.width = '100%'
        ..style.height = '44px';

      // Factory dipanggil sebelum node ditempel ke DOM. Menunda satu microtask
      // memastikan GIS menerima container yang sudah hidup di dokumen.
      scheduleMicrotask(
        () => _renderGoogleRedirectButton(element.id.toJS, widget.signUp.toJS),
      );
      return element;
    });
  }

  @override
  Widget build(BuildContext context) => HtmlElementView(viewType: _viewType);
}
