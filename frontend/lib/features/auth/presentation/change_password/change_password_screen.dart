import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_form.dart';
import '../widgets/auth_shell.dart';
import '../widgets/living_landscape.dart';

/// Tahap 3 dari alur Lupa Password: Email -> Verifikasi OTP -> Password Baru.
class ChangePasswordScreen extends StatefulWidget {
  final String email;
  final String resetToken;

  const ChangePasswordScreen({
    super.key,
    required this.email,
    required this.resetToken,
  });

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordCtr = TextEditingController();
  final _confirmPasswordCtr = TextEditingController();

  @override
  void dispose() {
    _passwordCtr.dispose();
    _confirmPasswordCtr.dispose();
    super.dispose();
  }

  bool get _canSubmit => AuthPasswordRules.accepts(_passwordCtr.text);

  void _submit() {
    if (!_canSubmit) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    context.read<AuthBloc>().add(
      AuthEvent.changePassword(
        email: widget.email,
        resetToken: widget.resetToken,
        newPassword: _passwordCtr.text,
        confirmPassword: _confirmPasswordCtr.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      // The landscape and the card belong to the stage around the page.
      backgroundColor: Colors.transparent,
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
          return AuthShell(
            title:
                l10n.forgotPasswordMobileHeroLine1 +
                l10n.forgotPasswordHeroHighlight,
            lead: l10n.forgotPasswordDesktopSubtitle,
            scene: AuthLandscapeScene.resetLake,
            child: _buildForm(state),
          );
        },
      ),
    );
  }

  Widget _buildForm(AuthState state) {
    final l10n = AppLocalizations.of(context)!;
    final gap = authFieldGap(context);

    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const ResetStepProgress(activeStep: 3),
            SizedBox(height: gap + 14),
            AuthHeading(
              title: l10n.authNewPasswordTitle,
              subtitle: l10n.authNewPasswordSubtitle,
            ),
            SizedBox(height: gap + 10),
            AuthField(
              label: l10n.registerPasswordLabel,
              controller: _passwordCtr,
              hint: l10n.authNewPasswordHint,
              password: true,
              autofillHints: const [AutofillHints.newPassword],
              onChanged: (_) => setState(() {}),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n.authPasswordRequired;
                }
                if (value.length < 8) return l10n.authPasswordMinLength;
                return null;
              },
            ),
            const SizedBox(height: 8),
            AuthPasswordRules(password: _passwordCtr.text),
            SizedBox(height: gap),
            AuthField(
              label: l10n.registerConfirmPasswordLabel,
              controller: _confirmPasswordCtr,
              hint: l10n.authConfirmPasswordHint,
              password: true,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              onSubmitted: state.isLoading ? null : _submit,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n.registerConfirmPasswordRequired;
                }
                if (value != _passwordCtr.text) {
                  return l10n.registerConfirmPasswordMismatch;
                }
                return null;
              },
            ),
            SizedBox(height: gap + 6),
            AuthPrimaryButton(
              label: l10n.authSavePasswordButton,
              loading: state.isLoading,
              onPressed: _canSubmit ? _submit : null,
            ),
            SizedBox(height: gap + 2),
            Center(
              child: AuthLink(
                icon: Icons.arrow_back_rounded,
                label: l10n.forgotPasswordBackToLogin,
                onTap: () => context.go(Routes.login),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
