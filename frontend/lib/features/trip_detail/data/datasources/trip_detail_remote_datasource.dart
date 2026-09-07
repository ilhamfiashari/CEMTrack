import '../../../../core/network/dio_client.dart';

class TripDetailRemoteDatasource {
  final DioClient client;

  const TripDetailRemoteDatasource({required this.client});

  /// [asAdmin] mengalihkan ke endpoint admin (`/admin/chem-track/{id}`) -
  /// dipakai saat dialog ini dibuka dari Manajemen User/Kendaraan untuk
  /// melihat perjalanan milik user LAIN, yang tidak akan ketemu lewat
  /// endpoint self-service biasa (itu discope ke chemTrackings milik akun
  /// yang sedang login sendiri).
  Future<dynamic> fetchTripDetail({
    required int tripId,
    bool asAdmin = false,
  }) async {
    final endpoint =
        asAdmin ? '/admin/chem-track/$tripId' : '/chem-track/$tripId';
    final response = await client.get(endpoint: endpoint);

    return response;
  }
}
