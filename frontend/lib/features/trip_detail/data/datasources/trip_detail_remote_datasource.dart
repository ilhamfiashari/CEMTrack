import '../../../../core/network/dio_client.dart';

class TripDetailRemoteDatasource {
  final DioClient client;

  const TripDetailRemoteDatasource({required this.client});

  Future<dynamic> fetchTripDetail({required int tripId}) async {
    final response = await client.get(endpoint: '/chem-track/$tripId');

    return response;
  }
}
