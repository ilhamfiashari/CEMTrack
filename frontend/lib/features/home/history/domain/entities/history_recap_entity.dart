class HistoryRecapEntity {
  final SummaryRecapEntity summary;
  final WeeklyStatsEntity? weeklyStats;
  final InsightEntity? insight;
  final List<RecentTripEntity> recentTrips;
  final List<VehicleRecapEntity> vehicles;
  final TrendRecapEntity trend;

  const HistoryRecapEntity({
    required this.summary,
    this.weeklyStats,
    this.insight,
    this.recentTrips = const [],
    required this.vehicles,
    required this.trend,
  });
}

class RecentTripEntity {
  final int id;
  final String? startLocationName;
  final String? endLocationName;
  final double distanceKm;
  final int durationMinutes;
  final String dateLabel;
  final double totalEmissionGram;
  final double co2Gram;
  final double ch4Gram;
  final double n2oGram;

  const RecentTripEntity({
    required this.id,
    this.startLocationName,
    this.endLocationName,
    required this.distanceKm,
    required this.durationMinutes,
    required this.dateLabel,
    required this.totalEmissionGram,
    this.co2Gram = 0,
    this.ch4Gram = 0,
    this.n2oGram = 0,
  });
}

class StatMetricEntity {
  final double value;
  final double changePct;

  const StatMetricEntity({required this.value, required this.changePct});

  bool get isIncrease => changePct > 0;
}

/// Satu hari dalam minggu berjalan.
class DayStatsEntity {
  final DateTime date;
  final double trips;
  final double distanceKm;
  final double avgSpeed;
  final double emissionGram;
  final double co2Gram;
  final double ch4Gram;
  final double n2oGram;

  const DayStatsEntity({
    required this.date,
    this.trips = 0,
    this.distanceKm = 0,
    this.avgSpeed = 0,
    this.emissionGram = 0,
    this.co2Gram = 0,
    this.ch4Gram = 0,
    this.n2oGram = 0,
  });
}

class WeeklyStatsEntity {
  final StatMetricEntity totalEmission;
  final double totalEmissionCo2Gram;
  final double totalEmissionCh4Gram;
  final double totalEmissionN2oGram;
  final StatMetricEntity totalTrips;
  final StatMetricEntity totalDistance;
  final StatMetricEntity avgEmissionPerKm;
  final StatMetricEntity avgSpeed;
  final StatMetricEntity efficiencyScore;

  /// Senin sampai Minggu; kosong bila server belum mengirimnya.
  final List<DayStatsEntity> daily;

  const WeeklyStatsEntity({
    required this.totalEmission,
    this.totalEmissionCo2Gram = 0,
    this.totalEmissionCh4Gram = 0,
    this.totalEmissionN2oGram = 0,
    required this.totalTrips,
    required this.totalDistance,
    required this.avgEmissionPerKm,
    required this.avgSpeed,
    required this.efficiencyScore,
    this.daily = const [],
  });
}

class PeakTripEntity {
  final String dayName;
  final String timeOfDay;
  final String time;

  const PeakTripEntity({
    required this.dayName,
    required this.timeOfDay,
    required this.time,
  });
}

class InsightEntity {
  final double co2ChangePct;
  final PeakTripEntity? peakTrip;

  const InsightEntity({required this.co2ChangePct, this.peakTrip});
}

class SummaryRecapEntity {
  final FuelSummaryEntity bensin;
  final FuelSummaryEntity diesel;

  const SummaryRecapEntity({
    required this.bensin,
    required this.diesel,
  });
}

class FuelSummaryEntity {
  final String fuelName;
  final double rataRataHarian;
  final double co2;
  final double ch4;
  final double n2o;

  const FuelSummaryEntity({
    required this.fuelName,
    required this.rataRataHarian,
    required this.co2,
    required this.ch4,
    required this.n2o,
  });
}

class VehicleRecapEntity {
  final int id;
  final String vehicleName;
  final String fuelType;
  final String? photo;
  final double rataRataHarian;
  final double co2Harian;
  final double ch4Harian;
  final double n2oHarian;
  final String? plateNumber;
  final String status;
  final int? year;
  final double? fuelConsumptionKmPerLiter;
  // Null berarti belum ada jarak tercatat di rentang ini (bukan 0, yang
  // bisa disalahartikan sebagai "sudah dipakai tapi emisinya nol").
  final double? emissionPer100kmGram;

  const VehicleRecapEntity({
    required this.id,
    required this.vehicleName,
    required this.fuelType,
    required this.rataRataHarian,
    required this.co2Harian,
    required this.ch4Harian,
    required this.n2oHarian,
    this.photo,
    this.plateNumber,
    this.status = 'aktif',
    this.year,
    this.fuelConsumptionKmPerLiter,
    this.emissionPer100kmGram,
  });

  bool get isActive => status.trim().toLowerCase() == 'aktif';
}

class TrendRecapEntity {
  final String period;
  final String vehicleFilter;
  final List<TrendItemEntity> co2;
  final List<TrendItemEntity> ch4;
  final List<TrendItemEntity> n2o;
  final List<TrendItemEntity> distance;
  final List<TrendItemEntity> avgSpeed;
  final List<TrendItemEntity> efficiencyScore;

  const TrendRecapEntity({
    required this.period,
    required this.vehicleFilter,
    required this.co2,
    required this.ch4,
    required this.n2o,
    required this.distance,
    required this.avgSpeed,
    required this.efficiencyScore,
  });
}

class TrendItemEntity {
  final String label;
  final double total;
  final List<TrendBreakdownEntity> breakdown;

  const TrendItemEntity({
    required this.label,
    required this.total,
    required this.breakdown,
  });
}

class TrendBreakdownEntity {
  final String vehicleName;
  final String fuelType;
  final double value;

  const TrendBreakdownEntity({
    required this.vehicleName,
    required this.fuelType,
    required this.value,
  });
}
