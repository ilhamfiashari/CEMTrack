import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_language_button.dart';
import '../widgets/cemtrack_brand.dart';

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
      backgroundColor:
          isDark ? const Color(0xFF081426) : const Color(0xFFF7FBFF),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.requestOtpSuccess) {
            context.push(Routes.inputOtp, extra: _emailCtr.text.trim());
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

    return Stack(
      children: [
        const Positioned.fill(child: _ForgotPasswordBackground()),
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
                    const _AuthHeader(),
                    SizedBox(height: compactHeight ? 12 : 24),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 9,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 54),
                              child: _ForgotPasswordStory(
                                compactHeight: compactHeight,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 11,
                            child: _ForgotPasswordCard(
                              formKey: _formKey,
                              emailController: _emailCtr,
                              state: state,
                              onSubmit: _submit,
                              onBack: _backToLogin,
                              compactHeight: compactHeight,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        const Positioned.fill(child: _ForgotPasswordBackground()),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 34),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: CemTrackBrand(compact: true)),
                        SizedBox(width: 12),
                        AuthDisplayControls(compact: true),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: l10n.forgotPasswordMobileHeroLine1),
                          TextSpan(
                            text: l10n.forgotPasswordHeroHighlight,
                            style: const TextStyle(color: Color(0xFF179A28)),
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
                    Center(
                      child: Image.asset(
                        isDark
                            ? 'assets/images/forgot_password_hero_dark.webp'
                            : 'assets/images/forgot_password_hero.webp',
                        height: 205,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      ),
                    ),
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

class _AuthHeader extends StatelessWidget {
  const _AuthHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Expanded(child: CemTrackBrand(compact: true)),
        const SizedBox(width: 16),
        AuthTagline(label: l10n.forgotPasswordHeaderTagline),
        const SizedBox(width: 12),
        const AuthDisplayControls(),
      ],
    );
  }
}

class _ForgotPasswordBackground extends StatelessWidget {
  const _ForgotPasswordBackground();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [
                      Color(0xFF081426),
                      Color(0xFF0C1B31),
                      Color(0xFF0C241F),
                    ]
                  : const [
                      Color(0xFFFFFFFF),
                      Color(0xFFF2F9FF),
                      Color(0xFFF7FFF9),
                    ],
            ),
          ),
          child: const SizedBox.expand(),
        ),
        Positioned(
          right: -110,
          top: 40,
          child: Container(
            width: 260,
            height: 420,
            decoration: BoxDecoration(
              color: isDark ? const Color(0x2638C878) : const Color(0x1838C878),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(220),
                bottomLeft: Radius.circular(220),
              ),
            ),
          ),
        ),
        Positioned(
          right: 18,
          bottom: 10,
          child: Icon(
            Icons.eco_rounded,
            size: 180,
            color: isDark ? const Color(0x2249B84B) : const Color(0x1749B84B),
          ),
        ),
        Positioned(
          left: -80,
          bottom: -160,
          child: Container(
            width: 720,
            height: 310,
            decoration: BoxDecoration(
              color: isDark ? const Color(0x2252C97C) : const Color(0x1752C97C),
              borderRadius: const BorderRadius.all(Radius.elliptical(450, 180)),
            ),
          ),
        ),
      ],
    );
  }
}

class _ForgotPasswordStory extends StatelessWidget {
  const _ForgotPasswordStory({this.compactHeight = false});

  final bool compactHeight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: l10n.forgotPasswordDesktopHeroLine1),
              TextSpan(
                text: l10n.forgotPasswordHeroHighlight,
                style: const TextStyle(color: Color(0xFF159A26)),
              ),
            ],
          ),
          style: TextStyle(
            color: isDark ? const Color(0xFFF4F7FF) : const Color(0xFF09234D),
            fontSize: compactHeight ? 34 : 42,
            height: 1.16,
            fontWeight: FontWeight.w800,
            letterSpacing: -.8,
          ),
        ),
        SizedBox(height: compactHeight ? 10 : 20),
        SizedBox(
          width: 390,
          child: Text(
            l10n.forgotPasswordDesktopSubtitle,
            style: TextStyle(
              color: isDark ? const Color(0xFFC0CEE3) : const Color(0xFF53647E),
              fontSize: compactHeight ? 14 : 17,
              height: 1.5,
            ),
          ),
        ),
        SizedBox(height: compactHeight ? 0 : 4),
        Center(
          child: Image.asset(
            isDark
                ? 'assets/images/forgot_password_hero_dark.webp'
                : 'assets/images/forgot_password_hero.webp',
            width: 650,
            height: compactHeight ? 250 : 330,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '“',
                style: TextStyle(
                  color: Color(0xFF8391AA),
                  fontSize: 54,
                  height: .75,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  l10n.forgotPasswordQuote,
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFB7C5DA)
                        : const Color(0xFF63728B),
                    fontSize: compactHeight ? 12 : 14,
                    height: 1.45,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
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

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 22 : (compactHeight ? 32 : 48),
        vertical: isMobile ? 30 : (compactHeight ? 20 : 30),
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xF216263F) : const Color(0xFAFFFFFF),
        borderRadius: BorderRadius.circular(isMobile ? 24 : 22),
        border: Border.all(
          color: isDark ? const Color(0xFF354965) : const Color(0xFFDDE7F0),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? const Color(0x66000000) : const Color(0x18365375),
            blurRadius: 34,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!compactHeight) ...[
              const CemTrackBrand(compact: true, centered: true),
              SizedBox(height: isMobile ? 24 : 20),
            ],
            Text(
              l10n.forgotPasswordTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color:
                    isDark ? const Color(0xFFF4F7FF) : const Color(0xFF0A1833),
                fontSize: isMobile ? 30 : (compactHeight ? 30 : 34),
                fontWeight: FontWeight.w800,
                letterSpacing: -.6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.forgotPasswordCardSubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color:
                    isDark ? const Color(0xFFB8C7DE) : const Color(0xFF637088),
                fontSize: 14,
                height: 1.45,
              ),
            ),
            SizedBox(height: isMobile ? 26 : (compactHeight ? 18 : 28)),
            const _ResetProgress(),
            SizedBox(height: isMobile ? 30 : (compactHeight ? 22 : 30)),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.authEmailLabel,
                style: TextStyle(
                  color: isDark
                      ? const Color(0xFFE6ECF8)
                      : const Color(0xFF1A2944),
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
                color:
                    isDark ? const Color(0xFFF1F5FC) : const Color(0xFF10254A),
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: l10n.authEmailHint,
                hintStyle: TextStyle(
                  color: isDark
                      ? const Color(0xFF8FA2BF)
                      : const Color(0xFF8D9AB0),
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  Icons.email_outlined,
                  color: isDark
                      ? const Color(0xFFAFC0DB)
                      : const Color(0xFF354C72),
                  size: 23,
                ),
                filled: true,
                fillColor: isDark ? const Color(0xFF0E1C31) : Colors.white,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: compactHeight ? 14 : 18,
                ),
                border: _fieldBorder(
                  isDark ? const Color(0xFF4B5E7A) : const Color(0xFFC9D3DF),
                ),
                enabledBorder: _fieldBorder(
                  isDark ? const Color(0xFF4B5E7A) : const Color(0xFFC9D3DF),
                ),
                focusedBorder: _fieldBorder(
                  const Color(0xFF4A63EE),
                  width: 1.5,
                ),
                errorBorder: _fieldBorder(const Color(0xFFE7515A)),
              ),
            ),
            SizedBox(height: compactHeight ? 14 : 20),
            _OtpButton(
              isLoading: state.isLoading,
              onPressed: state.isLoading ? null : onSubmit,
              compact: compactHeight,
            ),
            SizedBox(height: compactHeight ? 10 : 16),
            Text(
              l10n.forgotPasswordOtpHelperText,
              textAlign: TextAlign.center,
              style: TextStyle(
                color:
                    isDark ? const Color(0xFFAFC0DB) : const Color(0xFF68758B),
                fontSize: 13,
                height: 1.45,
              ),
            ),
            SizedBox(height: compactHeight ? 12 : 18),
            const _OrDivider(),
            SizedBox(height: compactHeight ? 6 : 8),
            TextButton.icon(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_rounded, size: 20),
              label: Text(l10n.forgotPasswordBackToLogin),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF1688F4),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(height: compactHeight ? 8 : 14),
            _EmailInfoBox(compact: compactHeight),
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

  static OutlineInputBorder _fieldBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

class _ResetProgress extends StatelessWidget {
  const _ResetProgress();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final sideInset = constraints.maxWidth / 6;
        return SizedBox(
          height: 70,
          child: Stack(
            children: [
              Positioned(
                top: 20,
                left: sideInset,
                right: sideInset,
                child: Container(
                  height: 1.5,
                  color: isDark
                      ? const Color(0xFF40516D)
                      : const Color(0xFFD4DCE6),
                ),
              ),
              Positioned.fill(
                child: Row(
                  children: [
                    Expanded(
                      child: _StepItem(
                        number: '1',
                        label: l10n.authEmailLabel,
                        active: true,
                      ),
                    ),
                    Expanded(
                      child: _StepItem(
                        number: '2',
                        label: l10n.forgotPasswordStepVerifyOtp,
                      ),
                    ),
                    Expanded(
                      child: _StepItem(
                        number: '3',
                        label: l10n.forgotPasswordStepNewPassword,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StepItem extends StatelessWidget {
  const _StepItem({
    required this.number,
    required this.label,
    this.active = false,
  });

  final String number;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Container(
          key: ValueKey('reset-step-$number-circle'),
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active
                ? const Color(0xFF159A26)
                : (isDark ? const Color(0xFF0E1C31) : Colors.white),
            shape: BoxShape.circle,
            border: Border.all(
              color: active
                  ? const Color(0xFF159A26)
                  : (isDark
                      ? const Color(0xFF4B5E7A)
                      : const Color(0xFFD4DCE6)),
              width: 1.5,
            ),
            boxShadow: active
                ? const [
                    BoxShadow(
                      color: Color(0x28229D3C),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Text(
            number,
            style: TextStyle(
              color: active
                  ? Colors.white
                  : (isDark
                      ? const Color(0xFFAFC0DB)
                      : const Color(0xFF758198)),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          key: ValueKey('reset-step-$number-label'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: active
                ? (isDark ? const Color(0xFFF0F4FC) : const Color(0xFF1B2941))
                : (isDark ? const Color(0xFF96A8C3) : const Color(0xFF768299)),
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _OtpButton extends StatelessWidget {
  const _OtpButton({
    required this.isLoading,
    required this.onPressed,
    this.compact = false,
  });

  final bool isLoading;
  final VoidCallback? onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: compact ? 50 : 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF4430ED), Color(0xFF513AE5)],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2B4936EA),
              blurRadius: 15,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        'Kirim kode OTP',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    Icon(Icons.arrow_forward_rounded, size: 22),
                  ],
                ),
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: Divider(
            color: isDark ? const Color(0xFF40516D) : const Color(0xFFD8E0E9),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            AppLocalizations.of(context)!.forgotPasswordOrDivider,
            style: TextStyle(
              color: isDark ? const Color(0xFFAFC0DB) : const Color(0xFF7A879A),
              fontSize: 12,
            ),
          ),
        ),
        Expanded(
          child: Divider(
            color: isDark ? const Color(0xFF40516D) : const Color(0xFFD8E0E9),
          ),
        ),
      ],
    );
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
        crossAxisAlignment: CrossAxisAlignment.start,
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
