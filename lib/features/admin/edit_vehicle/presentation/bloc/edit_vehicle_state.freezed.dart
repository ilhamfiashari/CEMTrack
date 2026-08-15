// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'edit_vehicle_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EditVehicleState {
  bool get isLoading;
  bool get isEditSuccess;
  VehicleDetailData? get vehicls;
  String? get errorMessage;

  /// Create a copy of EditVehicleState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $EditVehicleStateCopyWith<EditVehicleState> get copyWith =>
      _$EditVehicleStateCopyWithImpl<EditVehicleState>(
          this as EditVehicleState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is EditVehicleState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isEditSuccess, isEditSuccess) ||
                other.isEditSuccess == isEditSuccess) &&
            (identical(other.vehicls, vehicls) || other.vehicls == vehicls) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, isLoading, isEditSuccess, vehicls, errorMessage);

  @override
  String toString() {
    return 'EditVehicleState(isLoading: $isLoading, isEditSuccess: $isEditSuccess, vehicls: $vehicls, errorMessage: $errorMessage)';
  }
}

/// @nodoc
abstract mixin class $EditVehicleStateCopyWith<$Res> {
  factory $EditVehicleStateCopyWith(
          EditVehicleState value, $Res Function(EditVehicleState) _then) =
      _$EditVehicleStateCopyWithImpl;
  @useResult
  $Res call(
      {bool isLoading,
      bool isEditSuccess,
      VehicleDetailData? vehicls,
      String? errorMessage});

  $VehicleDetailDataCopyWith<$Res>? get vehicls;
}

/// @nodoc
class _$EditVehicleStateCopyWithImpl<$Res>
    implements $EditVehicleStateCopyWith<$Res> {
  _$EditVehicleStateCopyWithImpl(this._self, this._then);

  final EditVehicleState _self;
  final $Res Function(EditVehicleState) _then;

  /// Create a copy of EditVehicleState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isEditSuccess = null,
    Object? vehicls = freezed,
    Object? errorMessage = freezed,
  }) {
    return _then(_self.copyWith(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isEditSuccess: null == isEditSuccess
          ? _self.isEditSuccess
          : isEditSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      vehicls: freezed == vehicls
          ? _self.vehicls
          : vehicls // ignore: cast_nullable_to_non_nullable
              as VehicleDetailData?,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of EditVehicleState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VehicleDetailDataCopyWith<$Res>? get vehicls {
    if (_self.vehicls == null) {
      return null;
    }

    return $VehicleDetailDataCopyWith<$Res>(_self.vehicls!, (value) {
      return _then(_self.copyWith(vehicls: value));
    });
  }
}

/// Adds pattern-matching-related methods to [EditVehicleState].
extension EditVehicleStatePatterns on EditVehicleState {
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
    TResult Function(_EditVehicleState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _EditVehicleState() when $default != null:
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
    TResult Function(_EditVehicleState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EditVehicleState():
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
    TResult? Function(_EditVehicleState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EditVehicleState() when $default != null:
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
    TResult Function(bool isLoading, bool isEditSuccess,
            VehicleDetailData? vehicls, String? errorMessage)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _EditVehicleState() when $default != null:
        return $default(_that.isLoading, _that.isEditSuccess, _that.vehicls,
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
    TResult Function(bool isLoading, bool isEditSuccess,
            VehicleDetailData? vehicls, String? errorMessage)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EditVehicleState():
        return $default(_that.isLoading, _that.isEditSuccess, _that.vehicls,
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
    TResult? Function(bool isLoading, bool isEditSuccess,
            VehicleDetailData? vehicls, String? errorMessage)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EditVehicleState() when $default != null:
        return $default(_that.isLoading, _that.isEditSuccess, _that.vehicls,
            _that.errorMessage);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _EditVehicleState implements EditVehicleState {
  const _EditVehicleState(
      {this.isLoading = false,
      this.isEditSuccess = false,
      this.vehicls,
      this.errorMessage});

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isEditSuccess;
  @override
  final VehicleDetailData? vehicls;
  @override
  final String? errorMessage;

  /// Create a copy of EditVehicleState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$EditVehicleStateCopyWith<_EditVehicleState> get copyWith =>
      __$EditVehicleStateCopyWithImpl<_EditVehicleState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _EditVehicleState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isEditSuccess, isEditSuccess) ||
                other.isEditSuccess == isEditSuccess) &&
            (identical(other.vehicls, vehicls) || other.vehicls == vehicls) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, isLoading, isEditSuccess, vehicls, errorMessage);

  @override
  String toString() {
    return 'EditVehicleState(isLoading: $isLoading, isEditSuccess: $isEditSuccess, vehicls: $vehicls, errorMessage: $errorMessage)';
  }
}

/// @nodoc
abstract mixin class _$EditVehicleStateCopyWith<$Res>
    implements $EditVehicleStateCopyWith<$Res> {
  factory _$EditVehicleStateCopyWith(
          _EditVehicleState value, $Res Function(_EditVehicleState) _then) =
      __$EditVehicleStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool isEditSuccess,
      VehicleDetailData? vehicls,
      String? errorMessage});

  @override
  $VehicleDetailDataCopyWith<$Res>? get vehicls;
}

/// @nodoc
class __$EditVehicleStateCopyWithImpl<$Res>
    implements _$EditVehicleStateCopyWith<$Res> {
  __$EditVehicleStateCopyWithImpl(this._self, this._then);

  final _EditVehicleState _self;
  final $Res Function(_EditVehicleState) _then;

  /// Create a copy of EditVehicleState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? isLoading = null,
    Object? isEditSuccess = null,
    Object? vehicls = freezed,
    Object? errorMessage = freezed,
  }) {
    return _then(_EditVehicleState(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isEditSuccess: null == isEditSuccess
          ? _self.isEditSuccess
          : isEditSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      vehicls: freezed == vehicls
          ? _self.vehicls
          : vehicls // ignore: cast_nullable_to_non_nullable
              as VehicleDetailData?,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of EditVehicleState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VehicleDetailDataCopyWith<$Res>? get vehicls {
    if (_self.vehicls == null) {
      return null;
    }

    return $VehicleDetailDataCopyWith<$Res>(_self.vehicls!, (value) {
      return _then(_self.copyWith(vehicls: value));
    });
  }
}

// dart format on
