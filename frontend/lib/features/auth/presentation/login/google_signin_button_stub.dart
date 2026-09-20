import 'package:flutter/widgets.dart';

/// Stub untuk platform non-web (Android/iOS) - tidak pernah benar-benar
/// dipanggil karena UI hanya memanggil ini saat `kIsWeb == true`, tapi
/// tetap harus ada agar import kondisional bisa dikompilasi di semua
/// platform.
Widget buildGoogleSignInWebButton({bool signUp = false}) =>
    const SizedBox.shrink();

Widget buildGoogleRedirectWebButton({
  bool signUp = false,
  required String label,
}) =>
    const SizedBox.shrink();

Widget buildGoogleWebButton({
  bool signUp = false,
  required String label,
}) =>
    const SizedBox.shrink();
