import '../../../../core/network/dio_client.dart';

abstract class NotificationRemoteDataSource {
  Future<List<dynamic>> getNotifications();

  Future<int> getUnreadCount();

  Future<void> markAsRead(int id);

  Future<void> markAllAsRead();
}

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  final DioClient client;

  NotificationRemoteDataSourceImpl(this.client);

  @override
  Future<List<dynamic>> getNotifications() async {
    final response = await client.get(endpoint: '/notifications');
    return (response['data'] as List<dynamic>?) ?? [];
  }

  @override
  Future<int> getUnreadCount() async {
    final response = await client.get(endpoint: '/notifications/unread-count');
    return (response['data']?['count'] as num?)?.toInt() ?? 0;
  }

  @override
  Future<void> markAsRead(int id) async {
    await client.post(endpoint: '/notifications/$id/read', body: const {});
  }

  @override
  Future<void> markAllAsRead() async {
    await client.post(
      endpoint: '/notifications/mark-all-read',
      body: const {},
    );
  }
}
