// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_user_response_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserManagementResponse {
  @JsonKey(name: "summary")
  UserSummary get summary;
  @JsonKey(name: "data")
  List<UserData> get data;

  /// Create a copy of UserManagementResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserManagementResponseCopyWith<UserManagementResponse> get copyWith =>
      _$UserManagementResponseCopyWithImpl<UserManagementResponse>(
          this as UserManagementResponse, _$identity);

  /// Serializes this UserManagementResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserManagementResponse &&
            (identical(other.summary, summary) || other.summary == summary) &&
            const DeepCollectionEquality().equals(other.data, data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, summary, const DeepCollectionEquality().hash(data));

  @override
  String toString() {
    return 'UserManagementResponse(summary: $summary, data: $data)';
  }
}

/// @nodoc
abstract mixin class $UserManagementResponseCopyWith<$Res> {
  factory $UserManagementResponseCopyWith(UserManagementResponse value,
          $Res Function(UserManagementResponse) _then) =
      _$UserManagementResponseCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "summary") UserSummary summary,
      @JsonKey(name: "data") List<UserData> data});

  $UserSummaryCopyWith<$Res> get summary;
}

/// @nodoc
class _$UserManagementResponseCopyWithImpl<$Res>
    implements $UserManagementResponseCopyWith<$Res> {
  _$UserManagementResponseCopyWithImpl(this._self, this._then);

  final UserManagementResponse _self;
  final $Res Function(UserManagementResponse) _then;

  /// Create a copy of UserManagementResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? summary = null,
    Object? data = null,
  }) {
    return _then(_self.copyWith(
      summary: null == summary
          ? _self.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as UserSummary,
      data: null == data
          ? _self.data
          : data // ignore: cast_nullable_to_non_nullable
              as List<UserData>,
    ));
  }

  /// Create a copy of UserManagementResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserSummaryCopyWith<$Res> get summary {
    return $UserSummaryCopyWith<$Res>(_self.summary, (value) {
      return _then(_self.copyWith(summary: value));
    });
  }
}

/// Adds pattern-matching-related methods to [UserManagementResponse].
extension UserManagementResponsePatterns on UserManagementResponse {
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
    TResult Function(_UserManagementResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserManagementResponse() when $default != null:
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
    TResult Function(_UserManagementResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserManagementResponse():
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
    TResult? Function(_UserManagementResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserManagementResponse() when $default != null:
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
    TResult Function(@JsonKey(name: "summary") UserSummary summary,
            @JsonKey(name: "data") List<UserData> data)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserManagementResponse() when $default != null:
        return $default(_that.summary, _that.data);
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
    TResult Function(@JsonKey(name: "summary") UserSummary summary,
            @JsonKey(name: "data") List<UserData> data)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserManagementResponse():
        return $default(_that.summary, _that.data);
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
    TResult? Function(@JsonKey(name: "summary") UserSummary summary,
            @JsonKey(name: "data") List<UserData> data)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserManagementResponse() when $default != null:
        return $default(_that.summary, _that.data);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _UserManagementResponse implements UserManagementResponse {
  const _UserManagementResponse(
      {@JsonKey(name: "summary") required this.summary,
      @JsonKey(name: "data") required final List<UserData> data})
      : _data = data;
  factory _UserManagementResponse.fromJson(Map<String, dynamic> json) =>
      _$UserManagementResponseFromJson(json);

  @override
  @JsonKey(name: "summary")
  final UserSummary summary;
  final List<UserData> _data;
  @override
  @JsonKey(name: "data")
  List<UserData> get data {
    if (_data is EqualUnmodifiableListView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_data);
  }

  /// Create a copy of UserManagementResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UserManagementResponseCopyWith<_UserManagementResponse> get copyWith =>
      __$UserManagementResponseCopyWithImpl<_UserManagementResponse>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$UserManagementResponseToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UserManagementResponse &&
            (identical(other.summary, summary) || other.summary == summary) &&
            const DeepCollectionEquality().equals(other._data, _data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, summary, const DeepCollectionEquality().hash(_data));

  @override
  String toString() {
    return 'UserManagementResponse(summary: $summary, data: $data)';
  }
}

/// @nodoc
abstract mixin class _$UserManagementResponseCopyWith<$Res>
    implements $UserManagementResponseCopyWith<$Res> {
  factory _$UserManagementResponseCopyWith(_UserManagementResponse value,
          $Res Function(_UserManagementResponse) _then) =
      __$UserManagementResponseCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "summary") UserSummary summary,
      @JsonKey(name: "data") List<UserData> data});

  @override
  $UserSummaryCopyWith<$Res> get summary;
}

/// @nodoc
class __$UserManagementResponseCopyWithImpl<$Res>
    implements _$UserManagementResponseCopyWith<$Res> {
  __$UserManagementResponseCopyWithImpl(this._self, this._then);

  final _UserManagementResponse _self;
  final $Res Function(_UserManagementResponse) _then;

  /// Create a copy of UserManagementResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? summary = null,
    Object? data = null,
  }) {
    return _then(_UserManagementResponse(
      summary: null == summary
          ? _self.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as UserSummary,
      data: null == data
          ? _self._data
          : data // ignore: cast_nullable_to_non_nullable
              as List<UserData>,
    ));
  }

  /// Create a copy of UserManagementResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserSummaryCopyWith<$Res> get summary {
    return $UserSummaryCopyWith<$Res>(_self.summary, (value) {
      return _then(_self.copyWith(summary: value));
    });
  }
}

/// @nodoc
mixin _$UserSummary {
  @JsonKey(name: "total_user")
  int get totalUser;
  @JsonKey(name: "active_user")
  int get activeUser;
  @JsonKey(name: "inactive_user")
  int get inactiveUser;

  /// Create a copy of UserSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserSummaryCopyWith<UserSummary> get copyWith =>
      _$UserSummaryCopyWithImpl<UserSummary>(this as UserSummary, _$identity);

  /// Serializes this UserSummary to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserSummary &&
            (identical(other.totalUser, totalUser) ||
                other.totalUser == totalUser) &&
            (identical(other.activeUser, activeUser) ||
                other.activeUser == activeUser) &&
            (identical(other.inactiveUser, inactiveUser) ||
                other.inactiveUser == inactiveUser));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, totalUser, activeUser, inactiveUser);

  @override
  String toString() {
    return 'UserSummary(totalUser: $totalUser, activeUser: $activeUser, inactiveUser: $inactiveUser)';
  }
}

/// @nodoc
abstract mixin class $UserSummaryCopyWith<$Res> {
  factory $UserSummaryCopyWith(
          UserSummary value, $Res Function(UserSummary) _then) =
      _$UserSummaryCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "total_user") int totalUser,
      @JsonKey(name: "active_user") int activeUser,
      @JsonKey(name: "inactive_user") int inactiveUser});
}

/// @nodoc
class _$UserSummaryCopyWithImpl<$Res> implements $UserSummaryCopyWith<$Res> {
  _$UserSummaryCopyWithImpl(this._self, this._then);

  final UserSummary _self;
  final $Res Function(UserSummary) _then;

  /// Create a copy of UserSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalUser = null,
    Object? activeUser = null,
    Object? inactiveUser = null,
  }) {
    return _then(_self.copyWith(
      totalUser: null == totalUser
          ? _self.totalUser
          : totalUser // ignore: cast_nullable_to_non_nullable
              as int,
      activeUser: null == activeUser
          ? _self.activeUser
          : activeUser // ignore: cast_nullable_to_non_nullable
              as int,
      inactiveUser: null == inactiveUser
          ? _self.inactiveUser
          : inactiveUser // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [UserSummary].
extension UserSummaryPatterns on UserSummary {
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
    TResult Function(_UserSummary value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserSummary() when $default != null:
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
    TResult Function(_UserSummary value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserSummary():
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
    TResult? Function(_UserSummary value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserSummary() when $default != null:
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
            @JsonKey(name: "total_user") int totalUser,
            @JsonKey(name: "active_user") int activeUser,
            @JsonKey(name: "inactive_user") int inactiveUser)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserSummary() when $default != null:
        return $default(_that.totalUser, _that.activeUser, _that.inactiveUser);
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
            @JsonKey(name: "total_user") int totalUser,
            @JsonKey(name: "active_user") int activeUser,
            @JsonKey(name: "inactive_user") int inactiveUser)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserSummary():
        return $default(_that.totalUser, _that.activeUser, _that.inactiveUser);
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
            @JsonKey(name: "total_user") int totalUser,
            @JsonKey(name: "active_user") int activeUser,
            @JsonKey(name: "inactive_user") int inactiveUser)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserSummary() when $default != null:
        return $default(_that.totalUser, _that.activeUser, _that.inactiveUser);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _UserSummary implements UserSummary {
  const _UserSummary(
      {@JsonKey(name: "total_user") required this.totalUser,
      @JsonKey(name: "active_user") required this.activeUser,
      @JsonKey(name: "inactive_user") required this.inactiveUser});
  factory _UserSummary.fromJson(Map<String, dynamic> json) =>
      _$UserSummaryFromJson(json);

  @override
  @JsonKey(name: "total_user")
  final int totalUser;
  @override
  @JsonKey(name: "active_user")
  final int activeUser;
  @override
  @JsonKey(name: "inactive_user")
  final int inactiveUser;

  /// Create a copy of UserSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UserSummaryCopyWith<_UserSummary> get copyWith =>
      __$UserSummaryCopyWithImpl<_UserSummary>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$UserSummaryToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UserSummary &&
            (identical(other.totalUser, totalUser) ||
                other.totalUser == totalUser) &&
            (identical(other.activeUser, activeUser) ||
                other.activeUser == activeUser) &&
            (identical(other.inactiveUser, inactiveUser) ||
                other.inactiveUser == inactiveUser));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, totalUser, activeUser, inactiveUser);

  @override
  String toString() {
    return 'UserSummary(totalUser: $totalUser, activeUser: $activeUser, inactiveUser: $inactiveUser)';
  }
}

/// @nodoc
abstract mixin class _$UserSummaryCopyWith<$Res>
    implements $UserSummaryCopyWith<$Res> {
  factory _$UserSummaryCopyWith(
          _UserSummary value, $Res Function(_UserSummary) _then) =
      __$UserSummaryCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "total_user") int totalUser,
      @JsonKey(name: "active_user") int activeUser,
      @JsonKey(name: "inactive_user") int inactiveUser});
}

/// @nodoc
class __$UserSummaryCopyWithImpl<$Res> implements _$UserSummaryCopyWith<$Res> {
  __$UserSummaryCopyWithImpl(this._self, this._then);

  final _UserSummary _self;
  final $Res Function(_UserSummary) _then;

  /// Create a copy of UserSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? totalUser = null,
    Object? activeUser = null,
    Object? inactiveUser = null,
  }) {
    return _then(_UserSummary(
      totalUser: null == totalUser
          ? _self.totalUser
          : totalUser // ignore: cast_nullable_to_non_nullable
              as int,
      activeUser: null == activeUser
          ? _self.activeUser
          : activeUser // ignore: cast_nullable_to_non_nullable
              as int,
      inactiveUser: null == inactiveUser
          ? _self.inactiveUser
          : inactiveUser // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
mixin _$UserData {
  @JsonKey(name: "id")
  int get id;
  @JsonKey(name: "name")
  String get name;
  @JsonKey(name: "email")
  String get email;
  @JsonKey(name: "is_active")
  bool get isActive; // Sedang punya sesi login aktif (token Sanctum-nya belum
// dicabut/kedaluwarsa) - BEDA dari isActive (akun diaktifkan/
// dinonaktifkan admin, independen dari sedang login atau tidak). Lihat
// AdminController::onlineUserIds() di backend. Dipakai kolom "Status"
// di tab Pengguna Sistem (Keamanan & Akses); layar Manajemen User
// tetap memakai isActive seperti sebelumnya.
  @JsonKey(name: "is_online")
  bool get isOnline;
  @JsonKey(name: "stats")
  UserStats get stats;
  @JsonKey(name: "role")
  String get role;
  @JsonKey(name: "created_at")
  DateTime? get createdAt;
  @JsonKey(name: "last_login_at")
  DateTime? get lastLoginAt;
  String? get photo;

  /// Create a copy of UserData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserDataCopyWith<UserData> get copyWith =>
      _$UserDataCopyWithImpl<UserData>(this as UserData, _$identity);

  /// Serializes this UserData to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserData &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.isOnline, isOnline) ||
                other.isOnline == isOnline) &&
            (identical(other.stats, stats) || other.stats == stats) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.lastLoginAt, lastLoginAt) ||
                other.lastLoginAt == lastLoginAt) &&
            (identical(other.photo, photo) || other.photo == photo));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, name, email, isActive,
      isOnline, stats, role, createdAt, lastLoginAt, photo);

  @override
  String toString() {
    return 'UserData(id: $id, name: $name, email: $email, isActive: $isActive, isOnline: $isOnline, stats: $stats, role: $role, createdAt: $createdAt, lastLoginAt: $lastLoginAt, photo: $photo)';
  }
}

/// @nodoc
abstract mixin class $UserDataCopyWith<$Res> {
  factory $UserDataCopyWith(UserData value, $Res Function(UserData) _then) =
      _$UserDataCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "id") int id,
      @JsonKey(name: "name") String name,
      @JsonKey(name: "email") String email,
      @JsonKey(name: "is_active") bool isActive,
      @JsonKey(name: "is_online") bool isOnline,
      @JsonKey(name: "stats") UserStats stats,
      @JsonKey(name: "role") String role,
      @JsonKey(name: "created_at") DateTime? createdAt,
      @JsonKey(name: "last_login_at") DateTime? lastLoginAt,
      String? photo});

  $UserStatsCopyWith<$Res> get stats;
}

/// @nodoc
class _$UserDataCopyWithImpl<$Res> implements $UserDataCopyWith<$Res> {
  _$UserDataCopyWithImpl(this._self, this._then);

  final UserData _self;
  final $Res Function(UserData) _then;

  /// Create a copy of UserData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? email = null,
    Object? isActive = null,
    Object? isOnline = null,
    Object? stats = null,
    Object? role = null,
    Object? createdAt = freezed,
    Object? lastLoginAt = freezed,
    Object? photo = freezed,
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
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      isActive: null == isActive
          ? _self.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      isOnline: null == isOnline
          ? _self.isOnline
          : isOnline // ignore: cast_nullable_to_non_nullable
              as bool,
      stats: null == stats
          ? _self.stats
          : stats // ignore: cast_nullable_to_non_nullable
              as UserStats,
      role: null == role
          ? _self.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: freezed == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      lastLoginAt: freezed == lastLoginAt
          ? _self.lastLoginAt
          : lastLoginAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      photo: freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of UserData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserStatsCopyWith<$Res> get stats {
    return $UserStatsCopyWith<$Res>(_self.stats, (value) {
      return _then(_self.copyWith(stats: value));
    });
  }
}

/// Adds pattern-matching-related methods to [UserData].
extension UserDataPatterns on UserData {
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
    TResult Function(_UserData value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserData() when $default != null:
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
    TResult Function(_UserData value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserData():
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
    TResult? Function(_UserData value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserData() when $default != null:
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
            @JsonKey(name: "id") int id,
            @JsonKey(name: "name") String name,
            @JsonKey(name: "email") String email,
            @JsonKey(name: "is_active") bool isActive,
            @JsonKey(name: "is_online") bool isOnline,
            @JsonKey(name: "stats") UserStats stats,
            @JsonKey(name: "role") String role,
            @JsonKey(name: "created_at") DateTime? createdAt,
            @JsonKey(name: "last_login_at") DateTime? lastLoginAt,
            String? photo)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserData() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.email,
            _that.isActive,
            _that.isOnline,
            _that.stats,
            _that.role,
            _that.createdAt,
            _that.lastLoginAt,
            _that.photo);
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
            @JsonKey(name: "id") int id,
            @JsonKey(name: "name") String name,
            @JsonKey(name: "email") String email,
            @JsonKey(name: "is_active") bool isActive,
            @JsonKey(name: "is_online") bool isOnline,
            @JsonKey(name: "stats") UserStats stats,
            @JsonKey(name: "role") String role,
            @JsonKey(name: "created_at") DateTime? createdAt,
            @JsonKey(name: "last_login_at") DateTime? lastLoginAt,
            String? photo)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserData():
        return $default(
            _that.id,
            _that.name,
            _that.email,
            _that.isActive,
            _that.isOnline,
            _that.stats,
            _that.role,
            _that.createdAt,
            _that.lastLoginAt,
            _that.photo);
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
            @JsonKey(name: "id") int id,
            @JsonKey(name: "name") String name,
            @JsonKey(name: "email") String email,
            @JsonKey(name: "is_active") bool isActive,
            @JsonKey(name: "is_online") bool isOnline,
            @JsonKey(name: "stats") UserStats stats,
            @JsonKey(name: "role") String role,
            @JsonKey(name: "created_at") DateTime? createdAt,
            @JsonKey(name: "last_login_at") DateTime? lastLoginAt,
            String? photo)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserData() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.email,
            _that.isActive,
            _that.isOnline,
            _that.stats,
            _that.role,
            _that.createdAt,
            _that.lastLoginAt,
            _that.photo);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _UserData implements UserData {
  const _UserData(
      {@JsonKey(name: "id") required this.id,
      @JsonKey(name: "name") required this.name,
      @JsonKey(name: "email") required this.email,
      @JsonKey(name: "is_active") required this.isActive,
      @JsonKey(name: "is_online") this.isOnline = false,
      @JsonKey(name: "stats") required this.stats,
      @JsonKey(name: "role") this.role = 'user',
      @JsonKey(name: "created_at") this.createdAt,
      @JsonKey(name: "last_login_at") this.lastLoginAt,
      this.photo});
  factory _UserData.fromJson(Map<String, dynamic> json) =>
      _$UserDataFromJson(json);

  @override
  @JsonKey(name: "id")
  final int id;
  @override
  @JsonKey(name: "name")
  final String name;
  @override
  @JsonKey(name: "email")
  final String email;
  @override
  @JsonKey(name: "is_active")
  final bool isActive;
// Sedang punya sesi login aktif (token Sanctum-nya belum
// dicabut/kedaluwarsa) - BEDA dari isActive (akun diaktifkan/
// dinonaktifkan admin, independen dari sedang login atau tidak). Lihat
// AdminController::onlineUserIds() di backend. Dipakai kolom "Status"
// di tab Pengguna Sistem (Keamanan & Akses); layar Manajemen User
// tetap memakai isActive seperti sebelumnya.
  @override
  @JsonKey(name: "is_online")
  final bool isOnline;
  @override
  @JsonKey(name: "stats")
  final UserStats stats;
  @override
  @JsonKey(name: "role")
  final String role;
  @override
  @JsonKey(name: "created_at")
  final DateTime? createdAt;
  @override
  @JsonKey(name: "last_login_at")
  final DateTime? lastLoginAt;
  @override
  final String? photo;

  /// Create a copy of UserData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UserDataCopyWith<_UserData> get copyWith =>
      __$UserDataCopyWithImpl<_UserData>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$UserDataToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UserData &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.isOnline, isOnline) ||
                other.isOnline == isOnline) &&
            (identical(other.stats, stats) || other.stats == stats) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.lastLoginAt, lastLoginAt) ||
                other.lastLoginAt == lastLoginAt) &&
            (identical(other.photo, photo) || other.photo == photo));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, name, email, isActive,
      isOnline, stats, role, createdAt, lastLoginAt, photo);

  @override
  String toString() {
    return 'UserData(id: $id, name: $name, email: $email, isActive: $isActive, isOnline: $isOnline, stats: $stats, role: $role, createdAt: $createdAt, lastLoginAt: $lastLoginAt, photo: $photo)';
  }
}

/// @nodoc
abstract mixin class _$UserDataCopyWith<$Res>
    implements $UserDataCopyWith<$Res> {
  factory _$UserDataCopyWith(_UserData value, $Res Function(_UserData) _then) =
      __$UserDataCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "id") int id,
      @JsonKey(name: "name") String name,
      @JsonKey(name: "email") String email,
      @JsonKey(name: "is_active") bool isActive,
      @JsonKey(name: "is_online") bool isOnline,
      @JsonKey(name: "stats") UserStats stats,
      @JsonKey(name: "role") String role,
      @JsonKey(name: "created_at") DateTime? createdAt,
      @JsonKey(name: "last_login_at") DateTime? lastLoginAt,
      String? photo});

  @override
  $UserStatsCopyWith<$Res> get stats;
}

/// @nodoc
class __$UserDataCopyWithImpl<$Res> implements _$UserDataCopyWith<$Res> {
  __$UserDataCopyWithImpl(this._self, this._then);

  final _UserData _self;
  final $Res Function(_UserData) _then;

  /// Create a copy of UserData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? email = null,
    Object? isActive = null,
    Object? isOnline = null,
    Object? stats = null,
    Object? role = null,
    Object? createdAt = freezed,
    Object? lastLoginAt = freezed,
    Object? photo = freezed,
  }) {
    return _then(_UserData(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      isActive: null == isActive
          ? _self.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      isOnline: null == isOnline
          ? _self.isOnline
          : isOnline // ignore: cast_nullable_to_non_nullable
              as bool,
      stats: null == stats
          ? _self.stats
          : stats // ignore: cast_nullable_to_non_nullable
              as UserStats,
      role: null == role
          ? _self.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: freezed == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      lastLoginAt: freezed == lastLoginAt
          ? _self.lastLoginAt
          : lastLoginAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      photo: freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of UserData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserStatsCopyWith<$Res> get stats {
    return $UserStatsCopyWith<$Res>(_self.stats, (value) {
      return _then(_self.copyWith(stats: value));
    });
  }
}

/// @nodoc
mixin _$UserStats {
  @JsonKey(name: "co2_kg")
  double get co2Kg;
  @JsonKey(name: "ch4_kg")
  double get ch4Kg;
  @JsonKey(name: "n2o_kg")
  double get n2oKg;
  @JsonKey(name: "distance_km")
  double get distanceKm;
  @JsonKey(name: "eco_score_pct")
  double get ecoScorePct;
  @JsonKey(name: "vehicle_count")
  int get vehicleCount;
  @JsonKey(name: "trip_count")
  int get tripCount;

  /// Create a copy of UserStats
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserStatsCopyWith<UserStats> get copyWith =>
      _$UserStatsCopyWithImpl<UserStats>(this as UserStats, _$identity);

  /// Serializes this UserStats to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserStats &&
            (identical(other.co2Kg, co2Kg) || other.co2Kg == co2Kg) &&
            (identical(other.ch4Kg, ch4Kg) || other.ch4Kg == ch4Kg) &&
            (identical(other.n2oKg, n2oKg) || other.n2oKg == n2oKg) &&
            (identical(other.distanceKm, distanceKm) ||
                other.distanceKm == distanceKm) &&
            (identical(other.ecoScorePct, ecoScorePct) ||
                other.ecoScorePct == ecoScorePct) &&
            (identical(other.vehicleCount, vehicleCount) ||
                other.vehicleCount == vehicleCount) &&
            (identical(other.tripCount, tripCount) ||
                other.tripCount == tripCount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, co2Kg, ch4Kg, n2oKg, distanceKm,
      ecoScorePct, vehicleCount, tripCount);

  @override
  String toString() {
    return 'UserStats(co2Kg: $co2Kg, ch4Kg: $ch4Kg, n2oKg: $n2oKg, distanceKm: $distanceKm, ecoScorePct: $ecoScorePct, vehicleCount: $vehicleCount, tripCount: $tripCount)';
  }
}

/// @nodoc
abstract mixin class $UserStatsCopyWith<$Res> {
  factory $UserStatsCopyWith(UserStats value, $Res Function(UserStats) _then) =
      _$UserStatsCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "co2_kg") double co2Kg,
      @JsonKey(name: "ch4_kg") double ch4Kg,
      @JsonKey(name: "n2o_kg") double n2oKg,
      @JsonKey(name: "distance_km") double distanceKm,
      @JsonKey(name: "eco_score_pct") double ecoScorePct,
      @JsonKey(name: "vehicle_count") int vehicleCount,
      @JsonKey(name: "trip_count") int tripCount});
}

/// @nodoc
class _$UserStatsCopyWithImpl<$Res> implements $UserStatsCopyWith<$Res> {
  _$UserStatsCopyWithImpl(this._self, this._then);

  final UserStats _self;
  final $Res Function(UserStats) _then;

  /// Create a copy of UserStats
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? co2Kg = null,
    Object? ch4Kg = null,
    Object? n2oKg = null,
    Object? distanceKm = null,
    Object? ecoScorePct = null,
    Object? vehicleCount = null,
    Object? tripCount = null,
  }) {
    return _then(_self.copyWith(
      co2Kg: null == co2Kg
          ? _self.co2Kg
          : co2Kg // ignore: cast_nullable_to_non_nullable
              as double,
      ch4Kg: null == ch4Kg
          ? _self.ch4Kg
          : ch4Kg // ignore: cast_nullable_to_non_nullable
              as double,
      n2oKg: null == n2oKg
          ? _self.n2oKg
          : n2oKg // ignore: cast_nullable_to_non_nullable
              as double,
      distanceKm: null == distanceKm
          ? _self.distanceKm
          : distanceKm // ignore: cast_nullable_to_non_nullable
              as double,
      ecoScorePct: null == ecoScorePct
          ? _self.ecoScorePct
          : ecoScorePct // ignore: cast_nullable_to_non_nullable
              as double,
      vehicleCount: null == vehicleCount
          ? _self.vehicleCount
          : vehicleCount // ignore: cast_nullable_to_non_nullable
              as int,
      tripCount: null == tripCount
          ? _self.tripCount
          : tripCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [UserStats].
extension UserStatsPatterns on UserStats {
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
    TResult Function(_UserStats value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserStats() when $default != null:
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
    TResult Function(_UserStats value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserStats():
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
    TResult? Function(_UserStats value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserStats() when $default != null:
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
            @JsonKey(name: "co2_kg") double co2Kg,
            @JsonKey(name: "ch4_kg") double ch4Kg,
            @JsonKey(name: "n2o_kg") double n2oKg,
            @JsonKey(name: "distance_km") double distanceKm,
            @JsonKey(name: "eco_score_pct") double ecoScorePct,
            @JsonKey(name: "vehicle_count") int vehicleCount,
            @JsonKey(name: "trip_count") int tripCount)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserStats() when $default != null:
        return $default(_that.co2Kg, _that.ch4Kg, _that.n2oKg, _that.distanceKm,
            _that.ecoScorePct, _that.vehicleCount, _that.tripCount);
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
            @JsonKey(name: "co2_kg") double co2Kg,
            @JsonKey(name: "ch4_kg") double ch4Kg,
            @JsonKey(name: "n2o_kg") double n2oKg,
            @JsonKey(name: "distance_km") double distanceKm,
            @JsonKey(name: "eco_score_pct") double ecoScorePct,
            @JsonKey(name: "vehicle_count") int vehicleCount,
            @JsonKey(name: "trip_count") int tripCount)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserStats():
        return $default(_that.co2Kg, _that.ch4Kg, _that.n2oKg, _that.distanceKm,
            _that.ecoScorePct, _that.vehicleCount, _that.tripCount);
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
            @JsonKey(name: "co2_kg") double co2Kg,
            @JsonKey(name: "ch4_kg") double ch4Kg,
            @JsonKey(name: "n2o_kg") double n2oKg,
            @JsonKey(name: "distance_km") double distanceKm,
            @JsonKey(name: "eco_score_pct") double ecoScorePct,
            @JsonKey(name: "vehicle_count") int vehicleCount,
            @JsonKey(name: "trip_count") int tripCount)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserStats() when $default != null:
        return $default(_that.co2Kg, _that.ch4Kg, _that.n2oKg, _that.distanceKm,
            _that.ecoScorePct, _that.vehicleCount, _that.tripCount);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _UserStats implements UserStats {
  const _UserStats(
      {@JsonKey(name: "co2_kg") required this.co2Kg,
      @JsonKey(name: "ch4_kg") required this.ch4Kg,
      @JsonKey(name: "n2o_kg") required this.n2oKg,
      @JsonKey(name: "distance_km") required this.distanceKm,
      @JsonKey(name: "eco_score_pct") required this.ecoScorePct,
      @JsonKey(name: "vehicle_count") required this.vehicleCount,
      @JsonKey(name: "trip_count") required this.tripCount});
  factory _UserStats.fromJson(Map<String, dynamic> json) =>
      _$UserStatsFromJson(json);

  @override
  @JsonKey(name: "co2_kg")
  final double co2Kg;
  @override
  @JsonKey(name: "ch4_kg")
  final double ch4Kg;
  @override
  @JsonKey(name: "n2o_kg")
  final double n2oKg;
  @override
  @JsonKey(name: "distance_km")
  final double distanceKm;
  @override
  @JsonKey(name: "eco_score_pct")
  final double ecoScorePct;
  @override
  @JsonKey(name: "vehicle_count")
  final int vehicleCount;
  @override
  @JsonKey(name: "trip_count")
  final int tripCount;

  /// Create a copy of UserStats
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UserStatsCopyWith<_UserStats> get copyWith =>
      __$UserStatsCopyWithImpl<_UserStats>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$UserStatsToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UserStats &&
            (identical(other.co2Kg, co2Kg) || other.co2Kg == co2Kg) &&
            (identical(other.ch4Kg, ch4Kg) || other.ch4Kg == ch4Kg) &&
            (identical(other.n2oKg, n2oKg) || other.n2oKg == n2oKg) &&
            (identical(other.distanceKm, distanceKm) ||
                other.distanceKm == distanceKm) &&
            (identical(other.ecoScorePct, ecoScorePct) ||
                other.ecoScorePct == ecoScorePct) &&
            (identical(other.vehicleCount, vehicleCount) ||
                other.vehicleCount == vehicleCount) &&
            (identical(other.tripCount, tripCount) ||
                other.tripCount == tripCount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, co2Kg, ch4Kg, n2oKg, distanceKm,
      ecoScorePct, vehicleCount, tripCount);

  @override
  String toString() {
    return 'UserStats(co2Kg: $co2Kg, ch4Kg: $ch4Kg, n2oKg: $n2oKg, distanceKm: $distanceKm, ecoScorePct: $ecoScorePct, vehicleCount: $vehicleCount, tripCount: $tripCount)';
  }
}

/// @nodoc
abstract mixin class _$UserStatsCopyWith<$Res>
    implements $UserStatsCopyWith<$Res> {
  factory _$UserStatsCopyWith(
          _UserStats value, $Res Function(_UserStats) _then) =
      __$UserStatsCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "co2_kg") double co2Kg,
      @JsonKey(name: "ch4_kg") double ch4Kg,
      @JsonKey(name: "n2o_kg") double n2oKg,
      @JsonKey(name: "distance_km") double distanceKm,
      @JsonKey(name: "eco_score_pct") double ecoScorePct,
      @JsonKey(name: "vehicle_count") int vehicleCount,
      @JsonKey(name: "trip_count") int tripCount});
}

/// @nodoc
class __$UserStatsCopyWithImpl<$Res> implements _$UserStatsCopyWith<$Res> {
  __$UserStatsCopyWithImpl(this._self, this._then);

  final _UserStats _self;
  final $Res Function(_UserStats) _then;

  /// Create a copy of UserStats
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? co2Kg = null,
    Object? ch4Kg = null,
    Object? n2oKg = null,
    Object? distanceKm = null,
    Object? ecoScorePct = null,
    Object? vehicleCount = null,
    Object? tripCount = null,
  }) {
    return _then(_UserStats(
      co2Kg: null == co2Kg
          ? _self.co2Kg
          : co2Kg // ignore: cast_nullable_to_non_nullable
              as double,
      ch4Kg: null == ch4Kg
          ? _self.ch4Kg
          : ch4Kg // ignore: cast_nullable_to_non_nullable
              as double,
      n2oKg: null == n2oKg
          ? _self.n2oKg
          : n2oKg // ignore: cast_nullable_to_non_nullable
              as double,
      distanceKm: null == distanceKm
          ? _self.distanceKm
          : distanceKm // ignore: cast_nullable_to_non_nullable
              as double,
      ecoScorePct: null == ecoScorePct
          ? _self.ecoScorePct
          : ecoScorePct // ignore: cast_nullable_to_non_nullable
              as double,
      vehicleCount: null == vehicleCount
          ? _self.vehicleCount
          : vehicleCount // ignore: cast_nullable_to_non_nullable
              as int,
      tripCount: null == tripCount
          ? _self.tripCount
          : tripCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

// dart format on
