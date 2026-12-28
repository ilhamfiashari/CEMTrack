import '../../../../core/network/dio_client.dart';
import '../models/chem_track_request_model.dart';

abstract class TrackingRemoteDataSource {
  /// Mengembalikan id perjalanan yang baru dibuat, bila server mengirimnya.
  Future<int?> storeTracking(ChemTrackRequestModel request);

  Future<String?> reverseGeocode({required double lat, required double lng});

  /// Menahan idle timeout sesi (2 jam) selama pengukuran emisi berjalan.
  Future<void> sessionHeartbeat();
}

class TrackingRemoteDataSourceImpl implements TrackingRemoteDataSource {
  final DioClient client;

  TrackingRemoteDataSourceImpl(this.client);

  @override
  Future<int?> storeTracking(ChemTrackRequestModel request) async {
    final response = await client.post(
      endpoint: '/chem-track',
      body: request.toJson(),
    );
    // Perjalanannya sudah tersimpan di titik ini: bentuk respons yang tidak
    // terduga tidak boleh membuatnya terbaca sebagai gagal.
    final data = response is Map ? response['data'] : null;
    final id = data is Map ? data['id'] : null;
    return id is num ? id.toInt() : int.tryParse('$id');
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
