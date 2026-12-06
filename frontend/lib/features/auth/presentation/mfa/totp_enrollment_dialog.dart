import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:smart_emission_tracker/core/auth/google_auth_bootstrap.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../login/google_signin_button_stub.dart'
    if (dart.library.js_interop) '../login/google_signin_button_web.dart';

/// Dialog aktivasi/penggantian aplikasi autentikator TOTP (Google
/// Authenticator, Microsoft Authenticator, dll) untuk semua peran.
///
/// Dua langkah: (1) re-autentikasi - sama seperti [PasskeyEnrollmentDialog] -
/// untuk mendapatkan secret baru dari server, (2) pindai QR lalu buktikan
/// dengan satu kode 6 digit. Secret baru menggantikan yang lama hanya
/// setelah langkah (2) berhasil, jadi perangkat lama tetap berfungsi sampai
/// penggantian ini dikonfirmasi.
class TotpEnrollmentDialog {
  /// Mengembalikan `true` bila berhasil dikonfirmasi, `false`/`null` bila
  /// dibatalkan.
  static Future<bool?> show(BuildContext context) async {
    final isGoogleAccount = await _isGoogleAccount();
    if (!context.mounted) return null;
    return showDialog<bool>(
      context: context,
      builder: (_) => _TotpEnrollmentDialog(isGoogleAccount: isGoogleAccount),
    );
  }

  static Future<bool> _isGoogleAccount() async {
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
}

enum _Step { reauth, verify }

class _TotpEnrollmentDialog extends StatefulWidget {
  final bool isGoogleAccount;

  const _TotpEnrollmentDialog({required this.isGoogleAccount});

  @override
  State<_TotpEnrollmentDialog> createState() => _TotpEnrollmentDialogState();
}

class _TotpEnrollmentDialogState extends State<_TotpEnrollmentDialog> {
  final _passwordController = TextEditingController();
  final _codeController = TextEditingController();
  StreamSubscription<GoogleSignInAuthenticationEvent>? _googleReauthSub;
  String? _webIdToken;

  _Step _step = _Step.reauth;
  bool _isLoading = false;
  String? _error;
  String? _secret;
  String? _otpauthUri;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    if (widget.isGoogleAccount && kIsWeb) {
      _googleReauthSub =
          GoogleSignIn.instance.authenticationEvents.listen((event) {
        if (event is GoogleSignInAuthenticationEventSignIn) {
          setState(() {
            _webIdToken = event.user.authentication.idToken;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _googleReauthSub?.cancel();
    _passwordController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _googleReauthentication() async {
    if (kIsWeb) {
      if (_webIdToken == null || _webIdToken!.isEmpty) {
        throw StateError(_l10n.mfaGoogleConfirmFirst);
      }
      return {'oauth_id_token': _webIdToken};
    }
    await GoogleAuthBootstrap.ensureInitialized();
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw StateError(_l10n.mfaGoogleNoToken);
    }
    return {'oauth_id_token': idToken};
  }

  Future<void> _startSetup() async {
    if (!widget.isGoogleAccount && _passwordController.text.isEmpty) {
      setState(() => _error = _l10n.mfaEnterPassword);
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final reauthentication = widget.isGoogleAccount
          ? await _googleReauthentication()
          : <String, dynamic>{'current_password': _passwordController.text};
      final result = await sl<DioClient>().post(
        endpoint: '/mfa/totp/setup',
        body: reauthentication,
      );
      if (result is! Map ||
          result['secret'] is! String ||
          result['otpauth_uri'] is! String) {
        throw Exception(_l10n.mfaTotpOptionsInvalid);
      }
      if (!mounted) return;
      setState(() {
        _secret = result['secret'] as String;
        _otpauthUri = result['otpauth_uri'] as String;
        _step = _Step.verify;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _confirm() async {
    final code = _codeController.text.trim();
    if (code.length != 6) {
      setState(() => _error = _l10n.mfaEnter6Digits);
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await sl<DioClient>().post(
        endpoint: '/mfa/totp/confirm',
        body: {'code': code},
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = _l10n;
    return AlertDialog(
      title: Text(
          _step == _Step.reauth ? l10n.mfaTotpEnableTitle : l10n.mfaVerify),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: _step == _Step.reauth ? _buildReauthStep() : _buildVerifyStep(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context, false),
          child: Text(l10n.mfaCancel),
        ),
        FilledButton(
          onPressed: _isLoading
              ? null
              : (_step == _Step.reauth ? _startSetup : _confirm),
          child: _isLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(_step == _Step.reauth ? l10n.mfaEnable : l10n.mfaVerify),
        ),
      ],
    );
  }

  Widget _buildReauthStep() {
    final l10n = _l10n;
    final googleReady = _webIdToken?.isNotEmpty == true;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.isGoogleAccount ? l10n.mfaTotpGoogleIntro : l10n.mfaTotpIntro),
        const SizedBox(height: 16),
        if (widget.isGoogleAccount) ...[
          Row(
            children: [
              const Icon(Icons.verified_user_outlined, color: kPrimaryColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                    googleReady ? l10n.mfaGoogleConfirmed : l10n.mfaGoogleReauthNeeded),
              ),
            ],
          ),
          if (kIsWeb && !googleReady) ...[
            const SizedBox(height: 12),
            Text(l10n.mfaPickGoogleAccount),
            const SizedBox(height: 8),
            SizedBox(height: 44, child: Center(child: buildGoogleSignInWebButton())),
          ],
        ] else
          TextField(
            controller: _passwordController,
            obscureText: true,
            enabled: !_isLoading,
            decoration: InputDecoration(
              labelText: l10n.mfaCurrentPassword,
              border: const OutlineInputBorder(),
            ),
          ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: const TextStyle(color: colorDanger, fontSize: 13)),
        ],
      ],
    );
  }

  Widget _buildVerifyStep() {
    final l10n = _l10n;
    final secret = _secret ?? '';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.mfaTotpIntro),
        const SizedBox(height: 16),
        Center(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.withAlpha(90)),
            ),
            child: QrImageView(
              data: _otpauthUri ?? '',
              size: 180,
              backgroundColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(l10n.mfaTotpManualEntry, style: styleTextGrey(fontSize: 13)),
        const SizedBox(height: 4),
        InkWell(
          onTap: () {
            Clipboard.setData(ClipboardData(text: secret));
            CommonUtils.showSnackbar(
              context: context,
              content: l10n.mfaTotpSecretCopied,
              bgColor: colorSuccess,
            );
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.withAlpha(90)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    secret,
                    style: const TextStyle(
                        fontFamily: 'monospace', letterSpacing: 1.2),
                  ),
                ),
                const Icon(Icons.copy, size: 16, color: kPrimaryColor),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _codeController,
          autofocus: true,
          enabled: !_isLoading,
          keyboardType: TextInputType.number,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(fontSize: 22, letterSpacing: 6),
          decoration: InputDecoration(
            labelText: l10n.mfaTotpEnterCode,
            border: const OutlineInputBorder(),
            counterText: '',
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: const TextStyle(color: colorDanger, fontSize: 13)),
        ],
      ],
    );
  }
}
