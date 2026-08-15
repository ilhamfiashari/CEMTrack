import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/user_entity.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

bool _isActiveFromJson(dynamic value) {
  if (value is bool) return value;
  if (value is int) return value != 0;
  if (value is String) {
    return value == '1' || value.toLowerCase() == 'true';
  }
  return true;
}

@freezed
abstract class UserModel with _$UserModel {
  const UserModel._();

  const factory UserModel({
    required int id,
    required String name,
    @JsonKey(name: 'user_name') required String userName,
    required String email,
    String? role,
    @JsonKey(name: 'photo') String? imageUrl,
    @JsonKey(name: 'is_active', fromJson: _isActiveFromJson)
    @Default(true)
    bool isActive,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  factory UserModel.fromEntity(UserEntity entity) => UserModel(
        id: entity.id,
        name: entity.name,
        userName: entity.userName,
        email: entity.email,
        role: entity.role,
        imageUrl: entity.imageUrl,
        isActive: entity.isActive,
      );

  UserEntity toEntity() => UserEntity(
        id: id,
        name: name,
        userName: userName,
        email: email,
        role: role,
        imageUrl: imageUrl,
        isActive: isActive,
      );
}
