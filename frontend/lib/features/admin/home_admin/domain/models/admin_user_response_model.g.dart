// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_user_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserManagementResponse _$UserManagementResponseFromJson(
        Map<String, dynamic> json) =>
    _UserManagementResponse(
      summary: UserSummary.fromJson(json['summary'] as Map<String, dynamic>),
      data: (json['data'] as List<dynamic>)
          .map((e) => UserData.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$UserManagementResponseToJson(
        _UserManagementResponse instance) =>
    <String, dynamic>{
      'summary': instance.summary,
      'data': instance.data,
    };

_UserSummary _$UserSummaryFromJson(Map<String, dynamic> json) => _UserSummary(
      totalUser: (json['total_user'] as num).toInt(),
      activeUser: (json['active_user'] as num).toInt(),
      inactiveUser: (json['inactive_user'] as num).toInt(),
    );

Map<String, dynamic> _$UserSummaryToJson(_UserSummary instance) =>
    <String, dynamic>{
      'total_user': instance.totalUser,
      'active_user': instance.activeUser,
      'inactive_user': instance.inactiveUser,
    };

_UserData _$UserDataFromJson(Map<String, dynamic> json) => _UserData(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      email: json['email'] as String,
      isActive: json['is_active'] as bool,
      isOnline: json['is_online'] as bool? ?? false,
      stats: UserStats.fromJson(json['stats'] as Map<String, dynamic>),
      role: json['role'] as String? ?? 'user',
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      lastLoginAt: json['last_login_at'] == null
          ? null
          : DateTime.parse(json['last_login_at'] as String),
      photo: json['photo'] as String?,
    );

Map<String, dynamic> _$UserDataToJson(_UserData instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'is_active': instance.isActive,
      'is_online': instance.isOnline,
      'stats': instance.stats,
      'role': instance.role,
      'created_at': instance.createdAt?.toIso8601String(),
      'last_login_at': instance.lastLoginAt?.toIso8601String(),
      'photo': instance.photo,
    };

_UserStats _$UserStatsFromJson(Map<String, dynamic> json) => _UserStats(
      co2Kg: (json['co2_kg'] as num).toDouble(),
      ch4Kg: (json['ch4_kg'] as num).toDouble(),
      n2oKg: (json['n2o_kg'] as num).toDouble(),
      distanceKm: (json['distance_km'] as num).toDouble(),
      ecoScorePct: (json['eco_score_pct'] as num).toDouble(),
      vehicleCount: (json['vehicle_count'] as num).toInt(),
      tripCount: (json['trip_count'] as num).toInt(),
    );

Map<String, dynamic> _$UserStatsToJson(_UserStats instance) =>
    <String, dynamic>{
      'co2_kg': instance.co2Kg,
      'ch4_kg': instance.ch4Kg,
      'n2o_kg': instance.n2oKg,
      'distance_km': instance.distanceKm,
      'eco_score_pct': instance.ecoScorePct,
      'vehicle_count': instance.vehicleCount,
      'trip_count': instance.tripCount,
    };
