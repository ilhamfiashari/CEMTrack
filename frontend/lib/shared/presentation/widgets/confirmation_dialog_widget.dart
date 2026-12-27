import 'package:smart_emission_tracker/imports.dart';

/// Meminta kepastian sebelum tindakan yang tidak bisa dibatalkan begitu saja.
class ConfirmationDialogWidget extends StatelessWidget {
  const ConfirmationDialogWidget({
    super.key,
    required this.content,
    required this.onConfirm,
    this.title,
    this.confirmLabel,
    this.danger = false,
  });

  final String content;
  final VoidCallback onConfirm;
  final String? title;
  final String? confirmLabel;

  /// Untuk menghapus.
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    return AppDialog(
      title: title ?? l10n.confirmTitle,
      maxWidth: 420,
      actions: [
        OutlinedButton(
          onPressed: () => context.pop(),
          child: Text(l10n.profileCancelButton),
        ),
        FilledButton(
          style: danger ? appDangerButtonStyle(p) : null,
          onPressed: onConfirm,
          child: Text(confirmLabel ?? l10n.confirmYes),
        ),
      ],
      child: Text(
        content,
        style: TextStyle(color: p.inkSoft, fontSize: 14, height: 1.5),
      ),
    );
  }
}
