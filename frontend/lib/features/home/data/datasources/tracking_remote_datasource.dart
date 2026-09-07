import '../../../../core/network/dio_client.dart';
import '../models/chem_track_request_model.dart';

abstract class TrackingRemoteDataSource {
  Future<void> storeTracking(ChemTrackRequestModel request);

  Future<String?> reverseGeocode({required double lat, required double lng});

  /// Menahan idle timeout sesi (2 jam) selama pengukuran emisi berjalan.
  Future<void> sessionHeartbeat();
}

class TrackingRemoteDataSourceImpl implements TrackingRemoteDataSource {
  final DioClient client;

  TrackingRemoteDataSourceImpl(this.client);

  @override
  Future<void> storeTracking(ChemTrackRequestModel request) async {
    await client.post(
      endpoint: '/chem-track',
      body: request.toJson(),
    );
  }

  @override
  Future<String?> reverseGeocode({
    required double lat,
    required double lng,
  }) async {
    final response = await client.get(
      endpoint: '/geocode/reverse',
      queryParameters: {'lat': lat, 'lng': lng},
    );
    return response['location_name'] as String?;
  }

  @override
  Future<void> sessionHeartbeat() async {
    await client.post(endpoint: '/session/heartbeat', body: const {});
  }
}
