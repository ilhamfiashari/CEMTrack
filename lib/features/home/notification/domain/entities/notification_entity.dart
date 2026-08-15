class NotificationEntity {
  final int id;
  final DateTime? startTime;
  final DateTime? endTime;
  final double distance;
  final String duration;
  final String? startLocationName;
  final String? endLocationName;
  final double co2;
  final DateTime createdAt;
  final bool isRead;

  NotificationEntity({
    required this.id,
    this.startTime,
    this.endTime,
    required this.distance,
    required this.duration,
    this.startLocationName,
    this.endLocationName,
    required this.co2,
    required this.createdAt,
    required this.isRead,
  });

  NotificationEntity copyWith({bool? isRead}) {
    return NotificationEntity(
      id: id,
      startTime: startTime,
      endTime: endTime,
      distance: distance,
      duration: duration,
      startLocationName: startLocationName,
      endLocationName: endLocationName,
      co2: co2,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
    );
  }
}
