import 'package:smart_emission_tracker/imports.dart';

abstract class SecurityRemoteDataSource {
  Future<dynamic> getStats();

  Future<dynamic> getSessions({int? page, int? userId});

  Future<dynamic> revokeSession(int loginLogId);

  Future<dynamic> getLoginAttempts({int? page, bool? successful, int? days});

  Future<dynamic> getPolicy();

  Future<dynamic> updatePolicy(Map<String, dynamic> body);

  Future<dynamic> getSecurityActivity({int? page});
}

class SecurityRemoteDataSourceImpl implements SecurityRemoteDataSource {
  final DioClient client;

  SecurityRemoteDataSourceImpl(this.client);

  @override
  Future<dynamic> getStats() async {
    return await client.get(endpoint: '/admin/security/stats');
  }

  @override
  Future<dynamic> getSessions({int? page, int? userId}) async {
    return await client.get(
      endpoint: '/admin/security/sessions',
      queryParameters: {
        if (page != null) 'page': page,
        if (userId != null) 'user_id': userId,
      },
    );
  }

  @override
  Future<dynamic> revokeSession(int loginLogId) async {
    return await client.delete(
      endpoint: '/admin/security/sessions/$loginLogId',
    );
  }

  @override
  Future<dynamic> getLoginAttempts({
    int? page,
    bool? successful,
    int? days,
  }) async {
    return await client.get(
      endpoint: '/admin/security/login-attempts',
      queryParameters: {
        if (page != null) 'page': page,
        if (successful != null) 'successful': successful,
        if (days != null) 'days': days,
      },
    );
  }

  @override
  Future<dynamic> getPolicy() async {
    return await client.get(endpoint: '/admin/security/policy');
  }

  @override
  Future<dynamic> updatePolicy(Map<String, dynamic> body) async {
    return await client.post(endpoint: '/admin/security/policy', body: body);
  }

  @override
  Future<dynamic> getSecurityActivity({int? page}) async {
    return await client.get(
      endpoint: '/admin/security/activity',
      queryParameters: {
        if (page != null) 'page': page,
      },
    );
  }
}
