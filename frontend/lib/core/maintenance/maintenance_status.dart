/// Status mode maintenance dari server (GET /maintenance/status atau badan
/// respons 503). Hanya cermin: yang menegakkan blokir adalah backend.
class MaintenanceStatus {
  const MaintenanceStatus({
    required this.active,
    this.scheduled = false,
    this.startsAt,
    this.endsAt,
    this.message,
    this.serverTime,
  });

  const MaintenanceStatus.inactive()
      : active = false,
        scheduled = false,
        startsAt = null,
        endsAt = null,
        message = null,
        serverTime = null;

  final bool active;
  final bool scheduled;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String? message;
  final DateTime? serverTime;

  factory MaintenanceStatus.fromJson(Map<dynamic, dynamic> json) {
    DateTime? time(String key) {
      final raw = json[key];
      return raw is String ? DateTime.tryParse(raw) : null;
    }

    final message = json['message'];
    return MaintenanceStatus(
      active: json['active'] == true,
      scheduled: json['scheduled'] == true,
      startsAt: time('starts_at'),
      endsAt: time('ends_at'),
      message: message is String && message.trim().isNotEmpty
          ? message.trim()
          : null,
      serverTime: time('server_time'),
    );
  }

  /// Sisa waktu sampai [endsAt], dihitung terhadap [now] (jam server).
  /// Null bila tidak ada waktu selesai.
  Duration? remaining(DateTime now) {
    final end = endsAt;
    if (end == null) return null;
    final left = end.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  /// Kemajuan 0..1 antara [startsAt] dan [endsAt]; null bila salah satunya
  /// tidak diketahui (progres tidak dikarang).
  double? progress(DateTime now) {
    final start = startsAt;
    final end = endsAt;
    if (start == null || end == null) return null;
    final total = end.difference(start).inMilliseconds;
    if (total <= 0) return null;
    return (now.difference(start).inMilliseconds / total).clamp(0.0, 1.0);
  }
}
