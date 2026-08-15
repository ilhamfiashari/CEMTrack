// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserModel _$UserModelFromJson(Map<String, dynamic> json) => _UserModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      userName: json['user_name'] as String,
      email: json['email'] as String,
      role: json['role'] as String?,
      imageUrl: json['photo'] as String?,
      isActive: json['is_active'] == null
          ? true
          : _isActiveFromJson(json['is_active']),
    );

Map<String, dynamic> _$UserModelToJson(_UserModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'user_name': instance.userName,
      'email': instance.email,
      'role': instance.role,
      'photo': instance.imageUrl,
      'is_active': instance.isActive,
    };
