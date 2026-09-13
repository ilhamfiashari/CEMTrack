import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../login/google_signin_button_stub.dart'
    if (dart.library.js_interop) '../login/google_signin_button_web.dart';
import '../widgets/cemtrack_brand.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtr = TextEditingController();
  final _usernameCtr = TextEditingController();
  final _emailCtr = TextEditingController();
  final _passwordCtr = TextEditingController();
  final _confirmPasswordCtr = TextEditingController();

  bool _showPassword = false;
  bool _showConfirmPassword = false;
  StreamSubscription<GoogleSignInAuthenticationEvent>? _googleAuthSub;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _googleAuthSub = GoogleSignIn.instance.authenticationEvents.listen(
        (event) {
          if (event is GoogleSignInAuthenticationEventSignIn) {
            _completeGoogleSignIn(event.user);
          }
        },
        onError: (Object error) => _showGoogleError(error),
      );
    }
  }

  @override
  void dispose() {
    _googleAuthSub?.cancel();
    _nameCtr.dispose();
    _usernameCtr.dispose();
    _emailCtr.dispose();
    _passwordCtr.dispose();
    _confirmPasswordCtr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FBFF),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.user != null) {
            final isAdmin =
                state.user?.role == 'admin' || state.user?.role == 'superadmin';
            context.go(isAdmin ? Routes.adminHome : Routes.home);
          } else if (state.registerSuccessMessage != null) {
            CommonUtils.showSnackbar(
              context: context,
              content: state.registerSuccessMessage!,
            );
            context.go(Routes.login);
          } else if (state.errorMessage != null) {
            CommonUtils.showSnackbar(
              context: context,
              content: state.errorMessage!,
              bgColor: Colors.red,
            );
          }
        },
        builder: (context, state) {
          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 1080) {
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
    final compact = constraints.maxHeight < 960;

    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/images/login_eco_city.webp',
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
          ),
        ),
        const Positioned.fill(child: _RegisterDesktopOverlay()),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 54,
              vertical: compact ? 16 : 24,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1680),
                child: Column(
                  children: [
                    const _RegisterHeader(),
                    SizedBox(height: compact ? 12 : 22),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: _RegisterStory(compact: compact),
                          ),
                          const SizedBox(width: 42),
                          SizedBox(
                            width: constraints.maxWidth >= 1450 ? 610 : 560,
                            child: _buildCard(state, compact: compact),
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
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 430,
          child: Image.asset(
            'assets/images/login_eco_city.webp',
            fit: BoxFit.cover,
            alignment: const Alignment(.7, -.25),
          ),
        ),
        const Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 440,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFAFFFFFF),
                  Color(0xC7FFFFFF),
                  Color(0x45FFFFFF),
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 34),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CemTrackBrand(compact: true),
                    const SizedBox(height: 34),
                    const _RegisterStory(mobile: true),
                    const SizedBox(height: 28),
                    _buildCard(state, mobile: true),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCard(
    AuthState state, {
    bool mobile = false,
    bool compact = false,
  }) {
    return _RegisterCard(
      formKey: _formKey,
      nameController: _nameCtr,
      emailController: _emailCtr,
      usernameController: _usernameCtr,
      passwordController: _passwordCtr,
      confirmPasswordController: _confirmPasswordCtr,
      showPassword: _showPassword,
      showConfirmPassword: _showConfirmPassword,
      onTogglePassword: () => setState(() => _showPassword = !_showPassword),
      onToggleConfirmPassword: () => setState(
        () => _showConfirmPassword = !_showConfirmPassword,
      ),
      onSubmit: _submit,
      onGoogle: _handleGoogleSignIn,
      onLogin: () => context.go(Routes.login),
      state: state,
      mobile: mobile,
      compact: compact,
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      CommonUtils.showSnackbar(
        context: context,
        content: 'Semua field harus diisi dengan benar',
        bgColor: Colors.red,
      );
      return;
    }

    context.read<AuthBloc>().add(
          AuthEvent.register(
            name: _nameCtr.text.trim(),
            userName: _usernameCtr.text.trim(),
            email: _emailCtr.text.trim(),
            password: _passwordCtr.text,
          ),
        );
  }

  Future<bool> _requestGpsPermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      await Geolocator.openLocationSettings();
      return false;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      await openAppSettings();
      return false;
    }
    return permission != LocationPermission.denied;
  }

  Future<void> _handleGoogleSignIn() async {
    try {
      final account = await GoogleSignIn.instance.authenticate();
      await _completeGoogleSignIn(account);
    } on GoogleSignInException catch (error) {
      if (error.code.name.contains('canceled')) return;
      _showGoogleError(error.description ?? error);
    } catch (error) {
      _showGoogleError(error);
    }
  }

  Future<void> _completeGoogleSignIn(GoogleSignInAccount account) async {
    try {
      final googleAuth = account.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw StateError('Google tidak mengembalikan ID token yang valid.');
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final result =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final user = result.user;
      if (user == null || !mounted) return;

      await _requestGpsPermission();
      if (!mounted) return;

      context.read<AuthBloc>().add(
            AuthEvent.login(
              email: user.email ?? '',
              authType: 'google',
              idToken: idToken,
              provider: 'google',
              providerId: user.uid,
              name: user.displayName ?? '',
              userName: user.email?.split('@').first ?? '',
            ),
          );
    } catch (error) {
      _showGoogleError(error);
    }
  }

  void _showGoogleError(Object error) {
    if (!mounted) return;
    CommonUtils.showSnackbar(
      context: context,
      content: 'Gagal masuk dengan Google: $error',
      bgColor: Colors.red,
    );
  }
}

class _RegisterDesktopOverlay extends StatelessWidget {
  const _RegisterDesktopOverlay();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFFBFDFE),
            Color(0xF8FBFDFE),
            Color(0xCFF4FAFF),
            Color(0x39FFFFFF),
          ],
          stops: [0, .38, .58, .82],
        ),
      ),
    );
  }
}

class _RegisterHeader extends StatelessWidget {
  const _RegisterHeader();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CemTrackBrand(compact: true),
        AuthTagline(
          label: 'Menuju Transportasi yang Lebih Bersih',
        ),
      ],
    );
  }
}

class _RegisterStory extends StatelessWidget {
  const _RegisterStory({this.mobile = false, this.compact = false});

  final bool mobile;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final titleSize = mobile ? 30.0 : (compact ? 36.0 : 43.0);
    if (mobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _TogetherBadge(),
          const SizedBox(height: 14),
          Text.rich(
            const TextSpan(
              children: [
                TextSpan(text: 'Perjalanan Lebih Cerdas\nuntuk '),
                TextSpan(
                  text: 'Bumi yang Lebih Bersih',
                  style: TextStyle(color: Color(0xFF138F48)),
                ),
              ],
            ),
            style: TextStyle(
              color: const Color(0xFF081C43),
              fontSize: titleSize,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -.6,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Pantau perjalanan dan emisi kendaraan Anda dalam satu aplikasi.',
            style: TextStyle(
              color: Color(0xFF506281),
              fontSize: 14,
              height: 1.45,
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _TogetherBadge(),
        SizedBox(height: compact ? 14 : 22),
        Text.rich(
          const TextSpan(
            children: [
              TextSpan(text: 'Perjalanan Lebih Cerdas\nuntuk '),
              TextSpan(
                text: 'Bumi yang Lebih Bersih',
                style: TextStyle(color: Color(0xFF138F48)),
              ),
            ],
          ),
          style: TextStyle(
            color: const Color(0xFF081C43),
            fontSize: titleSize,
            height: 1.16,
            fontWeight: FontWeight.w800,
            letterSpacing: -.8,
          ),
        ),
        SizedBox(height: compact ? 14 : 22),
        SizedBox(
          width: 540,
          child: Text(
            'CEMTrack membantu Anda memantau perjalanan, mengukur emisi, dan '
            'berkontribusi pada lingkungan yang lebih hijau melalui teknologi.',
            style: TextStyle(
              color: const Color(0xFF526482),
              fontSize: compact ? 14 : 17,
              height: 1.5,
            ),
          ),
        ),
        SizedBox(height: compact ? 16 : 26),
        _StoryFeature(
          icon: Icons.eco_rounded,
          color: const Color(0xFF2DA64E),
          background: const Color(0xFFE5F7E9),
          title: 'Pantau Emisi',
          subtitle:
              'Ketahui jejak karbon dari setiap perjalanan kendaraan Anda.',
          compact: compact,
        ),
        SizedBox(height: compact ? 12 : 22),
        _StoryFeature(
          icon: Icons.location_on_rounded,
          color: const Color(0xFF2E7CF3),
          background: const Color(0xFFE6F2FF),
          title: 'Lacak Perjalanan',
          subtitle: 'Simpan dan kelola riwayat perjalanan dengan mudah.',
          compact: compact,
        ),
        SizedBox(height: compact ? 12 : 22),
        _StoryFeature(
          icon: Icons.bar_chart_rounded,
          color: const Color(0xFF2DA64E),
          background: const Color(0xFFE5F7E9),
          title: 'Lihat Statistik',
          subtitle:
              'Dapatkan insight untuk berkendara lebih efisien dan ramah lingkungan.',
          compact: compact,
        ),
      ],
    );
  }
}

class _TogetherBadge extends StatelessWidget {
  const _TogetherBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE5F8EC),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.eco_rounded, color: Color(0xFF26A659), size: 19),
          SizedBox(width: 8),
          Text(
            'Bersama CEMTrack',
            style: TextStyle(
              color: Color(0xFF319B55),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _StoryFeature extends StatelessWidget {
  const _StoryFeature({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.subtitle,
    required this.compact,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String subtitle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: compact ? 54 : 64,
          height: compact ? 54 : 64,
          decoration: BoxDecoration(color: background, shape: BoxShape.circle),
          child: Icon(icon, color: color, size: compact ? 29 : 35),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: const Color(0xFF0A2148),
                  fontSize: compact ? 14 : 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  color: const Color(0xFF566987),
                  fontSize: compact ? 11.5 : 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RegisterCard extends StatelessWidget {
  const _RegisterCard({
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.usernameController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.showPassword,
    required this.showConfirmPassword,
    required this.onTogglePassword,
    required this.onToggleConfirmPassword,
    required this.onSubmit,
    required this.onGoogle,
    required this.onLogin,
    required this.state,
    required this.mobile,
    required this.compact,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool showPassword;
  final bool showConfirmPassword;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmPassword;
  final VoidCallback onSubmit;
  final VoidCallback onGoogle;
  final VoidCallback onLogin;
  final AuthState state;
  final bool mobile;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final fieldGap = compact ? 7.0 : 11.0;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: mobile ? 22 : (compact ? 32 : 42),
        vertical: mobile ? 30 : (compact ? 18 : 26),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFAFFFFFF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFDDE7F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A294F75),
            blurRadius: 35,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!compact) ...[
              CemTrackLogoMark(size: mobile ? 68 : 62),
              const SizedBox(height: 5),
            ],
            Text(
              'Daftar Akun',
              style: TextStyle(
                color: const Color(0xFF091A3A),
                fontSize: mobile ? 29 : (compact ? 27 : 31),
                fontWeight: FontWeight.w800,
                letterSpacing: -.5,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Buat akun untuk mulai memantau perjalanan\ndan emisi kendaraan Anda.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF64728A),
                fontSize: compact ? 11.5 : 13,
                height: 1.35,
              ),
            ),
            SizedBox(height: compact ? 12 : 20),
            _RegisterField(
              label: 'Nama Lengkap',
              controller: nameController,
              hint: 'Masukkan nama lengkap Anda',
              icon: Icons.person_outline_rounded,
              keyboardType: TextInputType.name,
              compact: compact,
              validator: _validateName,
            ),
            SizedBox(height: fieldGap),
            _RegisterField(
              label: 'Email',
              controller: emailController,
              hint: 'Masukkan email Anda',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              compact: compact,
              validator: _validateEmail,
            ),
            SizedBox(height: fieldGap),
            _RegisterField(
              label: 'Username',
              controller: usernameController,
              hint: 'Masukkan username Anda',
              icon: Icons.alternate_email_rounded,
              compact: compact,
              validator: _validateUsername,
            ),
            SizedBox(height: fieldGap),
            _RegisterField(
              label: 'Password',
              controller: passwordController,
              hint: 'Masukkan password Anda',
              icon: Icons.lock_outline_rounded,
              compact: compact,
              obscureText: !showPassword,
              suffix: _VisibilityButton(
                visible: showPassword,
                onPressed: onTogglePassword,
              ),
              validator: _validatePassword,
            ),
            SizedBox(height: fieldGap),
            _RegisterField(
              label: 'Konfirmasi Password',
              controller: confirmPasswordController,
              hint: 'Masukkan konfirmasi password',
              icon: Icons.lock_outline_rounded,
              compact: compact,
              obscureText: !showConfirmPassword,
              suffix: _VisibilityButton(
                visible: showConfirmPassword,
                onPressed: onToggleConfirmPassword,
              ),
              validator: (value) {
                final error = _required(value, 'Konfirmasi password');
                if (error != null) return error;
                if (value != passwordController.text) {
                  return 'Konfirmasi password tidak sesuai';
                }
                return null;
              },
            ),
            SizedBox(height: compact ? 12 : 20),
            _RegisterButton(
              loading: state.isLoading,
              compact: compact,
              onPressed: state.isLoading ? null : onSubmit,
            ),
            SizedBox(height: compact ? 10 : 14),
            const _RegisterDivider(),
            SizedBox(height: compact ? 9 : 13),
            if (kIsWeb)
              SizedBox(
                height: 44,
                child: Center(
                  child: buildGoogleSignInWebButton(signUp: true),
                ),
              )
            else
              SizedBox(
                width: double.infinity,
                height: compact ? 44 : 50,
                child: OutlinedButton(
                  onPressed: state.isLoading ? null : onGoogle,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF203451),
                    side: const BorderSide(color: Color(0xFFD0D9E5)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('assets/images/google.webp', height: 21),
                      const SizedBox(width: 12),
                      const Flexible(
                        child: Text(
                          'Daftar dengan Google',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            SizedBox(height: compact ? 8 : 12),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Sudah punya akun? ',
                  style: TextStyle(color: Color(0xFF6B7890), fontSize: 13),
                ),
                InkWell(
                  onTap: onLogin,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      'Masuk',
                      style: TextStyle(
                        color: Color(0xFF1687F2),
                        fontSize: 13,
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

  static String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label harus diisi';
    return null;
  }

  static String? _validateName(String? value) {
    final required = _required(value, 'Nama lengkap');
    if (required != null) return required;
    final trimmed = value!.trim();
    if (trimmed.length < 2) return 'Nama lengkap minimal 2 karakter';
    if (trimmed.length > 50) return 'Nama lengkap maksimal 50 karakter';
    return null;
  }

  static String? _validateEmail(String? value) {
    final required = _required(value, 'Email');
    if (required != null) return required;
    if (!RegExp(
      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+\-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+$",
    ).hasMatch(value!.trim())) {
      return 'Format email tidak valid';
    }
    return null;
  }

  static String? _validatePassword(String? value) {
    final required = _required(value, 'Password');
    if (required != null) return required;
    // Disamakan dengan aturan di Ubah Password (lihat
    // update_password_screen.dart) - sebelumnya di sini cuma dicek panjang
    // minimal, jadi password baru saat daftar bisa lebih lemah daripada
    // yang diperbolehkan saat ganti password nanti.
    if (value!.length < 8) return 'Password minimal 8 karakter';
    if (!RegExp(r'[A-Z]').hasMatch(value) ||
        !RegExp(r'[a-z]').hasMatch(value)) {
      return 'Password harus mengandung huruf besar dan kecil';
    }
    if (!RegExp(r'[\d\W]').hasMatch(value)) {
      return 'Password harus mengandung angka atau simbol';
    }
    return null;
  }

  static final _usernameRegex = RegExp(r'^[a-zA-Z0-9._]+$');

  static String? _validateUsername(String? value) {
    final required = _required(value, 'Username');
    if (required != null) return required;
    final trimmed = value!.trim();
    if (trimmed.length < 4) return 'Username minimal 4 karakter';
    if (trimmed.length > 30) return 'Username maksimal 30 karakter';
    if (!_usernameRegex.hasMatch(trimmed)) {
      return 'Username hanya boleh huruf, angka, titik, dan garis bawah';
    }
    return null;
  }
}

class _RegisterField extends StatelessWidget {
  const _RegisterField({
    required this.label,
    required this.controller,
    required this.hint,
    required this.icon,
    required this.validator,
    required this.compact,
    this.keyboardType,
    this.obscureText = false,
    this.suffix,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final String? Function(String?) validator;
  final bool compact;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    const borderColor = Color(0xFFCBD5E1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            color: const Color(0xFF17263F),
            fontSize: compact ? 11.5 : 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: compact ? 3 : 5),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          validator: validator,
          style: const TextStyle(
            color: Color(0xFF12264A),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF95A1B5), fontSize: 13),
            prefixIcon: Icon(icon, color: const Color(0xFF405779), size: 21),
            suffixIcon: suffix,
            filled: true,
            fillColor: Colors.white,
            isDense: true,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 15,
              vertical: compact ? 12 : 15,
            ),
            border: _border(borderColor),
            enabledBorder: _border(borderColor),
            focusedBorder: _border(const Color(0xFF2C8DEB), width: 1.5),
            errorBorder: _border(const Color(0xFFE7515A)),
          ),
        ),
      ],
    );
  }

  static OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

class _VisibilityButton extends StatelessWidget {
  const _VisibilityButton({required this.visible, required this.onPressed});

  final bool visible;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: visible ? 'Sembunyikan password' : 'Lihat password',
      onPressed: onPressed,
      icon: Icon(
        visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: const Color(0xFF526683),
        size: 21,
      ),
    );
  }
}

class _RegisterButton extends StatelessWidget {
  const _RegisterButton({
    required this.loading,
    required this.compact,
    required this.onPressed,
  });

  final bool loading;
  final bool compact;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: compact ? 46 : 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF4E7CFA), Color(0xFF6040C4)],
          ),
          borderRadius: BorderRadius.circular(11),
          boxShadow: const [
            BoxShadow(
              color: Color(0x274F66EB),
              blurRadius: 14,
              offset: Offset(0, 5),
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
              borderRadius: BorderRadius.circular(11),
            ),
          ),
          child: loading
              ? const SizedBox(
                  width: 21,
                  height: 21,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Daftar',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 14),
                    Icon(Icons.arrow_forward_rounded, size: 21),
                  ],
                ),
        ),
      ),
    );
  }
}

class _RegisterDivider extends StatelessWidget {
  const _RegisterDivider();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: Divider(color: Color(0xFFD5DEE9))),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 13),
          child: Text(
            'atau daftar dengan',
            style: TextStyle(
              color: Color(0xFF66758D),
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(child: Divider(color: Color(0xFFD5DEE9))),
      ],
    );
  }
}
