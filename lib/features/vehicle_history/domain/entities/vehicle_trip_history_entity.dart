class VehicleTripEntity {
  final int id;
  final String date;
  final String dateLabel;

  /// Jam mulai/selesai format "HH:mm", null untuk trip lama sebelum kolom
  /// ini ada di backend.
  final String? startTime;
  final String? endTime;

  /// Fallback jam (dari created_at) untuk trip lama yang tidak punya
  /// startTime/endTime - selalu tersedia.
  final String recordedTime;
  final double distanceKm;
  final double avgSpeedKmh;
  final String trafficCondition;
  final double co2;
  final double ch4;
  final double n2o;
  final double totalEmission;
  final String? startLocationName;
  final String? endLocationName;

  const VehicleTripEntity({
    required this.id,
    required this.date,
    required this.dateLabel,
    this.startTime,
    this.endTime,
    required this.recordedTime,
    required this.distanceKm,
    required this.avgSpeedKmh,
    required this.trafficCondition,
    required this.co2,
    required this.ch4,
    required this.n2o,
    required this.totalEmission,
    this.startLocationName,
    this.endLocationName,
  });
}

class VehicleTripHistoryPageEntity {
  final List<VehicleTripEntity> items;
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;

  const VehicleTripHistoryPageEntity({
    required this.items,
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
  });

  factory VehicleTripHistoryPageEntity.empty() =>
      const VehicleTripHistoryPageEntity(
        items: [],
        currentPage: 1,
        perPage: 10,
        total: 0,
        lastPage: 1,
      );
}
