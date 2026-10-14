import 'package:freezed_annotation/freezed_annotation.dart';

part 'admin_user_response_model.freezed.dart';
part 'admin_user_response_model.g.dart';

@freezed
abstract class UserManagementResponse with _$UserManagementResponse {
  const factory UserManagementResponse({
    @JsonKey(name: "summary") required UserSummary summary,
    @JsonKey(name: "data") required List<UserData> data,
  }) = _UserManagementResponse;

  factory UserManagementResponse.fromJson(Map<String, dynamic> json) =>
      _$UserManagementResponseFromJson(json);

  factory UserManagementResponse.empty() => UserManagementResponse(
        summary: UserSummary.empty(),
        data: [UserData.empty(), UserData.empty()],
      );
}

@freezed
abstract class UserSummary with _$UserSummary {
  const factory UserSummary({
    @JsonKey(name: "total_user") required int totalUser,
    @JsonKey(name: "active_user") required int activeUser,
    @JsonKey(name: "inactive_user") required int inactiveUser,
  }) = _UserSummary;

  factory UserSummary.fromJson(Map<String, dynamic> json) =>
      _$UserSummaryFromJson(json);

  factory UserSummary.empty() => const UserSummary(
        totalUser: 5,
        activeUser: 2,
        inactiveUser: 3,
      );
}

@freezed
abstract class UserData with _$UserData {
  const factory UserData({
    @JsonKey(name: "id") required int id,
    @JsonKey(name: "name") required String name,
    @JsonKey(name: "email") required String email,
    @JsonKey(name: "is_active") required bool isActive,
    // Sedang punya sesi login aktif (token Sanctum-nya belum
    // dicabut/kedaluwarsa) - BEDA dari isActive (akun diaktifkan/
    // dinonaktifkan admin, independen dari sedang login atau tidak). Lihat
    // AdminController::onlineUserIds() di backend. Dipakai kolom "Status"
    // di tab Pengguna Sistem (Keamanan & Akses); layar Manajemen User
    // tetap memakai isActive seperti sebelumnya.
    @JsonKey(name: "is_online") @Default(false) bool isOnline,
    @JsonKey(name: "stats") required UserStats stats,
    @JsonKey(name: "role") @Default('user') String role,
    @JsonKey(name: "created_at") DateTime? createdAt,
    @JsonKey(name: "last_login_at") DateTime? lastLoginAt,
    String? photo,
  }) = _UserData;

  factory UserData.fromJson(Map<String, dynamic> json) =>
      _$UserDataFromJson(json);

  factory UserData.empty() => UserData(
        id: 1,
        name: "Test User",
        email: "test@user.com",
        photo: '',
        isActive: true,
        role: 'user',
        stats: UserStats.empty(),
      );
}

@freezed
abstract class UserStats with _$UserStats {
  const factory UserStats({
    @JsonKey(name: "co2_kg") required double co2Kg,
    @JsonKey(name: "ch4_kg") required double ch4Kg,
    @JsonKey(name: "n2o_kg") required double n2oKg,
    @JsonKey(name: "distance_km") required double distanceKm,
    @JsonKey(name: "eco_score_pct") required double ecoScorePct,
    @JsonKey(name: "vehicle_count") required int vehicleCount,
    @JsonKey(name: "trip_count") required int tripCount,
  }) = _UserStats;

  factory UserStats.fromJson(Map<String, dynamic> json) =>
      _$UserStatsFromJson(json);

  factory UserStats.empty() => const UserStats(
        co2Kg: 0.0,
        ch4Kg: 0.0,
        n2oKg: 0.0,
        distanceKm: 0.0,
        ecoScorePct: 100.0,
        vehicleCount: 1,
        tripCount: 12,
      );
}
