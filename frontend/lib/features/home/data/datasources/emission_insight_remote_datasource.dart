import '../../../../core/network/dio_client.dart';

abstract class EmissionInsightRemoteDataSource {
  Future<dynamic> getInsight();

  Future<dynamic> updateInsight({
    required String title,
    required String description,
  });
}

class EmissionInsightRemoteDataSourceImpl
    implements EmissionInsightRemoteDataSource {
  final DioClient client;

  EmissionInsightRemoteDataSourceImpl(this.client);

  @override
  Future<dynamic> getInsight() async {
    final response = await client.get(endpoint: '/emission-insight');
    return response['data'];
  }

  @override
  Future<dynamic> updateInsight({
    required String title,
    required String description,
  }) async {
    final response = await client.post(
      endpoint: '/admin/emission-insight',
      body: {'title': title, 'description': description},
    );
    return response['data'];
  }
}
