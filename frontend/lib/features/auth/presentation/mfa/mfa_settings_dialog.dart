import 'dart:async';

import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/core/security/passkey_platform.dart';
import 'package:smart_emission_tracker/features/auth/presentation/mfa/totp_enrollment_dialog.dart';
import 'package:smart_emission_tracker/features/auth/presentation/mfa/recovery_codes_dialog.dart';
import 'package:smart_emission_tracker/features/auth/presentation/passkey/passkey_enrollment_dialog.dart';
import 'package:smart_emission_tracker/imports.dart';

import 'reauthentication.dart';

/// Pengaturan autentikasi dua faktor (MFA): nonaktif, OTP email, passkey,
/// atau aplikasi autentikator (TOTP - Google Authenticator, Microsoft
/// Authenticator, dll).
///
/// MFA bersifat pilihan - akun yang tidak memilih login seperti biasa.
/// Perubahan yang mengubah/menurunkan keamanan dikonfirmasi dulu (password
/// saat ini untuk akun ber-password, atau kode yang dikirim ke email).
class MfaSettingsDialog {
  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => _MfaSettingsDialog(parentContext: context),
    );
  }
}

enum _Method {
  off('off'),
  emailOtp('email_otp'),
  passkey('passkey'),
  totp('totp');

  const _Method(this.wire);
  final String wire;

  static _Method parse(Object? value) => _Method.values.firstWhere(
    (m) => m.wire == value,
    orElse: () => _Method.off,
  );
}

class _MfaSettingsDialog extends StatefulWidget {
  final BuildContext parentContext;

  const _MfaSettingsDialog({required this.parentContext});

  @override
  State<_MfaSettingsDialog> createState() => _MfaSettingsDialogState();
}

class _MfaSettingsDialogState extends State<_MfaSettingsDialog> {
  final _passwordController = TextEditingController();
  final _codeController = TextEditingController();
  final _confirmationKey = GlobalKey();
  Timer? _timer;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  bool _isLoading = true;
  bool _isBusy = false;
  bool _isSendingCode = false;
  String? _loadError;
  String? _error;
  String? _info;

  _Method _current = _Method.off;
  _Method _selected = _Method.off;
  int _passkeyCount = 0;
  int _recoveryRemaining = 0;
  bool _totpEnabled = false;
  bool _hasPassword = true;
  String _emailHint = '';
  int _cooldown = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _passwordController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _apply(Map data) {
    _current = _Method.parse(data['method']);
    _passkeyCount = (data['passkey_count'] as num?)?.toInt() ?? 0;
    _recoveryRemaining =
        (data['recovery_codes_remaining'] as num?)?.toInt() ?? 0;
    _totpEnabled = data['totp_enabled'] as bool? ?? false;
    _hasPassword = data['has_password'] as bool? ?? true;
    _emailHint = data['email_hint'] as String? ?? '';
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final data = await sl<DioClient>().get(endpoint: '/mfa');
      if (data is! Map) throw Exception(_l10n.mfaInvalidSettingsResponse);
      if (!mounted) return;
      setState(() {
        _apply(data);
        _selected = _current;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _select(_Method method) {
    if (_isBusy) return;
    setState(() {
      _selected = method;
      _error = null;
      _info = null;
    });
    // Konfirmasi muncul di bawah pilihan; di layar pendek letaknya di luar
    // pandangan, jadi digulir sampai terlihat.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _confirmationKey.currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(
        target,
        alignment: 1,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: MediaQuery.disableAnimationsOf(target)
            ? Duration.zero
            : const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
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

  Future<void> _sendCode() async {
    setState(() {
      _isSendingCode = true;
      _error = null;
      _info = null;
    });
    try {
      final response = await sl<DioClient>().post(
        endpoint: '/mfa/code',
        body: const {},
      );
      if (!mounted) return;
      setState(() => _info = _l10n.mfaCodeSentTo(_emailHint));
      _startCooldown(
        response is Map && response['resend_after_seconds'] is int
            ? response['resend_after_seconds'] as int
            : 60,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isSendingCode = false);
    }
  }

  bool get _needsPassword => _selected == _Method.off && _hasPassword;
  bool get _needsEmailCode =>
      _selected == _Method.emailOtp ||
      (_selected == _Method.off && !_hasPassword);

  Future<void> _save() async {
    if (_selected == _current) return;

    if (_needsPassword && _passwordController.text.isEmpty) {
      setState(() => _error = _l10n.mfaEnterPassword);
      return;
    }
    if (_needsEmailCode && _codeController.text.trim().length != 6) {
      setState(() => _error = _l10n.mfaEnterCodeFromEmail);
      return;
    }

    setState(() {
      _isBusy = true;
      _error = null;
      _info = null;
    });
    try {
      final api = sl<DioClient>();

      // Passkey belum ada: daftarkan dulu (butuh re-autentikasi, ditangani
      // dialog pendaftaran), lalu aktifkan sebagai metode MFA.
      if (_selected == _Method.passkey && _passkeyCount == 0) {
        if (!PasskeyPlatform.isSupported) {
          throw Exception(_l10n.mfaPasskeyUnsupported);
        }
        await PasskeyEnrollmentDialog.show(context);
        final status = await api.get(endpoint: '/mfa');
        if (status is! Map || (status['passkey_count'] as num? ?? 0) == 0) {
          // Pendaftaran dibatalkan; tidak ada yang berubah.
          if (mounted) setState(() => _isBusy = false);
          return;
        }
        if (status['method'] != _Method.passkey.wire) {
          await api.post(
            endpoint: '/mfa/method',
            body: {'method': _Method.passkey.wire},
          );
        }
        _finish(_Method.passkey);
        return;
      }

      // Secret TOTP belum ada: jalankan penyiapan (QR + konfirmasi kode)
      // dulu, baru aktifkan sebagai metode MFA.
      if (_selected == _Method.totp && !_totpEnabled) {
        final confirmed = await TotpEnrollmentDialog.show(context);
        if (confirmed != true) {
          if (mounted) setState(() => _isBusy = false);
          return;
        }
        await api.post(
          endpoint: '/mfa/method',
          body: {'method': _Method.totp.wire},
        );
        _finish(_Method.totp);
        return;
      }

      final body = <String, dynamic>{'method': _selected.wire};
      if (_needsPassword) body['current_password'] = _passwordController.text;
      if (_needsEmailCode) body['code'] = _codeController.text.trim();

      await api.post(endpoint: '/mfa/method', body: body);
      _finish(_selected);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _finish(_Method method) {
    if (!mounted) return;
    final l10n = _l10n;
    final message = switch (method) {
      _Method.off => l10n.mfaDoneOff,
      _Method.emailOtp => l10n.mfaDoneEmail,
      _Method.passkey => l10n.mfaDonePasskey,
      _Method.totp => l10n.mfaDoneTotp,
    };
    Navigator.pop(context);
    if (widget.parentContext.mounted) {
      CommonUtils.showSnackbar(context: widget.parentContext, content: message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = _l10n;
    final ready = !_isLoading && _loadError == null;
    return AppDialog(
      title: l10n.mfaTitle,
      maxWidth: 500,
      actions: [
        OutlinedButton(
          onPressed: _isBusy ? null : () => Navigator.pop(context),
          child: Text(l10n.mfaClose),
        ),
        if (ready)
          AppSubmitButton(
            label: l10n.mfaSave,
            isLoading: _isBusy,
            onPressed: _selected == _current ? null : _save,
          ),
      ],
      child: ready
          ? _body(l10n)
          : _isLoading
          ? const SizedBox(
              height: 120,
              child: Center(child: CircularProgressIndicator()),
            )
          : AppMessage(
              text: _loadError!,
              actionLabel: l10n.mfaRetry,
              onAction: _load,
            ),
    );
  }

  Widget _body(AppLocalizations l10n) {
    final p = AppPalette.of(context);
    final passkeySupported = PasskeyPlatform.isSupported;
    final options = [
      _option(_Method.off, l10n.mfaOptionOff, l10n.mfaOptionOffDesc),
      _option(
        _Method.emailOtp,
        l10n.mfaOptionEmail,
        l10n.mfaOptionEmailDesc(_emailHint),
      ),
      _option(
        _Method.passkey,
        l10n.mfaOptionPasskey,
        !passkeySupported
            ? l10n.mfaPasskeyUnsupported
            : _passkeyCount == 0
            ? l10n.mfaPasskeyDescNew
            : l10n.mfaPasskeyDescRegistered(_passkeyCount),
        enabled: passkeySupported || _passkeyCount > 0,
      ),
      _option(
        _Method.totp,
        l10n.mfaOptionTotp,
        _totpEnabled
            ? l10n.mfaOptionTotpDescRegistered
            : l10n.mfaOptionTotpDescNew,
      ),
    ];
    return SecurityDialogBody(
      text: l10n.mfaIntro,
      error: _error,
      children: [
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppPalette.controlRadius),
            border: Border.all(color: p.line),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: RadioGroup<_Method>(
              groupValue: _selected,
              onChanged: (method) {
                if (method != null) _select(method);
              },
              child: Column(
                children: [
                  for (final (i, option) in options.indexed) ...[
                    if (i > 0) const Divider(),
                    option,
                  ],
                ],
              ),
            ),
          ),
        ),
        if (_selected != _current)
          Column(
            key: _confirmationKey,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _confirmation(l10n, p),
          ),
        if (_info != null) ...[
          const SizedBox(height: 10),
          Text(_info!, style: TextStyle(color: p.accent, fontSize: 13.5)),
        ],
        if (_totpEnabled || _current != _Method.off) const SizedBox(height: 14),
        if (_totpEnabled)
          _link(l10n.mfaTotpManageReset, () async {
            final confirmed = await TotpEnrollmentDialog.show(context);
            if (confirmed == true) await _load();
          }),
        if (_current != _Method.off)
          _link(l10n.mfaRecoveryManage, () async {
            await RecoveryCodesDialog.show(
              context,
              hasPassword: _hasPassword,
              remaining: _recoveryRemaining,
            );
            if (mounted) await _load();
          }, note: l10n.mfaRecoveryRemaining(_recoveryRemaining)),
      ],
    );
  }

  /// Password atau kode email yang diminta sebelum perubahan disimpan.
  List<Widget> _confirmation(AppLocalizations l10n, AppPalette p) => [
    if (_needsPassword) ...[
      const SizedBox(height: 18),
      AppField(
        label: l10n.mfaCurrentPassword,
        note: l10n.mfaCurrentPasswordHelper,
        child: TextField(
          key: const ValueKey('mfa-password'),
          controller: _passwordController,
          obscureText: true,
          enabled: !_isBusy,
          style: TextStyle(color: p.ink, fontSize: 14),
          decoration: appInputDecoration(context),
        ),
      ),
    ],
    if (_needsEmailCode) ...[
      const SizedBox(height: 18),
      Text(
        _selected == _Method.emailOtp
            ? l10n.mfaEnableConfirmHint(_emailHint)
            : l10n.mfaDisableConfirmHint(_emailHint),
        style: TextStyle(color: p.inkSoft, fontSize: 13.5, height: 1.45),
      ),
      const SizedBox(height: 10),
      AppField(
        label: l10n.mfaCodeLabel,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('mfa-code'),
                controller: _codeController,
                enabled: !_isBusy,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                style: TextStyle(
                  color: p.ink,
                  fontSize: 15,
                  letterSpacing: 2,
                  fontFeatures: AppPalette.figures,
                ),
                decoration: appInputDecoration(context),
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton(
              onPressed: _isBusy || _isSendingCode || _cooldown > 0
                  ? null
                  : _sendCode,
              child: _isSendingCode
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      _cooldown > 0
                          ? l10n.mfaSecondsShort(_cooldown)
                          : l10n.mfaSendCode,
                    ),
            ),
          ],
        ),
      ),
    ],
  ];

  Widget _option(
    _Method method,
    String title,
    String description, {
    bool enabled = true,
  }) {
    final p = AppPalette.of(context);
    return RadioListTile<_Method>(
      value: method,
      enabled: enabled && !_isBusy,
      contentPadding: const EdgeInsets.fromLTRB(8, 4, 16, 4),
      title: Row(
        children: [
          Flexible(
            child: Text(
              title,
              style: TextStyle(
                color: enabled ? p.ink : p.inkFaint,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (method == _current) ...[
            const SizedBox(width: 10),
            AppStatus(label: _l10n.mfaActiveBadge, color: p.co2),
          ],
        ],
      ),
      subtitle: Text(
        description,
        style: TextStyle(color: p.inkSoft, fontSize: 13, height: 1.4),
      ),
    );
  }

  Widget _link(String label, VoidCallback onTap, {String? note}) {
    final p = AppPalette.of(context);
    return InkWell(
      onTap: _isBusy ? null : onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: p.accent,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (note != null)
                    Text(
                      note,
                      style: TextStyle(color: p.inkFaint, fontSize: 13),
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: p.inkFaint),
          ],
        ),
      ),
    );
  }
}
