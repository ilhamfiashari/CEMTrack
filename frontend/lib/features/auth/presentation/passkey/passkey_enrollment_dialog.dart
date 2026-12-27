import 'package:smart_emission_tracker/core/security/passkey_platform.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../mfa/reauthentication.dart';

/// Mendaftarkan passkey perangkat ini, untuk semua peran.
class PasskeyEnrollmentDialog extends StatefulWidget {
  const PasskeyEnrollmentDialog._({
    required this.parentContext,
    required this.hasPassword,
  });

  /// Tempat pesan berhasil ditampilkan setelah dialog ditutup.
  final BuildContext parentContext;
  final bool hasPassword;

  static Future<void> show(BuildContext context) async {
    if (!PasskeyPlatform.isSupported) {
      CommonUtils.showSnackbar(
        context: context,
        content: AppLocalizations.of(context)!.mfaPasskeyUnsupported,
        bgColor: colorWarning,
      );
      return;
    }
    final isGoogleAccount = await Reauthentication.isGoogleAccount();
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => PasskeyEnrollmentDialog._(
        parentContext: context,
        hasPassword: !isGoogleAccount,
      ),
    );
  }

  @override
  State<PasskeyEnrollmentDialog> createState() =>
      _PasskeyEnrollmentDialogState();
}

class _PasskeyEnrollmentDialogState extends State<PasskeyEnrollmentDialog> {
  final _reauth = GlobalKey<ReauthenticationState>();
  bool _isLoading = false;
  String? _error;

  Future<void> _enroll() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final api = sl<DioClient>();
      final credentials = await _reauth.currentState!.credentials();
      final options = await api.post(
        endpoint: '/passkeys/registration/options',
        body: credentials,
      );
      if (options is! Map || options['publicKey'] is! Map) {
        throw Exception(l10n.mfaPasskeyOptionsInvalid);
      }
      final credential = await PasskeyPlatform.create(
        Map<String, dynamic>.from(options['publicKey'] as Map),
      );
      await api.post(
        endpoint: '/passkeys',
        body: {'credential': credential, 'name': 'Passkey perangkat ini'},
      );
      if (mounted) Navigator.pop(context);
      if (widget.parentContext.mounted) {
        CommonUtils.showSnackbar(
          context: widget.parentContext,
          content: l10n.mfaPasskeyRegistered,
        );
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = authErrorMessage(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppDialog(
      title: l10n.mfaPasskeyEnableTitle,
      actions: [
        OutlinedButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: Text(l10n.mfaCancel),
        ),
        AppSubmitButton(
          label: l10n.mfaEnable,
          isLoading: _isLoading,
          onPressed: _enroll,
        ),
      ],
      child: SecurityDialogBody(
        text: widget.hasPassword
            ? l10n.mfaPasskeyIntro
            : l10n.mfaPasskeyGoogleIntro,
        error: _error,
        children: [
          Reauthentication(
            key: _reauth,
            hasPassword: widget.hasPassword,
            enabled: !_isLoading,
          ),
        ],
      ),
    );
  }
}
