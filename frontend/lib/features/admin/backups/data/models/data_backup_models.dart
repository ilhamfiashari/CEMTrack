/// Model untuk halaman admin "Backup Data" - diparse langsung dari Map JSON,
/// sama seperti pola di modul admin/upload_settings. Lihat
/// AdminBackupController di backend.
class DataBackupEntity {
  final int id;
  final String filename;
  final int sizeBytes;
  final List<String> includes;
  final String type;
  final String status;
  final String? failureReason;
  final String? createdBy;
  final DateTime createdAt;

  const DataBackupEntity({
    required this.id,
    required this.filename,
    required this.sizeBytes,
    required this.includes,
    required this.type,
    required this.status,
    this.failureReason,
    this.createdBy,
    required this.createdAt,
  });

  bool get isSuccess => status == 'success';

  bool get isAutoBeforeRestore => type == 'auto_before_restore';

  factory DataBackupEntity.fromJson(Map<String, dynamic> json) =>
      DataBackupEntity(
        id: (json['id'] as num).toInt(),
        filename: json['filename'] as String? ?? '',
        sizeBytes: (json['size_bytes'] as num?)?.toInt() ?? 0,
        includes: (json['includes'] as List? ?? [])
            .map((e) => e as String)
            .toList(),
        type: json['type'] as String? ?? 'manual',
        status: json['status'] as String? ?? 'success',
        failureReason: json['failure_reason'] as String?,
        createdBy: json['created_by'] as String?,
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
            DateTime.now(),
      );
}

class DataBackupSummary {
  final int total;
  final DateTime? lastBackupAt;
  final int? lastBackupSizeBytes;

  const DataBackupSummary({
    required this.total,
    this.lastBackupAt,
    this.lastBackupSizeBytes,
  });

  factory DataBackupSummary.empty() =>
      const DataBackupSummary(total: 0, lastBackupAt: null, lastBackupSizeBytes: null);

  factory DataBackupSummary.fromJson(Map<String, dynamic> json) =>
      DataBackupSummary(
        total: (json['total'] as num?)?.toInt() ?? 0,
        lastBackupAt: json['last_backup_at'] != null
            ? DateTime.tryParse(json['last_backup_at'] as String)
            : null,
        lastBackupSizeBytes: (json['last_backup_size_bytes'] as num?)?.toInt(),
      );
}

class DataBackupListEntity {
  final List<DataBackupEntity> items;
  final DataBackupSummary summary;

  const DataBackupListEntity({required this.items, required this.summary});

  factory DataBackupListEntity.empty() =>
      DataBackupListEntity(items: const [], summary: DataBackupSummary.empty());

  factory DataBackupListEntity.fromJson(Map<String, dynamic> json) =>
      DataBackupListEntity(
        items: (json['data'] as List? ?? [])
            .map((e) =>
                DataBackupEntity.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        summary: DataBackupSummary.fromJson(
            Map<String, dynamic>.from(json['summary'] as Map? ?? const {})),
      );
}
