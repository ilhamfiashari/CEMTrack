import 'dart:async';

import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/features/auth/domain/entities/otp_request_result.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_language_button.dart';
import '../widgets/auth_sky_backdrop.dart';
import '../widgets/cemtrack_brand.dart';
import '../widgets/reset_password_shell.dart';

/// Tahap 2 dari alur Lupa Password (Email -> Verifikasi OTP -> Password
/// Baru) - memakai bahasa desain yang sama dengan [ForgotPasswordScreen]
/// (tahap 1): background gradient, kartu putih melayang, dan indikator 3
/// langkah yang sama, bukan lagi tampilan lama yang polos/berbeda sendiri.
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
  // _OtpBoxInput dibangun ulang bersih (6 kotak kosong) untuk kode yang
  // baru, bukan menyisakan digit dari kode lama.
  int _otpFieldGeneration = 0;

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
    return Scaffold(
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
            context.push(Routes.changePassword, extra: widget.email);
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
              setState(() => _applyRequestCooldown(
                    state.otpRequestCooldownUntil!,
                  ));
            }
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
                              key: ValueKey('otp-card-$_otpFieldGeneration'),
                              email: widget.email,
                              onOtpChanged: (value) =>
                                  setState(() => _otpValue = value),
                              state: state,
                              onSubmit: _submit,
                              onResend: _resend,
                              onBack: _backToLogin,
                              otpRemainingSeconds: _otpRemainingSeconds,
                              requestCooldownSeconds: _requestCooldownSeconds,
                              isOtpExpired: _isOtpExpired,
                              formatCountdown: _formatCountdown,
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
                    _OtpCard(
                      key: ValueKey('otp-card-$_otpFieldGeneration'),
                      email: widget.email,
                      onOtpChanged: (value) =>
                          setState(() => _otpValue = value),
                      state: state,
                      onSubmit: _submit,
                      onResend: _resend,
                      onBack: _backToLogin,
                      otpRemainingSeconds: _otpRemainingSeconds,
                      requestCooldownSeconds: _requestCooldownSeconds,
                      isOtpExpired: _isOtpExpired,
                      formatCountdown: _formatCountdown,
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

  void _backToLogin() => context.go(Routes.login);
}

class _OtpCard extends StatelessWidget {
  const _OtpCard({
    super.key,
    required this.email,
    required this.onOtpChanged,
    required this.state,
    required this.onSubmit,
    required this.onResend,
    required this.onBack,
    required this.otpRemainingSeconds,
    required this.requestCooldownSeconds,
    required this.isOtpExpired,
    required this.formatCountdown,
    this.isMobile = false,
    this.compactHeight = false,
  });

  final String email;
  final ValueChanged<String> onOtpChanged;
  final AuthState state;
  final VoidCallback onSubmit;
  final VoidCallback onResend;
  final VoidCallback onBack;
  final int otpRemainingSeconds;
  final int requestCooldownSeconds;
  final bool isOtpExpired;
  final String Function(int seconds) formatCountdown;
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
          _OtpBoxInput(
            length: 6,
            fieldSize: isMobile ? 42 : 48,
            onChanged: onOtpChanged,
            enabled: !isOtpExpired && !state.isLoading,
          ),
          const SizedBox(height: 12),
          Text(
            isOtpExpired
                ? l10n.authOtpExpired
                : l10n.authOtpExpiresIn(formatCountdown(otpRemainingSeconds)),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isOtpExpired
                  ? colorDanger
                  : (isDark
                      ? const Color(0xFFAFC0DB)
                      : const Color(0xFF68758B)),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: compactHeight ? 22 : 30),
          ResetGradientButton(
            label: l10n.authOtpVerifyButton,
            isLoading: state.isLoading,
            onPressed: state.isLoading || isOtpExpired ? null : onSubmit,
            icon: Icons.verified_rounded,
            compact: compactHeight,
          ),
          SizedBox(height: compactHeight ? 14 : 20),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                requestCooldownSeconds > 0
                    ? l10n.authOtpRequestLimitCountdown(
                        formatCountdown(requestCooldownSeconds),
                      )
                    : isOtpExpired
                        ? '${l10n.authOtpResendHelper} '
                        : l10n.authOtpResendAfterExpiry,
                style: TextStyle(
                  color: isDark
                      ? const Color(0xFFAFC0DB)
                      : const Color(0xFF68758B),
                  fontSize: 13,
                ),
              ),
              if (isOtpExpired && requestCooldownSeconds == 0)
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

/// Input OTP 6-kotak yang ditulis sendiri (BUKAN memakai package
/// `flutter_otp_text_field` lagi) - package itu punya dua bug nyata yang
/// bikin pengisian OTP terasa rusak:
/// 1. `onCodeChanged` mengirim HANYA satu digit yang baru diketik (bukan
///    kode gabungan sejauh ini), jadi kode yang tersimpan bisa salah kalau
///    `onSubmit` (yang baru terisi lengkap) tidak sempat terpanggil.
/// 2. State tiap kotakgampang ke-reset (kelihatan seperti "diketik lalu
///    langsung terhapus") karena package mengatur FocusNode/Controller-nya
///    sendiri secara internal tanpa cara yang jelas untuk menstabilkannya
///    lewat rebuild.
///
/// Implementasi di bawah mengatur sendiri satu TextEditingController +
/// FocusNode per kotak, jadi perilakunya predictable: ketik 1 digit -> maju
/// otomatis ke kotak berikutnya; Backspace di kotak kosong -> mundur ke
/// kotak sebelumnya (lewat KeyboardListener, karena Backspace pada field
/// yang SUDAH kosong tidak memicu onChanged sama sekali).
class _OtpBoxInput extends StatefulWidget {
  const _OtpBoxInput({
    required this.length,
    required this.fieldSize,
    required this.onChanged,
    required this.enabled,
  });

  final int length;
  final double fieldSize;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  State<_OtpBoxInput> createState() => _OtpBoxInputState();
}

class _OtpBoxInputState extends State<_OtpBoxInput> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _emit() {
    widget.onChanged(_controllers.map((c) => c.text).join());
  }

  void _handleChanged(int index, String rawValue) {
    // maxLength:1 di field sudah membatasi 1 karakter per kotak - jalur ini
    // hanya menangani kasus normal (1 digit masuk / kotak jadi kosong lagi
    // via clear/select-all-lalu-ketik).
    if (rawValue.isNotEmpty && index < widget.length - 1) {
      _focusNodes[index + 1].requestFocus();
    }
    _emit();
  }

  KeyEventResult _handleKeyEvent(int index, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      // Backspace ditekan di kotak yang SUDAH kosong - onChanged tidak
      // pernah terpanggil untuk kasus ini (tidak ada perubahan teks),
      // makanya harus ditangani lewat key event supaya bisa mundur &
      // menghapus kotak sebelumnya juga (perilaku umum di input OTP).
      _controllers[index - 1].clear();
      _focusNodes[index - 1].requestFocus();
      _emit();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.length, (index) {
        return Padding(
          padding: EdgeInsets.only(right: index == widget.length - 1 ? 0 : 10),
          child: SizedBox(
            width: widget.fieldSize,
            child: Focus(
              onKeyEvent: (node, event) => _handleKeyEvent(index, event),
              child: TextField(
                controller: _controllers[index],
                focusNode: _focusNodes[index],
                textAlign: TextAlign.center,
                maxLength: 1,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: TextStyle(
                  color: ResetFieldColors.text(isDark),
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: ResetFieldColors.fill(isDark),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: resetFieldBorder(ResetFieldColors.enabled(isDark)),
                  enabledBorder:
                      resetFieldBorder(ResetFieldColors.enabled(isDark)),
                  focusedBorder: resetFieldBorder(
                    ResetFieldColors.focused,
                    width: 1.5,
                  ),
                ),
                onChanged: (value) => _handleChanged(index, value),
                enabled: widget.enabled,
              ),
            ),
          ),
        );
      }),
    );
  }
}
