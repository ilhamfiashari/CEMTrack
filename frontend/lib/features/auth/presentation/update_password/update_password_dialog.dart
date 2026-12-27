import '../../../../imports.dart';
import '../bloc/auth_bloc.dart';
import 'update_password_form.dart';

/// Popup "Ubah Password" dari Profil, Pengaturan, dan Keamanan.
class UpdatePasswordDialog {
  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      return BlocProvider<AuthBloc>(
        create: (_) => sl<AuthBloc>(),
        child: AppDialogSurface(
          maxWidth: 460,
          child: UpdatePasswordForm(
            builder: (context, fields, submit) => AppDialogFrame(
              title: l10n.updatePasswordTitle,
              subtitle: l10n.updatePasswordSubtitle,
              actions: [
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.mfaCancel),
                ),
                submit,
              ],
              child: fields,
            ),
          ),
        ),
      );
    },
  );
}
