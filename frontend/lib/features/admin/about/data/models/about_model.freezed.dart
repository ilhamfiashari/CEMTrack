// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'about_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AboutData {
  int get id;
  @JsonKey(name: 'app_name')
  String get appName;
  String get version;
  String get description;

  /// Create a copy of AboutData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AboutDataCopyWith<AboutData> get copyWith =>
      _$AboutDataCopyWithImpl<AboutData>(this as AboutData, _$identity);

  /// Serializes this AboutData to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AboutData &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.appName, appName) || other.appName == appName) &&
            (identical(other.version, version) || other.version == version) &&
            (identical(other.description, description) ||
                other.description == description));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, appName, version, description);

  @override
  String toString() {
    return 'AboutData(id: $id, appName: $appName, version: $version, description: $description)';
  }
}

/// @nodoc
abstract mixin class $AboutDataCopyWith<$Res> {
  factory $AboutDataCopyWith(AboutData value, $Res Function(AboutData) _then) =
      _$AboutDataCopyWithImpl;
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'app_name') String appName,
      String version,
      String description});
}

/// @nodoc
class _$AboutDataCopyWithImpl<$Res> implements $AboutDataCopyWith<$Res> {
  _$AboutDataCopyWithImpl(this._self, this._then);

  final AboutData _self;
  final $Res Function(AboutData) _then;

  /// Create a copy of AboutData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? appName = null,
    Object? version = null,
    Object? description = null,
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
    ));
  }
}

/// Adds pattern-matching-related methods to [AboutData].
extension AboutDataPatterns on AboutData {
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
    TResult Function(_AboutData value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AboutData() when $default != null:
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
    TResult Function(_AboutData value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutData():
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
    TResult? Function(_AboutData value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutData() when $default != null:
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
    TResult Function(int id, @JsonKey(name: 'app_name') String appName,
            String version, String description)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AboutData() when $default != null:
        return $default(
            _that.id, _that.appName, _that.version, _that.description);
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
    TResult Function(int id, @JsonKey(name: 'app_name') String appName,
            String version, String description)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutData():
        return $default(
            _that.id, _that.appName, _that.version, _that.description);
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
    TResult? Function(int id, @JsonKey(name: 'app_name') String appName,
            String version, String description)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutData() when $default != null:
        return $default(
            _that.id, _that.appName, _that.version, _that.description);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _AboutData implements AboutData {
  const _AboutData(
      {required this.id,
      @JsonKey(name: 'app_name') required this.appName,
      required this.version,
      required this.description});
  factory _AboutData.fromJson(Map<String, dynamic> json) =>
      _$AboutDataFromJson(json);

  @override
  final int id;
  @override
  @JsonKey(name: 'app_name')
  final String appName;
  @override
  final String version;
  @override
  final String description;

  /// Create a copy of AboutData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AboutDataCopyWith<_AboutData> get copyWith =>
      __$AboutDataCopyWithImpl<_AboutData>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AboutDataToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AboutData &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.appName, appName) || other.appName == appName) &&
            (identical(other.version, version) || other.version == version) &&
            (identical(other.description, description) ||
                other.description == description));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, appName, version, description);

  @override
  String toString() {
    return 'AboutData(id: $id, appName: $appName, version: $version, description: $description)';
  }
}

/// @nodoc
abstract mixin class _$AboutDataCopyWith<$Res>
    implements $AboutDataCopyWith<$Res> {
  factory _$AboutDataCopyWith(
          _AboutData value, $Res Function(_AboutData) _then) =
      __$AboutDataCopyWithImpl;
  @override
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'app_name') String appName,
      String version,
      String description});
}

/// @nodoc
class __$AboutDataCopyWithImpl<$Res> implements _$AboutDataCopyWith<$Res> {
  __$AboutDataCopyWithImpl(this._self, this._then);

  final _AboutData _self;
  final $Res Function(_AboutData) _then;

  /// Create a copy of AboutData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? appName = null,
    Object? version = null,
    Object? description = null,
  }) {
    return _then(_AboutData(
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
    ));
  }
}

/// @nodoc
mixin _$AboutResponse {
  bool get success;
  String get message;
  AboutData? get data;

  /// Create a copy of AboutResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AboutResponseCopyWith<AboutResponse> get copyWith =>
      _$AboutResponseCopyWithImpl<AboutResponse>(
          this as AboutResponse, _$identity);

  /// Serializes this AboutResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AboutResponse &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.data, data) || other.data == data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, success, message, data);

  @override
  String toString() {
    return 'AboutResponse(success: $success, message: $message, data: $data)';
  }
}

/// @nodoc
abstract mixin class $AboutResponseCopyWith<$Res> {
  factory $AboutResponseCopyWith(
          AboutResponse value, $Res Function(AboutResponse) _then) =
      _$AboutResponseCopyWithImpl;
  @useResult
  $Res call({bool success, String message, AboutData? data});

  $AboutDataCopyWith<$Res>? get data;
}

/// @nodoc
class _$AboutResponseCopyWithImpl<$Res>
    implements $AboutResponseCopyWith<$Res> {
  _$AboutResponseCopyWithImpl(this._self, this._then);

  final AboutResponse _self;
  final $Res Function(AboutResponse) _then;

  /// Create a copy of AboutResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = freezed,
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
      data: freezed == data
          ? _self.data
          : data // ignore: cast_nullable_to_non_nullable
              as AboutData?,
    ));
  }

  /// Create a copy of AboutResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AboutDataCopyWith<$Res>? get data {
    if (_self.data == null) {
      return null;
    }

    return $AboutDataCopyWith<$Res>(_self.data!, (value) {
      return _then(_self.copyWith(data: value));
    });
  }
}

/// Adds pattern-matching-related methods to [AboutResponse].
extension AboutResponsePatterns on AboutResponse {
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
    TResult Function(_AboutResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AboutResponse() when $default != null:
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
    TResult Function(_AboutResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutResponse():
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
    TResult? Function(_AboutResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutResponse() when $default != null:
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
    TResult Function(bool success, String message, AboutData? data)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AboutResponse() when $default != null:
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
    TResult Function(bool success, String message, AboutData? data) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutResponse():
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
    TResult? Function(bool success, String message, AboutData? data)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutResponse() when $default != null:
        return $default(_that.success, _that.message, _that.data);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _AboutResponse implements AboutResponse {
  const _AboutResponse(
      {required this.success, required this.message, this.data});
  factory _AboutResponse.fromJson(Map<String, dynamic> json) =>
      _$AboutResponseFromJson(json);

  @override
  final bool success;
  @override
  final String message;
  @override
  final AboutData? data;

  /// Create a copy of AboutResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AboutResponseCopyWith<_AboutResponse> get copyWith =>
      __$AboutResponseCopyWithImpl<_AboutResponse>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AboutResponseToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AboutResponse &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.data, data) || other.data == data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, success, message, data);

  @override
  String toString() {
    return 'AboutResponse(success: $success, message: $message, data: $data)';
  }
}

/// @nodoc
abstract mixin class _$AboutResponseCopyWith<$Res>
    implements $AboutResponseCopyWith<$Res> {
  factory _$AboutResponseCopyWith(
          _AboutResponse value, $Res Function(_AboutResponse) _then) =
      __$AboutResponseCopyWithImpl;
  @override
  @useResult
  $Res call({bool success, String message, AboutData? data});

  @override
  $AboutDataCopyWith<$Res>? get data;
}

/// @nodoc
class __$AboutResponseCopyWithImpl<$Res>
    implements _$AboutResponseCopyWith<$Res> {
  __$AboutResponseCopyWithImpl(this._self, this._then);

  final _AboutResponse _self;
  final $Res Function(_AboutResponse) _then;

  /// Create a copy of AboutResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = freezed,
  }) {
    return _then(_AboutResponse(
      success: null == success
          ? _self.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      data: freezed == data
          ? _self.data
          : data // ignore: cast_nullable_to_non_nullable
              as AboutData?,
    ));
  }

  /// Create a copy of AboutResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AboutDataCopyWith<$Res>? get data {
    if (_self.data == null) {
      return null;
    }

    return $AboutDataCopyWith<$Res>(_self.data!, (value) {
      return _then(_self.copyWith(data: value));
    });
  }
}

// dart format on
