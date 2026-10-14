import 'package:smart_emission_tracker/imports.dart';

abstract class ActivityLogRemoteDataSource {
  Future<dynamic> getMyActivityLog({
    int? page,
    String? type,
    String? device,
    int? days,
    String? q,
  });

  Future<dynamic> reportActivity({
    required String type,
    required String description,
    String status = 'success',
  });
}

class ActivityLogRemoteDataSourceImpl implements ActivityLogRemoteDataSource {
  final DioClient client;

  ActivityLogRemoteDataSourceImpl(this.client);

  @override
  Future<dynamic> getMyActivityLog({
    int? page,
    String? type,
    String? device,
    int? days,
    String? q,
  }) async {
    final response = await client.get(
      endpoint: '/activity-logs/me',
      queryParameters: {
        if (page != null) 'page': page,
        if (type != null && type != 'all') 'type': type,
        if (device != null && device != 'all') 'device': device,
        if (days != null) 'days': days,
        if (q != null && q.isNotEmpty) 'q': q,
      },
    );
    return response;
  }

  @override
  Future<dynamic> reportActivity({
    required String type,
    required String description,
    String status = 'success',
  }) async {
    final response = await client.post(
      endpoint: '/activity-logs',
      body: {
        'type': type,
        'description': description,
        'status': status,
      },
    );
    return response;
  }
}
