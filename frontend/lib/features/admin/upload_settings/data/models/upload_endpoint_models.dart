/// Model untuk halaman admin "Pengaturan Upload File" - diparse langsung
/// dari Map JSON, sama seperti pola di modul admin/bug_reports. Lihat
/// AdminUploadSettingsController di backend.
class UploadEndpointSettingEntity {
  final String key;
  final String label;
  final String? description;
  final String roleAccess;
  final List<String> allowedExtensions;
  final int maxBytes;
  final bool isActive;
  final DateTime? updatedAt;

  const UploadEndpointSettingEntity({
    required this.key,
    required this.label,
    this.description,
    required this.roleAccess,
    required this.allowedExtensions,
    required this.maxBytes,
    required this.isActive,
    this.updatedAt,
  });

  factory UploadEndpointSettingEntity.fromJson(Map<String, dynamic> json) =>
      UploadEndpointSettingEntity(
        key: json['key'] as String,
        label: json['label'] as String? ?? json['key'] as String,
        description: json['description'] as String?,
        roleAccess: json['role_access'] as String? ?? 'user',
        allowedExtensions: (json['allowed_extensions'] as List? ?? [])
            .map((e) => e as String)
            .toList(),
        maxBytes: (json['max_bytes'] as num?)?.toInt() ?? 0,
        isActive: json['is_active'] as bool? ?? true,
        updatedAt: json['updated_at'] != null
            ? DateTime.tryParse(json['updated_at'] as String)
            : null,
      );
}

class UploadEndpointSummary {
  final int total;
  final int admin;
  final int user;
  final int activeRules;

  const UploadEndpointSummary({
    required this.total,
    required this.admin,
    required this.user,
    required this.activeRules,
  });

  factory UploadEndpointSummary.empty() =>
      const UploadEndpointSummary(total: 0, admin: 0, user: 0, activeRules: 0);

  factory UploadEndpointSummary.fromJson(Map<String, dynamic> json) =>
      UploadEndpointSummary(
        total: (json['total'] as num?)?.toInt() ?? 0,
        admin: (json['admin'] as num?)?.toInt() ?? 0,
        user: (json['user'] as num?)?.toInt() ?? 0,
        activeRules: (json['active_rules'] as num?)?.toInt() ?? 0,
      );
}

class UploadEndpointConstraints {
  final List<String> supportedExtensions;
  final int globalMaxBytes;
  final int globalMinBytes;

  const UploadEndpointConstraints({
    required this.supportedExtensions,
    required this.globalMaxBytes,
    required this.globalMinBytes,
  });

  factory UploadEndpointConstraints.empty() => const UploadEndpointConstraints(
        supportedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
        globalMaxBytes: 10 * 1024 * 1024,
        globalMinBytes: 10 * 1024,
      );

  factory UploadEndpointConstraints.fromJson(Map<String, dynamic> json) =>
      UploadEndpointConstraints(
        supportedExtensions: (json['supported_extensions'] as List? ?? [])
            .map((e) => e as String)
            .toList(),
        globalMaxBytes: (json['global_max_bytes'] as num?)?.toInt() ?? 10 * 1024 * 1024,
        globalMinBytes: (json['global_min_bytes'] as num?)?.toInt() ?? 10 * 1024,
      );
}

class UploadEndpointListEntity {
  final List<UploadEndpointSettingEntity> items;
  final UploadEndpointSummary summary;
  final UploadEndpointConstraints constraints;

  const UploadEndpointListEntity({
    required this.items,
    required this.summary,
    required this.constraints,
  });

  factory UploadEndpointListEntity.empty() => UploadEndpointListEntity(
        items: const [],
        summary: UploadEndpointSummary.empty(),
        constraints: UploadEndpointConstraints.empty(),
      );

  factory UploadEndpointListEntity.fromJson(Map<String, dynamic> json) =>
      UploadEndpointListEntity(
        items: (json['data'] as List? ?? [])
            .map((e) => UploadEndpointSettingEntity.fromJson(
                Map<String, dynamic>.from(e as Map)))
            .toList(),
        summary: UploadEndpointSummary.fromJson(
            Map<String, dynamic>.from(json['summary'] as Map? ?? const {})),
        constraints: UploadEndpointConstraints.fromJson(
            Map<String, dynamic>.from(json['constraints'] as Map? ?? const {})),
      );
}
