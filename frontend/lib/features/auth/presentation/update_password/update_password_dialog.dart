import '../../../../core/utils/form_validators.dart';
import '../../../../imports.dart';
import '../../../../shared/presentation/widgets/labeled_textformfield.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

/// Popup "Ubah Password" - versi dialog dari [UpdatePasswordScreen] (masih
/// dipertahankan sebagai halaman penuh di Routes.updatePassword untuk deep
/// link), dipakai dari Profile (mobile/desktop) dan Pengaturan supaya
/// mengubah password tidak perlu berpindah halaman.
class UpdatePasswordDialog {
  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (_) => BlocProvider<AuthBloc>(
        create: (context) => sl<AuthBloc>(),
        child: const _UpdatePasswordDialogBody(),
      ),
    );
  }
}

class _UpdatePasswordDialogBody extends StatefulWidget {
  const _UpdatePasswordDialogBody();

  @override
  State<_UpdatePasswordDialogBody> createState() =>
      _UpdatePasswordDialogBodyState();
}

class _UpdatePasswordDialogBodyState extends State<_UpdatePasswordDialogBody> {
  final _formKey = GlobalKey<FormState>();

  final _oldPasswordCtr = TextEditingController();
  final _passwordCtr = TextEditingController();
  final _confirmPasswordCtr = TextEditingController();

  bool _showOldPassword = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _characterValid = false;
  bool _capsCharacterValid = false;
  bool _symbolValid = false;

  @override
  void dispose() {
    _oldPasswordCtr.dispose();
    _passwordCtr.dispose();
    _confirmPasswordCtr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A24);

    return Dialog(
      backgroundColor: isDark ? const Color(0xFF14162A) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 460,
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: BlocConsumer<AuthBloc, AuthState>(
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
          builder: (context, state) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.updatePasswordTitle,
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  color: textColor),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: Icon(Icons.close, color: textColor),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.updatePasswordSubtitle,
                        style: styleTextGrey(fontSize: 12),
                      ),
                      const SizedBox(height: 20),
                      LabeledTextformfield(
                        label: l10n.updatePasswordOldLabel,
                        controller: _oldPasswordCtr,
                        hint: l10n.updatePasswordOldHint,
                        obscure: !_showOldPassword,
                        labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor),
                        textStyle: TextStyle(color: textColor),
                        validator: (value) =>
                            FormValidators.required(l10n, value),
                        trailing: InkWell(
                          onTap: () => setState(
                              () => _showOldPassword = !_showOldPassword),
                          child: Icon(
                            _showOldPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: textColor,
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      LabeledTextformfield(
                        label: l10n.updatePasswordNewLabel,
                        controller: _passwordCtr,
                        hint: l10n.updatePasswordNewHint,
                        obscure: !_showPassword,
                        labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor),
                        textStyle: TextStyle(color: textColor),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n.validatorRequiredField(
                                l10n.validatorThisField);
                          } else if (value.length < 8) {
                            return l10n.updatePasswordMinLengthError;
                          } else if (!RegExp(r'[A-Z]').hasMatch(value) ||
                              !RegExp(r'[a-z]').hasMatch(value)) {
                            return l10n.updatePasswordCaseError;
                          } else if (!RegExp(r'[\d\W]').hasMatch(value)) {
                            return l10n.updatePasswordSymbolError;
                          } else if (value == _oldPasswordCtr.text) {
                            return l10n.updatePasswordSameAsOldError;
                          }
                          return null;
                        },
                        onChange: (value) {
                          final hasUpper = value.contains(RegExp(r'[A-Z]'));
                          final hasLower = value.contains(RegExp(r'[a-z]'));
                          final hasNumber = value.contains(RegExp(r'\d'));
                          final hasSymbol =
                              value.contains(RegExp(r'[^A-Za-z0-9]'));

                          setState(() {
                            _characterValid = value.length >= 8;
                            _capsCharacterValid = hasUpper && hasLower;
                            _symbolValid = hasNumber || hasSymbol;
                          });
                        },
                        trailing: InkWell(
                          onTap: () =>
                              setState(() => _showPassword = !_showPassword),
                          child: Icon(
                            _showPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: textColor,
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _ValidityRow(
                          valid: _characterValid,
                          label: l10n.updatePasswordMinLengthHint),
                      _ValidityRow(
                          valid: _capsCharacterValid,
                          label: l10n.updatePasswordCaseHint),
                      _ValidityRow(
                          valid: _symbolValid,
                          label: l10n.updatePasswordSymbolHint),
                      const SizedBox(height: 16),
                      LabeledTextformfield(
                        label: l10n.updatePasswordConfirmLabel,
                        controller: _confirmPasswordCtr,
                        hint: l10n.updatePasswordConfirmHint,
                        obscure: !_showConfirmPassword,
                        labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor),
                        textStyle: TextStyle(color: textColor),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n.validatorRequiredField(
                                l10n.validatorThisField);
                          } else if (value != _passwordCtr.text) {
                            return l10n.updatePasswordMismatchError;
                          }
                          return null;
                        },
                        trailing: InkWell(
                          onTap: () => setState(() =>
                              _showConfirmPassword = !_showConfirmPassword),
                          child: Icon(
                            _showConfirmPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: textColor,
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      WidgetElevatedButton(
                        label: l10n.updatePasswordSaveButton,
                        isLoading: state.isLoading,
                        onPressed: () {
                          if (!_formKey.currentState!.validate()) return;

                          context.read<AuthBloc>().add(
                                AuthEvent.updatePassword(
                                  currentPassword: _oldPasswordCtr.text,
                                  newPassword: _passwordCtr.text,
                                  confirmPassword: _confirmPasswordCtr.text,
                                ),
                              );
                        },
                        labelStyle: styleTextWhite(),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ValidityRow extends StatelessWidget {
  final bool valid;
  final String label;

  const _ValidityRow({required this.valid, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Visibility(
          visible: valid,
          child: const Padding(
            padding: EdgeInsets.only(right: 8),
            child: Icon(Icons.done, color: colorSuccess, size: 16),
          ),
        ),
        Expanded(
          child: Text(label, style: valid ? styleTextGreen() : styleTextGrey()),
        ),
      ],
    );
  }
}
