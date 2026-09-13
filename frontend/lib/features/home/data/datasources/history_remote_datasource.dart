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

  Future<dynamic> getTripList({
    required int page,
    required int perPage,
    required String sort,
    String? vehicleId,
    String? startDate,
    String? endDate,
    String? query,
  });

  Future<dynamic> getVehicleEmissionSummary({
    String? vehicleId,
    String? startDate,
    String? endDate,
  });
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

  @override
  Future<dynamic> getTripList({
    required int page,
    required int perPage,
    required String sort,
    String? vehicleId,
    String? startDate,
    String? endDate,
    String? query,
  }) async {
    final queryParameters = <String, dynamic>{
      'page': page,
      'per_page': perPage,
      'sort': sort,
    };
    if (vehicleId != null) queryParameters['vehicle_id'] = vehicleId;
    if (startDate != null) queryParameters['start_date'] = startDate;
    if (endDate != null) queryParameters['end_date'] = endDate;
    if (query != null && query.isNotEmpty) queryParameters['q'] = query;

    final response = await client.get(
      endpoint: '/trips',
      queryParameters: queryParameters,
    );
    return response;
  }

  @override
  Future<dynamic> getVehicleEmissionSummary({
    String? vehicleId,
    String? startDate,
    String? endDate,
  }) async {
    final queryParameters = <String, dynamic>{};
    if (vehicleId != null) queryParameters['vehicle_id'] = vehicleId;
    if (startDate != null) queryParameters['start_date'] = startDate;
    if (endDate != null) queryParameters['end_date'] = endDate;

    final response = await client.get(
      endpoint: '/vehicle-emission-summary',
      queryParameters: queryParameters,
    );
    return response;
  }
}
