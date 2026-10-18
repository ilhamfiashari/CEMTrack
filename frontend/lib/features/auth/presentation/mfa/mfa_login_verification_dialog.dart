import 'dart:async';

import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Dialog verifikasi MFA yang dipakai oleh kode dari email dan aplikasi
/// autentikator. Tampilan kotak per-digit membuat kode lebih mudah dipindai.
class MfaLoginVerificationDialog extends StatefulWidget {
  final String mfaToken;
  final String verificationEndpoint;
  final bool isAuthenticator;
  final String? emailHint;
  final int resendAfterSeconds;

  const MfaLoginVerificationDialog({
    super.key,
    required this.mfaToken,
    required this.verificationEndpoint,
    required this.isAuthenticator,
    this.emailHint,
    this.resendAfterSeconds = 60,
  });

  @override
  State<MfaLoginVerificationDialog> createState() =>
      _MfaLoginVerificationDialogState();
}

class _MfaLoginVerificationDialogState
    extends State<MfaLoginVerificationDialog> {
  static const _codeLength = 6;
  final _controllers = List.generate(_codeLength, (_) => TextEditingController());
  final _focusNodes = List.generate(_codeLength, (_) => FocusNode());
  Timer? _timer;
  late int _cooldown;
  String? _emailHint;
  String? _error;
  bool _isVerifying = false;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _cooldown = widget.resendAfterSeconds;
    _emailHint = widget.emailHint;
    if (!widget.isAuthenticator) _startCooldown(_cooldown);
    for (final node in _focusNodes) {
      node.addListener(() {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  String get _code => _controllers.map((controller) => controller.text).join();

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

  void _onDigitChanged(int index, String value) {
    if (_error != null) setState(() => _error = null);
    if (value.isNotEmpty && index < _codeLength - 1) {
      _focusNodes[index + 1].requestFocus();
    }
    if (_code.length == _codeLength) _verify();
  }

  KeyEventResult _onKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      _focusNodes[index - 1].requestFocus();
      _controllers[index - 1].clear();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Future<void> _verify() async {
    if (_isVerifying) return;
    final l10n = AppLocalizations.of(context)!;
    if (_code.length != _codeLength) {
      setState(() => _error = l10n.mfaEnter6Digits);
      _focusNodes[_controllers.indexWhere((controller) => controller.text.isEmpty)]
          .requestFocus();
      return;
    }
    setState(() {
      _isVerifying = true;
      _error = null;
    });
    try {
      final response = await sl<DioClient>().post(
        endpoint: widget.verificationEndpoint,
        body: {'mfa_token': widget.mfaToken, 'code': _code},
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
      for (final controller in _controllers) {
        controller.clear();
      }
      _focusNodes.first.requestFocus();
      _startCooldown(response is Map && response['resend_after_seconds'] is int
          ? response['resend_after_seconds'] as int
          : 60);
    } catch (error) {
      if (mounted) {
        setState(() => _error = error.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = isDark ? Colors.white : const Color(0xFF101B35);
    final muted = isDark ? Colors.white70 : const Color(0xFF66728C);
    final surface = isDark ? const Color(0xFF121C31) : Colors.white;
    final canResend = !widget.isAuthenticator &&
        _cooldown <= 0 &&
        !_isResending &&
        !_isVerifying;
    final body = widget.isAuthenticator
        ? l10n.mfaLoginTotpBody
        : l10n.mfaLoginBody(_emailHint ?? l10n.mfaYourEmail);

    return PopScope(
      canPop: false,
      child: Dialog(
        insetPadding: const EdgeInsets.all(20),
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040, maxHeight: 720),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 760;
              final content = _VerificationContent(
                title: l10n.mfaLoginTitle,
                description: body,
                codeLabel: l10n.mfaLoginCodeLabel,
                cancelLabel: l10n.mfaCancel,
                verifyLabel: l10n.mfaVerify,
                showResend: !widget.isAuthenticator,
                resendLabel: _cooldown > 0
                    ? l10n.mfaResendIn(_cooldown)
                    : l10n.mfaResend,
                isLoading: _isVerifying,
                isResending: _isResending,
                error: _error,
                foreground: foreground,
                muted: muted,
                onCancel: _isVerifying ? null : () => Navigator.pop(context),
                onVerify: _isVerifying ? null : _verify,
                onResend: canResend ? _resend : null,
                codeFields: _buildCodeFields(isDark),
              );

              if (compact) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: _CloseButton(
                          onPressed: _isVerifying
                              ? null
                              : () => Navigator.pop(context),
                        ),
                      ),
                      Image.asset('assets/images/mfa_login_security.png', height: 150),
                      const SizedBox(height: 8),
                      content,
                    ],
                  ),
                );
              }
              return Stack(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF172545) : const Color(0xFFF2F4FF),
                            borderRadius: const BorderRadius.horizontal(left: Radius.circular(28)),
                          ),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(40),
                              child: Image.asset('assets/images/mfa_login_security.png', fit: BoxFit.contain),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 6,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(48, 54, 48, 36),
                          child: content,
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    top: 16,
                    right: 16,
                    child: _CloseButton(onPressed: _isVerifying ? null : () => Navigator.pop(context)),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCodeFields(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(_codeLength, (index) {
        return SizedBox(
          width: 48,
          height: 58,
          child: Focus(
            onKeyEvent: (_, event) => _onKeyEvent(index, event),
            child: TextField(
              controller: _controllers[index],
              focusNode: _focusNodes[index],
              enabled: !_isVerifying,
              autofocus: index == 0,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              textInputAction: index == _codeLength - 1
                  ? TextInputAction.done
                  : TextInputAction.next,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 1,
              onChanged: (value) => _onDigitChanged(index, value),
              onSubmitted: (_) => index == _codeLength - 1
                  ? _verify()
                  : _focusNodes[index + 1].requestFocus(),
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF1D2A55),
              ),
              decoration: InputDecoration(
                counterText: '',
                contentPadding: EdgeInsets.zero,
                filled: true,
                fillColor: isDark ? const Color(0xFF1C2943) : const Color(0xFFF8F9FF),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: isDark ? Colors.white24 : const Color(0xFFE0E4F3), width: 2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: kPrimaryColor, width: 3),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _VerificationContent extends StatelessWidget {
  final String title;
  final String description;
  final String codeLabel;
  final String cancelLabel;
  final String verifyLabel;
  final bool showResend;
  final String resendLabel;
  final bool isLoading;
  final bool isResending;
  final String? error;
  final Color foreground;
  final Color muted;
  final VoidCallback? onCancel;
  final VoidCallback? onVerify;
  final VoidCallback? onResend;
  final Widget codeFields;

  const _VerificationContent({
    required this.title, required this.description, required this.codeLabel,
    required this.cancelLabel, required this.verifyLabel, required this.showResend,
    required this.resendLabel,
    required this.isLoading, required this.isResending,
    required this.error, required this.foreground, required this.muted,
    required this.onCancel, required this.onVerify, required this.onResend,
    required this.codeFields,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontSize: 32, height: 1.15, fontWeight: FontWeight.w800, color: foreground)),
        const SizedBox(height: 16),
        Text(description, style: TextStyle(fontSize: 16, height: 1.55, color: muted)),
        const SizedBox(height: 30),
        Text(codeLabel, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kPrimaryColor)),
        const SizedBox(height: 12),
        codeFields,
        if (error != null) ...[
          const SizedBox(height: 10),
          Text(error!, style: const TextStyle(color: colorDanger, fontSize: 13)),
        ],
        if (showResend) ...[
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: onResend,
            icon: isResending
                ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.refresh_rounded, size: 18),
            label: Text(resendLabel),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(onPressed: onCancel, child: Text(cancelLabel)),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: onVerify,
              style: FilledButton.styleFrom(
                backgroundColor: kPrimaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: isLoading
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.arrow_forward_rounded),
              label: Text(verifyLabel),
            ),
          ],
        ),
      ],
    );
  }
}

class _CloseButton extends StatelessWidget {
  final VoidCallback? onPressed;
  const _CloseButton({required this.onPressed});

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
        onPressed: onPressed,
        icon: const Icon(Icons.close_rounded),
        tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
      );
}
