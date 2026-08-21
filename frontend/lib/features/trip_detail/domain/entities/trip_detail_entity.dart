class RoutePointEntity {
  final double lat;
  final double lng;

  const RoutePointEntity({required this.lat, required this.lng});
}

class TripDetailEntity {
  final int id;
  final String? startLocationName;
  final String? endLocationName;
  final DateTime? startTime;
  final DateTime? endTime;
  final double? startLat;
  final double? startLng;
  final double? endLat;
  final double? endLng;
  final double distanceKm;
  final int durationMinutes;
  final double avgSpeedKmh;
  final double maxSpeedKmh;
  final List<RoutePointEntity> routePoints;

  const TripDetailEntity({
    required this.id,
    this.startLocationName,
    this.endLocationName,
    this.startTime,
    this.endTime,
    this.startLat,
    this.startLng,
    this.endLat,
    this.endLng,
    required this.distanceKm,
    required this.durationMinutes,
    required this.avgSpeedKmh,
    required this.maxSpeedKmh,
    this.routePoints = const [],
  });

  bool get hasRoute => routePoints.length >= 2;
}
