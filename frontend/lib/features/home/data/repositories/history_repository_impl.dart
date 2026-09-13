import 'package:fpdart/fpdart.dart';
import 'package:smart_emission_tracker/features/home/data/models/history_recap_response_model.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import '../../../../core/error/failures.dart';
import '../../history/domain/entities/history_entity.dart';
import '../../history/domain/entities/trip_history_entity.dart';
import '../../statistics/domain/entities/vehicle_emission_summary_entity.dart';
import '../../history/domain/repositories/history_repository.dart';
import '../datasources/history_remote_datasource.dart';
import '../models/history_response_model.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  final HistoryRemoteDataSource remoteDataSource;

  HistoryRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, HistoryEntity>> getHistory({
    required String period,
    String? date,
  }) async {
    try {
      final response = await remoteDataSource.getHistory(
        period: period,
        date: date,
      );
      return Right(HistoryResponseModel.fromJson(response).toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, HistoryRecapEntity>> fetchRecap({
    required String period,
    required String vehicleId,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final response = await remoteDataSource.fetchRecap(
        period: period,
        vehicleId: vehicleId,
        startDate: startDate,
        endDate: endDate,
      );

      return Right(HistoryRecapResponseModel.fromJson(response).toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteVehicle({required int vehicleId}) async {
    try {
      await remoteDataSource.deleteVehicle(vehicleId: vehicleId);

      return const Right(true);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  TripHistoryItemEntity _toTripItem(dynamic json) {
    final map = json as Map<String, dynamic>;
    DateTime? parseTime(String? value) =>
        value == null ? null : DateTime.tryParse(value)?.toLocal();

    return TripHistoryItemEntity(
      id: map['id'] as int,
      startLocationName: map['start_location_name'] as String?,
      endLocationName: map['end_location_name'] as String?,
      startTime: parseTime(map['start_time'] as String?),
      endTime: parseTime(map['end_time'] as String?),
      distanceKm: (map['distance_km'] as num?)?.toDouble() ?? 0,
      durationMinutes: (map['duration_minutes'] as num?)?.toInt() ?? 0,
      avgSpeedKmh: (map['avg_speed_kmh'] as num?)?.toDouble() ?? 0,
      totalEmissionGram: (map['total_emission_gram'] as num?)?.toDouble() ?? 0,
      co2Gram: (map['co2_gram'] as num?)?.toDouble() ?? 0,
      ch4Gram: (map['ch4_gram'] as num?)?.toDouble() ?? 0,
      n2oGram: (map['n2o_gram'] as num?)?.toDouble() ?? 0,
      vehicleName: map['vehicle_name'] as String?,
      plateNumber: map['plate_number'] as String?,
      status: map['status'] as String? ?? 'selesai',
    );
  }

  @override
  Future<Either<Failure, TripHistoryPageEntity>> getTripList({
    required int page,
    required int perPage,
    required String sort,
    String? vehicleId,
    String? startDate,
    String? endDate,
    String? query,
  }) async {
    try {
      final response = await remoteDataSource.getTripList(
        page: page,
        perPage: perPage,
        sort: sort,
        vehicleId: vehicleId,
        startDate: startDate,
        endDate: endDate,
        query: query,
      );
      final data = (response['data'] as List<dynamic>? ?? [])
          .map(_toTripItem)
          .toList();
      final meta = response['meta'] as Map<String, dynamic>? ?? {};
      final totals = meta['totals'] as Map<String, dynamic>? ?? {};

      return Right(TripHistoryPageEntity(
        items: data,
        currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
        perPage: (meta['per_page'] as num?)?.toInt() ?? perPage,
        total: (meta['total'] as num?)?.toInt() ?? data.length,
        lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
        totals: TripHistoryTotalsEntity(
          trips: (totals['trips'] as num?)?.toInt() ?? 0,
          distanceKm: (totals['distance_km'] as num?)?.toDouble() ?? 0,
          durationMinutes: (totals['duration_minutes'] as num?)?.toInt() ?? 0,
          emissionGram: (totals['emission_gram'] as num?)?.toDouble() ?? 0,
        ),
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  VehicleEmissionItemEntity _toVehicleEmissionItem(dynamic json) {
    final map = json as Map<String, dynamic>;
    return VehicleEmissionItemEntity(
      vehicleId: (map['vehicle_id'] as num?)?.toInt() ?? 0,
      vehicleName: map['vehicle_name'] as String? ?? 'Kendaraan',
      fuelType: map['fuel_type'] as String?,
      plateNumber: map['plate_number'] as String?,
      trips: (map['trips'] as num?)?.toInt() ?? 0,
      distanceKm: (map['distance_km'] as num?)?.toDouble() ?? 0,
      avgSpeedKmh: (map['avg_speed_kmh'] as num?)?.toDouble() ?? 0,
      co2Gram: (map['co2_gram'] as num?)?.toDouble() ?? 0,
      ch4Gram: (map['ch4_gram'] as num?)?.toDouble() ?? 0,
      n2oGram: (map['n2o_gram'] as num?)?.toDouble() ?? 0,
      emissionGram: (map['emission_gram'] as num?)?.toDouble() ?? 0,
      percentage: (map['percentage'] as num?)?.toDouble() ?? 0,
    );
  }

  @override
  Future<Either<Failure, VehicleEmissionSummaryEntity>>
      getVehicleEmissionSummary({
    String? vehicleId,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final response = await remoteDataSource.getVehicleEmissionSummary(
        vehicleId: vehicleId,
        startDate: startDate,
        endDate: endDate,
      );
      final data = (response['data'] as List<dynamic>? ?? [])
          .map(_toVehicleEmissionItem)
          .toList();
      final meta = response['meta'] as Map<String, dynamic>? ?? {};

      return Right(VehicleEmissionSummaryEntity(
        vehicles: data,
        totalTrips: (meta['total_trips'] as num?)?.toInt() ?? 0,
        totalDistanceKm: (meta['total_distance_km'] as num?)?.toDouble() ?? 0,
        totalDurationMinutes:
            (meta['total_duration_minutes'] as num?)?.toInt() ?? 0,
        avgSpeedKmh: (meta['avg_speed_kmh'] as num?)?.toDouble() ?? 0,
        totalEmissionGram:
            (meta['total_emission_gram'] as num?)?.toDouble() ?? 0,
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
