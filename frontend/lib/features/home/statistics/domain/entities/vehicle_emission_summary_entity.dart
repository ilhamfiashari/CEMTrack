class VehicleEmissionItemEntity {
  final int vehicleId;
  final String vehicleName;
  final String? fuelType;
  final String? plateNumber;
  final int trips;
  final double distanceKm;
  final double avgSpeedKmh;
  final double co2Gram;
  final double ch4Gram;
  final double n2oGram;
  final double emissionGram;
  final double percentage;

  const VehicleEmissionItemEntity({
    required this.vehicleId,
    required this.vehicleName,
    this.fuelType,
    this.plateNumber,
    required this.trips,
    required this.distanceKm,
    required this.avgSpeedKmh,
    required this.co2Gram,
    required this.ch4Gram,
    required this.n2oGram,
    required this.emissionGram,
    required this.percentage,
  });
}

class VehicleEmissionSummaryEntity {
  final List<VehicleEmissionItemEntity> vehicles;
  final int totalTrips;
  final double totalDistanceKm;
  final int totalDurationMinutes;
  final double avgSpeedKmh;
  final double totalEmissionGram;

  const VehicleEmissionSummaryEntity({
    required this.vehicles,
    required this.totalTrips,
    required this.totalDistanceKm,
    required this.totalDurationMinutes,
    required this.avgSpeedKmh,
    required this.totalEmissionGram,
  });

  static const empty = VehicleEmissionSummaryEntity(
    vehicles: [],
    totalTrips: 0,
    totalDistanceKm: 0,
    totalDurationMinutes: 0,
    avgSpeedKmh: 0,
    totalEmissionGram: 0,
  );
}
