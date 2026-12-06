import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:smart_emission_tracker/core/widgets/copyright_overlay.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_language_button.dart';
import '../widgets/cemtrack_brand.dart';
import '../widgets/maintenance_login_notice.dart';
import '../widgets/auth_sky_backdrop.dart';
import '../../../../core/auth/google_auth_bootstrap.dart';
import '../../../../core/security/google_redirect.dart';
import 'google_signin_button_stub.dart'
    if (dart.library.js_interop) 'google_signin_button_web.dart';

/// Layar masuk untuk pengguna.
///chb_cms_4297
/// Mengelola form email/username dan password serta izin GPS sebelum masuk.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _usernameCtr = TextEditingController();

  final _passwordCtr = TextEditingController();

  bool _showPassword = false;

  // Ditampilkan saat login gagal karena email belum diverifikasi, supaya
  // pengguna punya jalan keluar kalau email verifikasi pertama hilang/
  // kadaluarsa.
  bool _showResendVerification = false;
  bool _isCompletingGoogleSignIn = false;

  bool _hasConsumedGoogleRedirect = false;

  // Tombol Google resmi di desktop (popup) tidak mengembalikan hasil lewat
  // Future, hanya lewat stream ini. Di browser HP alurnya redirect, jadi
  // stream ini tidak pernah menerima apa pun.
  StreamSubscription<GoogleSignInAuthenticationEvent>? _googleAuthSub;

  @override
  void initState() {
    super.initState();

    if (kIsWeb) {
      _consumeGoogleRedirect();
      unawaited(
        GoogleAuthBootstrap.ensureInitialized().then((_) {
          if (!mounted) return;
          _googleAuthSub = GoogleSignIn.instance.authenticationEvents.listen(
            (event) {
              if (event is GoogleSignInAuthenticationEventSignIn) {
                _completeGoogleSignIn(event.user);
              }
            },
            onError: (Object e) {
              if (mounted) {
                CommonUtils.showSnackbar(
                  context: context,
                  content: AppLocalizations.of(
                    context,
                  )!.authGoogleSignInFailed(e.toString()),
                  bgColor: Colors.red,
                );
              }
            },
          );
        }).catchError((Object _) {}),
      );
    }
  }

  @override
  void dispose() {
    _googleAuthSub?.cancel();
    _usernameCtr.dispose();
    _passwordCtr.dispose();
    super.dispose();
  }

  void _consumeGoogleRedirect() {
    final code = pendingGoogleRedirectCode();
    if (code == null || _hasConsumedGoogleRedirect) return;
    _hasConsumedGoogleRedirect = true;
    // Kode sudah di tangan: buang dari URL agar tidak terpakai ulang saat
    // refresh/logout (router akan menganggapnya masih menunggu) dan tidak
    // tertinggal di riwayat browser.
    clearGoogleRedirectCode();

    // Kode ini bukan token Google maupun token sesi; backend menyimpannya
    // maksimal dua menit dan menghapusnya setelah satu kali pemakaian.
    context.read<AuthBloc>().add(
      AuthEvent.login(
        email: '',
        authType: 'google',
        idToken: 'redirect.$code',
        provider: 'google',
      ),
    );
  }

  /// Meminta izin GPS sebelum pengguna melanjutkan.
  ///
  /// Memeriksa layanan lokasi dan meminta izin jika belum diberikan.
  Future<bool> _requestGpsPermission() async {
    final isGpsOn = await Geolocator.isLocationServiceEnabled();

    if (!isGpsOn) {
      await Geolocator.openLocationSettings();
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        return false;
      }
    } else if (permission == LocationPermission.deniedForever) {
      await openAppSettings();
      return false;
    }

    return true;
  }

  /// Trigger alur sign in imperatif - dipakai tombol kustom di mobile.
  /// Di web, alur ini tidak dipakai; tombol Google memakai redirect same-origin.
  Future<void> _handleGoogleSignIn() async {
    try {
      await GoogleAuthBootstrap.ensureInitialized();
      final GoogleSignIn googleSignIn = GoogleSignIn.instance;
      final GoogleSignInAccount googleUser = await googleSignIn.authenticate();
      await _completeGoogleSignIn(googleUser);
    } on GoogleSignInException catch (e) {
      if (mounted) {
        debugPrint('Google Sign In Error $e');
        final message = e.code.name.contains('canceled')
            ? AppLocalizations.of(context)!.authOperationCancelled
            : e.description;

        if (message != null) {
          CommonUtils.showSnackbar(
            context: context,
            content: message,
            bgColor: Colors.red,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        CommonUtils.showSnackbar(
          context: context,
          content: e.toString(),
          bgColor: Colors.red,
        );
      }
    }
  }

  /// Menyelesaikan sign in setelah dapat [googleUser], baik dari alur
  /// imperatif pada Android/iOS.
  Future<void> _completeGoogleSignIn(GoogleSignInAccount googleUser) async {
    if (_isCompletingGoogleSignIn) return;
    _isCompletingGoogleSignIn = true;
    try {
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final String? googleIdToken = googleAuth.idToken;

      if (googleIdToken == null || googleIdToken.isEmpty) {
        throw StateError(AppLocalizations.of(context)!.authGoogleTokenInvalid);
      }

      // ID token dan profil ini berasal langsung dari Google Sign-In. Server
      // memverifikasi signature/audience/issuer token tersebut dan memakai
      // claim-nya sendiri; login Firebase tambahan tidak diperlukan. Di
      // Safari mobile, langkah Firebase itu dapat gagal karena dokumen sudah
      // tidak lagi dianggap focus setelah popup Google ditutup.
      // Jangan meminta izin GPS dari callback popup Google. Safari mobile
      // mensyaratkan dokumen kembali fokus untuk izin tersebut; pengukuran
      // tetap meminta izin lokasi saat pengguna benar-benar memulai tracking.
      if (!mounted) return;

      context.read<AuthBloc>().add(
        AuthEvent.login(
          email: googleUser.email,
          authType: 'google',
          idToken: googleIdToken,
          provider: 'google',
          providerId: googleUser.id,
          name: googleUser.displayName ?? '',
          userName: googleUser.email.split('@')[0],
        ),
      );
    } catch (e) {
      _isCompletingGoogleSignIn = false;
      if (mounted) {
        CommonUtils.showSnackbar(
          context: context,
          content: AppLocalizations.of(
            context,
          )!.authGoogleSignInFailed(e.toString()),
          bgColor: Colors.red,
        );
      }
    }
  }

  // Future<void> _handleFacebookSignIn() async {
  //   try {
  //     final LoginResult result = await FacebookAuth.instance.login();

  //     if (result.status == LoginStatus.success) {
  //       final AuthCredential credential =
  //           FacebookAuthProvider.credential(result.accessToken!.tokenString);
  //       final UserCredential userCredential =
  //           await FirebaseAuth.instance.signInWithCredential(credential);
  //       final User? user = userCredential.user;

  //       if (user != null && mounted) {
  //         context.read<AuthBloc>().add(
  //               AuthEvent.login(
  //                 email: user.email ?? '',
  //                 authType: 'social_media',
  //                 provider: 'facebook',
  //                 providerId: user.uid,
  //                 name: user.displayName ?? '',
  //                 userName: user.email?.split('@')[0] ?? '',
  //               ),
  //             );
  //       }
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       CommonUtils.showSnackbar(
  //         context: context,
  //         content: 'Gagal masuk dengan Facebook: $e',
  //         bgColor: Colors.red,
  //       );
  //     }
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF081426)
          : const Color(0xFFF9FCFF),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.user != null) {
            if (state.user?.role == 'admin' ||
                state.user?.role == 'superadmin') {
              context.go(Routes.adminHome);
            } else {
              context.go(Routes.home);
            }
          }
          if (state.errorMessage != null) {
            _isCompletingGoogleSignIn = false;
            CommonUtils.showSnackbar(
              context: context,
              content: state.errorMessage!,
              bgColor: Colors.red,
            );
            setState(() {
              _showResendVerification = state.errorMessage!.contains(
                'belum diverifikasi',
              );
            });
          }
          if (state.resendVerificationMessage != null) {
            CommonUtils.showSnackbar(
              context: context,
              content: state.resendVerificationMessage!,
            );
            setState(() => _showResendVerification = false);
          }
        },
        builder: (context, state) {
          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 1150) {
                return _buildMobileLayout(state);
              }
              return _buildDesktopLayout(state, constraints);
            },
          );
        },
      ),
    );
  }

  Widget _buildDesktopLayout(AuthState state, BoxConstraints constraints) {
    final horizontalPadding = constraints.maxWidth >= 1440 ? 64.0 : 40.0;
    // Sama seperti register/forgot-password: layar desktop TIDAK boleh
    // scroll sama sekali. 'compact' menyusutkan jarak & ukuran font story
    // supaya kolom kiri selalu muat dalam tinggi yang tersisa (Expanded),
    // bukan mengandalkan SingleChildScrollView seperti sebelumnya - yang
    // di beberapa ukuran layar (terutama setelah AuthDisplayControls
    // ditambahkan) membuat halaman ini sedikit bisa di-scroll padahal
    // dua halaman auth lainnya tidak pernah bisa.
    final compact = constraints.maxHeight < 800;

    return Stack(
      children: [
        const Positioned.fill(child: AuthSkyBackdrop(photographic: true)),
        const Positioned.fill(child: AuthLandscapeScrim()),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: compact ? 16 : 24,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1580),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthSceneTheme(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: CemTrackBrand(compact: compact)),
                          const SizedBox(width: 16),
                          const AuthDisplayControls(
                            showWeather: true,
                            showApkDownload: true,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: compact ? 12 : 20),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Transform.translate(
                              offset: Offset(
                                0,
                                -((constraints.maxHeight - 800) * .35).clamp(
                                  0,
                                  90,
                                ).toDouble(),
                              ),
                              child: _buildDesktopStory(compact: compact),
                            ),
                          ),
                          const SizedBox(width: 36),
                          SizedBox(
                            width: constraints.maxWidth >= 1280 ? 500 : 440,
                            child: Transform.translate(
                              offset: Offset(
                                0,
                                -((constraints.maxHeight - 800) * .12).clamp(
                                  0,
                                  32,
                                ).toDouble(),
                              ),
                              child: _buildAuthCard(
                                state,
                                isMobile: false,
                                compact: constraints.maxHeight < 960,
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

  Widget _buildDesktopStory({required bool compact}) {
    final l10n = AppLocalizations.of(context)!;

    return AuthSceneTheme(
      builder: (sceneContext) =>
          _desktopStoryBody(sceneContext, l10n, compact: compact),
    );
  }

  Widget _desktopStoryBody(
    BuildContext sceneContext,
    AppLocalizations l10n, {
    required bool compact,
  }) {
    final isDark = Theme.of(sceneContext).brightness == Brightness.dark;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 900),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const _EcoBadge(),
          SizedBox(height: compact ? 14 : 18),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${l10n.loginHeroTitleLine1}\n'),
                TextSpan(
                  text: l10n.loginHeroTitleLine2,
                  style: const TextStyle(color: Color(0xFF079447)),
                ),
              ],
            ),
            style: TextStyle(
              color: isDark ? const Color(0xFFF4F7FF) : const Color(0xFF071B45),
              fontSize: compact ? 36 : 48,
              height: 1.12,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.6,
            ),
          ),
          SizedBox(height: compact ? 12 : 16),
          SizedBox(
            width: 570,
            child: Text(
              l10n.loginHeroDescription,
              style: TextStyle(
                color: isDark
                    ? const Color(0xFFC5D2E8)
                    : const Color(0xFF1A315F),
                fontSize: compact ? 15 : 18,
                height: 1.5,
              ),
            ),
          ),
          SizedBox(height: compact ? 18 : 24),
          SizedBox(
            width: 570,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: _FeatureItem(
                    icon: Icons.eco_outlined,
                    color: const Color(0xFF09B86B),
                    background: const Color(0xFFE7FAF1),
                    title: l10n.loginFeatureMeasureTitle,
                    subtitle: l10n.loginFeatureMeasureSubtitleDesktop,
                  ),
                ),
                Expanded(
                  child: _FeatureItem(
                    icon: Icons.location_on_rounded,
                    color: const Color(0xFF377AF5),
                    background: const Color(0xFFEAF2FF),
                    title: l10n.authFeatureTrackTripsTitle,
                    subtitle: l10n.loginFeatureTrackSubtitle,
                  ),
                ),
                Expanded(
                  child: _FeatureItem(
                    icon: Icons.bar_chart_rounded,
                    color: const Color(0xFF8157E9),
                    background: const Color(0xFFF2EDFF),
                    title: l10n.authFeatureViewStatsTitle,
                    subtitle: l10n.loginFeatureStatsSubtitleDesktop,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: compact ? 18 : 24),
          const _StatsBar(),
          SizedBox(height: compact ? 14 : 18),
          const _Quote(),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(AuthState state) {
    final l10n = AppLocalizations.of(context)!;

    return Stack(
      children: [
        const Positioned.fill(
          child: AuthSkyBackdrop(
            photographic: true,
            alignment: Alignment(-.25, -.1),
          ),
        ),
        const Positioned.fill(child: AuthLandscapeScrim()),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 34),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AuthSceneTheme(
                      builder: (sceneContext) {
                        final isDark =
                            Theme.of(sceneContext).brightness == Brightness.dark;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(child: CemTrackBrand(compact: true)),
                                SizedBox(width: 12),
                                AuthDisplayControls(
                                  showWeather: true,
                                  compact: true,
                                  showApkDownload: true,
                                ),
                              ],
                            ),
                            const SizedBox(height: 52),
                            Padding(
                              padding: const EdgeInsets.only(left: 16),
                              child: Text(
                                l10n.loginMobileHeroLine1,
                                style: TextStyle(
                                  color: isDark
                                      ? const Color(0xFF63D99A)
                                      : const Color(0xFF078B43),
                                  fontSize: 24,
                                  height: 1.28,
                                  fontWeight: FontWeight.w600,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                            const SizedBox(height: 42),
                            Padding(
                              padding: const EdgeInsets.only(left: 16),
                              child: Text(
                                l10n.loginMobileHeroLine2,
                                style: TextStyle(
                                  color: isDark
                                      ? const Color(0xFFE6ECF8)
                                      : const Color(0xFF112A5A),
                                  fontSize: 21,
                                  height: 1.45,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 40),
                    _buildAuthCard(state, isMobile: true),
                    const SizedBox(height: 24),
                    const AuthSceneTheme(child: _MobileFeatureBar()),
                    const SizedBox(height: 24),
                    const Center(child: AuthSceneTheme(child: _Quote())),
                    const SizedBox(height: 20),
                    Center(
                      child: AuthSceneTheme(
                        builder: (sceneContext) => Text(
                          CopyrightOverlay.label(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color:
                                Theme.of(sceneContext).brightness ==
                                    Brightness.dark
                                ? Colors.white54
                                : Colors.black45,
                          ),
                        ),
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

  Widget _buildAuthCard(
    AuthState state, {
    required bool isMobile,
    bool compact = false,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 22 : 38,
        vertical: isMobile ? 36 : (compact ? 24 : 42),
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xF216263F) : Colors.white.withAlpha(247),
        borderRadius: BorderRadius.circular(isMobile ? 24 : 22),
        border: Border.all(
          color: isDark ? const Color(0xFF354965) : const Color(0xFFE2EBF5),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? const Color(0x66000000) : const Color(0x1A3B6E9E),
            blurRadius: 34,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.loginWelcomeBackTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark
                    ? const Color(0xFFF4F7FF)
                    : const Color(0xFF071B45),
                fontWeight: FontWeight.w800,
                fontSize: isMobile ? 28 : 29,
                letterSpacing: -.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.loginWelcomeBackSubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark
                    ? const Color(0xFFB8C7DE)
                    : const Color(0xFF35466C),
                fontSize: isMobile ? 15 : 16,
              ),
            ),
            const MaintenanceLoginNotice(),
            const SizedBox(height: 30),
            _LoginTextField(
              controller: _usernameCtr,
              hint: l10n.authEmailHint,
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.authEmailRequired;
                }
                if (!RegExp(
                  r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+\-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
                ).hasMatch(value.trim())) {
                  return l10n.authEmailInvalidFormat;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _LoginTextField(
              controller: _passwordCtr,
              hint: l10n.loginPasswordHint,
              icon: Icons.lock_outline_rounded,
              obscureText: !_showPassword,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n.authPasswordRequired;
                }
                if (value.length < 8) {
                  return l10n.authPasswordMinLength;
                }
                return null;
              },
              suffix: IconButton(
                tooltip: _showPassword
                    ? l10n.authHidePassword
                    : l10n.authShowPassword,
                onPressed: () => setState(() => _showPassword = !_showPassword),
                icon: Icon(
                  _showPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: isDark
                      ? const Color(0xFFAFC0DB)
                      : const Color(0xFF40547C),
                  size: 22,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push(Routes.forgotPassword),
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  l10n.loginForgotPasswordLink,
                  style: const TextStyle(
                    color: Color(0xFF0877EE),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (_showResendVerification) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF6E8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.mark_email_unread_outlined,
                      size: 18,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.loginEmailNotVerified,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF324465),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: state.isLoading
                          ? null
                          : () => context.read<AuthBloc>().add(
                              AuthEvent.resendVerification(
                                email: _usernameCtr.text,
                              ),
                            ),
                      child: Text(
                        l10n.loginResendVerification,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4E7CFA), Color(0xFF6040C4)],
                  ),
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x274F66EB),
                      blurRadius: 15,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: state.isLoading ? null : _submitLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    disabledBackgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: state.isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          l10n.authSignInLabel,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 25),
            _LoginDivider(text: l10n.loginOrSignInWith),
            const SizedBox(height: 22),
            if (kIsWeb)
              SizedBox(
                width: double.infinity,
                height: 44,
                child: buildGoogleWebButton(label: l10n.loginWithGoogle),
              )
            else
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton(
                  onPressed: state.isLoading
                      ? null
                      : () => _handleGoogleSignIn(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark
                        ? const Color(0xFFE5ECF8)
                        : const Color(0xFF0C214C),
                    side: BorderSide(
                      color: isDark
                          ? const Color(0xFF4B5E7A)
                          : const Color(0xFFCFD9E8),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('assets/images/google.webp', height: 23),
                      const SizedBox(width: 14),
                      Flexible(
                        child: Text(
                          l10n.loginWithGoogle,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 25),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.loginNoAccountYet,
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFB8C7DE)
                        : const Color(0xFF35466C),
                    fontSize: 14,
                  ),
                ),
                InkWell(
                  onTap: () => context.push(Routes.register),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      l10n.loginRegisterNow,
                      style: const TextStyle(
                        color: Color(0xFF0877EE),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      CommonUtils.showSnackbar(
        context: context,
        content: AppLocalizations.of(context)!.authFillAllFieldsRequired,
        bgColor: Colors.red,
      );
      return;
    }

    final status = await _requestGpsPermission();
    if (status && mounted) {
      context.read<AuthBloc>().add(
        AuthEvent.login(
          email: _usernameCtr.text.trim(),
          password: _passwordCtr.text,
          authType: 'normal',
        ),
      );
    }
  }
}

class _LoginTextField extends StatelessWidget {
  const _LoginTextField({
    required this.controller,
    required this.hint,
    required this.icon,
    required this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.suffix,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final String? Function(String?) validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? const Color(0xFF4B5E7A)
        : const Color(0xFFCFD9E8);

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      style: TextStyle(
        color: isDark ? const Color(0xFFF1F5FC) : const Color(0xFF0C214C),
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: isDark ? const Color(0xFF8FA2BF) : const Color(0xFF8B99B5),
          fontSize: 15,
          fontWeight: FontWeight.w400,
        ),
        prefixIcon: Icon(
          icon,
          color: isDark ? const Color(0xFFAFC0DB) : const Color(0xFF40547C),
          size: 22,
        ),
        suffixIcon: suffix,
        filled: true,
        fillColor: isDark ? const Color(0xFF0E1C31) : const Color(0xFCFFFFFF),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 19,
          horizontal: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFF4E7CFA), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFFE7515A)),
        ),
      ),
    );
  }
}

class _EcoBadge extends StatelessWidget {
  const _EcoBadge();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF143B36) : const Color(0xFFDFF8ED),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.eco_rounded, color: Color(0xFF05A34A), size: 20),
          const SizedBox(width: 10),
          Text(
            l10n.loginEcoBadgeText,
            style: TextStyle(
              color: isDark ? const Color(0xFF68DEA1) : const Color(0xFF078B43),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: isDark ? color.withAlpha(38) : background,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 34),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isDark ? const Color(0xFFF0F4FC) : const Color(0xFF071B45),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isDark ? const Color(0xFFAFC0DB) : const Color(0xFF53668F),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _MobileFeatureBar extends StatelessWidget {
  const _MobileFeatureBar();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xEB16263F) : const Color(0xF2FFFFFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF354965) : const Color(0xFFDDEAF7),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _FeatureItem(
              icon: Icons.eco_outlined,
              color: const Color(0xFF09B86B),
              background: const Color(0xFFE7FAF1),
              title: l10n.loginFeatureMeasureTitle,
              subtitle: l10n.loginMobileFeatureMeasureSubtitle,
            ),
          ),
          const SizedBox(
            height: 82,
            child: VerticalDivider(color: Color(0xFFD3DFED)),
          ),
          Expanded(
            child: _FeatureItem(
              icon: Icons.location_on_rounded,
              color: const Color(0xFF377AF5),
              background: const Color(0xFFEAF2FF),
              title: l10n.loginMobileFeatureTrackTitle,
              subtitle: l10n.loginFeatureTrackSubtitle,
            ),
          ),
          const SizedBox(
            height: 82,
            child: VerticalDivider(color: Color(0xFFD3DFED)),
          ),
          Expanded(
            child: _FeatureItem(
              icon: Icons.bar_chart_rounded,
              color: const Color(0xFF8157E9),
              background: const Color(0xFFF2EDFF),
              title: l10n.loginMobileFeatureStatsTitle,
              subtitle: l10n.loginMobileFeatureStatsSubtitle,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsBar extends StatelessWidget {
  const _StatsBar();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      constraints: const BoxConstraints(maxWidth: 720),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xEB16263F) : const Color(0xEFFFFFFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF354965) : const Color(0xFFDCE8F4),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Stat(
              icon: Icons.eco_rounded,
              value: l10n.loginStatTripsValue,
              label: l10n.loginStatTripsLabel,
            ),
          ),
          const _StatDivider(),
          Expanded(
            child: _Stat(
              icon: Icons.cloud_outlined,
              value: l10n.loginStatCo2Value,
              label: l10n.loginStatCo2Label,
            ),
          ),
          const _StatDivider(),
          Expanded(
            child: _Stat(
              icon: Icons.groups_rounded,
              value: l10n.loginStatUsersValue,
              label: l10n.loginStatUsersLabel,
            ),
          ),
          const _StatDivider(),
          Expanded(
            child: _Stat(
              icon: Icons.park_rounded,
              value: l10n.loginStatTreesValue,
              label: l10n.loginStatTreesLabel,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 44,
      child: VerticalDivider(
        color: isDark ? const Color(0xFF40516D) : const Color(0xFFD2DEEB),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: const Color(0xFF26A852), size: 28),
        const SizedBox(width: 9),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: isDark
                      ? const Color(0xFFF0F4FC)
                      : const Color(0xFF071B45),
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isDark
                      ? const Color(0xFFAFC0DB)
                      : const Color(0xFF566A93),
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LoginDivider extends StatelessWidget {
  const _LoginDivider({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: Divider(
            color: isDark ? const Color(0xFF40516D) : const Color(0xFFD7DFEA),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Text(
            text,
            style: TextStyle(
              color: isDark ? const Color(0xFFAFC0DB) : const Color(0xFF425477),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Divider(
            color: isDark ? const Color(0xFF40516D) : const Color(0xFFD7DFEA),
          ),
        ),
      ],
    );
  }
}

class _Quote extends StatelessWidget {
  const _Quote();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          '“',
          style: TextStyle(
            color: Color(0xFF6C88F6),
            fontSize: 62,
            height: .7,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            '“${l10n.loginQuoteText}”',
            style: TextStyle(
              color: isDark ? const Color(0xFFC5D2E8) : const Color(0xFF17325F),
              fontSize: 14,
              height: 1.35,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
