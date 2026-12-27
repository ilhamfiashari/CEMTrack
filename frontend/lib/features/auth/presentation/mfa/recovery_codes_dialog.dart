import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/imports.dart';

import 'reauthentication.dart';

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
  final _reauth = GlobalKey<ReauthenticationState>();
  List<String>? _codes;
  String? _error;
  bool _busy = false;

  Future<void> _generate() async {
    final invalid = AppLocalizations.of(context)!.mfaInvalidSettingsResponse;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final credentials = await _reauth.currentState!.credentials();
      final response = await sl<DioClient>().post(
        endpoint: '/mfa/recovery/regenerate',
        body: credentials,
      );
      if (response is! Map || response['codes'] is! List) {
        throw Exception(invalid);
      }
      if (!mounted) return;
      setState(() => _codes = List<String>.from(response['codes'] as List));
    } catch (error) {
      if (mounted) setState(() => _error = authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _codes!.join('\n')));
    if (!mounted) return;
    CommonUtils.showSnackbar(
      context: context,
      content: AppLocalizations.of(context)!.mfaRecoveryCopied,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final codes = _codes;
    return AppDialog(
      title: l10n.mfaRecoveryManage,
      subtitle: l10n.mfaRecoveryRemaining(codes?.length ?? widget.remaining),
      actions: [
        OutlinedButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(l10n.mfaClose),
        ),
        if (codes != null)
          FilledButton(onPressed: _copy, child: Text(l10n.mfaRecoveryCopy))
        else
          AppSubmitButton(
            label: widget.remaining > 0
                ? l10n.mfaRecoveryRegenerate
                : l10n.mfaRecoveryGenerate,
            isLoading: _busy,
            onPressed: _generate,
          ),
      ],
      child: SecurityDialogBody(
        text: l10n.mfaRecoveryWarning,
        error: _error,
        children: [
          if (codes == null)
            Reauthentication(
              key: _reauth,
              hasPassword: widget.hasPassword,
              enabled: !_busy,
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: p.sunken,
                borderRadius: BorderRadius.circular(AppPalette.controlRadius),
              ),
              child: SelectableText(
                codes.join('\n'),
                style: TextStyle(
                  color: p.ink,
                  fontSize: 15,
                  height: 1.8,
                  fontWeight: FontWeight.w600,
                  fontFeatures: AppPalette.figures,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
