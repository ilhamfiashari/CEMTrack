// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'about_app_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AboutAppModelResponse _$AboutAppModelResponseFromJson(
        Map<String, dynamic> json) =>
    _AboutAppModelResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: AboutAppData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AboutAppModelResponseToJson(
        _AboutAppModelResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data,
    };

_AboutAppData _$AboutAppDataFromJson(Map<String, dynamic> json) =>
    _AboutAppData(
      id: (json['id'] as num).toInt(),
      appName: json['app_name'] as String,
      version: json['version'] as String,
      description: json['description'] as String,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );

Map<String, dynamic> _$AboutAppDataToJson(_AboutAppData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'app_name': instance.appName,
      'version': instance.version,
      'description': instance.description,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };
