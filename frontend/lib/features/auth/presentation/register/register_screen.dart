import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../../../core/auth/google_auth_bootstrap.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_form.dart';
import '../widgets/auth_shell.dart';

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

  StreamSubscription<GoogleSignInAuthenticationEvent>? _googleAuthSub;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      unawaited(
        GoogleAuthBootstrap.ensureInitialized()
            .then((_) {
              if (!mounted) return;
              _googleAuthSub = GoogleSignIn.instance.authenticationEvents
                  .listen((event) {
                    if (event is GoogleSignInAuthenticationEventSignIn) {
                      _completeGoogleSignIn(event.user);
                    }
                  }, onError: (Object error) => _showGoogleError(error));
            })
            .catchError((Object _) {}),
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
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      // The landscape and the card belong to the stage around the page.
      backgroundColor: Colors.transparent,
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
          return AuthShell(
            title: l10n.registerTitleHeroLine1 + l10n.registerTitleHeroLine2,
            lead: l10n.registerDesktopSubtitle,
            child: _buildForm(state),
          );
        },
      ),
    );
  }

  Widget _buildForm(AuthState state) {
    final l10n = AppLocalizations.of(context)!;
    final gap = authFieldGap(context, long: true);

    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AuthHeading(
              title: l10n.registerCardTitle,
              subtitle: l10n.registerCardSubtitle,
              brief: true,
            ),
            SizedBox(height: gap + 6),
            AuthField(
              label: l10n.registerNameLabel,
              controller: _nameCtr,
              hint: l10n.registerNameHint,
              autofillHints: const [AutofillHints.name],
              validator: (value) => _validateName(value, l10n),
            ),
            SizedBox(height: gap),
            AuthField(
              label: l10n.authEmailLabel,
              controller: _emailCtr,
              hint: l10n.authEmailHint,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              validator: (value) => validateAuthEmail(value, l10n),
            ),
            SizedBox(height: gap),
            AuthField(
              label: l10n.registerUsernameLabel,
              controller: _usernameCtr,
              hint: l10n.registerUsernameHint,
              autofillHints: const [AutofillHints.newUsername],
              validator: (value) => _validateUsername(value, l10n),
            ),
            SizedBox(height: gap),
            AuthField(
              label: l10n.registerPasswordLabel,
              controller: _passwordCtr,
              hint: l10n.loginPasswordHint,
              password: true,
              autofillHints: const [AutofillHints.newPassword],
              validator: (value) => _validatePassword(value, l10n),
            ),
            SizedBox(height: gap),
            AuthField(
              label: l10n.registerConfirmPasswordLabel,
              controller: _confirmPasswordCtr,
              hint: l10n.registerConfirmPasswordHint,
              password: true,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              onSubmitted: state.isLoading ? null : _submit,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n.registerConfirmPasswordRequired;
                }
                if (value != _passwordCtr.text) {
                  return l10n.registerConfirmPasswordMismatch;
                }
                return null;
              },
            ),
            SizedBox(height: gap + 6),
            AuthPrimaryButton(
              label: l10n.registerSubmitButton,
              loading: state.isLoading,
              onPressed: _submit,
            ),
            SizedBox(height: gap),
            AuthDivider(label: l10n.registerOrSignUpWith),
            SizedBox(height: gap),
            AuthGoogleButton(
              signUp: true,
              label: l10n.registerWithGoogle,
              onPressed: state.isLoading ? null : _handleGoogleSignIn,
            ),
            SizedBox(height: gap),
            Center(
              child: AuthLink(
                question: l10n.registerAlreadyHaveAccount,
                label: l10n.authSignInLabel,
                onTap: () => context.go(Routes.login),
              ),
            ),
          ],
        ),
      ),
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
      await GoogleAuthBootstrap.ensureInitialized();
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
      final result = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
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
      content: AppLocalizations.of(
        context,
      )!.authGoogleSignInFailed(error.toString()),
      bgColor: Colors.red,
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
