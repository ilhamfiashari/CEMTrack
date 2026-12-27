import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../widgets/auth_form.dart';
import 'reauthentication.dart';

/// Memasang atau mengganti aplikasi autentikator (TOTP), untuk semua peran.
///
/// Dua langkah: (1) re-autentikasi untuk mendapat secret baru dari server,
/// (2) pindai QR lalu buktikan dengan satu kode 6 digit. Secret lama baru
/// diganti setelah langkah (2) berhasil, jadi perangkat lama tetap berfungsi
/// sampai saat itu.
class TotpEnrollmentDialog extends StatefulWidget {
  const TotpEnrollmentDialog._({required this.hasPassword});

  final bool hasPassword;

  /// `true` bila berhasil dikonfirmasi, `false`/`null` bila dibatalkan.
  static Future<bool?> show(BuildContext context) async {
    final isGoogleAccount = await Reauthentication.isGoogleAccount();
    if (!context.mounted) return null;
    return showDialog<bool>(
      context: context,
      builder: (_) => TotpEnrollmentDialog._(hasPassword: !isGoogleAccount),
    );
  }

  @override
  State<TotpEnrollmentDialog> createState() => _TotpEnrollmentDialogState();
}

class _TotpEnrollmentDialogState extends State<TotpEnrollmentDialog> {
  final _reauth = GlobalKey<ReauthenticationState>();
  bool _isLoading = false;
  String? _error;
  String _code = '';
  int _rejections = 0;

  /// Diisi server setelah langkah pertama.
  ({String secret, String uri})? _setup;

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) setState(() => _error = authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _start() => _run(() async {
    final invalid = AppLocalizations.of(context)!.mfaTotpOptionsInvalid;
    final credentials = await _reauth.currentState!.credentials();
    final result = await sl<DioClient>().post(
      endpoint: '/mfa/totp/setup',
      body: credentials,
    );
    if (result case {
      'secret': final String secret,
      'otpauth_uri': final String uri,
    }) {
      if (mounted) setState(() => _setup = (secret: secret, uri: uri));
      return;
    }
    throw Exception(invalid);
  });

  Future<void> _confirm() async {
    final complete = _code.length == 6;
    await _run(() async {
      if (!complete) {
        throw Exception(AppLocalizations.of(context)!.mfaEnter6Digits);
      }
      await sl<DioClient>().post(
        endpoint: '/mfa/totp/confirm',
        body: {'code': _code},
      );
      if (mounted) Navigator.pop(context, true);
    });
    // Kode yang ditolak dikosongkan; yang belum lengkap dibiarkan.
    if (complete && mounted && _error != null) {
      setState(() {
        _code = '';
        _rejections++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final setup = _setup;
    return AppDialog(
      title: l10n.mfaTotpEnableTitle,
      actions: [
        OutlinedButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context, false),
          child: Text(l10n.mfaCancel),
        ),
        AppSubmitButton(
          label: setup == null ? l10n.mfaEnable : l10n.mfaVerify,
          isLoading: _isLoading,
          onPressed: setup == null ? _start : _confirm,
        ),
      ],
      child: SecurityDialogBody(
        text: widget.hasPassword || setup != null
            ? l10n.mfaTotpIntro
            : l10n.mfaTotpGoogleIntro,
        error: _error,
        children: setup == null
            ? [
                Reauthentication(
                  key: _reauth,
                  hasPassword: widget.hasPassword,
                  enabled: !_isLoading,
                ),
              ]
            : _verifyStep(l10n, setup),
      ),
    );
  }

  List<Widget> _verifyStep(
    AppLocalizations l10n,
    ({String secret, String uri}) setup,
  ) {
    final p = AppPalette.of(context);
    return [
      Center(
        // Latar putih juga di mode gelap, supaya kamera bisa membacanya.
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppPalette.controlRadius),
            border: Border.all(color: p.line),
          ),
          child: QrImageView(
            data: setup.uri,
            size: 180,
            backgroundColor: Colors.white,
          ),
        ),
      ),
      const SizedBox(height: 16),
      Text(
        l10n.mfaTotpManualEntry,
        style: TextStyle(color: p.inkSoft, fontSize: 13.5, height: 1.45),
      ),
      Row(
        children: [
          Expanded(
            child: SelectableText(
              setup.secret,
              style: TextStyle(
                color: p.ink,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).copyButtonLabel,
            onPressed: () {
              Clipboard.setData(ClipboardData(text: setup.secret));
              CommonUtils.showSnackbar(
                context: context,
                content: l10n.mfaTotpSecretCopied,
              );
            },
            icon: Icon(Icons.copy_rounded, size: 18, color: p.inkSoft),
          ),
        ],
      ),
      const SizedBox(height: 14),
      AppField(
        label: l10n.mfaTotpEnterCode,
        child: AuthOtpInput(
          autofocus: true,
          enabled: !_isLoading,
          rejections: _rejections,
          onChanged: (code) => _code = code,
        ),
      ),
    ];
  }
}
