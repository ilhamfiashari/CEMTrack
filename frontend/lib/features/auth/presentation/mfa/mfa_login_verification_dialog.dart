import 'dart:async';

import 'package:smart_emission_tracker/imports.dart';

import '../widgets/auth_form.dart';
import '../widgets/auth_language_button.dart';
import '../widgets/auth_stage.dart';

/// Second step of the login, over the login page.
///
/// Takes the place of the form on the card. Without an [AuthStage] around it,
/// it is a page of its own.
class MfaLoginVerificationDialog extends StatefulWidget {
  const MfaLoginVerificationDialog({
    super.key,
    required this.mfaToken,
    required this.verificationEndpoint,
    required this.isAuthenticator,
    this.emailHint,
    this.resendAfterSeconds = 60,
  });

  final String mfaToken;
  final String verificationEndpoint;
  final bool isAuthenticator;
  final String? emailHint;
  final int resendAfterSeconds;

  @override
  State<MfaLoginVerificationDialog> createState() =>
      _MfaLoginVerificationDialogState();
}

class _MfaLoginVerificationDialogState
    extends State<MfaLoginVerificationDialog> {
  String _code = '';

  /// A new number gives six empty boxes.
  int _codeGeneration = 0;
  int _rejections = 0;
  final _recoveryController = TextEditingController();
  final _recoveryFocus = FocusNode();
  Timer? _timer;
  late int _cooldown;
  String? _emailHint;
  String? _error;
  bool _usingRecovery = false;
  bool _isVerifying = false;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _cooldown = widget.resendAfterSeconds;
    _emailHint = widget.emailHint;
    if (!widget.isAuthenticator) _startCooldown(_cooldown);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _recoveryController.dispose();
    _recoveryFocus.dispose();
    super.dispose();
  }

  void _startCooldown(int seconds) {
    _timer?.cancel();
    _cooldown = seconds;
    if (seconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _cooldown--);
      if (_cooldown <= 0) timer.cancel();
    });
  }

  void _toggleRecovery() {
    setState(() {
      _usingRecovery = !_usingRecovery;
      _code = '';
      _error = null;
    });
  }

  Future<void> _verify() async {
    if (_isVerifying) return;
    final l10n = AppLocalizations.of(context)!;
    final code = _usingRecovery ? _recoveryController.text.trim() : _code;
    if (!_usingRecovery && code.length != 6) {
      setState(() => _error = l10n.mfaEnter6Digits);
      return;
    }
    if (_usingRecovery && code.isEmpty) {
      setState(() => _error = l10n.mfaRecoveryEnterCode);
      _recoveryFocus.requestFocus();
      return;
    }
    setState(() {
      _isVerifying = true;
      _error = null;
    });
    try {
      final response = await sl<DioClient>().post(
        endpoint: _usingRecovery
            ? '/mfa/recovery/verify'
            : widget.verificationEndpoint,
        body: {'mfa_token': widget.mfaToken, 'code': code},
      );
      if (response is! Map) throw Exception(l10n.mfaInvalidVerifyResponse);
      if (mounted) Navigator.pop(context, Map<String, dynamic>.from(response));
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isVerifying = false;
        _error = error.toString().replaceFirst('Exception: ', '');
        _code = '';
        _rejections++;
      });
    }
  }

  Future<void> _resend() async {
    if (_isResending || _cooldown > 0) return;
    setState(() {
      _isResending = true;
      _error = null;
    });
    try {
      final response = await sl<DioClient>().post(
        endpoint: '/mfa/email/resend',
        body: {'mfa_token': widget.mfaToken},
      );
      if (!mounted) return;
      if (response is Map && response['email_hint'] is String) {
        _emailHint = response['email_hint'] as String;
      }
      _code = '';
      _codeGeneration++;
      _startCooldown(
        response is Map && response['resend_after_seconds'] is int
            ? response['resend_after_seconds'] as int
            : 60,
      );
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      PopScope(canPop: false, child: _page(context));

  Widget _page(BuildContext context) {
    final scenery = AuthStage.sceneryOf(context);
    if (scenery != null) {
      return Material(
        type: MaterialType.transparency,
        child: AuthStagePage(scenery: scenery, child: _form()),
      );
    }
    return Material(
      color: AppPalette.of(context).surface,
      child: SafeArea(
        child: SingleChildScrollView(
          // Room for the keyboard, so that the button can be reached.
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            32 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    children: [
                      Expanded(child: CemTrackBrand(compact: true)),
                      SizedBox(width: 12),
                      AuthDisplayControls(compact: true),
                    ],
                  ),
                  const SizedBox(height: 44),
                  _form(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _form() {
    final l10n = AppLocalizations.of(context)!;
    final palette = AppPalette.of(context);
    final gap = authFieldGap(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AuthHeading(
          title: l10n.mfaLoginTitle,
          subtitle: _usingRecovery
              ? l10n.mfaRecoveryLoginBody
              : widget.isAuthenticator
              ? l10n.mfaLoginTotpBody
              : l10n.mfaLoginBody(_emailHint ?? l10n.mfaYourEmail),
        ),
        SizedBox(height: gap + 10),
        AppField(
          label: _usingRecovery
              ? l10n.mfaRecoveryCodeLabel
              : l10n.mfaLoginCodeLabel,
          child: _usingRecovery
              ? TextField(
                  key: const ValueKey('mfa-recovery-input'),
                  controller: _recoveryController,
                  focusNode: _recoveryFocus,
                  autofocus: true,
                  enabled: !_isVerifying,
                  textCapitalization: TextCapitalization.characters,
                  autocorrect: false,
                  style: TextStyle(color: palette.ink, fontSize: 15),
                  decoration: appInputDecoration(
                    context,
                    hint: 'XXXX-XXXX-XXXX-XXXX-XXXX',
                  ),
                  onSubmitted: (_) => _verify(),
                )
              : AuthOtpInput(
                  key: ValueKey('mfa-code-$_codeGeneration'),
                  fieldKey: const ValueKey('mfa-otp-input'),
                  rejections: _rejections,
                  autofocus: true,
                  enabled: !_isVerifying,
                  onChanged: (code) {
                    setState(() {
                      _code = code;
                      _error = null;
                    });
                    if (code.length == 6) _verify();
                  },
                ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!, style: TextStyle(color: palette.danger, fontSize: 14)),
        ],
        SizedBox(height: gap + 6),
        AuthPrimaryButton(
          label: l10n.mfaVerify,
          loading: _isVerifying,
          onPressed: _verify,
        ),
        SizedBox(height: gap),
        if (!widget.isAuthenticator && !_usingRecovery) ...[
          if (_cooldown > 0)
            Text(
              l10n.mfaResendIn(_cooldown),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.inkFaint,
                fontSize: 14,
                fontFeatures: AppPalette.figures,
              ),
            )
          else
            Center(
              child: AuthLink(
                label: l10n.mfaResend,
                onTap: _isResending || _isVerifying ? null : _resend,
              ),
            ),
          const SizedBox(height: 8),
        ],
        Center(
          child: AuthLink(
            label: _usingRecovery
                ? l10n.mfaUseOtpInstead
                : l10n.mfaUseRecoveryCode,
            onTap: _isVerifying ? null : _toggleRecovery,
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: AuthLink(
            icon: Icons.arrow_back_rounded,
            label: l10n.mfaCancel,
            onTap: _isVerifying ? null : () => Navigator.pop(context),
          ),
        ),
      ],
    );
  }
}
