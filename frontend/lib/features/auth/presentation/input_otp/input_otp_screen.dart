import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_language_button.dart';
import '../widgets/cemtrack_brand.dart';
import '../widgets/reset_password_shell.dart';

/// Tahap 2 dari alur Lupa Password (Email -> Verifikasi OTP -> Password
/// Baru) - memakai bahasa desain yang sama dengan [ForgotPasswordScreen]
/// (tahap 1): background gradient, kartu putih melayang, dan indikator 3
/// langkah yang sama, bukan lagi tampilan lama yang polos/berbeda sendiri.
class InputOtpScreen extends StatefulWidget {
  final String email;

  const InputOtpScreen({
    super.key,
    required this.email,
  });

  @override
  State<InputOtpScreen> createState() => _InputOtpScreenState();
}

class _InputOtpScreenState extends State<InputOtpScreen> {
  final _otpCtr = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.otpVerifiedSuccess) {
            context.push(Routes.changePassword, extra: widget.email);
          } else if (state.requestOtpSuccess) {
            // Hasil dari tombol "Kirim ulang" di layar ini, BUKAN dari
            // submitOtp - jangan ikut pindah layar, cukup beri tahu kode
            // baru sudah dikirim (lihat catatan di AuthState.
            // otpVerifiedSuccess kenapa dua flag ini sengaja dipisah).
            CommonUtils.showSnackbar(
              context: context,
              content: AppLocalizations.of(context)!.authOtpResendSuccess,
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
                            child: _OtpCard(
                              email: widget.email,
                              otpController: _otpCtr,
                              state: state,
                              onSubmit: _submit,
                              onResend: _resend,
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
                    const Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: CemTrackBrand(compact: true)),
                        SizedBox(width: 12),
                        AuthDisplayControls(compact: true),
                      ],
                    ),
                    const SizedBox(height: 28),
                    _OtpCard(
                      email: widget.email,
                      otpController: _otpCtr,
                      state: state,
                      onSubmit: _submit,
                      onResend: _resend,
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
    final l10n = AppLocalizations.of(context)!;
    if (_otpCtr.text.trim().isEmpty) {
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.authOtpEmptyError,
        bgColor: colorDanger,
      );
      return;
    }

    context.read<AuthBloc>().add(
          AuthEvent.submitOtp(email: widget.email, otp: _otpCtr.text.trim()),
        );
  }

  void _resend() {
    context.read<AuthBloc>().add(AuthEvent.requestOtp(email: widget.email));
  }

  void _backToLogin() => context.go(Routes.login);
}

class _OtpCard extends StatelessWidget {
  const _OtpCard({
    required this.email,
    required this.otpController,
    required this.state,
    required this.onSubmit,
    required this.onResend,
    required this.onBack,
    this.isMobile = false,
    this.compactHeight = false,
  });

  final String email;
  final TextEditingController otpController;
  final AuthState state;
  final VoidCallback onSubmit;
  final VoidCallback onResend;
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!compactHeight) ...[
            const CemTrackBrand(compact: true, centered: true),
            SizedBox(height: isMobile ? 24 : 20),
          ],
          ResetCardHeading(
            title: l10n.authOtpTitle,
            subtitle: l10n.authOtpSubtitle(email),
            isMobile: isMobile,
            compactHeight: compactHeight,
          ),
          SizedBox(height: isMobile ? 26 : (compactHeight ? 18 : 28)),
          const ResetStepProgress(activeStep: 2),
          SizedBox(height: isMobile ? 30 : (compactHeight ? 22 : 30)),
          OtpTextField(
            numberOfFields: 6,
            showFieldAsBox: true,
            fieldWidth: isMobile ? 42 : 48,
            borderRadius: BorderRadius.circular(12),
            borderWidth: 1,
            enabledBorderColor: ResetFieldColors.enabled(isDark),
            borderColor: ResetFieldColors.enabled(isDark),
            focusedBorderColor: ResetFieldColors.focused,
            filled: true,
            fillColor: ResetFieldColors.fill(isDark),
            textStyle: TextStyle(
              color: ResetFieldColors.text(isDark),
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
            onCodeChanged: (value) => otpController.text = value,
            onSubmit: (value) => otpController.text = value,
          ),
          SizedBox(height: compactHeight ? 22 : 30),
          ResetGradientButton(
            label: l10n.authOtpVerifyButton,
            isLoading: state.isLoading,
            onPressed: state.isLoading ? null : onSubmit,
            icon: Icons.verified_rounded,
            compact: compactHeight,
          ),
          SizedBox(height: compactHeight ? 14 : 20),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${l10n.authOtpResendHelper} ',
                style: TextStyle(
                  color: isDark
                      ? const Color(0xFFAFC0DB)
                      : const Color(0xFF68758B),
                  fontSize: 13,
                ),
              ),
              InkWell(
                onTap: state.isLoading ? null : onResend,
                child: Text(
                  l10n.authOtpResendAction,
                  style: const TextStyle(
                    color: Color(0xFF1688F4),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compactHeight ? 12 : 18),
          const ResetOrDivider(),
          SizedBox(height: compactHeight ? 6 : 8),
          ResetBackToLoginLink(onTap: onBack),
        ],
      ),
    );
  }
}
