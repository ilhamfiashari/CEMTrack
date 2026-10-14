// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'about_app_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AboutAppModelResponse {
  bool get success;
  String get message;
  AboutAppData get data;

  /// Create a copy of AboutAppModelResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AboutAppModelResponseCopyWith<AboutAppModelResponse> get copyWith =>
      _$AboutAppModelResponseCopyWithImpl<AboutAppModelResponse>(
          this as AboutAppModelResponse, _$identity);

  /// Serializes this AboutAppModelResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AboutAppModelResponse &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.data, data) || other.data == data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, success, message, data);

  @override
  String toString() {
    return 'AboutAppModelResponse(success: $success, message: $message, data: $data)';
  }
}

/// @nodoc
abstract mixin class $AboutAppModelResponseCopyWith<$Res> {
  factory $AboutAppModelResponseCopyWith(AboutAppModelResponse value,
          $Res Function(AboutAppModelResponse) _then) =
      _$AboutAppModelResponseCopyWithImpl;
  @useResult
  $Res call({bool success, String message, AboutAppData data});

  $AboutAppDataCopyWith<$Res> get data;
}

/// @nodoc
class _$AboutAppModelResponseCopyWithImpl<$Res>
    implements $AboutAppModelResponseCopyWith<$Res> {
  _$AboutAppModelResponseCopyWithImpl(this._self, this._then);

  final AboutAppModelResponse _self;
  final $Res Function(AboutAppModelResponse) _then;

  /// Create a copy of AboutAppModelResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = null,
  }) {
    return _then(_self.copyWith(
      success: null == success
          ? _self.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      data: null == data
          ? _self.data
          : data // ignore: cast_nullable_to_non_nullable
              as AboutAppData,
    ));
  }

  /// Create a copy of AboutAppModelResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AboutAppDataCopyWith<$Res> get data {
    return $AboutAppDataCopyWith<$Res>(_self.data, (value) {
      return _then(_self.copyWith(data: value));
    });
  }
}

/// Adds pattern-matching-related methods to [AboutAppModelResponse].
extension AboutAppModelResponsePatterns on AboutAppModelResponse {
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
    TResult Function(_AboutAppModelResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AboutAppModelResponse() when $default != null:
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
    TResult Function(_AboutAppModelResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutAppModelResponse():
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
    TResult? Function(_AboutAppModelResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutAppModelResponse() when $default != null:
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
    TResult Function(bool success, String message, AboutAppData data)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AboutAppModelResponse() when $default != null:
        return $default(_that.success, _that.message, _that.data);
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
    TResult Function(bool success, String message, AboutAppData data) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutAppModelResponse():
        return $default(_that.success, _that.message, _that.data);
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
    TResult? Function(bool success, String message, AboutAppData data)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutAppModelResponse() when $default != null:
        return $default(_that.success, _that.message, _that.data);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _AboutAppModelResponse implements AboutAppModelResponse {
  const _AboutAppModelResponse(
      {required this.success, required this.message, required this.data});
  factory _AboutAppModelResponse.fromJson(Map<String, dynamic> json) =>
      _$AboutAppModelResponseFromJson(json);

  @override
  final bool success;
  @override
  final String message;
  @override
  final AboutAppData data;

  /// Create a copy of AboutAppModelResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AboutAppModelResponseCopyWith<_AboutAppModelResponse> get copyWith =>
      __$AboutAppModelResponseCopyWithImpl<_AboutAppModelResponse>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AboutAppModelResponseToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AboutAppModelResponse &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.data, data) || other.data == data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, success, message, data);

  @override
  String toString() {
    return 'AboutAppModelResponse(success: $success, message: $message, data: $data)';
  }
}

/// @nodoc
abstract mixin class _$AboutAppModelResponseCopyWith<$Res>
    implements $AboutAppModelResponseCopyWith<$Res> {
  factory _$AboutAppModelResponseCopyWith(_AboutAppModelResponse value,
          $Res Function(_AboutAppModelResponse) _then) =
      __$AboutAppModelResponseCopyWithImpl;
  @override
  @useResult
  $Res call({bool success, String message, AboutAppData data});

  @override
  $AboutAppDataCopyWith<$Res> get data;
}

/// @nodoc
class __$AboutAppModelResponseCopyWithImpl<$Res>
    implements _$AboutAppModelResponseCopyWith<$Res> {
  __$AboutAppModelResponseCopyWithImpl(this._self, this._then);

  final _AboutAppModelResponse _self;
  final $Res Function(_AboutAppModelResponse) _then;

  /// Create a copy of AboutAppModelResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = null,
  }) {
    return _then(_AboutAppModelResponse(
      success: null == success
          ? _self.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      data: null == data
          ? _self.data
          : data // ignore: cast_nullable_to_non_nullable
              as AboutAppData,
    ));
  }

  /// Create a copy of AboutAppModelResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AboutAppDataCopyWith<$Res> get data {
    return $AboutAppDataCopyWith<$Res>(_self.data, (value) {
      return _then(_self.copyWith(data: value));
    });
  }
}

/// @nodoc
mixin _$AboutAppData {
  int get id;
  @JsonKey(name: 'app_name')
  String get appName;
  String get version;
  String get description;
  @JsonKey(name: 'created_at')
  String get createdAt;
  @JsonKey(name: 'updated_at')
  String get updatedAt;

  /// Create a copy of AboutAppData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AboutAppDataCopyWith<AboutAppData> get copyWith =>
      _$AboutAppDataCopyWithImpl<AboutAppData>(
          this as AboutAppData, _$identity);

  /// Serializes this AboutAppData to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AboutAppData &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.appName, appName) || other.appName == appName) &&
            (identical(other.version, version) || other.version == version) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, id, appName, version, description, createdAt, updatedAt);

  @override
  String toString() {
    return 'AboutAppData(id: $id, appName: $appName, version: $version, description: $description, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}

/// @nodoc
abstract mixin class $AboutAppDataCopyWith<$Res> {
  factory $AboutAppDataCopyWith(
          AboutAppData value, $Res Function(AboutAppData) _then) =
      _$AboutAppDataCopyWithImpl;
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'app_name') String appName,
      String version,
      String description,
      @JsonKey(name: 'created_at') String createdAt,
      @JsonKey(name: 'updated_at') String updatedAt});
}

/// @nodoc
class _$AboutAppDataCopyWithImpl<$Res> implements $AboutAppDataCopyWith<$Res> {
  _$AboutAppDataCopyWithImpl(this._self, this._then);

  final AboutAppData _self;
  final $Res Function(AboutAppData) _then;

  /// Create a copy of AboutAppData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? appName = null,
    Object? version = null,
    Object? description = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      appName: null == appName
          ? _self.appName
          : appName // ignore: cast_nullable_to_non_nullable
              as String,
      version: null == version
          ? _self.version
          : version // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String,
      updatedAt: null == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [AboutAppData].
extension AboutAppDataPatterns on AboutAppData {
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
    TResult Function(_AboutAppData value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AboutAppData() when $default != null:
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
    TResult Function(_AboutAppData value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutAppData():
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
    TResult? Function(_AboutAppData value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutAppData() when $default != null:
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
            @JsonKey(name: 'app_name') String appName,
            String version,
            String description,
            @JsonKey(name: 'created_at') String createdAt,
            @JsonKey(name: 'updated_at') String updatedAt)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AboutAppData() when $default != null:
        return $default(_that.id, _that.appName, _that.version,
            _that.description, _that.createdAt, _that.updatedAt);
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
            @JsonKey(name: 'app_name') String appName,
            String version,
            String description,
            @JsonKey(name: 'created_at') String createdAt,
            @JsonKey(name: 'updated_at') String updatedAt)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutAppData():
        return $default(_that.id, _that.appName, _that.version,
            _that.description, _that.createdAt, _that.updatedAt);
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
            @JsonKey(name: 'app_name') String appName,
            String version,
            String description,
            @JsonKey(name: 'created_at') String createdAt,
            @JsonKey(name: 'updated_at') String updatedAt)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutAppData() when $default != null:
        return $default(_that.id, _that.appName, _that.version,
            _that.description, _that.createdAt, _that.updatedAt);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _AboutAppData implements AboutAppData {
  const _AboutAppData(
      {required this.id,
      @JsonKey(name: 'app_name') required this.appName,
      required this.version,
      required this.description,
      @JsonKey(name: 'created_at') required this.createdAt,
      @JsonKey(name: 'updated_at') required this.updatedAt});
  factory _AboutAppData.fromJson(Map<String, dynamic> json) =>
      _$AboutAppDataFromJson(json);

  @override
  final int id;
  @override
  @JsonKey(name: 'app_name')
  final String appName;
  @override
  final String version;
  @override
  final String description;
  @override
  @JsonKey(name: 'created_at')
  final String createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final String updatedAt;

  /// Create a copy of AboutAppData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AboutAppDataCopyWith<_AboutAppData> get copyWith =>
      __$AboutAppDataCopyWithImpl<_AboutAppData>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AboutAppDataToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AboutAppData &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.appName, appName) || other.appName == appName) &&
            (identical(other.version, version) || other.version == version) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, id, appName, version, description, createdAt, updatedAt);

  @override
  String toString() {
    return 'AboutAppData(id: $id, appName: $appName, version: $version, description: $description, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}

/// @nodoc
abstract mixin class _$AboutAppDataCopyWith<$Res>
    implements $AboutAppDataCopyWith<$Res> {
  factory _$AboutAppDataCopyWith(
          _AboutAppData value, $Res Function(_AboutAppData) _then) =
      __$AboutAppDataCopyWithImpl;
  @override
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'app_name') String appName,
      String version,
      String description,
      @JsonKey(name: 'created_at') String createdAt,
      @JsonKey(name: 'updated_at') String updatedAt});
}

/// @nodoc
class __$AboutAppDataCopyWithImpl<$Res>
    implements _$AboutAppDataCopyWith<$Res> {
  __$AboutAppDataCopyWithImpl(this._self, this._then);

  final _AboutAppData _self;
  final $Res Function(_AboutAppData) _then;

  /// Create a copy of AboutAppData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? appName = null,
    Object? version = null,
    Object? description = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_AboutAppData(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      appName: null == appName
          ? _self.appName
          : appName // ignore: cast_nullable_to_non_nullable
              as String,
      version: null == version
          ? _self.version
          : version // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String,
      updatedAt: null == updatedAt
          ? _self.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

// dart format on
