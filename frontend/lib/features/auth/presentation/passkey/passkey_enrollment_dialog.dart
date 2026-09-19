import 'dart:convert';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:smart_emission_tracker/core/security/passkey_platform.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Dialog aktivasi passkey untuk semua peran.
///
/// Akun Google tidak pernah diminta password lokal karena memang tidak
/// memilikinya. Sebagai gantinya, pengguna melakukan re-autentikasi Google.
class PasskeyEnrollmentDialog {
  static Future<void> show(BuildContext context) async {
    if (!PasskeyPlatform.isSupported) {
      CommonUtils.showSnackbar(
        context: context,
        content: 'Passkey tersedia di CEMTrack Web pada browser modern.',
        bgColor: colorWarning,
      );
      return;
    }

    final isGoogleAccount = await _isGoogleAccount();
    if (!context.mounted) return;
    final passwordController = TextEditingController();
    var isLoading = false;
    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            title: const Text('Aktifkan Passkey'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isGoogleAccount
                      ? 'Konfirmasi akun Google yang sama, lalu gunakan Face ID, Touch ID, sidik jari, atau PIN perangkat. Data biometrik tidak pernah dikirim ke CEMTrack.'
                      : 'Gunakan Face ID, Touch ID, sidik jari, atau PIN perangkat. Data biometrik tidak pernah dikirim ke CEMTrack.',
                ),
                const SizedBox(height: 16),
                if (isGoogleAccount)
                  const Row(
                    children: [
                      Icon(Icons.verified_user_outlined, color: kPrimaryColor),
                      SizedBox(width: 10),
                      Expanded(
                          child: Text('Re-autentikasi Google diperlukan.')),
                    ],
                  )
                else
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    enabled: !isLoading,
                    decoration: const InputDecoration(
                      labelText: 'Password saat ini',
                      border: OutlineInputBorder(),
                    ),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed:
                    isLoading ? null : () => Navigator.pop(dialogContext),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        if (!isGoogleAccount &&
                            passwordController.text.isEmpty) {
                          CommonUtils.showSnackbar(
                            context: dialogContext,
                            content: 'Masukkan password saat ini.',
                            bgColor: colorDanger,
                          );
                          return;
                        }
                        setDialogState(() => isLoading = true);
                        try {
                          final api = sl<DioClient>();
                          final reauthentication = isGoogleAccount
                              ? await _googleReauthentication()
                              : <String, dynamic>{
                                  'current_password': passwordController.text,
                                };
                          final optionsResult = await api.post(
                            endpoint: '/passkeys/registration/options',
                            body: reauthentication,
                          );
                          if (optionsResult is! Map ||
                              optionsResult['publicKey'] is! Map) {
                            throw Exception('Pilihan passkey tidak valid.');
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
                              content:
                                  'Passkey aktif. Login berikutnya memerlukan verifikasi perangkat.',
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
                    : const Text('Aktifkan'),
              ),
            ],
          ),
        ),
      );
    } finally {
      passwordController.dispose();
    }
  }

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

  static Future<Map<String, dynamic>> _googleReauthentication() async {
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw StateError('Google tidak mengembalikan token verifikasi.');
    }
    return {'oauth_id_token': idToken};
  }
}
