import 'package:smart_emission_tracker/imports.dart';

import 'cemtrack_brand.dart';
import 'auth_language_button.dart';
import 'auth_sky_backdrop.dart';
import 'living_landscape.dart';
import 'reset_lakeside_story.dart';

/// Potongan visual bersama untuk seluruh alur "Lupa Password" (3 tahap:
/// email -> verifikasi OTP -> password baru) - diekstrak dari implementasi
/// awal [ForgotPasswordScreen] (tahap 1) supaya tahap 2 & 3 memakai bahasa
/// desain yang SAMA PERSIS (gradient background, header brand, kartu putih
/// melayang, indikator langkah), bukan tampilan lama yang polos/berbeda
/// sendiri seperti sebelumnya.
class ResetPasswordBackground extends StatelessWidget {
  const ResetPasswordBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AuthSkyBackdrop(
          photographic: true,
          scene: AuthLandscapeScene.resetLake,
          alignment: MediaQuery.sizeOf(context).width < 1050
              ? const Alignment(-.3, 0)
              : Alignment.center,
        ),
        const AuthLandscapeScrim(),
      ],
    );
  }
}

/// Header desktop (brand + tagline mengambang + kontrol tema/bahasa) yang
/// sama di ketiga tahap.
class ResetPasswordHeader extends StatelessWidget {
  const ResetPasswordHeader({super.key, required this.tagline});

  final String tagline;

  @override
  Widget build(BuildContext context) {
    return AuthSceneTheme(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: CemTrackBrand(
              compact: MediaQuery.sizeOf(context).height < 820,
            ),
          ),
          const SizedBox(width: 16),
          AuthTagline(label: tagline),
          const SizedBox(width: 12),
          const AuthDisplayControls(showWeather: true),
        ],
      ),
    );
  }
}

/// Panel ilustrasi + kutipan di sisi kiri layout desktop - dipakai ulang di
/// ketiga tahap supaya split-layout-nya konsisten, bukan cuma tahap 1.
class ResetPasswordStory extends StatelessWidget {
  const ResetPasswordStory({super.key, this.compactHeight = false});

  final bool compactHeight;

  @override
  Widget build(BuildContext context) {
    return AuthSceneTheme(
      child: ResetLakesideStory(compactHeight: compactHeight),
    );
  }
}

/// Bingkai kartu putih melayang (border+shadow+radius) yang sama di ketiga
/// tahap - isinya (judul, progress, form) disusun oleh pemanggil.
class ResetCardContainer extends StatelessWidget {
  const ResetCardContainer({
    super.key,
    required this.child,
    this.isMobile = false,
    this.compactHeight = false,
    this.padding,
  });

  final Widget child;
  final bool isMobile;
  final bool compactHeight;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding:
          padding ??
          EdgeInsets.symmetric(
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
      child: child,
    );
  }
}

/// Indikator 3 langkah (Email -> Verifikasi OTP -> Password Baru).
/// [activeStep] menentukan lingkaran mana yang ditandai aktif (1, 2, atau 3)
/// - langkah SEBELUM activeStep juga ditandai selesai/aktif secara visual
/// (hijau) supaya pengguna tahu langkah itu sudah dilewati.
class ResetStepProgress extends StatelessWidget {
  const ResetStepProgress({super.key, required this.activeStep});

  final int activeStep;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final sideInset = constraints.maxWidth / 6;
        final isDark = Theme.of(context).brightness == Brightness.dark;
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
                      child: _ResetStepItem(
                        number: '1',
                        label: l10n.authEmailLabel,
                        state: activeStep == 1
                            ? _StepState.active
                            : _StepState.done,
                      ),
                    ),
                    Expanded(
                      child: _ResetStepItem(
                        number: '2',
                        label: l10n.forgotPasswordStepVerifyOtp,
                        state: activeStep == 2
                            ? _StepState.active
                            : (activeStep > 2
                                  ? _StepState.done
                                  : _StepState.pending),
                      ),
                    ),
                    Expanded(
                      child: _ResetStepItem(
                        number: '3',
                        label: l10n.forgotPasswordStepNewPassword,
                        state: activeStep == 3
                            ? _StepState.active
                            : _StepState.pending,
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

enum _StepState { pending, active, done }

class _ResetStepItem extends StatelessWidget {
  const _ResetStepItem({
    required this.number,
    required this.label,
    required this.state,
  });

  final String number;
  final String label;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filled = state != _StepState.pending;

    return Column(
      children: [
        Container(
          key: ValueKey('reset-step-$number-circle'),
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: filled
                ? const Color(0xFF159A26)
                : (isDark ? const Color(0xFF0E1C31) : Colors.white),
            shape: BoxShape.circle,
            border: Border.all(
              color: filled
                  ? const Color(0xFF159A26)
                  : (isDark
                        ? const Color(0xFF4B5E7A)
                        : const Color(0xFFD4DCE6)),
              width: 1.5,
            ),
            boxShadow: state == _StepState.active
                ? const [
                    BoxShadow(
                      color: Color(0x28229D3C),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: state == _StepState.done
              ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
              : Text(
                  number,
                  style: TextStyle(
                    color: filled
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
            color: filled
                ? (isDark ? const Color(0xFFF0F4FC) : const Color(0xFF1B2941))
                : (isDark ? const Color(0xFF96A8C3) : const Color(0xFF768299)),
            fontSize: 12,
            fontWeight: filled ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

/// Tombol utama gradient ungu - dipakai untuk aksi utama di ketiga tahap
/// (Kirim OTP / Verifikasi OTP / Simpan Password) supaya bentuknya identik.
class ResetGradientButton extends StatelessWidget {
  const ResetGradientButton({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
    this.icon = Icons.arrow_forward_rounded,
    this.compact = false,
  });

  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;
  final IconData icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: compact ? 50 : 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF287EF3), Color(0xFF8E3CC5)],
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
            // Gradient tetap terlihat saat validasi password belum lengkap;
            // maka teks dan ikon tidak boleh berubah gelap oleh warna
            // disabled bawaan ElevatedButton.
            disabledForegroundColor: Colors.white,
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
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(icon, size: 22),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Garis pembatas "atau" - dipakai di tahap 1 (email/OTP) di atas tautan
/// kembali ke login.
class ResetOrDivider extends StatelessWidget {
  const ResetOrDivider({super.key});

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

/// Tautan "Kembali ke login" - gaya sama di ketiga tahap.
class ResetBackToLoginLink extends StatelessWidget {
  const ResetBackToLoginLink({
    super.key,
    required this.onTap,
    this.dense = false,
  });

  final VoidCallback onTap;

  /// Tanpa tinggi minimum 48px, untuk layar pendek.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.arrow_back_rounded, size: 20),
      label: Text(AppLocalizations.of(context)!.forgotPasswordBackToLogin),
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFF1688F4),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        minimumSize: dense ? const Size(0, 28) : null,
        tapTargetSize: dense ? MaterialTapTargetSize.shrinkWrap : null,
      ),
    );
  }
}

/// Border field input bergaya sama di ketiga tahap (email/OTP/password).
OutlineInputBorder resetFieldBorder(Color color, {double width = 1}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color, width: width),
  );
}

/// Warna border field netral/fokus/error - dipakai bersama supaya field OTP
/// dan password memakai palet yang identik dengan field email tahap 1.
class ResetFieldColors {
  static Color enabled(bool isDark) =>
      isDark ? const Color(0xFF4B5E7A) : const Color(0xFFC9D3DF);
  static const focused = Color(0xFF4A63EE);
  static const error = Color(0xFFE7515A);
  static Color fill(bool isDark) =>
      isDark ? const Color(0xFF0E1C31) : Colors.white;
  static Color label(bool isDark) =>
      isDark ? const Color(0xFFE6ECF8) : const Color(0xFF1A2944);
  static Color hint(bool isDark) =>
      isDark ? const Color(0xFF8FA2BF) : const Color(0xFF8D9AB0);
  static Color icon(bool isDark) =>
      isDark ? const Color(0xFFAFC0DB) : const Color(0xFF354C72);
  static Color text(bool isDark) =>
      isDark ? const Color(0xFFF1F5FC) : const Color(0xFF10254A);
}

/// Judul + subjudul kartu - gaya tipografi sama di ketiga tahap.
class ResetCardHeading extends StatelessWidget {
  const ResetCardHeading({
    super.key,
    required this.title,
    required this.subtitle,
    this.isMobile = false,
    this.compactHeight = false,
  });

  final String title;
  final String subtitle;
  final bool isMobile;
  final bool compactHeight;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isDark ? const Color(0xFFF4F7FF) : const Color(0xFF0A1833),
            fontSize: isMobile ? 30 : (compactHeight ? 30 : 34),
            fontWeight: FontWeight.w800,
            letterSpacing: -.6,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isDark ? const Color(0xFFB8C7DE) : const Color(0xFF637088),
            fontSize: 14,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}
