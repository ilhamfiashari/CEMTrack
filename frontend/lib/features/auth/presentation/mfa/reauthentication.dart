import 'dart:async';
import 'dart:convert';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:smart_emission_tracker/core/auth/google_auth_bootstrap.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../login/google_signin_button_stub.dart'
    if (dart.library.js_interop) '../login/google_signin_button_web.dart';

/// Proves again who is at the screen, before a change to the account's
/// security: the password, or the Google account for those without one.
///
/// Ask [ReauthenticationState.credentials] through a [GlobalKey].
class Reauthentication extends StatefulWidget {
  const Reauthentication({
    super.key,
    required this.hasPassword,
    required this.enabled,
  });

  final bool hasPassword;
  final bool enabled;

  /// A Google account never got a password of ours.
  static Future<bool> isGoogleAccount() async {
    try {
      final saved = await CommonUtils.readFromSecureStorage(
        key: CommonConstants.userData,
      );
      if (saved.isEmpty) return false;
      return UserModel.fromJson(jsonDecode(saved)).provider == 'google';
    } catch (_) {
      return false;
    }
  }

  @override
  State<Reauthentication> createState() => ReauthenticationState();
}

class ReauthenticationState extends State<Reauthentication> {
  final _password = TextEditingController();
  StreamSubscription<GoogleSignInAuthenticationEvent>? _googleSub;
  String? _googleToken;
  String? _googleEmail;

  bool get _googleReady => _googleToken?.isNotEmpty ?? false;

  @override
  void initState() {
    super.initState();
    if (widget.hasPassword || !kIsWeb) return;
    _googleSub = GoogleSignIn.instance.authenticationEvents.listen((event) {
      if (event is GoogleSignInAuthenticationEventSignIn && mounted) {
        setState(() {
          _googleToken = event.user.authentication.idToken;
          _googleEmail = event.user.email;
        });
      }
    });
  }

  @override
  void dispose() {
    _googleSub?.cancel();
    _password.dispose();
    super.dispose();
  }

  /// The body fields the server checks. Throws an [Exception] with a message
  /// for the reader when something is missing.
  Future<Map<String, dynamic>> credentials() async {
    final l10n = AppLocalizations.of(context)!;
    if (widget.hasPassword) {
      if (_password.text.isEmpty) throw Exception(l10n.mfaEnterPassword);
      return {'current_password': _password.text};
    }
    if (kIsWeb) {
      if (!_googleReady) throw Exception(l10n.mfaGoogleConfirmFirst);
      return {'oauth_id_token': _googleToken};
    }
    await GoogleAuthBootstrap.ensureInitialized();
    final account = await GoogleSignIn.instance.authenticate();
    final token = account.authentication.idToken;
    if (token == null || token.isEmpty) {
      throw Exception(l10n.mfaGoogleNoToken);
    }
    return {'oauth_id_token': token};
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    if (widget.hasPassword) {
      return AppField(
        label: l10n.mfaCurrentPassword,
        child: TextField(
          key: const ValueKey('reauth-password'),
          controller: _password,
          obscureText: true,
          enabled: widget.enabled,
          autofillHints: const [AutofillHints.password],
          style: TextStyle(color: p.ink, fontSize: 14),
          decoration: appInputDecoration(context),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _googleReady
              ? [l10n.mfaGoogleConfirmed, ?_googleEmail].join('\n')
              : l10n.mfaGoogleReauthNeeded,
          style: TextStyle(
            color: p.ink,
            fontSize: 14,
            height: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (kIsWeb && !_googleReady) ...[
          const SizedBox(height: 2),
          Text(
            l10n.mfaPickGoogleAccount,
            style: TextStyle(color: p.inkSoft, fontSize: 13.5),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: Align(
              alignment: Alignment.centerLeft,
              child: buildGoogleSignInWebButton(),
            ),
          ),
        ],
      ],
    );
  }
}

/// Message of an error from the server or from [ReauthenticationState].
String authErrorMessage(Object error) =>
    error.toString().replaceFirst('Exception: ', '');

/// Body text and error line of the security dialogs.
class SecurityDialogBody extends StatelessWidget {
  const SecurityDialogBody({
    super.key,
    required this.text,
    this.error,
    required this.children,
  });

  final String text;
  final String? error;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          text,
          style: TextStyle(color: p.inkSoft, fontSize: 14, height: 1.5),
        ),
        const SizedBox(height: 18),
        ...children,
        if (error != null) ...[
          const SizedBox(height: 10),
          Text(error!, style: TextStyle(color: p.danger, fontSize: 13.5)),
        ],
      ],
    );
  }
}
