import 'package:smart_emission_tracker/imports.dart';

import '../../../../core/utils/form_validators.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_form.dart';

/// Mengganti password saat sudah masuk; sama di popup dan di halaman penuh.
class UpdatePasswordForm extends StatefulWidget {
  const UpdatePasswordForm({super.key, required this.builder});

  /// Menempatkan isian dan tombol simpan.
  final Widget Function(BuildContext context, Widget fields, Widget submit)
  builder;

  @override
  State<UpdatePasswordForm> createState() => _UpdatePasswordFormState();
}

class _UpdatePasswordFormState extends State<UpdatePasswordForm> {
  final _formKey = GlobalKey<FormState>();
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      AuthEvent.updatePassword(
        currentPassword: _old.text,
        newPassword: _new.text,
        confirmPassword: _confirm.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.passwordUpdateSuccess) {
          CommonUtils.showSnackbar(
            context: context,
            content: l10n.updatePasswordSuccessMessage,
          );
          context.pop();
        } else if (state.errorMessage != null) {
          CommonUtils.showSnackbar(
            context: context,
            content: state.errorMessage!,
            bgColor: colorDanger,
          );
        }
      },
      builder: (context, state) => Form(
        key: _formKey,
        child: widget.builder(
          context,
          _fields(l10n),
          AppSubmitButton(
            label: l10n.updatePasswordSaveButton,
            isLoading: state.isLoading,
            onPressed: _submit,
          ),
        ),
      ),
    );
  }

  Widget _fields(AppLocalizations l10n) => AutofillGroup(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthField(
          label: l10n.updatePasswordOldLabel,
          controller: _old,
          hint: l10n.updatePasswordOldHint,
          password: true,
          autofillHints: const [AutofillHints.password],
          validator: (value) => FormValidators.required(l10n, value),
        ),
        const SizedBox(height: 18),
        AuthField(
          label: l10n.updatePasswordNewLabel,
          controller: _new,
          hint: l10n.updatePasswordNewHint,
          password: true,
          autofillHints: const [AutofillHints.newPassword],
          onChanged: (_) => setState(() {}),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return l10n.validatorRequiredField(l10n.validatorThisField);
            }
            if (value.length < 8) return l10n.updatePasswordMinLengthError;
            if (!RegExp('[A-Z]').hasMatch(value) ||
                !RegExp('[a-z]').hasMatch(value)) {
              return l10n.updatePasswordCaseError;
            }
            if (!AuthPasswordRules.accepts(value)) {
              return l10n.updatePasswordSymbolError;
            }
            if (value == _old.text) return l10n.updatePasswordSameAsOldError;
            return null;
          },
        ),
        const SizedBox(height: 8),
        AuthPasswordRules(password: _new.text),
        const SizedBox(height: 18),
        AuthField(
          label: l10n.updatePasswordConfirmLabel,
          controller: _confirm,
          hint: l10n.updatePasswordConfirmHint,
          password: true,
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: TextInputAction.done,
          onSubmitted: _submit,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return l10n.validatorRequiredField(l10n.validatorThisField);
            }
            return value == _new.text ? null : l10n.updatePasswordMismatchError;
          },
        ),
      ],
    ),
  );
}
