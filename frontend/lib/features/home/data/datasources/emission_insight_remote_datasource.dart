import '../../../../core/network/dio_client.dart';

abstract class EmissionInsightRemoteDataSource {
  Future<dynamic> getInsights();

  Future<dynamic> getAdminInsights();

  Future<dynamic> createInsight({
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  });

  Future<dynamic> updateInsight({
    required int id,
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  });

  Future<void> deleteInsight(int id);
}

class EmissionInsightRemoteDataSourceImpl
    implements EmissionInsightRemoteDataSource {
  final DioClient client;

  EmissionInsightRemoteDataSourceImpl(this.client);

  @override
  Future<dynamic> getInsights() async {
    final response = await client.get(endpoint: '/emission-insight');
    return response['data'];
  }

  @override
  Future<dynamic> getAdminInsights() async {
    final response = await client.get(endpoint: '/admin/emission-insight');
    return response['data'];
  }

  @override
  Future<dynamic> createInsight({
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  }) async {
    final response = await client.post(
      endpoint: '/admin/emission-insight',
      body: {
        'title': title,
        'description': description,
        'sort_order': sortOrder,
        'is_active': isActive,
      },
    );
    return response['data'];
  }

  @override
  Future<dynamic> updateInsight({
    required int id,
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  }) async {
    final response = await client.put(
      endpoint: '/admin/emission-insight/$id',
      body: {
        'title': title,
        'description': description,
        'sort_order': sortOrder,
        'is_active': isActive,
      },
    );
    return response['data'];
  }

  @override
  Future<void> deleteInsight(int id) async {
    await client.delete(endpoint: '/admin/emission-insight/$id');
  }
}
