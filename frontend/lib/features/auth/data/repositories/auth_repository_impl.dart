import 'dart:async';
import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import '../../../../core/auth/auth_session.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/locale/locale_cubit.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/common_utils.dart';
import '../../../../core/constants/common_constants.dart';
import '../../../../core/security/passkey_platform.dart';
import '../../../../injections.dart';
import '../../domain/entities/user_entity.dart';
import '../../presentation/mfa/email_otp_login_dialog.dart';
import '../../presentation/mfa/totp_login_dialog.dart';
import '../../presentation/security/unusual_login_dialog.dart';
import '../../domain/entities/otp_request_result.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/auth_response_model.dart';

/// Teks untuk langkah MFA yang dibuat repository (tanpa BuildContext) -
/// mengikuti bahasa yang sedang dipilih pengguna.
AppLocalizations _mfaL10n() => lookupAppLocalizations(sl<LocaleCubit>().state);

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    String? password,
    required String authType,
    String? idToken,
    String? provider,
    String? providerId,
    String? name,
    String? userName,
  }) async {
    try {
      dynamic response = await remoteDataSource.login(
        email: email,
        password: password,
        authType: authType,
        idToken: idToken,
        provider: provider,
        providerId: providerId,
        name: name,
        userName: userName,
      );

      // Password/Google identity sudah diverifikasi oleh server. Bila akun
      // memilih MFA, token Sanctum baru boleh diterbitkan setelah faktor
      // kedua terpenuhi: kode OTP email, atau assertion WebAuthn (passkey).
      if (response is Map &&
          response['mfa_required'] == true &&
          response['mfa_method'] == 'email_otp') {
        final mfaToken = response['mfa_token'];
        if (mfaToken is! String || mfaToken.isEmpty) {
          return Left(ServerFailure(_mfaL10n().mfaSessionInvalid));
        }
        final verified = await EmailOtpLoginDialog.show(
          mfaToken: mfaToken,
          emailHint: response['email_hint'] as String?,
          resendAfterSeconds: response['resend_after_seconds'] as int? ?? 60,
        );
        if (verified == null) {
          return Left(ServerFailure(_mfaL10n().mfaVerificationCancelled));
        }
        response = verified;
      } else if (response is Map &&
          response['mfa_required'] == true &&
          response['mfa_method'] == 'totp') {
        final mfaToken = response['mfa_token'];
        if (mfaToken is! String || mfaToken.isEmpty) {
          return Left(ServerFailure(_mfaL10n().mfaSessionInvalid));
        }
        final verified = await TotpLoginDialog.show(mfaToken: mfaToken);
        if (verified == null) {
          return Left(ServerFailure(_mfaL10n().mfaVerificationCancelled));
        }
        response = verified;
      } else if (response is Map && response['mfa_required'] == true) {
        if (!PasskeyPlatform.isSupported) {
          return Left(ServerFailure(
            'Akun ini memerlukan passkey. Selesaikan login melalui CEMTrack Web pada browser modern.',
          ));
        }
        final mfaToken = response['mfa_token'];
        if (mfaToken is! String || mfaToken.isEmpty) {
          return Left(ServerFailure('Sesi verifikasi passkey tidak valid.'));
        }
        final optionsResponse = await remoteDataSource.passkeyLoginOptions(
          mfaToken: mfaToken,
        );
        if (optionsResponse is! Map || optionsResponse['publicKey'] is! Map) {
          return Left(ServerFailure('Pilihan verifikasi passkey tidak valid.'));
        }
        final credential = await PasskeyPlatform.get(
          Map<String, dynamic>.from(optionsResponse['publicKey'] as Map),
        );
        response = await remoteDataSource.verifyPasskeyLogin(
          mfaToken: mfaToken,
          credential: credential,
        );
      }

      final authResponseModel = AuthResponseModel.fromJson(
        Map<String, dynamic>.from(response as Map),
      );

      if (!authResponseModel.user.isActive) {
        return Left(
          ServerFailure('Akun Anda tidak aktif. Silakan hubungi admin.'),
        );
      }

      // Lewat AuthSession (bukan tulis storage langsung) supaya status
      // login in-memory yang dibaca penjaga rute ikut diperbarui saat itu
      // juga - lihat _guard di routes.dart.
      await sl<AuthSession>().signIn(
        token: authResponseModel.accessToken,
        role: authResponseModel.user.role ?? '',
      );

      await CommonUtils.writeToSecureStorage(
        key: CommonConstants.userData,
        value: jsonEncode(authResponseModel.user.toJson()),
      );

      // Tidak di-await dengan sengaja: login tidak boleh menunggu/gagal
      // gara-gara pengecekan ini. Dialognya (kalau login ini ditandai tidak
      // lazim) muncul belakangan, di atas layar home yang baru terbuka.
      unawaited(checkUnusualLoginAlert());

      return Right(authResponseModel.user.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> register({
    required String name,
    required String userName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await remoteDataSource.register(
        name: name,
        userName: userName,
        email: email,
        password: password,
      );

      // Backend tidak lagi mengembalikan access_token/user di sini - akun
      // baru harus verifikasi email dulu lewat link yang dikirim sebelum
      // bisa login, jadi tidak ada apa pun yang perlu disimpan ke secure
      // storage di titik ini.
      final message = response is Map<String, dynamic>
          ? response['message'] as String? ?? 'Registrasi berhasil.'
          : 'Registrasi berhasil.';

      return Right(message);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> resendVerificationEmail({
    required String email,
  }) async {
    try {
      final response =
          await remoteDataSource.resendVerificationEmail(email: email);
      final message = response is Map<String, dynamic>
          ? response['message'] as String? ?? 'Link verifikasi telah dikirim.'
          : 'Link verifikasi telah dikirim.';
      return Right(message);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      await remoteDataSource.logout();
      await sl<AuthSession>().signOut();
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> changePassword({
    required String email,
    required String resetToken,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      await remoteDataSource.changePassword(
        email: email,
        resetToken: resetToken,
        password: password,
        confirmPassword: confirmPassword,
      );
      return const Right('Success');
    } catch (e) {
      return Left(ServerFailure(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  @override
  Future<Either<Failure, String>> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      await remoteDataSource.updatePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      return const Right('Success');
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OtpRequestResult>> requestOtp(
      {required String email}) async {
    try {
      final response = await remoteDataSource.requestOtp(email: email);
      final data = response is Map<String, dynamic>
          ? response
          : Map<String, dynamic>.from(response as Map);
      return Right(OtpRequestResult.fromJson(data));
    } catch (e) {
      if (e is ApiException && e.statusCode == 429 && e.data is Map) {
        final data = Map<String, dynamic>.from(e.data as Map);
        final retryAfterSeconds =
            (data['retry_after_seconds'] as num?)?.toInt();
        if (retryAfterSeconds != null) {
          return Left(OtpRequestLimitFailure(
            message: e.message,
            retryAfterSeconds: retryAfterSeconds,
          ));
        }
      }
      final message = e.toString().replaceFirst('Exception: ', '');
      return Left(ServerFailure(message));
    }
  }

  @override
  Future<Either<Failure, String>> submitOtp(
      {required String email, required String otp}) async {
    try {
      final response = await remoteDataSource.submitOtp(email: email, otp: otp);
      // Bukti bahwa perangkat inilah yang memasukkan kodenya. Server
      // memintanya kembali saat password baru disimpan.
      final token = response is Map ? response['reset_token'] : null;
      if (token is! String || token.isEmpty) {
        return Left(
          ServerFailure('Verifikasi belum lengkap. Minta kode baru lalu coba lagi.'),
        );
      }
      return Right(token);
    } catch (e) {
      return Left(ServerFailure(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}
