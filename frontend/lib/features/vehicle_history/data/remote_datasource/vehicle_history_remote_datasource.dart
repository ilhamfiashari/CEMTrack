import 'package:smart_emission_tracker/imports.dart';

class VehicleHistoryRemoteDatasource {
  final DioClient client;

  const VehicleHistoryRemoteDatasource({required this.client});

  Future<dynamic> fetchVehicleHistory({
    required String vehicleId,
    required String period,
    String? startDate,
    String? endDate,
  }) async {
    final response = client.post(endpoint: '/vehicle-history-summary', body: {
      'vehicle_id': vehicleId,
      'period': period,
      'start_date': startDate,
      'end_date': endDate
    });

    return response;
  }

  Future<dynamic> fetchVehicleHistoryDetail({
    required String vehicleId,
    required int page,
    int perPage = 10,
    String? search,
    String? startDate,
    String? endDate,
  }) async {
    final response = client.get(
      endpoint: '/vehicle-history-detail',
      queryParameters: {
        'vehicle_id': vehicleId,
        'page': page,
        'per_page': perPage,
        if (search != null && search.isNotEmpty) 'search': search,
        if (startDate != null) 'start_date': startDate,
        if (endDate != null) 'end_date': endDate,
      },
    );

    return response;
  }
}
