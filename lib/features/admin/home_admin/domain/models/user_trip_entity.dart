class UserTripEntity {
  final int id;
  final String? date;
  final String? startLocationName;
  final String? endLocationName;
  final String? vehicleName;
  final double distanceKm;
  final double co2Gram;
  final double ch4Gram;
  final double n2oGram;

  const UserTripEntity({
    required this.id,
    this.date,
    this.startLocationName,
    this.endLocationName,
    this.vehicleName,
    required this.distanceKm,
    required this.co2Gram,
    required this.ch4Gram,
    required this.n2oGram,
  });

  String get route {
    final start = startLocationName ?? '-';
    final end = endLocationName ?? '-';
    return '$start → $end';
  }
}
