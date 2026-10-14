// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'about_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AboutData _$AboutDataFromJson(Map<String, dynamic> json) => _AboutData(
      id: (json['id'] as num).toInt(),
      appName: json['app_name'] as String,
      version: json['version'] as String,
      description: json['description'] as String,
    );

Map<String, dynamic> _$AboutDataToJson(_AboutData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'app_name': instance.appName,
      'version': instance.version,
      'description': instance.description,
    };

_AboutResponse _$AboutResponseFromJson(Map<String, dynamic> json) =>
    _AboutResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] == null
          ? null
          : AboutData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AboutResponseToJson(_AboutResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data,
    };
