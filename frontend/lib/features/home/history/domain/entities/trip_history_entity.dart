class TripHistoryItemEntity {
  final int id;
  final String? startLocationName;
  final String? endLocationName;
  final DateTime? startTime;
  final DateTime? endTime;
  final double distanceKm;
  final int durationMinutes;
  final double avgSpeedKmh;
  final double totalEmissionGram;
  final double co2Gram;
  final double ch4Gram;
  final double n2oGram;
  final String? vehicleName;
  final String? plateNumber;
  final String status;

  const TripHistoryItemEntity({
    required this.id,
    this.startLocationName,
    this.endLocationName,
    this.startTime,
    this.endTime,
    required this.distanceKm,
    required this.durationMinutes,
    required this.avgSpeedKmh,
    required this.totalEmissionGram,
    this.co2Gram = 0,
    this.ch4Gram = 0,
    this.n2oGram = 0,
    this.vehicleName,
    this.plateNumber,
    this.status = 'selesai',
  });
}

class TripHistoryTotalsEntity {
  final int trips;
  final double distanceKm;
  final int durationMinutes;
  final double emissionGram;

  const TripHistoryTotalsEntity({
    this.trips = 0,
    this.distanceKm = 0,
    this.durationMinutes = 0,
    this.emissionGram = 0,
  });
}

class TripHistoryPageEntity {
  final List<TripHistoryItemEntity> items;
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;
  final TripHistoryTotalsEntity totals;

  const TripHistoryPageEntity({
    required this.items,
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
    required this.totals,
  });

  static const empty = TripHistoryPageEntity(
    items: [],
    currentPage: 1,
    perPage: 5,
    total: 0,
    lastPage: 1,
    totals: TripHistoryTotalsEntity(),
  );
}
