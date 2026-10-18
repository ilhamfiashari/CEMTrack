import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/entities/login_history_entity.dart'
    show deviceLabelFromUserAgent;

import '../../../core/colors.dart';

/// Jenis aktivitas yang dikenali "Riwayat Aktivitas" (lihat
/// ActivityLogController & ActivityLog::TYPE_* di backend). Dipertahankan
/// sebagai konstanta string (bukan enum) supaya jenis baru dari server tidak
/// pernah menyebabkan crash decode di klien lama - jenis yang tidak dikenali
/// cukup jatuh ke [ActivityLogEntryEntity.typeLabel] generik.
abstract class ActivityLogType {
  static const login = 'login';
  static const logout = 'logout';
  static const register = 'register';
  static const passwordChange = 'password_change';
  static const mfaChange = 'mfa_change';
  static const profileUpdate = 'profile_update';
  static const vehicleCreate = 'vehicle_create';
  static const vehicleUpdate = 'vehicle_update';
  static const vehicleDelete = 'vehicle_delete';
  static const userUpdate = 'user_update';
  static const userDelete = 'user_delete';
  static const settingsChange = 'settings_change';
  static const exportReport = 'export_report';
  static const cacheClear = 'cache_clear';
  static const uploadSettingsChange = 'upload_settings_change';

  /// Jenis aktivitas yang boleh dilaporkan sendiri oleh klien lewat
  /// POST /activity-logs - HARUS sama persis dengan
  /// ActivityLog::CLIENT_REPORTABLE_TYPES di backend. Jenis sensitif
  /// (login, password_change, dst) sengaja tidak ada di sini karena hanya
  /// boleh ditulis server lewat aksi aslinya.
  static const clientReportable = [settingsChange, exportReport, cacheClear];

  static const all = [
    login,
    logout,
    register,
    passwordChange,
    mfaChange,
    profileUpdate,
    vehicleCreate,
    vehicleUpdate,
    vehicleDelete,
    userUpdate,
    userDelete,
    settingsChange,
    exportReport,
    cacheClear,
    uploadSettingsChange,
  ];
}

/// Satu baris "Riwayat Aktivitas" di Pengaturan (Admin & User) - superset
/// dari LoginHistoryEntryEntity (yang dipakai kartu "Aktivitas Akun" di
/// Profil dan HANYA berisi event login).
class ActivityLogEntryEntity {
  final int id;
  final String type;
  final String description;
  final String status;
  final String? ipAddress;
  final String? userAgent;
  final String? location;
  final Map<String, dynamic>? metadata;
  final DateTime? createdAt;

  /// Hanya terisi saat baris ini berasal dari umpan lintas-pengguna admin
  /// (GET /admin/security/activity) - null saat berasal dari riwayat milik
  /// sendiri (GET /activity-logs/me, dipakai ActivityHistoryView), karena
  /// di sana pemiliknya sudah jelas (akun yang sedang login).
  final String? userName;
  final String? userEmail;

  const ActivityLogEntryEntity({
    required this.id,
    required this.type,
    required this.description,
    required this.status,
    this.ipAddress,
    this.userAgent,
    this.location,
    this.metadata,
    this.createdAt,
    this.userName,
    this.userEmail,
  });

  bool get isSuccess => status != 'failed';

  String get deviceLabel => deviceLabelFromUserAgent(userAgent);

  String? get loginMethod => metadata?['method'] as String?;
}

class ActivityLogPageEntity {
  final List<ActivityLogEntryEntity> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final int perPage;

  const ActivityLogPageEntity({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.perPage,
  });

  factory ActivityLogPageEntity.empty() => const ActivityLogPageEntity(
        items: [],
        currentPage: 1,
        lastPage: 1,
        total: 0,
        perPage: 10,
      );
}

/// Metadata tampilan (ikon, warna, label Indonesia) per jenis aktivitas -
/// dipakai baik oleh baris tabel maupun opsi filter "Semua Aktivitas" di
/// [ActivityHistoryView]. Fallback generik dipakai untuk jenis yang belum
/// dikenal klien ini, supaya server bisa menambah jenis baru tanpa
/// mewajibkan rilis aplikasi baru terlebih dulu.
class ActivityTypeMeta {
  final IconData icon;
  final Color color;

  const ActivityTypeMeta(this.icon, this.color);

  static const _map = <String, ActivityTypeMeta>{
    ActivityLogType.login: ActivityTypeMeta(Icons.login, colorSuccess),
    ActivityLogType.logout: ActivityTypeMeta(Icons.logout, colorDanger),
    ActivityLogType.register:
        ActivityTypeMeta(Icons.person_add_alt_1, colorSuccess),
    ActivityLogType.passwordChange:
        ActivityTypeMeta(Icons.vpn_key_outlined, colorWarning),
    ActivityLogType.mfaChange:
        ActivityTypeMeta(Icons.phonelink_lock_outlined, kPrimaryColor),
    ActivityLogType.profileUpdate:
        ActivityTypeMeta(Icons.person_outline, colorInfo),
    ActivityLogType.vehicleCreate:
        ActivityTypeMeta(Icons.directions_car_outlined, colorSuccess),
    ActivityLogType.vehicleUpdate:
        ActivityTypeMeta(Icons.edit_outlined, colorInfo),
    ActivityLogType.vehicleDelete:
        ActivityTypeMeta(Icons.delete_outline, colorDanger),
    ActivityLogType.userUpdate:
        ActivityTypeMeta(Icons.manage_accounts_outlined, kSecondaryColor),
    ActivityLogType.userDelete:
        ActivityTypeMeta(Icons.person_remove_outlined, colorDanger),
    ActivityLogType.settingsChange:
        ActivityTypeMeta(Icons.settings_outlined, colorWarning),
    ActivityLogType.exportReport:
        ActivityTypeMeta(Icons.file_download_outlined, kSecondaryColor),
    ActivityLogType.cacheClear:
        ActivityTypeMeta(Icons.delete_sweep_outlined, colorDanger),
    ActivityLogType.uploadSettingsChange:
        ActivityTypeMeta(Icons.upload_file_outlined, kPrimaryColor),
  };

  static const _fallback = ActivityTypeMeta(Icons.circle_outlined, colorInfo);

  static ActivityTypeMeta of(String type) => _map[type] ?? _fallback;
}
