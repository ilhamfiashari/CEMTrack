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

class _UpdatePasswordDialogBodyState
    extends State<_UpdatePasswordDialogBody> {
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
                content: 'Password berhasil diperbarui.',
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
                              'Ubah Password',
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
                        'Masukan password lama dan password baru Anda',
                        style: styleTextGrey(fontSize: 12),
                      ),
                      const SizedBox(height: 20),
                      LabeledTextformfield(
                        label: 'Password Lama',
                        controller: _oldPasswordCtr,
                        hint: 'Masukan password lama',
                        obscure: !_showOldPassword,
                        labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor),
                        textStyle: TextStyle(color: textColor),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'field ini harus diisi';
                          }
                          return null;
                        },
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
                        label: 'Password Baru',
                        controller: _passwordCtr,
                        hint: 'Masukan password baru',
                        obscure: !_showPassword,
                        labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor),
                        textStyle: TextStyle(color: textColor),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'field ini harus diisi';
                          } else if (value.length < 8) {
                            return 'password minimal 8 karakter';
                          } else if (!RegExp(r'[A-Z]').hasMatch(value) ||
                              !RegExp(r'[a-z]').hasMatch(value)) {
                            return 'password harus mengandung huruf besar dan kecil';
                          } else if (!RegExp(r'[\d\W]').hasMatch(value)) {
                            return 'password harus mengandung angka atau simbol';
                          } else if (value == _oldPasswordCtr.text) {
                            return 'password baru tidak boleh sama dengan password lama';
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
                          onTap: () => setState(
                              () => _showPassword = !_showPassword),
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
                          valid: _characterValid, label: 'Minimal 8 karakter'),
                      _ValidityRow(
                          valid: _capsCharacterValid,
                          label: 'Mengandung huruf besar dan kecil'),
                      _ValidityRow(
                          valid: _symbolValid,
                          label: 'Mengandung angka dan simbol'),
                      const SizedBox(height: 16),
                      LabeledTextformfield(
                        label: 'Konfirmasi Password Baru',
                        controller: _confirmPasswordCtr,
                        hint: 'Konfirmasi password baru',
                        obscure: !_showConfirmPassword,
                        labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor),
                        textStyle: TextStyle(color: textColor),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'field ini harus diisi';
                          } else if (value != _passwordCtr.text) {
                            return 'password tidak sama';
                          }
                          return null;
                        },
                        trailing: InkWell(
                          onTap: () => setState(() => _showConfirmPassword =
                              !_showConfirmPassword),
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
                        label: 'Simpan Password',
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
