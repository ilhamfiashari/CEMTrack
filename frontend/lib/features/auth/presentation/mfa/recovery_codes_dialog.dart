import 'dart:async';

import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:smart_emission_tracker/core/auth/google_auth_bootstrap.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../login/google_signin_button_stub.dart'
    if (dart.library.js_interop) '../login/google_signin_button_web.dart';

/// Account setting shared by regular users and the admin security page.
/// Plaintext codes live only in this widget until it is closed.
class RecoveryCodesDialog extends StatefulWidget {
  const RecoveryCodesDialog({
    super.key,
    required this.hasPassword,
    required this.remaining,
  });

  final bool hasPassword;
  final int remaining;

  static Future<void> show(
    BuildContext context, {
    required bool hasPassword,
    required int remaining,
  }) => showDialog<void>(
    context: context,
    builder: (_) =>
        RecoveryCodesDialog(hasPassword: hasPassword, remaining: remaining),
  );

  @override
  State<RecoveryCodesDialog> createState() => _RecoveryCodesDialogState();
}

class _RecoveryCodesDialogState extends State<RecoveryCodesDialog> {
  final _password = TextEditingController();
  StreamSubscription<GoogleSignInAuthenticationEvent>? _googleSub;
  String? _googleToken;
  String? _googleEmail;
  List<String>? _codes;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (!widget.hasPassword && kIsWeb) {
      _googleSub = GoogleSignIn.instance.authenticationEvents.listen((event) {
        if (event is GoogleSignInAuthenticationEventSignIn && mounted) {
          setState(() {
            _googleToken = event.user.authentication.idToken;
            _googleEmail = event.user.email;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _googleSub?.cancel();
    _password.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    final l10n = AppLocalizations.of(context)!;
    if (widget.hasPassword && _password.text.isEmpty) {
      setState(() => _error = l10n.mfaEnterPassword);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      String? googleToken;
      if (!widget.hasPassword) {
        if (kIsWeb) {
          googleToken = _googleToken;
        } else {
          await GoogleAuthBootstrap.ensureInitialized();
          googleToken = (await GoogleSignIn.instance.authenticate())
              .authentication
              .idToken;
        }
        if (googleToken == null || googleToken.isEmpty) {
          throw StateError(l10n.mfaGoogleConfirmFirst);
        }
      }
      final response = await sl<DioClient>().post(
        endpoint: '/mfa/recovery/regenerate',
        body: widget.hasPassword
            ? {'current_password': _password.text}
            : {'oauth_id_token': googleToken},
      );
      if (response is! Map || response['codes'] is! List) {
        throw StateError(l10n.mfaInvalidSettingsResponse);
      }
      if (!mounted) return;
      setState(() => _codes = List<String>.from(response['codes'] as List));
      _password.clear();
      _googleToken = null;
      _googleEmail = null;
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.mfaRecoveryManage),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _codes == null
                    ? l10n.mfaRecoveryRemaining(widget.remaining)
                    : l10n.mfaRecoveryRemaining(_codes!.length),
              ),
              const SizedBox(height: 12),
              Text(l10n.mfaRecoveryWarning),
              if (_codes == null) ...[
                const SizedBox(height: 20),
                if (widget.hasPassword)
                  TextField(
                    controller: _password,
                    obscureText: true,
                    enabled: !_busy,
                    decoration: InputDecoration(
                      labelText: l10n.mfaCurrentPassword,
                      border: const OutlineInputBorder(),
                    ),
                  )
                else if (kIsWeb) ...[
                  if (_googleToken?.isNotEmpty == true)
                    Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _googleEmail == null
                                ? l10n.mfaGoogleConfirmed
                                : '${l10n.mfaGoogleConfirmed}\n$_googleEmail',
                          ),
                        ),
                      ],
                    )
                  else ...[
                    Text(l10n.mfaGoogleReauthNeeded),
                    const SizedBox(height: 10),
                    SizedBox(height: 44, child: buildGoogleSignInWebButton()),
                  ],
                ],
              ] else ...[
                const SizedBox(height: 18),
                SelectableText(
                  _codes!.join('\n'),
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.7,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: colorDanger)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(l10n.mfaClose),
        ),
        if (_codes != null)
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: _codes!.join('\n')));
              if (context.mounted) {
                CommonUtils.showSnackbar(
                  context: context,
                  content: l10n.mfaRecoveryCopied,
                );
              }
            },
            icon: const Icon(Icons.copy_outlined),
            label: Text(l10n.mfaRecoveryCopy),
          )
        else
          FilledButton(
            onPressed: _busy ? null : _generate,
            child: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    widget.remaining > 0
                        ? l10n.mfaRecoveryRegenerate
                        : l10n.mfaRecoveryGenerate,
                  ),
          ),
      ],
    );
  }
}
