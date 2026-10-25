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
import '../widgets/auth_language_button.dart';
import '../widgets/cemtrack_brand.dart';
import '../widgets/sky_ambience.dart';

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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF081426) : const Color(0xFFF7FBFF),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final compact = constraints.maxHeight < 960;

    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            isDark
                ? 'assets/images/login_eco_city_dark.webp'
                : 'assets/images/login_eco_city.webp',
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
          ),
        ),
        Positioned.fill(child: SkyAmbience(isDark: isDark)),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 430,
          child: Image.asset(
            isDark
                ? 'assets/images/login_eco_city_dark.webp'
                : 'assets/images/login_eco_city.webp',
            fit: BoxFit.cover,
            alignment: const Alignment(.7, -.25),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 430,
          child: SkyAmbience(isDark: isDark),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 440,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? const [
                        Color(0xF2081426),
                        Color(0xC7081426),
                        Color(0x4D081426),
                      ]
                    : const [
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
                    const Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: CemTrackBrand(compact: true)),
                        SizedBox(width: 12),
                        AuthDisplayControls(compact: true),
                      ],
                    ),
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
        content: AppLocalizations.of(context)!.authFillAllFieldsRequired,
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
        throw StateError(AppLocalizations.of(context)!.authGoogleTokenInvalid);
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
      content: AppLocalizations.of(context)!
          .authGoogleSignInFailed(error.toString()),
      bgColor: Colors.red,
    );
  }
}

class _RegisterDesktopOverlay extends StatelessWidget {
  const _RegisterDesktopOverlay();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: isDark
              ? const [
                  Color(0xFF081426),
                  Color(0xF7081426),
                  Color(0xD10B1B31),
                  Color(0x3D081426),
                ]
              : const [
                  Color(0xFFFBFDFE),
                  Color(0xF8FBFDFE),
                  Color(0xCFF4FAFF),
                  Color(0x39FFFFFF),
                ],
          stops: const [0, .38, .58, .82],
        ),
      ),
    );
  }
}

class _RegisterHeader extends StatelessWidget {
  const _RegisterHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Expanded(child: CemTrackBrand(compact: true)),
        const SizedBox(width: 16),
        AuthTagline(label: l10n.registerHeaderTagline),
        const SizedBox(width: 12),
        const AuthDisplayControls(),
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
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleSize = mobile ? 30.0 : (compact ? 36.0 : 43.0);
    if (mobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _TogetherBadge(),
          const SizedBox(height: 14),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: l10n.registerTitleHeroLine1),
                TextSpan(
                  text: l10n.registerTitleHeroLine2,
                  style: const TextStyle(color: Color(0xFF138F48)),
                ),
              ],
            ),
            style: TextStyle(
              color: isDark ? const Color(0xFFF4F7FF) : const Color(0xFF081C43),
              fontSize: titleSize,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -.6,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.registerMobileSubtitle,
            style: TextStyle(
              color: isDark ? const Color(0xFFC0CEE3) : const Color(0xFF506281),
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
          TextSpan(
            children: [
              TextSpan(text: l10n.registerTitleHeroLine1),
              TextSpan(
                text: l10n.registerTitleHeroLine2,
                style: const TextStyle(color: Color(0xFF138F48)),
              ),
            ],
          ),
          style: TextStyle(
            color: isDark ? const Color(0xFFF4F7FF) : const Color(0xFF081C43),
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
            l10n.registerDesktopSubtitle,
            style: TextStyle(
              color: isDark ? const Color(0xFFC0CEE3) : const Color(0xFF526482),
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
          title: l10n.registerFeatureEmisiTitle,
          subtitle: l10n.registerFeatureEmisiSubtitle,
          compact: compact,
        ),
        SizedBox(height: compact ? 12 : 22),
        _StoryFeature(
          icon: Icons.location_on_rounded,
          color: const Color(0xFF2E7CF3),
          background: const Color(0xFFE6F2FF),
          title: l10n.authFeatureTrackTripsTitle,
          subtitle: l10n.registerFeatureTrackSubtitle,
          compact: compact,
        ),
        SizedBox(height: compact ? 12 : 22),
        _StoryFeature(
          icon: Icons.bar_chart_rounded,
          color: const Color(0xFF2DA64E),
          background: const Color(0xFFE5F7E9),
          title: l10n.authFeatureViewStatsTitle,
          subtitle: l10n.registerFeatureStatsSubtitle,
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
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF143B36) : const Color(0xFFE5F8EC),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.eco_rounded, color: Color(0xFF26A659), size: 19),
          const SizedBox(width: 8),
          Text(
            l10n.registerTogetherBadge,
            style: TextStyle(
              color: isDark ? const Color(0xFF68DEA1) : const Color(0xFF319B55),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          width: compact ? 54 : 64,
          height: compact ? 54 : 64,
          decoration: BoxDecoration(
            color: isDark ? color.withAlpha(38) : background,
            shape: BoxShape.circle,
          ),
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
                  color: isDark
                      ? const Color(0xFFF0F4FC)
                      : const Color(0xFF0A2148),
                  fontSize: compact ? 14 : 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  color: isDark
                      ? const Color(0xFFAFC0DB)
                      : const Color(0xFF566987),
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
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fieldGap = compact ? 7.0 : 11.0;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: mobile ? 22 : (compact ? 32 : 42),
        vertical: mobile ? 30 : (compact ? 18 : 26),
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xF216263F) : const Color(0xFAFFFFFF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF354965) : const Color(0xFFDDE7F0),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? const Color(0x66000000) : const Color(0x1A294F75),
            blurRadius: 35,
            offset: const Offset(0, 12),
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
              l10n.registerCardTitle,
              style: TextStyle(
                color:
                    isDark ? const Color(0xFFF4F7FF) : const Color(0xFF091A3A),
                fontSize: mobile ? 29 : (compact ? 27 : 31),
                fontWeight: FontWeight.w800,
                letterSpacing: -.5,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              l10n.registerCardSubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color:
                    isDark ? const Color(0xFFB8C7DE) : const Color(0xFF64728A),
                fontSize: compact ? 11.5 : 13,
                height: 1.35,
              ),
            ),
            SizedBox(height: compact ? 12 : 20),
            _RegisterField(
              label: l10n.registerNameLabel,
              controller: nameController,
              hint: l10n.registerNameHint,
              icon: Icons.person_outline_rounded,
              keyboardType: TextInputType.name,
              compact: compact,
              validator: (value) => _validateName(value, l10n),
            ),
            SizedBox(height: fieldGap),
            _RegisterField(
              label: l10n.authEmailLabel,
              controller: emailController,
              hint: l10n.authEmailHint,
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              compact: compact,
              validator: (value) => _validateEmail(value, l10n),
            ),
            SizedBox(height: fieldGap),
            _RegisterField(
              label: l10n.registerUsernameLabel,
              controller: usernameController,
              hint: l10n.registerUsernameHint,
              icon: Icons.alternate_email_rounded,
              compact: compact,
              validator: (value) => _validateUsername(value, l10n),
            ),
            SizedBox(height: fieldGap),
            _RegisterField(
              label: l10n.registerPasswordLabel,
              controller: passwordController,
              hint: l10n.loginPasswordHint,
              icon: Icons.lock_outline_rounded,
              compact: compact,
              obscureText: !showPassword,
              suffix: _VisibilityButton(
                visible: showPassword,
                onPressed: onTogglePassword,
              ),
              validator: (value) => _validatePassword(value, l10n),
            ),
            SizedBox(height: fieldGap),
            _RegisterField(
              label: l10n.registerConfirmPasswordLabel,
              controller: confirmPasswordController,
              hint: l10n.registerConfirmPasswordHint,
              icon: Icons.lock_outline_rounded,
              compact: compact,
              obscureText: !showConfirmPassword,
              suffix: _VisibilityButton(
                visible: showConfirmPassword,
                onPressed: onToggleConfirmPassword,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.registerConfirmPasswordRequired;
                }
                if (value != passwordController.text) {
                  return l10n.registerConfirmPasswordMismatch;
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
            _RegisterDivider(text: l10n.registerOrSignUpWith),
            SizedBox(height: compact ? 9 : 13),
            if (kIsWeb)
              SizedBox(
                height: 44,
                child: Center(
                  child: buildGoogleWebButton(
                    signUp: true,
                    label: l10n.registerWithGoogle,
                  ),
                ),
              )
            else
              SizedBox(
                width: double.infinity,
                height: compact ? 44 : 50,
                child: OutlinedButton(
                  onPressed: state.isLoading ? null : onGoogle,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark
                        ? const Color(0xFFE5ECF8)
                        : const Color(0xFF203451),
                    side: BorderSide(
                      color: isDark
                          ? const Color(0xFF4B5E7A)
                          : const Color(0xFFD0D9E5),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('assets/images/google.webp', height: 21),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          l10n.registerWithGoogle,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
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
                Text(
                  l10n.registerAlreadyHaveAccount,
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFB8C7DE)
                        : const Color(0xFF6B7890),
                    fontSize: 13,
                  ),
                ),
                InkWell(
                  onTap: onLogin,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      l10n.authSignInLabel,
                      style: const TextStyle(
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

  static String? _validateName(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return l10n.registerNameRequired;
    }
    final trimmed = value.trim();
    if (trimmed.length < 2) return l10n.registerNameTooShort;
    if (trimmed.length > 50) return l10n.registerNameTooLong;
    return null;
  }

  static String? _validateEmail(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return l10n.authEmailRequired;
    }
    if (!RegExp(
      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+\-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+$",
    ).hasMatch(value.trim())) {
      return l10n.authEmailInvalidFormat;
    }
    return null;
  }

  static String? _validatePassword(String? value, AppLocalizations l10n) {
    if (value == null || value.isEmpty) {
      return l10n.authPasswordRequired;
    }
    // Disamakan dengan aturan di Ubah Password (lihat
    // update_password_screen.dart) - sebelumnya di sini cuma dicek panjang
    // minimal, jadi password baru saat daftar bisa lebih lemah daripada
    // yang diperbolehkan saat ganti password nanti.
    if (value.length < 8) return l10n.authPasswordMinLength;
    if (!RegExp(r'[A-Z]').hasMatch(value) ||
        !RegExp(r'[a-z]').hasMatch(value)) {
      return l10n.registerPasswordCaseError;
    }
    if (!RegExp(r'[\d\W]').hasMatch(value)) {
      return l10n.registerPasswordSymbolError;
    }
    return null;
  }

  static final _usernameRegex = RegExp(r'^[a-zA-Z0-9._]+$');

  static String? _validateUsername(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return l10n.registerUsernameRequired;
    }
    final trimmed = value.trim();
    if (trimmed.length < 4) return l10n.registerUsernameTooShort;
    if (trimmed.length > 30) return l10n.registerUsernameTooLong;
    if (!_usernameRegex.hasMatch(trimmed)) {
      return l10n.registerUsernameInvalidChars;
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor =
        isDark ? const Color(0xFF4B5E7A) : const Color(0xFFCBD5E1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isDark ? const Color(0xFFE6ECF8) : const Color(0xFF17263F),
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
          style: TextStyle(
            color: isDark ? const Color(0xFFF1F5FC) : const Color(0xFF12264A),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: isDark ? const Color(0xFF8FA2BF) : const Color(0xFF95A1B5),
              fontSize: 13,
            ),
            prefixIcon: Icon(
              icon,
              color: isDark ? const Color(0xFFAFC0DB) : const Color(0xFF405779),
              size: 21,
            ),
            suffixIcon: suffix,
            filled: true,
            fillColor: isDark ? const Color(0xFF0E1C31) : Colors.white,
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
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return IconButton(
      tooltip: visible ? l10n.authHidePassword : l10n.authShowPassword,
      onPressed: onPressed,
      icon: Icon(
        visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: isDark ? const Color(0xFFAFC0DB) : const Color(0xFF526683),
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
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.registerSubmitButton,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Icon(Icons.arrow_forward_rounded, size: 21),
                  ],
                ),
        ),
      ),
    );
  }
}

class _RegisterDivider extends StatelessWidget {
  const _RegisterDivider({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: Divider(
            color: isDark ? const Color(0xFF40516D) : const Color(0xFFD5DEE9),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13),
          child: Text(
            text,
            style: TextStyle(
              color: isDark ? const Color(0xFFAFC0DB) : const Color(0xFF66758D),
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Divider(
            color: isDark ? const Color(0xFF40516D) : const Color(0xFFD5DEE9),
          ),
        ),
      ],
    );
  }
}
