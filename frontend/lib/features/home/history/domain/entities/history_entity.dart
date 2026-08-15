class HistoryEntity {
  final String period;
  final String? date;
  final HistoryTotalsEntity? totals;
  final List<HistoryItemEntity>? historyList;
  final double? totalCo2;
  final double? avgCo2PerDay;
  final int? activeVehicles;
  final List<TrendDataEntity>? trendEmisiCo2;
  final List<VehicleEmissionEntity>? emisiPerKendaraan;

  HistoryEntity({
    required this.period,
    this.date,
    this.totals,
    this.historyList,
    this.totalCo2,
    this.avgCo2PerDay,
    this.activeVehicles,
    this.trendEmisiCo2,
    this.emisiPerKendaraan,
  });
}

class HistoryTotalsEntity {
  final double totalDistance;
  final String totalTime;
  final double totalCo2Bensin;
  final double totalCo2Diesel;
  final double totalCh4Bensin;
  final double totalCh4Diesel;
  final double totalN2oBensin;
  final double totalN2oDiesel;

  HistoryTotalsEntity({
    required this.totalDistance,
    required this.totalTime,
    required this.totalCo2Bensin,
    required this.totalCo2Diesel,
    required this.totalCh4Bensin,
    required this.totalCh4Diesel,
    required this.totalN2oBensin,
    required this.totalN2oDiesel,
  });
}

class HistoryItemEntity {
  final String waktuMulai;
  final String waktuBerakhir;
  final String duration;
  final String trafficCondition;
  final double distance;
  final double totalCo2;

  HistoryItemEntity({
    required this.waktuMulai,
    required this.waktuBerakhir,
    required this.duration,
    required this.trafficCondition,
    required this.distance,
    required this.totalCo2,
  });
}

class TrendDataEntity {
  final String label;
  final double value;

  TrendDataEntity({required this.label, required this.value});
}

class VehicleEmissionEntity {
  final String namaKendaraan;
  final double jarak;
  final int totalPerjalanan;
  final double totalCo2;
  final String persentase;

  VehicleEmissionEntity({
    required this.namaKendaraan,
    required this.jarak,
    required this.totalPerjalanan,
    required this.totalCo2,
    required this.persentase,
  });
}
