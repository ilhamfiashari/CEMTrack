import '../../../../core/network/dio_client.dart';

abstract class PrivacyPolicyRemoteDataSource {
  Future<dynamic> getPolicy();

  Future<dynamic> updatePolicy({required String content});
}

class PrivacyPolicyRemoteDataSourceImpl
    implements PrivacyPolicyRemoteDataSource {
  final DioClient client;

  PrivacyPolicyRemoteDataSourceImpl(this.client);

  @override
  Future<dynamic> getPolicy() async {
    final response = await client.get(endpoint: '/privacy-policy');
    return response['data'];
  }

  @override
  Future<dynamic> updatePolicy({required String content}) async {
    final response = await client.post(
      endpoint: '/admin/privacy-policy',
      body: {'content': content},
    );
    return response['data'];
  }
}
