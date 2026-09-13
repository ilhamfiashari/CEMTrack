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
      phone: json['phone'] as String?,
      dateOfBirth: json['date_of_birth'] == null
          ? null
          : DateTime.parse(json['date_of_birth'] as String),
      gender: json['gender'] as String?,
      address: json['address'] as String?,
      provider: json['provider'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      passwordChangedAt: json['password_changed_at'] == null
          ? null
          : DateTime.parse(json['password_changed_at'] as String),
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
      'phone': instance.phone,
      'date_of_birth': instance.dateOfBirth?.toIso8601String(),
      'gender': instance.gender,
      'address': instance.address,
      'provider': instance.provider,
      'created_at': instance.createdAt?.toIso8601String(),
      'password_changed_at': instance.passwordChangedAt?.toIso8601String(),
    };
