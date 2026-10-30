import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_language_button.dart';
import '../widgets/auth_sky_backdrop.dart';
import '../widgets/cemtrack_brand.dart';
import '../widgets/reset_password_shell.dart';
import '../widgets/reset_lakeside_story.dart';
import '../input_otp/input_otp_route_args.dart';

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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF081426)
          : const Color(0xFFF7FBFF),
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
    final compactHeight = constraints.maxHeight < 820;
    final l10n = AppLocalizations.of(context)!;
    final horizontal = constraints.maxWidth >= 1500 ? 70.0 : 48.0;
    final cardWidth = constraints.maxWidth >= 1500
        ? 594.0
        : constraints.maxWidth >= 1280
        ? 560.0
        : 500.0;

    return Stack(
      children: [
        const Positioned.fill(child: ResetPasswordBackground()),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontal,
              vertical: compactHeight
                  ? 20
                  : constraints.maxHeight >= 960
                  ? 72
                  : 40,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1680),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: ResetPasswordHeader(
                        tagline: l10n.forgotPasswordHeaderTagline,
                      ),
                    ),
                    SizedBox(height: compactHeight ? 12 : 30),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(
                                left: 20,
                                right: 54,
                              ),
                              child: Transform.translate(
                                offset: Offset(0, compactHeight ? 0 : -32),
                                child: ResetPasswordStory(
                                  compactHeight:
                                      compactHeight ||
                                      constraints.maxWidth < 1280,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: cardWidth,
                            child: Transform.translate(
                              offset: Offset(0, compactHeight ? 0 : -6),
                              child: _ForgotPasswordCard(
                                formKey: _formKey,
                                emailController: _emailCtr,
                                state: state,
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
    final l10n = AppLocalizations.of(context)!;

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
                    AuthSceneTheme(
                      builder: (context) {
                        final isDark =
                            Theme.of(context).brightness == Brightness.dark;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(child: CemTrackBrand(compact: true)),
                                SizedBox(width: 12),
                                AuthDisplayControls(
                                  compact: true,
                                  showWeather: true,
                                ),
                              ],
                            ),
                            const SizedBox(height: 28),
                            const ResetSceneBadge(),
                            const SizedBox(height: 16),
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: l10n.forgotPasswordMobileHeroLine1,
                                  ),
                                  TextSpan(
                                    text: l10n.forgotPasswordHeroHighlight,
                                    style: const TextStyle(
                                      color: Color(0xFF179A28),
                                    ),
                                  ),
                                ],
                              ),
                              style: TextStyle(
                                color: isDark
                                    ? const Color(0xFFF4F7FF)
                                    : const Color(0xFF09234D),
                                fontSize: 30,
                                height: 1.14,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -.6,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.forgotPasswordSubtitleMobile,
                              style: TextStyle(
                                color: isDark
                                    ? const Color(0xFFC0CEE3)
                                    : const Color(0xFF53647E),
                                fontSize: 14,
                                height: 1.45,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    _ForgotPasswordCard(
                      formKey: _formKey,
                      emailController: _emailCtr,
                      state: state,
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

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    context.read<AuthBloc>().add(
      AuthEvent.requestOtp(email: _emailCtr.text.trim()),
    );
  }

  void _backToLogin() => context.go(Routes.login);
}

class _ForgotPasswordCard extends StatelessWidget {
  const _ForgotPasswordCard({
    required this.formKey,
    required this.emailController,
    required this.state,
    required this.onSubmit,
    required this.onBack,
    this.isMobile = false,
    this.compactHeight = false,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final AuthState state;
  final VoidCallback onSubmit;
  final VoidCallback onBack;
  final bool isMobile;
  final bool compactHeight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ResetCardContainer(
      isMobile: isMobile,
      compactHeight: compactHeight,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 22 : 32,
        vertical: compactHeight ? 22 : 28,
      ),
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ResetCardHeading(
              title: l10n.forgotPasswordTitle,
              subtitle: l10n.forgotPasswordCardSubtitle,
              isMobile: isMobile,
              compactHeight: true,
            ),
            SizedBox(height: isMobile ? 26 : (compactHeight ? 18 : 24)),
            const ResetStepProgress(activeStep: 1),
            SizedBox(height: compactHeight ? 22 : 24),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.authEmailLabel,
                style: TextStyle(
                  color: ResetFieldColors.label(isDark),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              onFieldSubmitted: state.isLoading ? null : (_) => onSubmit(),
              validator: (value) => _validateEmail(value, l10n),
              style: TextStyle(
                color: ResetFieldColors.text(isDark),
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: l10n.authEmailHint,
                hintStyle: TextStyle(
                  color: ResetFieldColors.hint(isDark),
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  Icons.email_outlined,
                  color: ResetFieldColors.icon(isDark),
                  size: 23,
                ),
                filled: true,
                fillColor: ResetFieldColors.fill(isDark),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: compactHeight ? 14 : 16,
                ),
                border: resetFieldBorder(ResetFieldColors.enabled(isDark)),
                enabledBorder: resetFieldBorder(
                  ResetFieldColors.enabled(isDark),
                ),
                focusedBorder: resetFieldBorder(
                  ResetFieldColors.focused,
                  width: 1.5,
                ),
                errorBorder: resetFieldBorder(ResetFieldColors.error),
              ),
            ),
            SizedBox(height: compactHeight ? 14 : 16),
            ResetGradientButton(
              label: l10n.forgotPasswordOtpButton,
              isLoading: state.isLoading,
              onPressed: state.isLoading ? null : onSubmit,
              compact: compactHeight,
            ),
            SizedBox(height: compactHeight ? 10 : 12),
            Text(
              l10n.forgotPasswordOtpHelperText,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark
                    ? const Color(0xFFAFC0DB)
                    : const Color(0xFF68758B),
                fontSize: 13,
                height: 1.45,
              ),
            ),
            SizedBox(height: compactHeight ? 12 : 14),
            const ResetOrDivider(),
            SizedBox(height: compactHeight ? 6 : 8),
            ResetBackToLoginLink(onTap: onBack),
            SizedBox(height: compactHeight ? 8 : 14),
            const _EmailInfoBox(compact: true),
          ],
        ),
      ),
    );
  }

  static String? _validateEmail(String? value, AppLocalizations l10n) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return l10n.authEmailRequired;
    if (!RegExp(
      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+\-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+$",
    ).hasMatch(email)) {
      return l10n.authEmailInvalidFormat;
    }
    return null;
  }
}

class _EmailInfoBox extends StatelessWidget {
  const _EmailInfoBox({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 11 : 15),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF133A36) : const Color(0xFFEAF8F2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: compact
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: compact ? 15 : 17,
            backgroundColor: const Color(0xFF24A79A),
            child: const Icon(
              Icons.info_outline_rounded,
              color: Colors.white,
              size: 21,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.forgotPasswordInfoTitle,
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFF68DEA1)
                        : const Color(0xFF15813B),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                if (!compact) ...[
                  const SizedBox(height: 3),
                  Text(
                    l10n.forgotPasswordInfoSubtitle,
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFB7C5DA)
                          : const Color(0xFF66768A),
                      fontSize: 11.5,
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
