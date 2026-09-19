// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_log_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LoginLogModel _$LoginLogModelFromJson(Map<String, dynamic> json) =>
    _LoginLogModel(
      id: (json['id'] as num).toInt(),
      ipAddress: json['ip_address'] as String?,
      location: json['location'] as String?,
      userAgent: json['user_agent'] as String?,
      loggedInAtLabel: json['logged_in_at_label'] as String,
    );

Map<String, dynamic> _$LoginLogModelToJson(_LoginLogModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'ip_address': instance.ipAddress,
      'location': instance.location,
      'user_agent': instance.userAgent,
      'logged_in_at_label': instance.loggedInAtLabel,
    };

_LoginLogUserModel _$LoginLogUserModelFromJson(Map<String, dynamic> json) =>
    _LoginLogUserModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      email: json['email'] as String,
    );

Map<String, dynamic> _$LoginLogUserModelToJson(_LoginLogUserModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
    };

_LoginLogPaginationModel _$LoginLogPaginationModelFromJson(
        Map<String, dynamic> json) =>
    _LoginLogPaginationModel(
      currentPage: (json['current_page'] as num).toInt(),
      perPage: (json['per_page'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      lastPage: (json['last_page'] as num).toInt(),
    );

Map<String, dynamic> _$LoginLogPaginationModelToJson(
        _LoginLogPaginationModel instance) =>
    <String, dynamic>{
      'current_page': instance.currentPage,
      'per_page': instance.perPage,
      'total': instance.total,
      'last_page': instance.lastPage,
    };

_LoginLogPageModel _$LoginLogPageModelFromJson(Map<String, dynamic> json) =>
    _LoginLogPageModel(
      user: LoginLogUserModel.fromJson(json['user'] as Map<String, dynamic>),
      data: (json['data'] as List<dynamic>)
          .map((e) => LoginLogModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: LoginLogPaginationModel.fromJson(
          json['pagination'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$LoginLogPageModelToJson(_LoginLogPageModel instance) =>
    <String, dynamic>{
      'user': instance.user,
      'data': instance.data,
      'pagination': instance.pagination,
    };
