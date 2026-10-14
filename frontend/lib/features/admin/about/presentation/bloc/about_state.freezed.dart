// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'about_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AboutState {
  bool get isLoading;
  bool get isUpdateSuccess;
  AboutData? get data;
  String? get errorMessage;

  /// Create a copy of AboutState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AboutStateCopyWith<AboutState> get copyWith =>
      _$AboutStateCopyWithImpl<AboutState>(this as AboutState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AboutState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isUpdateSuccess, isUpdateSuccess) ||
                other.isUpdateSuccess == isUpdateSuccess) &&
            (identical(other.data, data) || other.data == data) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, isLoading, isUpdateSuccess, data, errorMessage);

  @override
  String toString() {
    return 'AboutState(isLoading: $isLoading, isUpdateSuccess: $isUpdateSuccess, data: $data, errorMessage: $errorMessage)';
  }
}

/// @nodoc
abstract mixin class $AboutStateCopyWith<$Res> {
  factory $AboutStateCopyWith(
          AboutState value, $Res Function(AboutState) _then) =
      _$AboutStateCopyWithImpl;
  @useResult
  $Res call(
      {bool isLoading,
      bool isUpdateSuccess,
      AboutData? data,
      String? errorMessage});

  $AboutDataCopyWith<$Res>? get data;
}

/// @nodoc
class _$AboutStateCopyWithImpl<$Res> implements $AboutStateCopyWith<$Res> {
  _$AboutStateCopyWithImpl(this._self, this._then);

  final AboutState _self;
  final $Res Function(AboutState) _then;

  /// Create a copy of AboutState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isUpdateSuccess = null,
    Object? data = freezed,
    Object? errorMessage = freezed,
  }) {
    return _then(_self.copyWith(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isUpdateSuccess: null == isUpdateSuccess
          ? _self.isUpdateSuccess
          : isUpdateSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      data: freezed == data
          ? _self.data
          : data // ignore: cast_nullable_to_non_nullable
              as AboutData?,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of AboutState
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

/// Adds pattern-matching-related methods to [AboutState].
extension AboutStatePatterns on AboutState {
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
    TResult Function(_AboutState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AboutState() when $default != null:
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
    TResult Function(_AboutState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutState():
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
    TResult? Function(_AboutState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutState() when $default != null:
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
    TResult Function(bool isLoading, bool isUpdateSuccess, AboutData? data,
            String? errorMessage)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AboutState() when $default != null:
        return $default(_that.isLoading, _that.isUpdateSuccess, _that.data,
            _that.errorMessage);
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
    TResult Function(bool isLoading, bool isUpdateSuccess, AboutData? data,
            String? errorMessage)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutState():
        return $default(_that.isLoading, _that.isUpdateSuccess, _that.data,
            _that.errorMessage);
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
    TResult? Function(bool isLoading, bool isUpdateSuccess, AboutData? data,
            String? errorMessage)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AboutState() when $default != null:
        return $default(_that.isLoading, _that.isUpdateSuccess, _that.data,
            _that.errorMessage);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _AboutState implements AboutState {
  const _AboutState(
      {this.isLoading = false,
      this.isUpdateSuccess = false,
      this.data,
      this.errorMessage});

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isUpdateSuccess;
  @override
  final AboutData? data;
  @override
  final String? errorMessage;

  /// Create a copy of AboutState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AboutStateCopyWith<_AboutState> get copyWith =>
      __$AboutStateCopyWithImpl<_AboutState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AboutState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isUpdateSuccess, isUpdateSuccess) ||
                other.isUpdateSuccess == isUpdateSuccess) &&
            (identical(other.data, data) || other.data == data) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, isLoading, isUpdateSuccess, data, errorMessage);

  @override
  String toString() {
    return 'AboutState(isLoading: $isLoading, isUpdateSuccess: $isUpdateSuccess, data: $data, errorMessage: $errorMessage)';
  }
}

/// @nodoc
abstract mixin class _$AboutStateCopyWith<$Res>
    implements $AboutStateCopyWith<$Res> {
  factory _$AboutStateCopyWith(
          _AboutState value, $Res Function(_AboutState) _then) =
      __$AboutStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool isUpdateSuccess,
      AboutData? data,
      String? errorMessage});

  @override
  $AboutDataCopyWith<$Res>? get data;
}

/// @nodoc
class __$AboutStateCopyWithImpl<$Res> implements _$AboutStateCopyWith<$Res> {
  __$AboutStateCopyWithImpl(this._self, this._then);

  final _AboutState _self;
  final $Res Function(_AboutState) _then;

  /// Create a copy of AboutState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? isLoading = null,
    Object? isUpdateSuccess = null,
    Object? data = freezed,
    Object? errorMessage = freezed,
  }) {
    return _then(_AboutState(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isUpdateSuccess: null == isUpdateSuccess
          ? _self.isUpdateSuccess
          : isUpdateSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      data: freezed == data
          ? _self.data
          : data // ignore: cast_nullable_to_non_nullable
              as AboutData?,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of AboutState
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
