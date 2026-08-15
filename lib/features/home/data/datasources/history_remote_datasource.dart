import '../../../../core/network/dio_client.dart';

abstract class HistoryRemoteDataSource {
  Future<dynamic> getHistory({
    required String period,
    String? date,
  });

  Future<dynamic> fetchRecap(
      {required String period, required String vehicleId});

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
  Future<dynamic> fetchRecap(
      {required String period, required String vehicleId}) async {
    final response = await client.get(
        endpoint: '/daily-recap?'
            'period=$period&&vehicleId=$vehicleId');
    return response;
  }

  @override
  Future<dynamic> deleteVehicle({required int vehicleId}) async {
    final response = await client.delete(endpoint: '/vehicles/$vehicleId');
    return response;
  }
}
