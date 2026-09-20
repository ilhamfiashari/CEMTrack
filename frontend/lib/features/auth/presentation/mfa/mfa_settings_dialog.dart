import 'dart:async';

import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/core/security/passkey_platform.dart';
import 'package:smart_emission_tracker/features/auth/presentation/passkey/passkey_enrollment_dialog.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Pengaturan autentikasi dua faktor (MFA): nonaktif, passkey, atau OTP email.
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
  passkey('passkey');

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
  Timer? _timer;

  bool _isLoading = true;
  bool _isBusy = false;
  bool _isSendingCode = false;
  String? _loadError;
  String? _error;
  String? _info;

  _Method _current = _Method.off;
  _Method _selected = _Method.off;
  int _passkeyCount = 0;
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
      if (data is! Map) throw Exception('Respons pengaturan tidak valid.');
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
      setState(() => _info = 'Kode dikirim ke $_emailHint.');
      _startCooldown(
        response is Map && response['resend_after_seconds'] is int
            ? response['resend_after_seconds'] as int
            : 30,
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
      setState(() => _error = 'Masukkan password saat ini.');
      return;
    }
    if (_needsEmailCode && _codeController.text.trim().length != 6) {
      setState(() => _error = 'Masukkan 6 digit kode dari email Anda.');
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
          throw Exception(
              'Passkey tersedia di CEMTrack Web pada browser modern.');
        }
        await PasskeyEnrollmentDialog.show(context);
        final status = await api.get(endpoint: '/mfa');
        if (status is! Map || (status['passkey_count'] as num? ?? 0) == 0) {
          // Pendaftaran dibatalkan; tidak ada yang berubah.
          if (mounted) setState(() => _isBusy = false);
          return;
        }
        if (status['method'] != _Method.passkey.wire) {
          _finish(await api.post(
            endpoint: '/mfa/method',
            body: {'method': _Method.passkey.wire},
          ));
        } else {
          _finish({'message': 'Autentikasi dua faktor memakai passkey aktif.'});
        }
        return;
      }

      final body = <String, dynamic>{'method': _selected.wire};
      if (_needsPassword) body['current_password'] = _passwordController.text;
      if (_needsEmailCode) body['code'] = _codeController.text.trim();

      _finish(await api.post(endpoint: '/mfa/method', body: body));
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _finish(dynamic response) {
    final message = response is Map && response['message'] is String
        ? response['message'] as String
        : 'Pengaturan autentikasi dua faktor diperbarui.';
    if (mounted) Navigator.pop(context);
    if (widget.parentContext.mounted) {
      CommonUtils.showSnackbar(
        context: widget.parentContext,
        content: message,
        bgColor: colorSuccess,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Autentikasi Dua Faktor'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: _isLoading
            ? const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              )
            : _loadError != null
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_loadError!,
                          style: const TextStyle(color: colorDanger)),
                      TextButton(
                          onPressed: _load, child: const Text('Coba lagi')),
                    ],
                  )
                : SingleChildScrollView(child: _buildBody()),
      ),
      actions: [
        TextButton(
          onPressed: _isBusy ? null : () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
        if (!_isLoading && _loadError == null)
          FilledButton(
            onPressed: _isBusy || _selected == _current ? null : _save,
            child: _isBusy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Simpan'),
          ),
      ],
    );
  }

  Widget _buildBody() {
    final passkeySupported = PasskeyPlatform.isSupported;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bersifat pilihan. Bila diaktifkan, setelah password atau akun Google Anda benar, Anda perlu satu langkah verifikasi tambahan saat login.',
        ),
        const SizedBox(height: 12),
        _optionTile(
          method: _Method.off,
          icon: Icons.lock_open_outlined,
          title: 'Nonaktif',
          subtitle: 'Login hanya dengan password atau akun Google.',
        ),
        _optionTile(
          method: _Method.emailOtp,
          icon: Icons.mark_email_read_outlined,
          title: 'OTP via Email',
          subtitle: 'Kode 6 digit dikirim ke $_emailHint setiap login.',
        ),
        _optionTile(
          method: _Method.passkey,
          icon: Icons.phonelink_lock_outlined,
          title: 'Passkey',
          subtitle: !passkeySupported
              ? 'Tersedia di CEMTrack Web pada browser modern.'
              : _passkeyCount == 0
                  ? 'Face ID, sidik jari, atau PIN perangkat. Anda akan diminta mendaftarkan passkey.'
                  : 'Face ID, sidik jari, atau PIN perangkat ($_passkeyCount passkey terdaftar).',
          enabled: passkeySupported || _passkeyCount > 0,
        ),
        if (_selected != _current) ...[
          const SizedBox(height: 12),
          if (_needsPassword)
            TextField(
              controller: _passwordController,
              obscureText: true,
              enabled: !_isBusy,
              decoration: const InputDecoration(
                labelText: 'Password saat ini',
                helperText: 'Diperlukan untuk menonaktifkan MFA.',
                border: OutlineInputBorder(),
              ),
            ),
          if (_needsEmailCode) ...[
            Text(
              _selected == _Method.emailOtp
                  ? 'Konfirmasi dulu bahwa Anda dapat menerima email di $_emailHint.'
                  : 'Untuk menonaktifkan MFA, konfirmasi dengan kode yang dikirim ke $_emailHint.',
              style: styleTextGrey(fontSize: 13.5),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _codeController,
                    enabled: !_isBusy,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Kode 6 digit',
                      border: OutlineInputBorder(),
                      counterText: '',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 56,
                  child: OutlinedButton(
                    onPressed: _isBusy || _isSendingCode || _cooldown > 0
                        ? null
                        : _sendCode,
                    child: _isSendingCode
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_cooldown > 0 ? '$_cooldown dtk' : 'Kirim kode'),
                  ),
                ),
              ],
            ),
          ],
        ],
        if (_info != null) ...[
          const SizedBox(height: 8),
          Text(_info!,
              style: const TextStyle(color: colorSuccess, fontSize: 13)),
        ],
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!,
              style: const TextStyle(color: colorDanger, fontSize: 13)),
        ],
      ],
    );
  }

  Widget _optionTile({
    required _Method method,
    required IconData icon,
    required String title,
    required String subtitle,
    bool enabled = true,
  }) {
    final selected = _selected == method;
    final isCurrent = _current == method;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: enabled ? () => _select(method) : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? kPrimaryColor : Colors.grey.withAlpha(90),
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? kPrimaryColor : Colors.grey,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Icon(icon, size: 22, color: kPrimaryColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ),
                          if (isCurrent) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: colorSuccess.withAlpha(30),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text('Aktif',
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: colorSuccess)),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(subtitle, style: styleTextGrey(fontSize: 13)),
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
}
