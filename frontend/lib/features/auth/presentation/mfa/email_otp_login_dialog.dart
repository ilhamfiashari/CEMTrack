import 'dart:async';

import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Langkah kedua login untuk akun yang memilih MFA "OTP via Email".
///
/// Dipanggil dari repository login (di titik yang sama dengan verifikasi
/// passkey), jadi dibuka lewat navigator root, bukan BuildContext layar.
class EmailOtpLoginDialog {
  /// Mengembalikan respons login lengkap (access_token + user), atau `null`
  /// bila pengguna membatalkan.
  static Future<Map<String, dynamic>?> show({
    required String mfaToken,
    String? emailHint,
    int resendAfterSeconds = 60,
  }) {
    // Context milik Navigator itu sendiri tidak bisa dipakai showDialog;
    // context overlay-nya berada DI BAWAH Navigator.
    final context = rootNavigatorKey.currentState?.overlay?.context;
    if (context == null) return Future.value(null);

    return showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _EmailOtpLoginDialog(
        mfaToken: mfaToken,
        emailHint: emailHint,
        resendAfterSeconds: resendAfterSeconds,
      ),
    );
  }
}

class _EmailOtpLoginDialog extends StatefulWidget {
  final String mfaToken;
  final String? emailHint;
  final int resendAfterSeconds;

  const _EmailOtpLoginDialog({
    required this.mfaToken,
    required this.emailHint,
    required this.resendAfterSeconds,
  });

  @override
  State<_EmailOtpLoginDialog> createState() => _EmailOtpLoginDialogState();
}

class _EmailOtpLoginDialogState extends State<_EmailOtpLoginDialog> {
  final _codeController = TextEditingController();
  Timer? _timer;
  String? _emailHint;
  late int _cooldown = widget.resendAfterSeconds;
  bool _isVerifying = false;
  bool _isResending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _emailHint = widget.emailHint;
    _startCooldown(_cooldown);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  void _startCooldown(int seconds) {
    _timer?.cancel();
    setState(() => _cooldown = seconds);
    if (seconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _cooldown = _cooldown - 1);
      if (_cooldown <= 0) timer.cancel();
    });
  }

  Future<void> _verify() async {
    final code = _codeController.text.trim();
    if (code.length != 6) {
      setState(() => _error = AppLocalizations.of(context)!.mfaEnter6Digits);
      return;
    }
    final invalidResponse =
        AppLocalizations.of(context)!.mfaInvalidVerifyResponse;
    setState(() {
      _isVerifying = true;
      _error = null;
    });
    try {
      final response = await sl<DioClient>().post(
        endpoint: '/mfa/email/verify',
        body: {'mfa_token': widget.mfaToken, 'code': code},
      );
      if (response is! Map) {
        throw Exception(invalidResponse);
      }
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
      _startCooldown(
        response is Map && response['resend_after_seconds'] is int
            ? response['resend_after_seconds'] as int
            : 60,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canResend = _cooldown <= 0 && !_isResending && !_isVerifying;
    // Tanpa ini, tombol/gestur kembali Android menutup dialog diam-diam
    // (barrierDismissible:false cuma mencegah tap di luar dialog, BUKAN
    // tombol back sistem - itu tetap mem-pop route ini lewat
    // Navigator.maybePop() bawaan Flutter) sehingga login dilaporkan
    // "dibatalkan" padahal pengguna belum sempat memasukkan kode sama
    // sekali. Pola yang sama dengan UnusualLoginDialog.
    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(l10n.mfaLoginTitle),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.mfaLoginBody(_emailHint ?? l10n.mfaYourEmail)),
              const SizedBox(height: 16),
              TextField(
                controller: _codeController,
                autofocus: true,
                enabled: !_isVerifying,
                keyboardType: TextInputType.number,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                autofillHints: const [AutofillHints.oneTimeCode],
                onSubmitted: (_) => _verify(),
                style: const TextStyle(fontSize: 22, letterSpacing: 6),
                decoration: InputDecoration(
                  labelText: l10n.mfaLoginCodeLabel,
                  border: const OutlineInputBorder(),
                  counterText: '',
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!,
                    style: const TextStyle(color: colorDanger, fontSize: 13)),
              ],
              const SizedBox(height: 4),
              TextButton(
                onPressed: canResend ? _resend : null,
                child: Text(_cooldown > 0
                    ? l10n.mfaResendIn(_cooldown)
                    : l10n.mfaResend),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isVerifying ? null : () => Navigator.pop(context),
            child: Text(l10n.mfaCancel),
          ),
          FilledButton(
            onPressed: _isVerifying ? null : _verify,
            child: _isVerifying
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.mfaVerify),
          ),
        ],
      ),
    );
  }
}
