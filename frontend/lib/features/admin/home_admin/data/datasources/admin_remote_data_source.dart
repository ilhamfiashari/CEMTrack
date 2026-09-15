import 'package:smart_emission_tracker/imports.dart';

abstract class AdminRemoteDataSource {
  Future<dynamic> getDashboardData({
    String? period,
    int? vehicleId,
  });

  Future<dynamic> getUsers({
    String? period,
    int? vehicleId,
    int? page,
    int? perPage,
  });

  Future<dynamic> searchUsers({
    required String query,
    String? period,
    int? vehicleId,
    CancelToken? cancelToken,
  });

  Future<dynamic> updateStatus({
    required int id,
    required bool isActive,
  });

  Future<dynamic> updateUserRole({
    required int id,
    required String role,
  });

  Future<dynamic> deleteUser({required int id});

  Future<dynamic> getUserLoginLogs({required int id, int? page});

  Future<dynamic> getUserTrips({required int id});

  Future<dynamic> getVehicles({
    String? name,
    String? status,
    CancelToken? cancelToken,
  });

  Future<dynamic> getVehicleTrips({required int id});

  Future<dynamic> updateStatusVehicle({
    required int id,
    required bool isActive,
  });

  Future<dynamic> deleteVehicle({required int id});

  Future<dynamic> getAiReport({required String modelType, String? period});
}

class AdminRemoteDataSourceImpl implements AdminRemoteDataSource {
  final DioClient _dioClient;

  AdminRemoteDataSourceImpl(this._dioClient);

  @override
  Future<dynamic> getDashboardData({
    String? period,
    int? vehicleId,
  }) async {
    final response = await _dioClient.get(
      endpoint: '/admin/dashboard',
      queryParameters: {
        if (period != null) 'period': period,
        if (vehicleId != null) 'vehicle_id': vehicleId,
      },
    );
    return response;
  }

  @override
  Future<dynamic> getUsers({
    String? period,
    int? vehicleId,
    int? page,
    int? perPage,
  }) async {
    final response = await _dioClient.get(
      endpoint: '/admin/users',
      queryParameters: {
        if (period != null) 'period': period,
        if (vehicleId != null) 'vehicle_id': vehicleId,
        if (page != null) 'page': page,
        if (perPage != null) 'per_page': perPage,
      },
    );
    return response;
  }

  @override
  Future<dynamic> searchUsers({
    required String query,
    String? period,
    int? vehicleId,
    CancelToken? cancelToken,
  }) async {
    final response = await _dioClient.get(
      endpoint: '/admin/users/search',
      queryParameters: {
        'q': query,
        if (period != null) 'period': period,
        if (vehicleId != null) 'vehicle_id': vehicleId,
      },
      cancelToken: cancelToken,
    );
    return response;
  }

  @override
  Future<dynamic> updateStatus(
      {required int id, required bool isActive}) async {
    final response = await _dioClient.patch(
      endpoint: '/admin/users/$id/status',
      body: {
        'is_active': isActive,
      },
    );
    return response;
  }

  @override
  Future<dynamic> updateUserRole(
      {required int id, required String role}) async {
    final response = await _dioClient.patch(
      endpoint: '/admin/users/$id/role',
      body: {
        'role': role,
      },
    );
    return response;
  }

  @override
  Future<dynamic> deleteUser({required int id}) async {
    final response = await _dioClient.delete(
      endpoint: '/admin/users',
      body: {
        'id': id,
      },
    );
    return response;
  }

  @override
  Future<dynamic> getUserLoginLogs({required int id, int? page}) async {
    final response = await _dioClient.get(
      endpoint: '/admin/users/$id/login-logs?page=${page ?? 1}',
    );
    return response;
  }

  @override
  Future<dynamic> getUserTrips({required int id}) async {
    final response = await _dioClient.get(
      endpoint: '/admin/users/$id/trips',
    );
    return response;
  }

  @override
  Future<dynamic> getVehicleTrips({required int id}) async {
    final response = await _dioClient.get(
      endpoint: '/admin/vehicles/$id/trips',
    );
    return response;
  }

  @override
  Future<dynamic> getVehicles({
    String? name,
    String? status,
    CancelToken? cancelToken,
  }) async {
    // Sebelumnya string query digabung manual ke URL ("?q=$name&..."),
    // yang tidak meng-encode karakter spesial (spasi, "&", dsb.) di nama
    // kendaraan yang dicari - dipindah ke queryParameters supaya Dio yang
    // meng-encode-nya, sama seperti endpoint admin lain.
    final response = await _dioClient.get(
      endpoint: '/admin/vehicles',
      queryParameters: {
        if (name != null) 'q': name,
        if (status != null) 'status': status,
      },
      cancelToken: cancelToken,
    );

    return response;
  }

  @override
  Future<dynamic> updateStatusVehicle(
      {required int id, required bool isActive}) async {
    final response = await _dioClient.patch(
      endpoint: '/admin/vehicles/$id/status',
      body: {
        'is_active': isActive,
      },
    );
    return response;
  }

  @override
  Future<dynamic> deleteVehicle({required int id}) async {
    final response = await _dioClient.delete(
      endpoint: '/admin/vehicles/$id',
      body: {},
    );
    return response;
  }

  @override
  Future<dynamic> getAiReport(
      {required String modelType, String? period}) async {
    final response = await _dioClient.get(
      endpoint: '/admin/ai-report',
      queryParameters: {
        'model_type': modelType,
        if (period != null) 'period': period,
      },
    );
    return response;
  }
}
