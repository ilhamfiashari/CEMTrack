import '../../../../core/network/dio_client.dart';

abstract class HistoryRemoteDataSource {
  Future<dynamic> getHistory({
    required String period,
    String? date,
  });

  Future<dynamic> fetchRecap({
    required String period,
    required String vehicleId,
    String? startDate,
    String? endDate,
  });

  Future<dynamic> deleteVehicle({required int vehicleId});
}

class HistoryRemoteDataSourceImpl implements HistoryRemoteDataSource {
  final DioClient client;

  HistoryRemoteDataSourceImpl(this.client);

  @override
  Future<dynamic> getHistory({
    required String period,
    String? date,
  }) async {
    final queryParameters = {
      'period': period,
    };
    if (date != null) {
      queryParameters['date'] = date;
    }

    final response = await client.get(
      endpoint: '/history',
      queryParameters: queryParameters,
    );
    return response;
  }

  @override
  Future<dynamic> fetchRecap({
    required String period,
    required String vehicleId,
    String? startDate,
    String? endDate,
  }) async {
    var endpoint = '/daily-recap?period=$period&&vehicleId=$vehicleId';
    if (startDate != null && endDate != null) {
      endpoint += '&start_date=$startDate&end_date=$endDate';
    }

    final response = await client.get(endpoint: endpoint);
    return response;
  }

  @override
  Future<dynamic> deleteVehicle({required int vehicleId}) async {
    final response = await client.delete(endpoint: '/vehicles/$vehicleId');
    return response;
  }
}
