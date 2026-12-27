import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';
import '../input_otp/input_otp_route_args.dart';
import '../widgets/auth_form.dart';
import '../widgets/auth_shell.dart';
import '../widgets/living_landscape.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtr = TextEditingController();

  @override
  void dispose() {
    _emailCtr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      // The landscape and the card belong to the stage around the page.
      backgroundColor: Colors.transparent,
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.requestOtpSuccess && state.otpRequest != null) {
            context.push(
              Routes.inputOtp,
              extra: InputOtpRouteArgs(
                email: _emailCtr.text.trim(),
                otpRequest: state.otpRequest!,
              ),
            );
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
    final palette = AppPalette.of(context);
    final gap = authFieldGap(context);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const ResetStepProgress(activeStep: 1),
          SizedBox(height: gap + 14),
          AuthHeading(
            title: l10n.forgotPasswordTitle,
            subtitle: l10n.forgotPasswordCardSubtitle,
          ),
          SizedBox(height: gap + 10),
          AuthField(
            label: l10n.authEmailLabel,
            controller: _emailCtr,
            hint: l10n.authEmailHint,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.done,
            onSubmitted: state.isLoading ? null : _submit,
            validator: (value) => validateAuthEmail(value, l10n),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.forgotPasswordInfoSubtitle,
            style: TextStyle(
              color: palette.inkFaint,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          SizedBox(height: gap + 6),
          AuthPrimaryButton(
            label: l10n.forgotPasswordOtpButton,
            loading: state.isLoading,
            onPressed: _submit,
          ),
          SizedBox(height: gap + 6),
          Center(
            child: AuthLink(
              icon: Icons.arrow_back_rounded,
              label: l10n.forgotPasswordBackToLogin,
              onTap: () => context.go(Routes.login),
            ),
          ),
        ],
      ),
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    context.read<AuthBloc>().add(
      AuthEvent.requestOtp(email: _emailCtr.text.trim()),
    );
  }
}
