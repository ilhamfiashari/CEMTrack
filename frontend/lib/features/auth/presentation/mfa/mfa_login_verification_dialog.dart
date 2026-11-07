import 'dart:async';

import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../widgets/auth_sky_backdrop.dart';
import '../widgets/sky_ambience.dart';

/// Full-page login step. The six visual cells share one editable field so
/// browser paste and OS one-time-code autofill arrive as a complete code.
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
  final _codeController = TextEditingController();
  final _recoveryController = TextEditingController();
  final _codeFocus = FocusNode();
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
    SkyAmbience.transparentOverlays.value++;
    _cooldown = widget.resendAfterSeconds;
    _emailHint = widget.emailHint;
    if (!widget.isAuthenticator) _startCooldown(_cooldown);
  }

  @override
  void dispose() {
    SkyAmbience.transparentOverlays.value--;
    _timer?.cancel();
    _codeController.dispose();
    _recoveryController.dispose();
    _codeFocus.dispose();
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
      _error = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        (_usingRecovery ? _recoveryFocus : _codeFocus).requestFocus();
      }
    });
  }

  Future<void> _verify() async {
    if (_isVerifying) return;
    final l10n = AppLocalizations.of(context)!;
    final code = _usingRecovery
        ? _recoveryController.text.trim()
        : _codeController.text.trim();
    if (!_usingRecovery && code.length != 6) {
      setState(() => _error = l10n.mfaEnter6Digits);
      _codeFocus.requestFocus();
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
      _codeController.clear();
      _codeFocus.requestFocus();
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xFFF4F7FF) : const Color(0xFF102444);
    final muted = dark ? const Color(0xFFC2CEE0) : const Color(0xFF60718A);
    final body = widget.isAuthenticator
        ? l10n.mfaLoginTotpBody
        : l10n.mfaLoginBody(_emailHint ?? l10n.mfaYourEmail);

    return PopScope(
      canPop: false,
      child: Material(
        color: Colors.transparent,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final card = _verificationCard(
              l10n: l10n,
              dark: dark,
              ink: ink,
              muted: muted,
              body: body,
              isMobile: constraints.maxWidth < 1150,
              compact: constraints.maxHeight < 960,
            );
            return constraints.maxWidth < 1150
                ? _mobileCardSlot(card, l10n, dark)
                : _desktopCardSlot(card, constraints);
          },
        ),
      ),
    );
  }

  Widget _desktopCardSlot(Widget card, BoxConstraints constraints) {
    final horizontalPadding = constraints.maxWidth >= 1440 ? 64.0 : 40.0;
    final compact = constraints.maxHeight < 800;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: compact ? 16 : 24,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1580),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Tingginya sama dengan wordmark pada LoginScreen. Elemen
                // asli tetap terlihat dari route login transparan di bawah.
                SizedBox(height: compact ? 58 : 78),
                SizedBox(height: compact ? 12 : 20),
                Expanded(
                  child: Row(
                    children: [
                      const Expanded(child: SizedBox()),
                      const SizedBox(width: 36),
                      SizedBox(
                        width: constraints.maxWidth >= 1280 ? 500 : 440,
                        child: LayoutBuilder(
                          builder: (context, cardConstraints) =>
                              SingleChildScrollView(
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: cardConstraints.maxHeight,
                                  ),
                                  child: Center(
                                    child: Transform.translate(
                                      offset: Offset(
                                        0,
                                        -((constraints.maxHeight - 800) * .12)
                                            .clamp(0, 32)
                                            .toDouble(),
                                      ),
                                      child: card,
                                    ),
                                  ),
                                ),
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _mobileCardSlot(Widget card, AppLocalizations l10n, bool dark) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 34),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Visibility(
                  visible: false,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: AuthSceneTheme(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 58),
                        const SizedBox(height: 52),
                        Padding(
                          padding: const EdgeInsets.only(left: 16),
                          child: Text(
                            l10n.loginMobileHeroLine1,
                            style: TextStyle(
                              color: dark
                                  ? const Color(0xFF63D99A)
                                  : const Color(0xFF078B43),
                              fontSize: 24,
                              height: 1.28,
                              fontWeight: FontWeight.w600,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                        const SizedBox(height: 42),
                        Padding(
                          padding: const EdgeInsets.only(left: 16),
                          child: Text(
                            l10n.loginMobileHeroLine2,
                            style: TextStyle(
                              color: dark
                                  ? const Color(0xFFE6ECF8)
                                  : const Color(0xFF112A5A),
                              fontSize: 21,
                              height: 1.45,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                card,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _verificationCard({
    required AppLocalizations l10n,
    required bool dark,
    required Color ink,
    required Color muted,
    required String body,
    required bool isMobile,
    required bool compact,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 22 : 38,
        vertical: isMobile ? 30 : (compact ? 24 : 36),
      ),
      decoration: BoxDecoration(
        color: dark ? const Color(0xF216263F) : Colors.white.withAlpha(247),
        borderRadius: BorderRadius.circular(isMobile ? 24 : 22),
        border: Border.all(
          color: dark ? const Color(0xFF354965) : const Color(0xFFE2EBF5),
        ),
        boxShadow: [
          BoxShadow(
            color: dark ? const Color(0x66000000) : const Color(0x1A3B6E9E),
            blurRadius: 34,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _isVerifying ? null : () => Navigator.pop(context),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.arrow_back_rounded),
              label: Text(l10n.mfaBackToLogin),
            ),
          ),
          Image.asset(
            'assets/images/mfa_login_security.png',
            height: isMobile ? 112 : (compact ? 104 : 122),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.mfaLoginTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isMobile ? 28 : 29,
              fontWeight: FontWeight.w800,
              letterSpacing: -.5,
              color: ink,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _usingRecovery ? l10n.mfaRecoveryLoginBody : body,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, height: 1.42, color: muted),
          ),
          const SizedBox(height: 24),
          if (_usingRecovery)
            TextField(
              key: const ValueKey('mfa-recovery-input'),
              controller: _recoveryController,
              focusNode: _recoveryFocus,
              enabled: !_isVerifying,
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l10n.mfaRecoveryCodeLabel,
                hintText: 'XXXX-XXXX-XXXX-XXXX-XXXX',
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => _verify(),
            )
          else ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.mfaLoginCodeLabel,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: muted,
                ),
              ),
            ),
            const SizedBox(height: 9),
            _codeCells(dark),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: colorDanger, fontSize: 14),
            ),
          ],
          if (!widget.isAuthenticator && !_usingRecovery) ...[
            const SizedBox(height: 10),
            TextButton(
              onPressed: _cooldown == 0 && !_isResending && !_isVerifying
                  ? _resend
                  : null,
              child: Text(
                _cooldown > 0 ? l10n.mfaResendIn(_cooldown) : l10n.mfaResend,
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4E7CFA), Color(0xFF6040C4)],
                ),
                borderRadius: BorderRadius.circular(13),
              ),
              child: ElevatedButton.icon(
                onPressed: _isVerifying ? null : _verify,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                icon: _isVerifying
                    ? const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.verified_user_outlined),
                label: Text(l10n.mfaVerify),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _isVerifying ? null : _toggleRecovery,
            child: Text(
              _usingRecovery ? l10n.mfaUseOtpInstead : l10n.mfaUseRecoveryCode,
            ),
          ),
          TextButton(
            onPressed: _isVerifying ? null : () => Navigator.pop(context),
            child: Text(l10n.mfaCancel, style: TextStyle(color: muted)),
          ),
        ],
      ),
    );
  }

  Widget _codeCells(bool dark) {
    final value = _codeController.text;
    return Semantics(
      label: AppLocalizations.of(context)!.mfaLoginCodeLabel,
      child: SizedBox(
        height: 64,
        child: Stack(
          children: [
            ExcludeSemantics(
              child: Row(
                children: List.generate(6, (index) {
                  final active = index == value.length && !_isVerifying;
                  return Expanded(
                    child: Container(
                      margin: EdgeInsets.only(right: index == 5 ? 0 : 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: dark
                            ? const Color(0xFF1C304B)
                            : const Color(0xFFF8FAFE),
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: active
                              ? kPrimaryColor
                              : dark
                              ? const Color(0xFF52637E)
                              : const Color(0xFFD6E0EC),
                          width: active ? 2 : 1.5,
                        ),
                      ),
                      child: Text(
                        index < value.length ? value[index] : '',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          color: dark ? Colors.white : const Color(0xFF1D2A55),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            Positioned.fill(
              child: TextField(
                key: const ValueKey('mfa-otp-input'),
                controller: _codeController,
                focusNode: _codeFocus,
                autofocus: true,
                enabled: !_isVerifying,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                maxLength: 6,
                showCursor: false,
                style: const TextStyle(fontSize: 1, color: Colors.transparent),
                cursorColor: Colors.transparent,
                decoration: const InputDecoration(
                  filled: false,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  counterText: '',
                ),
                onChanged: (text) {
                  setState(() => _error = null);
                  if (text.length == 6) _verify();
                },
                onSubmitted: (_) => _verify(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
