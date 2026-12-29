import 'dart:async';

import 'package:smart_emission_tracker/features/auth/domain/entities/otp_request_result.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_form.dart';
import 'input_otp_route_args.dart';
import '../widgets/auth_shell.dart';
import '../widgets/living_landscape.dart';

/// Tahap 2 dari alur Lupa Password: Email -> Verifikasi OTP -> Password Baru.
class InputOtpScreen extends StatefulWidget {
  final String email;
  final OtpRequestResult otpRequest;

  const InputOtpScreen({
    super.key,
    required this.email,
    required this.otpRequest,
  });

  @override
  State<InputOtpScreen> createState() => _InputOtpScreenState();
}

class _InputOtpScreenState extends State<InputOtpScreen> {
  String _otpValue = '';
  Timer? _countdownTimer;
  DateTime? _otpExpiresOnDevice;
  DateTime? _requestCooldownUntil;
  // Dinaikkan tiap kali "Kirim ulang" ditekan - dipakai sebagai Key supaya
  // AuthOtpInput dibangun ulang bersih (6 kotak kosong) untuk kode yang
  // baru, bukan menyisakan digit dari kode lama.
  int _otpFieldGeneration = 0;
  int _otpRejections = 0;

  @override
  void initState() {
    super.initState();
    _applyOtpRequest(widget.otpRequest);
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  int get _otpRemainingSeconds => _secondsUntil(_otpExpiresOnDevice);
  int get _requestCooldownSeconds => _secondsUntil(_requestCooldownUntil);
  bool get _isOtpExpired => _otpRemainingSeconds == 0;
  bool get _isRequestLimited => _requestCooldownSeconds > 0;

  int _secondsUntil(DateTime? deadline) {
    if (deadline == null) return 0;
    final seconds = deadline.difference(DateTime.now()).inSeconds;
    return seconds < 0 ? 0 : seconds;
  }

  void _applyOtpRequest(OtpRequestResult request) {
    // Backend mengirim dua timestamp. Durasi dihitung dari keduanya, lalu
    // dijalankan dari waktu perangkat saat respons diterima. Dengan begitu
    // jam perangkat yang maju/mundur tidak membuat UI berbeda dari
    // masa berlaku sebenarnya di backend.
    final duration = request.expiresAt.difference(request.serverTime);
    _otpExpiresOnDevice = DateTime.now().add(
      duration.isNegative ? Duration.zero : duration,
    );
    _requestCooldownUntil = null;
    _ensureCountdownTimer();
  }

  void _applyRequestCooldown(DateTime retryAt) {
    _requestCooldownUntil = retryAt;
    _ensureCountdownTimer();
  }

  void _ensureCountdownTimer() {
    _countdownTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
      if (_otpRemainingSeconds == 0 && _requestCooldownSeconds == 0) {
        _countdownTimer?.cancel();
        _countdownTimer = null;
      }
    });
  }

  String _formatCountdown(int seconds) {
    final minutes = seconds ~/ 60;
    final remainder = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainder.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      // The landscape and the card belong to the stage around the page.
      backgroundColor: Colors.transparent,
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.otpVerifiedSuccess) {
            if (_isOtpExpired) {
              CommonUtils.showSnackbar(
                context: context,
                content: AppLocalizations.of(context)!.authOtpExpired,
                bgColor: colorDanger,
              );
              return;
            }
            context.push(
              Routes.changePassword,
              extra: ChangePasswordRouteArgs(
                email: widget.email,
                resetToken: state.passwordResetToken!,
              ),
            );
          } else if (state.requestOtpSuccess) {
            // Hasil dari tombol "Kirim ulang" di layar ini, BUKAN dari
            // submitOtp - jangan ikut pindah layar, cukup beri tahu kode
            // baru sudah dikirim (lihat catatan di AuthState.
            // otpVerifiedSuccess kenapa dua flag ini sengaja dipisah).
            if (state.otpRequest != null) {
              setState(() {
                _applyOtpRequest(state.otpRequest!);
                _otpValue = '';
                _otpFieldGeneration++;
              });
            }
            CommonUtils.showSnackbar(
              context: context,
              content: AppLocalizations.of(context)!.authOtpResendSuccess,
            );
          } else if (state.errorMessage != null) {
            if (state.otpRequestCooldownUntil != null) {
              setState(
                () => _applyRequestCooldown(state.otpRequestCooldownUntil!),
              );
            }
            CommonUtils.showSnackbar(
              context: context,
              content: state.errorMessage!,
              bgColor: colorDanger,
            );
            // Kode yang ditolak dikosongkan supaya bisa langsung diisi lagi.
            if (_otpValue.length == 6) {
              setState(() {
                _otpValue = '';
                _otpRejections++;
              });
            }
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
    final canResend = _isOtpExpired && !_isRequestLimited;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const ResetStepProgress(activeStep: 2),
        SizedBox(height: gap + 14),
        AuthHeading(
          title: l10n.authOtpTitle,
          subtitle: l10n.authOtpSubtitle(widget.email),
        ),
        SizedBox(height: gap + 10),
        AuthOtpInput(
          key: ValueKey('otp-input-$_otpFieldGeneration'),
          enabled: !_isOtpExpired,
          busy: state.isLoading,
          autofocus: true,
          rejections: _otpRejections,
          onChanged: (value) {
            setState(() => _otpValue = value);
            if (value.length == 6) _submit();
          },
        ),
        const SizedBox(height: 12),
        Text(
          _isOtpExpired
              ? l10n.authOtpExpired
              : l10n.authOtpExpiresIn(_formatCountdown(_otpRemainingSeconds)),
          style: TextStyle(
            color: _isOtpExpired ? palette.danger : palette.inkSoft,
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            fontFeatures: AppPalette.figures,
          ),
        ),
        SizedBox(height: gap + 6),
        AuthPrimaryButton(
          label: l10n.authOtpVerifyButton,
          loading: state.isLoading,
          onPressed: _isOtpExpired ? null : _submit,
        ),
        SizedBox(height: gap),
        if (canResend)
          Center(
            child: AuthLink(
              question: '${l10n.authOtpResendHelper} ',
              label: l10n.authOtpResendAction,
              onTap: state.isLoading ? null : _resend,
            ),
          )
        else
          Text(
            _isRequestLimited
                ? l10n.authOtpRequestLimitCountdown(
                    _formatCountdown(_requestCooldownSeconds),
                  )
                : l10n.authOtpResendAfterExpiry,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: palette.inkFaint,
              fontSize: 13,
              fontFeatures: AppPalette.figures,
            ),
          ),
        SizedBox(height: gap),
        Center(
          child: AuthLink(
            icon: Icons.arrow_back_rounded,
            label: l10n.forgotPasswordBackToLogin,
            onTap: () => context.go(Routes.login),
          ),
        ),
      ],
    );
  }

  void _submit() {
    final l10n = AppLocalizations.of(context)!;
    if (_isOtpExpired) {
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.authOtpExpired,
        bgColor: colorDanger,
      );
      return;
    }
    if (_otpValue.trim().isEmpty) {
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.authOtpEmptyError,
        bgColor: colorDanger,
      );
      return;
    }

    context.read<AuthBloc>().add(
      AuthEvent.submitOtp(email: widget.email, otp: _otpValue.trim()),
    );
  }

  void _resend() {
    if (!_isOtpExpired || _isRequestLimited) return;
    setState(() {
      _otpValue = '';
      _otpFieldGeneration++;
    });
    context.read<AuthBloc>().add(AuthEvent.requestOtp(email: widget.email));
  }
}
