import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/labeled_textformfield.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';

class ChangePasswordScreen extends StatefulWidget {
  final String email;

  const ChangePasswordScreen({
    super.key,
    required this.email,
  });

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final _passwordCtr = TextEditingController();
  final _confirmPasswordCtr = TextEditingController();

  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _characterValid = false;
  bool _capsCharacterValid = false;
  bool _symbolValid = false;

  @override
  Widget build(BuildContext context) {
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1E232C);

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.zero,
        child: AppBar(),
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.requestOtpSuccess) {
            CommonUtils.showSnackbar(
              context: context,
              content: 'Password berhasil diperbarui.',
            );

            context.go(Routes.login);
          } else if (state.errorMessage != null) {
            CommonUtils.showSnackbar(
              context: context,
              content: state.errorMessage!,
              bgColor: colorDanger,
            );
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 56, left: 24, right: 24),
                child: Column(
                  children: [
                    Center(
                      child: Image.asset(
                        'assets/images/in_app_logo.webp',
                        width: 144,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Atur Ulang Password',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: textColor),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Buat password baru yang kuat dan mudah anda ingat',
                      style: TextStyle(color: textColor),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                            color: kPrimaryColor.withAlpha(25),
                            shape: BoxShape.circle),
                        child: const Icon(
                          Icons.lock_outlined,
                          color: kPrimaryColor,
                          size: 48,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    LabeledTextformfield(
                      label: 'Password',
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
                        onTap: () {
                          _showPassword = !_showPassword;
                          setState(() {});
                        },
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
                    Row(
                      children: [
                        Visibility(
                          visible: _characterValid,
                          child: const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: Icon(
                              Icons.done,
                              color: colorSuccess,
                              size: 16,
                            ),
                          ),
                        ),
                        Text(
                          'Minimal 8 karakter',
                          style: _characterValid
                              ? styleTextGreen()
                              : styleTextGrey(),
                        )
                      ],
                    ),
                    Row(
                      children: [
                        Visibility(
                          visible: _capsCharacterValid,
                          child: const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: Icon(
                              Icons.done,
                              color: colorSuccess,
                              size: 16,
                            ),
                          ),
                        ),
                        Text(
                          'Mengandung huruf besar dan kecil',
                          style: _capsCharacterValid
                              ? styleTextGreen()
                              : styleTextGrey(),
                        )
                      ],
                    ),
                    Row(
                      children: [
                        Visibility(
                          visible: _symbolValid,
                          child: const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: Icon(
                              Icons.done,
                              color: colorSuccess,
                              size: 16,
                            ),
                          ),
                        ),
                        Text(
                          'Mengandung angka dan simbol',
                          style:
                              _symbolValid ? styleTextGreen() : styleTextGrey(),
                        )
                      ],
                    ),
                    const SizedBox(height: 16),
                    LabeledTextformfield(
                      label: 'Konfirmasi Password',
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
                        onTap: () {
                          _showConfirmPassword = !_showConfirmPassword;
                          setState(() {});
                        },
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
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) {
                        return WidgetElevatedButton(
                          label: 'Kirim kode OTP',
                          isLoading: state.isLoading,
                          onPressed: _capsCharacterValid &&
                                  _characterValid &&
                                  _symbolValid
                              ? () {
                                  if (!_formKey.currentState!.validate()) {
                                    return;
                                  }

                                  context.read<AuthBloc>().add(
                                        AuthEvent.changePassword(
                                          email: widget.email,
                                          confirmPassword:
                                              _confirmPasswordCtr.text,
                                          newPassword: _passwordCtr.text,
                                        ),
                                      );
                                }
                              : () {},
                          labelStyle: styleTextWhite(),
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    Center(
                      child: InkWell(
                        onTap: () {
                          context.go(Routes.login);
                        },
                        child: Text(
                          'Kembali ke login',
                          style: styleTextBlue(
                              fontSize: 12, weight: FontWeight.bold),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
