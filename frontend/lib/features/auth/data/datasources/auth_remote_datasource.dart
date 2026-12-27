import '../../../../core/network/dio_client.dart';

abstract class AuthRemoteDataSource {
  Future<dynamic> login({
    required String email,
    String? password,
    required String authType,
    String? idToken,
    String? provider,
    String? providerId,
    String? name,
    String? userName,
  });

  Future<dynamic> register({
    required String name,
    required String userName,
    required String email,
    required String password,
  });

  Future requestOtp({required String email});

  Future<dynamic> resendVerificationEmail({required String email});

  Future submitOtp({required String email, required String otp});

  Future changePassword({
    required String email,
    required String resetToken,
    required String password,
    required String confirmPassword,
  });

  Future<void> logout();

  Future<dynamic> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  });

  Future<dynamic> passkeyLoginOptions({required String mfaToken});

  Future<dynamic> verifyPasskeyLogin({
    required String mfaToken,
    required Map<String, dynamic> credential,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final DioClient client;

  AuthRemoteDataSourceImpl(this.client);

  @override
  Future<dynamic> login({
    required String email,
    String? password,
    required String authType,
    String? idToken,
    String? provider,
    String? providerId,
    String? name,
    String? userName,
  }) async {
    final response = await client.post(
      endpoint: '/login',
      body: {
        'email': email,
        'password': password,
        'auth_type': authType,
        'id_token': idToken,
        'provider': provider,
        'provider_id': providerId,
        'name': name,
        'user_name': userName,
      },
    );
    return response;
  }

  @override
  Future<dynamic> register({
    required String name,
    required String userName,
    required String email,
    required String password,
  }) async {
    final response = await client.post(
      endpoint: '/register',
      body: {
        'name': name,
        'user_name': userName,
        'email': email,
        'password': password,
        'password_confirmation': password,
      },
    );
    return response;
  }

  @override
  Future<void> logout() async {
    await client.post(endpoint: '/logout', body: {});
  }

  @override
  Future<dynamic> resendVerificationEmail({required String email}) async {
    final response = await client.post(
      endpoint: '/resend-verification',
      body: {'email': email},
    );

    return response;
  }

  @override
  Future<dynamic> changePassword({
    required String email,
    required String resetToken,
    required String password,
    required String confirmPassword,
  }) async {
    final response = await client.post(
      endpoint: '/reset-password-otp',
      body: {
        'email': email,
        'reset_token': resetToken,
        'password': password,
        'confirmPassword': confirmPassword,
      },
    );

    return response;
  }

  @override
  Future<dynamic> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final response = await client.post(
      endpoint: '/update-password',
      body: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': confirmPassword,
      },
    );

    return response;
  }

  @override
  Future<dynamic> passkeyLoginOptions({required String mfaToken}) {
    return client.post(
      endpoint: '/passkeys/login/options',
      body: {'mfa_token': mfaToken},
    );
  }

  @override
  Future<dynamic> verifyPasskeyLogin({
    required String mfaToken,
    required Map<String, dynamic> credential,
  }) {
    return client.post(
      endpoint: '/passkeys/login/verify',
      body: {'mfa_token': mfaToken, 'credential': credential},
    );
  }

  @override
  Future<dynamic> requestOtp({required String email}) async {
    final response = await client.post(
      endpoint: '/forgot-password',
      body: {'email': email},
    );

    return response;
  }

  @override
  Future<dynamic> submitOtp(
      {required String email, required String otp}) async {
    final response = await client.post(
      endpoint: '/verify-otp',
      body: {
        'email': email,
        'otp': otp,
      },
    );

    return response;
  }
}
