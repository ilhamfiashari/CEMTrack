/// Respons GET/PUT /admin/maintenance (lihat AdminMaintenanceController).
class AdminMaintenanceEntity {
  const AdminMaintenanceEntity({
    required this.isEnabled,
    required this.active,
    this.startsAt,
    this.endsAt,
    this.message,
    this.serverTime,
    this.updatedBy,
    this.messageMaxLength = 300,
    this.maxDurationDays = 14,
  });

  const AdminMaintenanceEntity.empty()
      : isEnabled = false,
        active = false,
        startsAt = null,
        endsAt = null,
        message = null,
        serverTime = null,
        updatedBy = null,
        messageMaxLength = 300,
        maxDurationDays = 14;

  /// Saklar menyala (bisa saja belum mulai atau sudah lewat waktunya).
  final bool isEnabled;

  /// Benar-benar memblokir pengguna SAAT INI (saklar + dalam jendela waktu).
  final bool active;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String? message;
  final DateTime? serverTime;
  final String? updatedBy;
  final int messageMaxLength;
  final int maxDurationDays;

  /// Terjadwal: saklar menyala, belum aktif, dan masih akan mulai.
  bool isScheduledAt(DateTime now) =>
      isEnabled && !active && startsAt != null && startsAt!.isAfter(now);

  factory AdminMaintenanceEntity.fromJson(Map<String, dynamic> json) {
    DateTime? time(String key) {
      final raw = json[key];
      return raw is String ? DateTime.tryParse(raw) : null;
    }

    final constraints = json['constraints'];
    final c = constraints is Map ? constraints : const {};
    return AdminMaintenanceEntity(
      isEnabled: json['is_enabled'] == true,
      active: json['active'] == true,
      startsAt: time('starts_at'),
      endsAt: time('ends_at'),
      message: json['message'] as String?,
      serverTime: time('server_time'),
      updatedBy: json['updated_by'] as String?,
      messageMaxLength: (c['message_max_length'] as num?)?.toInt() ?? 300,
      maxDurationDays: (c['max_duration_days'] as num?)?.toInt() ?? 14,
    );
  }
}
