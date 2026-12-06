import 'dart:async';
import 'dart:convert';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:smart_emission_tracker/core/auth/google_auth_bootstrap.dart';
import 'package:smart_emission_tracker/core/security/passkey_platform.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../login/google_signin_button_stub.dart'
    if (dart.library.js_interop) '../login/google_signin_button_web.dart';

/// Dialog aktivasi passkey untuk semua peran.
///
/// Akun Google tidak pernah diminta password lokal karena memang tidak
/// memilikinya. Sebagai gantinya, pengguna melakukan re-autentikasi Google.
class PasskeyEnrollmentDialog {
  static Future<void> show(BuildContext context) async {
    if (!PasskeyPlatform.isSupported) {
      CommonUtils.showSnackbar(
        context: context,
        content: AppLocalizations.of(context)!.mfaPasskeyUnsupported,
        bgColor: colorWarning,
      );
      return;
    }

    final isGoogleAccount = await _isGoogleAccount();
    if (!context.mounted) return;
    final passwordController = TextEditingController();
    var isLoading = false;
    String? webIdToken;
    StateSetter? updateDialog;
    final googleReauthSub = isGoogleAccount && kIsWeb
        ? GoogleSignIn.instance.authenticationEvents.listen((event) {
            if (event is GoogleSignInAuthenticationEventSignIn) {
              webIdToken = event.user.authentication.idToken;
              updateDialog?.call(() {});
            }
          })
        : null;
    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            updateDialog = setDialogState;
            final l10n = AppLocalizations.of(dialogContext)!;
            final googleReady = webIdToken?.isNotEmpty == true;
            return AlertDialog(
              title: Text(l10n.mfaPasskeyEnableTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isGoogleAccount
                        ? l10n.mfaPasskeyGoogleIntro
                        : l10n.mfaPasskeyIntro,
                  ),
                  const SizedBox(height: 16),
                  if (isGoogleAccount) ...[
                    Row(
                      children: [
                        const Icon(Icons.verified_user_outlined,
                            color: kPrimaryColor),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(googleReady
                              ? l10n.mfaGoogleConfirmed
                              : l10n.mfaGoogleReauthNeeded),
                        ),
                      ],
                    ),
                    if (kIsWeb && !googleReady) ...[
                      const SizedBox(height: 12),
                      Text(l10n.mfaPickGoogleAccount),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 44,
                        child: Center(child: buildGoogleSignInWebButton()),
                      ),
                    ],
                  ] else
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      enabled: !isLoading,
                      decoration: InputDecoration(
                        labelText: l10n.mfaCurrentPassword,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed:
                      isLoading ? null : () => Navigator.pop(dialogContext),
                  child: Text(l10n.mfaCancel),
                ),
                FilledButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (!isGoogleAccount &&
                              passwordController.text.isEmpty) {
                            CommonUtils.showSnackbar(
                              context: dialogContext,
                              content: l10n.mfaEnterPassword,
                              bgColor: colorDanger,
                            );
                            return;
                          }
                          setDialogState(() => isLoading = true);
                          try {
                            final api = sl<DioClient>();
                            final reauthentication = isGoogleAccount
                                ? await _googleReauthentication(
                                    webIdToken: webIdToken,
                                  )
                                : <String, dynamic>{
                                    'current_password': passwordController.text,
                                  };
                            final optionsResult = await api.post(
                              endpoint: '/passkeys/registration/options',
                              body: reauthentication,
                            );
                            if (optionsResult is! Map ||
                                optionsResult['publicKey'] is! Map) {
                              throw Exception(l10n.mfaPasskeyOptionsInvalid);
                            }
                            final credential = await PasskeyPlatform.create(
                              Map<String, dynamic>.from(
                                optionsResult['publicKey'] as Map,
                              ),
                            );
                            await api.post(
                              endpoint: '/passkeys',
                              body: {
                                'credential': credential,
                                'name': 'Passkey perangkat ini',
                              },
                            );
                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext);
                            }
                            if (context.mounted) {
                              CommonUtils.showSnackbar(
                                context: context,
                                content: l10n.mfaPasskeyRegistered,
                                bgColor: colorSuccess,
                              );
                            }
                          } catch (error) {
                            if (dialogContext.mounted) {
                              CommonUtils.showSnackbar(
                                context: dialogContext,
                                content: error
                                    .toString()
                                    .replaceFirst('Exception: ', ''),
                                bgColor: colorDanger,
                              );
                            }
                          } finally {
                            if (dialogContext.mounted) {
                              setDialogState(() => isLoading = false);
                            }
                          }
                        },
                  child: isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.mfaEnable),
                ),
              ],
            );
          },
        ),
      );
    } finally {
      await googleReauthSub?.cancel();
      passwordController.dispose();
    }
  }

  /// Teks untuk kode non-widget (di luar builder) - mengikuti bahasa aktif.
  static AppLocalizations _l10n() =>
      lookupAppLocalizations(sl<LocaleCubit>().state);

  static Future<bool> _isGoogleAccount() async {
    try {
      final saved = await CommonUtils.readFromSecureStorage(
        key: CommonConstants.userData,
      );
      if (saved.isEmpty) return false;
      return UserModel.fromJson(jsonDecode(saved)).provider == 'google';
    } catch (_) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> _googleReauthentication({
    String? webIdToken,
  }) async {
    if (kIsWeb) {
      if (webIdToken == null || webIdToken.isEmpty) {
        throw StateError(_l10n().mfaGoogleConfirmFirst);
      }
      return {'oauth_id_token': webIdToken};
    }
    await GoogleAuthBootstrap.ensureInitialized();
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw StateError(_l10n().mfaGoogleNoToken);
    }
    return {'oauth_id_token': idToken};
  }
}
