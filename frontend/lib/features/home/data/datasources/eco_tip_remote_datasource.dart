import '../../../../core/network/dio_client.dart';

abstract class EcoTipRemoteDataSource {
  Future<dynamic> getTips();

  Future<dynamic> getAdminTips();

  Future<dynamic> createTip({
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  });

  Future<dynamic> updateTip({
    required int id,
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  });

  Future<void> deleteTip(int id);
}

class EcoTipRemoteDataSourceImpl implements EcoTipRemoteDataSource {
  final DioClient client;

  EcoTipRemoteDataSourceImpl(this.client);

  @override
  Future<dynamic> getTips() async {
    final response = await client.get(endpoint: '/eco-tips');
    return response['data'];
  }

  @override
  Future<dynamic> getAdminTips() async {
    final response = await client.get(endpoint: '/admin/eco-tips');
    return response['data'];
  }

  @override
  Future<dynamic> createTip({
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  }) async {
    final response = await client.post(
      endpoint: '/admin/eco-tips',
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
  Future<dynamic> updateTip({
    required int id,
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  }) async {
    final response = await client.put(
      endpoint: '/admin/eco-tips/$id',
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
  Future<void> deleteTip(int id) async {
    await client.delete(endpoint: '/admin/eco-tips/$id');
  }
}
