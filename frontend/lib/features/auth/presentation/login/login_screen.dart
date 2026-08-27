import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/elevated_button_widget.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/labeled_textformfield.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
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

  StreamSubscription<GoogleSignInAuthenticationEvent>? _googleAuthSub;

  @override
  void initState() {
    super.initState();

    // Di web, tombol Google Sign-In resmi (renderButton) tidak mengembalikan
    // hasil lewat Future seperti authenticate() di mobile - hasilnya hanya
    // dikirim lewat stream authenticationEvents ini.
    if (kIsWeb) {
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
              content: 'Gagal masuk dengan Google: $e',
              bgColor: Colors.red,
            );
          }
        },
      );
    }
  }

  @override
  void dispose() {
    _googleAuthSub?.cancel();
    super.dispose();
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
  /// Di web, alur ini tidak dipakai sama sekali; tombol Google resminya
  /// (renderButton) langsung memicu hasil lewat [_googleAuthSub].
  Future<void> _handleGoogleSignIn() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn.instance;
      final GoogleSignInAccount googleUser = await googleSignIn.authenticate();
      await _completeGoogleSignIn(googleUser);
    } on GoogleSignInException catch (e) {
      if (mounted) {
        debugPrint('Google Sign In Error $e');
        final message = e.code.name.contains('canceled')
            ? 'Operasi Dibatalkan'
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
  /// imperatif mobile maupun dari event tombol resmi Google di web.
  Future<void> _completeGoogleSignIn(GoogleSignInAccount googleUser) async {
    try {
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final String? googleIdToken = googleAuth.idToken;

      if (googleIdToken == null || googleIdToken.isEmpty) {
        throw StateError('Google tidak mengembalikan ID token yang valid.');
      }

      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleIdToken,
      );

      final UserCredential userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final User? user = userCredential.user;

      if (user != null && mounted) {
        await _requestGpsPermission();

        if (!mounted) return;

        context.read<AuthBloc>().add(
              AuthEvent.login(
                email: user.email ?? '',
                authType: 'google',
                idToken: googleIdToken,
                provider: 'google',
                providerId: user.uid,
                name: user.displayName ?? '',
                userName: user.email?.split('@')[0] ?? '',
              ),
            );
      }
    } catch (e) {
      if (mounted) {
        CommonUtils.showSnackbar(
          context: context,
          content: 'Gagal masuk dengan Google: $e',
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
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.zero,
        child: AppBar(),
      ),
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
            CommonUtils.showSnackbar(
              context: context,
              content: state.errorMessage!,
              bgColor: Colors.red,
            );
            setState(() {
              _showResendVerification =
                  state.errorMessage!.contains('belum diverifikasi');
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
          return SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.only(top: 56, left: 24, right: 24),
                children: [
                  const Center(
                    child: AppLogo(width: 144),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Selamat Datang Kembali',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: textColor),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Masuk ke akun Anda untuk melanjutkan',
                    style: TextStyle(color: textColor),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  LabeledTextformfield(
                    label: 'Email',
                    controller: _usernameCtr,
                    hint: 'Masukan email anda',
                    keyboardType: TextInputType.emailAddress,
                    labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: textColor),
                    textStyle: TextStyle(color: textColor),
                    trailing: Icon(
                      Icons.email_outlined,
                      size: 16,
                      color: textColor,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'field ini harus diisi';
                      }
                      if (value.contains('@')) {
                        if (!RegExp(
                                r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
                            .hasMatch(value)) {
                          return 'format email tidak valid';
                        }
                      } else {
                        return 'format email tidak valid';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  LabeledTextformfield(
                    label: 'Password',
                    controller: _passwordCtr,
                    hint: 'Masukan password anda',
                    obscure: !_showPassword,
                    labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: textColor),
                    textStyle: TextStyle(color: textColor),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'field ini harus diisi';
                      } else if (value.length < 8) {
                        return 'password minimal 8 karakter';
                      }

                      return null;
                    },
                    trailing: InkWell(
                      onTap: () {
                        _showPassword = !_showPassword;
                        setState(() {});
                      },
                      child: Icon(
                        _showPassword ? Icons.visibility_off : Icons.visibility,
                        color: textColor,
                        size: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.topRight,
                    child: InkWell(
                      onTap: () {
                        context.push(Routes.forgotPassword);
                      },
                      child: Text(
                        'Lupa password?',
                        style: styleTextBlue(
                            weight: FontWeight.w500, fontSize: 12),
                      ),
                    ),
                  ),
                  if (_showResendVerification) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.mark_email_unread_outlined,
                              size: 18, color: Colors.orange),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Email belum diverifikasi',
                              style: TextStyle(fontSize: 12, color: textColor),
                            ),
                          ),
                          TextButton(
                            onPressed: state.isLoading
                                ? null
                                : () {
                                    context.read<AuthBloc>().add(
                                          AuthEvent.resendVerification(
                                            email: _usernameCtr.text,
                                          ),
                                        );
                                  },
                            child: const Text('Kirim ulang',
                                style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 48),
                  ElevatedButtonWidget(
                    label: 'Masuk',
                    onTap: state.isLoading
                        ? null
                        : () async {
                            if (!_formKey.currentState!.validate()) {
                              CommonUtils.showSnackbar(
                                context: context,
                                content: 'semua field harus diisi',
                                bgColor: Colors.red,
                              );
                              return;
                            }

                            final status = await _requestGpsPermission();

                            if (status && context.mounted) {
                              context.read<AuthBloc>().add(
                                    AuthEvent.login(
                                      email: _usernameCtr.text,
                                      password: _passwordCtr.text,
                                      authType: 'normal',
                                    ),
                                  );
                            }
                          },
                    isLoading: state.isLoading,
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 1,
                          width: double.infinity,
                          color: isDark ? Colors.white24 : Colors.black12,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'atau masuk dengan',
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: textColor),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          height: 1,
                          width: double.infinity,
                          color: isDark ? Colors.white24 : Colors.black12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  // Web wajib pakai tombol resmi Google (renderButton) -
                  // tombol kustom yang memicu authenticate() tidak didukung
                  // di web (kebijakan anti-abuse Google).
                  if (kIsWeb)
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: buildGoogleSignInWebButton(),
                    )
                  else
                    OutlinedButton(
                      onPressed:
                          state.isLoading ? null : () => _handleGoogleSignIn(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/google.webp',
                              height: 20,
                            ),
                            const SizedBox(width: 16),
                            Text(
                              'Google',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Belum punya akun? ',
                        style: TextStyle(fontSize: 12, color: textColor),
                      ),
                      InkWell(
                        onTap: () {
                          context.push(Routes.register);
                        },
                        child: Text(
                          'Daftar sekarang',
                          style: styleTextBlue(
                              fontSize: 12, weight: FontWeight.bold),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
