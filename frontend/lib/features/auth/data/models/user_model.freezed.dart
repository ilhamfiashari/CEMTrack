// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserModel {
  int get id;
  String get name;
  @JsonKey(name: 'user_name')
  String get userName;
  String get email;
  String? get role;
  @JsonKey(name: 'photo')
  String? get imageUrl;
  @JsonKey(name: 'is_active', fromJson: _isActiveFromJson)
  bool get isActive;
  String? get phone;
  @JsonKey(name: 'date_of_birth')
  DateTime? get dateOfBirth;
  String? get gender;
  String? get address;
  String? get provider;
  @JsonKey(name: 'created_at')
  DateTime? get createdAt;
  @JsonKey(name: 'password_changed_at')
  DateTime? get passwordChangedAt;

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserModelCopyWith<UserModel> get copyWith =>
      _$UserModelCopyWithImpl<UserModel>(this as UserModel, _$identity);

  /// Serializes this UserModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.userName, userName) ||
                other.userName == userName) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.dateOfBirth, dateOfBirth) ||
                other.dateOfBirth == dateOfBirth) &&
            (identical(other.gender, gender) || other.gender == gender) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.provider, provider) ||
                other.provider == provider) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.passwordChangedAt, passwordChangedAt) ||
                other.passwordChangedAt == passwordChangedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      name,
      userName,
      email,
      role,
      imageUrl,
      isActive,
      phone,
      dateOfBirth,
      gender,
      address,
      provider,
      createdAt,
      passwordChangedAt);

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, userName: $userName, email: $email, role: $role, imageUrl: $imageUrl, isActive: $isActive, phone: $phone, dateOfBirth: $dateOfBirth, gender: $gender, address: $address, provider: $provider, createdAt: $createdAt, passwordChangedAt: $passwordChangedAt)';
  }
}

/// @nodoc
abstract mixin class $UserModelCopyWith<$Res> {
  factory $UserModelCopyWith(UserModel value, $Res Function(UserModel) _then) =
      _$UserModelCopyWithImpl;
  @useResult
  $Res call(
      {int id,
      String name,
      @JsonKey(name: 'user_name') String userName,
      String email,
      String? role,
      @JsonKey(name: 'photo') String? imageUrl,
      @JsonKey(name: 'is_active', fromJson: _isActiveFromJson) bool isActive,
      String? phone,
      @JsonKey(name: 'date_of_birth') DateTime? dateOfBirth,
      String? gender,
      String? address,
      String? provider,
      @JsonKey(name: 'created_at') DateTime? createdAt,
      @JsonKey(name: 'password_changed_at') DateTime? passwordChangedAt});
}

/// @nodoc
class _$UserModelCopyWithImpl<$Res> implements $UserModelCopyWith<$Res> {
  _$UserModelCopyWithImpl(this._self, this._then);

  final UserModel _self;
  final $Res Function(UserModel) _then;

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? userName = null,
    Object? email = null,
    Object? role = freezed,
    Object? imageUrl = freezed,
    Object? isActive = null,
    Object? phone = freezed,
    Object? dateOfBirth = freezed,
    Object? gender = freezed,
    Object? address = freezed,
    Object? provider = freezed,
    Object? createdAt = freezed,
    Object? passwordChangedAt = freezed,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      userName: null == userName
          ? _self.userName
          : userName // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      role: freezed == role
          ? _self.role
          : role // ignore: cast_nullable_to_non_nullable
              as String?,
      imageUrl: freezed == imageUrl
          ? _self.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      isActive: null == isActive
          ? _self.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      phone: freezed == phone
          ? _self.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String?,
      dateOfBirth: freezed == dateOfBirth
          ? _self.dateOfBirth
          : dateOfBirth // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      gender: freezed == gender
          ? _self.gender
          : gender // ignore: cast_nullable_to_non_nullable
              as String?,
      address: freezed == address
          ? _self.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      provider: freezed == provider
          ? _self.provider
          : provider // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      passwordChangedAt: freezed == passwordChangedAt
          ? _self.passwordChangedAt
          : passwordChangedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// Adds pattern-matching-related methods to [UserModel].
extension UserModelPatterns on UserModel {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_UserModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserModel() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_UserModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserModel():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_UserModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserModel() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            int id,
            String name,
            @JsonKey(name: 'user_name') String userName,
            String email,
            String? role,
            @JsonKey(name: 'photo') String? imageUrl,
            @JsonKey(name: 'is_active', fromJson: _isActiveFromJson)
            bool isActive,
            String? phone,
            @JsonKey(name: 'date_of_birth') DateTime? dateOfBirth,
            String? gender,
            String? address,
            String? provider,
            @JsonKey(name: 'created_at') DateTime? createdAt,
            @JsonKey(name: 'password_changed_at') DateTime? passwordChangedAt)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserModel() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.userName,
            _that.email,
            _that.role,
            _that.imageUrl,
            _that.isActive,
            _that.phone,
            _that.dateOfBirth,
            _that.gender,
            _that.address,
            _that.provider,
            _that.createdAt,
            _that.passwordChangedAt);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            int id,
            String name,
            @JsonKey(name: 'user_name') String userName,
            String email,
            String? role,
            @JsonKey(name: 'photo') String? imageUrl,
            @JsonKey(name: 'is_active', fromJson: _isActiveFromJson)
            bool isActive,
            String? phone,
            @JsonKey(name: 'date_of_birth') DateTime? dateOfBirth,
            String? gender,
            String? address,
            String? provider,
            @JsonKey(name: 'created_at') DateTime? createdAt,
            @JsonKey(name: 'password_changed_at') DateTime? passwordChangedAt)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserModel():
        return $default(
            _that.id,
            _that.name,
            _that.userName,
            _that.email,
            _that.role,
            _that.imageUrl,
            _that.isActive,
            _that.phone,
            _that.dateOfBirth,
            _that.gender,
            _that.address,
            _that.provider,
            _that.createdAt,
            _that.passwordChangedAt);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            int id,
            String name,
            @JsonKey(name: 'user_name') String userName,
            String email,
            String? role,
            @JsonKey(name: 'photo') String? imageUrl,
            @JsonKey(name: 'is_active', fromJson: _isActiveFromJson)
            bool isActive,
            String? phone,
            @JsonKey(name: 'date_of_birth') DateTime? dateOfBirth,
            String? gender,
            String? address,
            String? provider,
            @JsonKey(name: 'created_at') DateTime? createdAt,
            @JsonKey(name: 'password_changed_at') DateTime? passwordChangedAt)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserModel() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.userName,
            _that.email,
            _that.role,
            _that.imageUrl,
            _that.isActive,
            _that.phone,
            _that.dateOfBirth,
            _that.gender,
            _that.address,
            _that.provider,
            _that.createdAt,
            _that.passwordChangedAt);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _UserModel extends UserModel {
  const _UserModel(
      {required this.id,
      required this.name,
      @JsonKey(name: 'user_name') required this.userName,
      required this.email,
      this.role,
      @JsonKey(name: 'photo') this.imageUrl,
      @JsonKey(name: 'is_active', fromJson: _isActiveFromJson)
      this.isActive = true,
      this.phone,
      @JsonKey(name: 'date_of_birth') this.dateOfBirth,
      this.gender,
      this.address,
      this.provider,
      @JsonKey(name: 'created_at') this.createdAt,
      @JsonKey(name: 'password_changed_at') this.passwordChangedAt})
      : super._();
  factory _UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  @override
  final int id;
  @override
  final String name;
  @override
  @JsonKey(name: 'user_name')
  final String userName;
  @override
  final String email;
  @override
  final String? role;
  @override
  @JsonKey(name: 'photo')
  final String? imageUrl;
  @override
  @JsonKey(name: 'is_active', fromJson: _isActiveFromJson)
  final bool isActive;
  @override
  final String? phone;
  @override
  @JsonKey(name: 'date_of_birth')
  final DateTime? dateOfBirth;
  @override
  final String? gender;
  @override
  final String? address;
  @override
  final String? provider;
  @override
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @override
  @JsonKey(name: 'password_changed_at')
  final DateTime? passwordChangedAt;

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UserModelCopyWith<_UserModel> get copyWith =>
      __$UserModelCopyWithImpl<_UserModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$UserModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UserModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.userName, userName) ||
                other.userName == userName) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.dateOfBirth, dateOfBirth) ||
                other.dateOfBirth == dateOfBirth) &&
            (identical(other.gender, gender) || other.gender == gender) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.provider, provider) ||
                other.provider == provider) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.passwordChangedAt, passwordChangedAt) ||
                other.passwordChangedAt == passwordChangedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      name,
      userName,
      email,
      role,
      imageUrl,
      isActive,
      phone,
      dateOfBirth,
      gender,
      address,
      provider,
      createdAt,
      passwordChangedAt);

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, userName: $userName, email: $email, role: $role, imageUrl: $imageUrl, isActive: $isActive, phone: $phone, dateOfBirth: $dateOfBirth, gender: $gender, address: $address, provider: $provider, createdAt: $createdAt, passwordChangedAt: $passwordChangedAt)';
  }
}

/// @nodoc
abstract mixin class _$UserModelCopyWith<$Res>
    implements $UserModelCopyWith<$Res> {
  factory _$UserModelCopyWith(
          _UserModel value, $Res Function(_UserModel) _then) =
      __$UserModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {int id,
      String name,
      @JsonKey(name: 'user_name') String userName,
      String email,
      String? role,
      @JsonKey(name: 'photo') String? imageUrl,
      @JsonKey(name: 'is_active', fromJson: _isActiveFromJson) bool isActive,
      String? phone,
      @JsonKey(name: 'date_of_birth') DateTime? dateOfBirth,
      String? gender,
      String? address,
      String? provider,
      @JsonKey(name: 'created_at') DateTime? createdAt,
      @JsonKey(name: 'password_changed_at') DateTime? passwordChangedAt});
}

/// @nodoc
class __$UserModelCopyWithImpl<$Res> implements _$UserModelCopyWith<$Res> {
  __$UserModelCopyWithImpl(this._self, this._then);

  final _UserModel _self;
  final $Res Function(_UserModel) _then;

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? userName = null,
    Object? email = null,
    Object? role = freezed,
    Object? imageUrl = freezed,
    Object? isActive = null,
    Object? phone = freezed,
    Object? dateOfBirth = freezed,
    Object? gender = freezed,
    Object? address = freezed,
    Object? provider = freezed,
    Object? createdAt = freezed,
    Object? passwordChangedAt = freezed,
  }) {
    return _then(_UserModel(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      userName: null == userName
          ? _self.userName
          : userName // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      role: freezed == role
          ? _self.role
          : role // ignore: cast_nullable_to_non_nullable
              as String?,
      imageUrl: freezed == imageUrl
          ? _self.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      isActive: null == isActive
          ? _self.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      phone: freezed == phone
          ? _self.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String?,
      dateOfBirth: freezed == dateOfBirth
          ? _self.dateOfBirth
          : dateOfBirth // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      gender: freezed == gender
          ? _self.gender
          : gender // ignore: cast_nullable_to_non_nullable
              as String?,
      address: freezed == address
          ? _self.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      provider: freezed == provider
          ? _self.provider
          : provider // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      passwordChangedAt: freezed == passwordChangedAt
          ? _self.passwordChangedAt
          : passwordChangedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

// dart format on
