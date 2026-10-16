import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Langkah kedua login untuk akun yang memilih MFA "Aplikasi Autentikator"
/// (TOTP). Tidak ada kode yang dikirim server - kodenya dihasilkan sendiri
/// oleh aplikasi autentikator di perangkat pengguna, jadi tidak ada tombol
/// kirim ulang seperti pada [EmailOtpLoginDialog].
///
/// Dipanggil dari repository login (di titik yang sama dengan verifikasi
/// OTP email/passkey), jadi dibuka lewat navigator root, bukan BuildContext
/// layar.
class TotpLoginDialog {
  /// Mengembalikan respons login lengkap (access_token + user), atau `null`
  /// bila pengguna membatalkan.
  static Future<Map<String, dynamic>?> show({required String mfaToken}) {
    final context = rootNavigatorKey.currentState?.overlay?.context;
    if (context == null) return Future.value(null);

    return showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _TotpLoginDialog(mfaToken: mfaToken),
    );
  }
}

class _TotpLoginDialog extends StatefulWidget {
  final String mfaToken;

  const _TotpLoginDialog({required this.mfaToken});

  @override
  State<_TotpLoginDialog> createState() => _TotpLoginDialogState();
}

class _TotpLoginDialogState extends State<_TotpLoginDialog> {
  final _codeController = TextEditingController();
  bool _isVerifying = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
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
        endpoint: '/mfa/totp/verify',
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
              Text(l10n.mfaLoginTotpBody),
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
