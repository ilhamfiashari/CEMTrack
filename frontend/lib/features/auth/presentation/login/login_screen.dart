import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/maintenance_login_notice.dart';
import '../../../../core/auth/google_auth_bootstrap.dart';
import '../../../../core/security/google_redirect.dart';
import '../widgets/auth_form.dart';
import '../widgets/auth_shell.dart';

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
        GoogleAuthBootstrap.ensureInitialized()
            .then((_) {
              if (!mounted) return;
              _googleAuthSub = GoogleSignIn.instance.authenticationEvents
                  .listen(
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
            })
            .catchError((Object _) {}),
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
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      // The landscape and the card belong to the stage around the page.
      backgroundColor: Colors.transparent,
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
          return AuthShell(
            title: '${l10n.loginHeroTitleLine1}\n${l10n.loginHeroTitleLine2}',
            lead: l10n.loginHeroDescription,
            showApkDownload: true,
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
            AuthHeading(
              title: l10n.loginWelcomeBackTitle,
              subtitle: l10n.loginWelcomeBackSubtitle,
              brief: true,
            ),
            const MaintenanceLoginNotice(),
            SizedBox(height: gap + 10),
            AuthField(
              label: l10n.authEmailLabel,
              controller: _usernameCtr,
              hint: l10n.authEmailHint,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              validator: (value) => validateAuthEmail(value, l10n),
            ),
            SizedBox(height: gap),
            AuthField(
              label: l10n.registerPasswordLabel,
              controller: _passwordCtr,
              hint: l10n.loginPasswordHint,
              password: true,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              onSubmitted: state.isLoading ? null : _submitLogin,
              labelAction: AuthLink(
                label: l10n.loginForgotPasswordLink,
                onTap: () => context.push(Routes.forgotPassword),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n.authPasswordRequired;
                }
                if (value.length < 8) return l10n.authPasswordMinLength;
                return null;
              },
            ),
            if (_showResendVerification) ...[
              SizedBox(height: gap),
              _ResendVerification(
                onResend: state.isLoading
                    ? null
                    : () => context.read<AuthBloc>().add(
                        AuthEvent.resendVerification(email: _usernameCtr.text),
                      ),
              ),
            ],
            SizedBox(height: gap + 6),
            AuthPrimaryButton(
              label: l10n.authSignInLabel,
              loading: state.isLoading,
              onPressed: _submitLogin,
            ),
            SizedBox(height: gap + 4),
            AuthDivider(label: l10n.loginOrSignInWith),
            SizedBox(height: gap + 4),
            AuthGoogleButton(
              label: l10n.loginWithGoogle,
              onPressed: state.isLoading ? null : _handleGoogleSignIn,
            ),
            SizedBox(height: gap + 6),
            Center(
              child: AuthLink(
                question: l10n.loginNoAccountYet,
                label: l10n.loginRegisterNow,
                onTap: () => context.push(Routes.register),
              ),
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

/// Shown after a sign-in that failed because the address is not verified yet.
class _ResendVerification extends StatelessWidget {
  const _ResendVerification({required this.onResend});

  final VoidCallback? onResend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.only(left: 14, right: 4),
      decoration: BoxDecoration(
        color: palette.warningTint,
        borderRadius: BorderRadius.circular(AppPalette.controlRadius),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.loginEmailNotVerified,
              style: TextStyle(fontSize: 13.5, color: palette.ink),
            ),
          ),
          TextButton(
            onPressed: onResend,
            child: Text(l10n.loginResendVerification),
          ),
        ],
      ),
    );
  }
}
