import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_language_button.dart';
import '../widgets/auth_sky_backdrop.dart';
import '../widgets/cemtrack_brand.dart';
import '../widgets/reset_password_shell.dart';

/// Tahap 3 (terakhir) dari alur Lupa Password (Email -> Verifikasi OTP ->
/// Password Baru) - memakai bahasa desain yang sama dengan
/// [ForgotPasswordScreen] & [InputOtpScreen], bukan lagi tampilan lama yang
/// polos/berbeda sendiri.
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
  bool _lengthValid = false;
  bool _caseValid = false;
  bool _symbolValid = false;

  @override
  void dispose() {
    _passwordCtr.dispose();
    _confirmPasswordCtr.dispose();
    super.dispose();
  }

  void _onPasswordChanged(String value) {
    final hasUpper = value.contains(RegExp(r'[A-Z]'));
    final hasLower = value.contains(RegExp(r'[a-z]'));
    final hasNumber = value.contains(RegExp(r'\d'));
    final hasSymbol = value.contains(RegExp(r'[^A-Za-z0-9]'));

    setState(() {
      _lengthValid = value.length >= 8;
      _caseValid = hasUpper && hasLower;
      _symbolValid = hasNumber || hasSymbol;
    });
  }

  bool get _canSubmit => _lengthValid && _caseValid && _symbolValid;

  void _submit() {
    if (!_canSubmit) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    context.read<AuthBloc>().add(
          AuthEvent.changePassword(
            email: widget.email,
            newPassword: _passwordCtr.text,
            confirmPassword: _confirmPasswordCtr.text,
          ),
        );
  }

  void _backToLogin() => context.go(Routes.login);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.changePasswordSuccess) {
            CommonUtils.showSnackbar(
              context: context,
              content: AppLocalizations.of(context)!.authPasswordUpdatedSuccess,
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
          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 1050) {
                return _buildMobile(state);
              }
              return _buildDesktop(state, constraints);
            },
          );
        },
      ),
    );
  }

  Widget _buildDesktop(AuthState state, BoxConstraints constraints) {
    final compactHeight = constraints.maxHeight < 960;
    final l10n = AppLocalizations.of(context)!;

    return Stack(
      children: [
        const Positioned.fill(child: ResetPasswordBackground()),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 56,
              vertical: compactHeight ? 16 : 24,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1680),
                child: Column(
                  children: [
                    ResetPasswordHeader(
                      tagline: l10n.forgotPasswordHeaderTagline,
                    ),
                    SizedBox(height: compactHeight ? 12 : 24),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 9,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 54),
                              child: ResetPasswordStory(
                                compactHeight: compactHeight,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 11,
                            child: SingleChildScrollView(
                              child: _NewPasswordCard(
                                formKey: _formKey,
                                passwordController: _passwordCtr,
                                confirmController: _confirmPasswordCtr,
                                state: state,
                                showPassword: _showPassword,
                                showConfirmPassword: _showConfirmPassword,
                                lengthValid: _lengthValid,
                                caseValid: _caseValid,
                                symbolValid: _symbolValid,
                                canSubmit: _canSubmit,
                                onTogglePassword: () => setState(
                                    () => _showPassword = !_showPassword),
                                onToggleConfirmPassword: () => setState(() =>
                                    _showConfirmPassword =
                                        !_showConfirmPassword),
                                onPasswordChanged: _onPasswordChanged,
                                onSubmit: _submit,
                                onBack: _backToLogin,
                                compactHeight: compactHeight,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobile(AuthState state) {
    return Stack(
      children: [
        const Positioned.fill(child: ResetPasswordBackground()),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 34),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AuthSceneTheme(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(child: CemTrackBrand(compact: true)),
                          SizedBox(width: 12),
                          AuthDisplayControls(compact: true),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    _NewPasswordCard(
                      formKey: _formKey,
                      passwordController: _passwordCtr,
                      confirmController: _confirmPasswordCtr,
                      state: state,
                      showPassword: _showPassword,
                      showConfirmPassword: _showConfirmPassword,
                      lengthValid: _lengthValid,
                      caseValid: _caseValid,
                      symbolValid: _symbolValid,
                      canSubmit: _canSubmit,
                      onTogglePassword: () =>
                          setState(() => _showPassword = !_showPassword),
                      onToggleConfirmPassword: () => setState(
                          () => _showConfirmPassword = !_showConfirmPassword),
                      onPasswordChanged: _onPasswordChanged,
                      onSubmit: _submit,
                      onBack: _backToLogin,
                      isMobile: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NewPasswordCard extends StatelessWidget {
  const _NewPasswordCard({
    required this.formKey,
    required this.passwordController,
    required this.confirmController,
    required this.state,
    required this.showPassword,
    required this.showConfirmPassword,
    required this.lengthValid,
    required this.caseValid,
    required this.symbolValid,
    required this.canSubmit,
    required this.onTogglePassword,
    required this.onToggleConfirmPassword,
    required this.onPasswordChanged,
    required this.onSubmit,
    required this.onBack,
    this.isMobile = false,
    this.compactHeight = false,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController passwordController;
  final TextEditingController confirmController;
  final AuthState state;
  final bool showPassword;
  final bool showConfirmPassword;
  final bool lengthValid;
  final bool caseValid;
  final bool symbolValid;
  final bool canSubmit;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmPassword;
  final ValueChanged<String> onPasswordChanged;
  final VoidCallback onSubmit;
  final VoidCallback onBack;
  final bool isMobile;
  final bool compactHeight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ResetCardContainer(
      isMobile: isMobile,
      compactHeight: compactHeight,
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!compactHeight) ...[
              const CemTrackBrand(compact: true, centered: true),
              SizedBox(height: isMobile ? 24 : 20),
            ],
            ResetCardHeading(
              title: l10n.authNewPasswordTitle,
              subtitle: l10n.authNewPasswordSubtitle,
              isMobile: isMobile,
              compactHeight: compactHeight,
            ),
            SizedBox(height: isMobile ? 26 : (compactHeight ? 18 : 28)),
            const ResetStepProgress(activeStep: 3),
            SizedBox(height: isMobile ? 30 : (compactHeight ? 22 : 30)),
            _PasswordField(
              label: l10n.registerPasswordLabel,
              hint: l10n.authNewPasswordHint,
              controller: passwordController,
              obscure: !showPassword,
              onToggleObscure: onTogglePassword,
              onChanged: onPasswordChanged,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n.authPasswordRequired;
                }
                if (value.length < 8) return l10n.authPasswordMinLength;
                return null;
              },
              compactHeight: compactHeight,
            ),
            const SizedBox(height: 10),
            _PasswordRuleRow(
              label: l10n.authPasswordRuleMinLength,
              valid: lengthValid,
            ),
            _PasswordRuleRow(
              label: l10n.registerPasswordCaseError,
              valid: caseValid,
            ),
            _PasswordRuleRow(
              label: l10n.registerPasswordSymbolError,
              valid: symbolValid,
            ),
            SizedBox(height: compactHeight ? 12 : 18),
            _PasswordField(
              label: l10n.registerConfirmPasswordLabel,
              hint: l10n.authConfirmPasswordHint,
              controller: confirmController,
              obscure: !showConfirmPassword,
              onToggleObscure: onToggleConfirmPassword,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n.registerConfirmPasswordRequired;
                }
                if (value != passwordController.text) {
                  return l10n.registerConfirmPasswordMismatch;
                }
                return null;
              },
              compactHeight: compactHeight,
            ),
            SizedBox(height: compactHeight ? 18 : 26),
            ResetGradientButton(
              label: l10n.authSavePasswordButton,
              isLoading: state.isLoading,
              onPressed: (state.isLoading || !canSubmit) ? null : onSubmit,
              icon: Icons.check_circle_outline_rounded,
              compact: compactHeight,
            ),
            SizedBox(height: compactHeight ? 12 : 18),
            const ResetOrDivider(),
            SizedBox(height: compactHeight ? 6 : 8),
            ResetBackToLoginLink(onTap: onBack),
          ],
        ),
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.obscure,
    required this.onToggleObscure,
    required this.validator,
    this.onChanged,
    this.compactHeight = false,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final VoidCallback onToggleObscure;
  final String? Function(String?) validator;
  final ValueChanged<String>? onChanged;
  final bool compactHeight;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: ResetFieldColors.label(isDark),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          validator: validator,
          onChanged: onChanged,
          style: TextStyle(
            color: ResetFieldColors.text(isDark),
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: ResetFieldColors.hint(isDark),
              fontSize: 14,
            ),
            prefixIcon: Icon(
              Icons.lock_outline_rounded,
              color: ResetFieldColors.icon(isDark),
              size: 23,
            ),
            suffixIcon: InkWell(
              onTap: onToggleObscure,
              child: Icon(
                obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: ResetFieldColors.icon(isDark),
                size: 21,
              ),
            ),
            filled: true,
            fillColor: ResetFieldColors.fill(isDark),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 18,
              vertical: compactHeight ? 14 : 18,
            ),
            border: resetFieldBorder(ResetFieldColors.enabled(isDark)),
            enabledBorder: resetFieldBorder(ResetFieldColors.enabled(isDark)),
            focusedBorder:
                resetFieldBorder(ResetFieldColors.focused, width: 1.5),
            errorBorder: resetFieldBorder(ResetFieldColors.error),
          ),
        ),
      ],
    );
  }
}

class _PasswordRuleRow extends StatelessWidget {
  const _PasswordRuleRow({required this.label, required this.valid});

  final String label;
  final bool valid;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(
            valid ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 15,
            color: valid
                ? colorSuccess
                : (isDark ? const Color(0xFF5C6E8B) : const Color(0xFF9AA7BC)),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              color: valid
                  ? colorSuccess
                  : (isDark
                      ? const Color(0xFF8FA2BF)
                      : const Color(0xFF758198)),
              fontWeight: valid ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
