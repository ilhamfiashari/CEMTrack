// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_vehicle_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AddVehicleState {
  bool get isLoading;
  bool get isAddSuccess;
  bool get isEditSuccess;
  List<VehicleEntity> get vehicles;
  VehicleDetailData? get vehicle;
  String? get errorMessage;

  /// Create a copy of AddVehicleState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AddVehicleStateCopyWith<AddVehicleState> get copyWith =>
      _$AddVehicleStateCopyWithImpl<AddVehicleState>(
          this as AddVehicleState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AddVehicleState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isAddSuccess, isAddSuccess) ||
                other.isAddSuccess == isAddSuccess) &&
            (identical(other.isEditSuccess, isEditSuccess) ||
                other.isEditSuccess == isEditSuccess) &&
            const DeepCollectionEquality().equals(other.vehicles, vehicles) &&
            (identical(other.vehicle, vehicle) || other.vehicle == vehicle) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      isLoading,
      isAddSuccess,
      isEditSuccess,
      const DeepCollectionEquality().hash(vehicles),
      vehicle,
      errorMessage);

  @override
  String toString() {
    return 'AddVehicleState(isLoading: $isLoading, isAddSuccess: $isAddSuccess, isEditSuccess: $isEditSuccess, vehicles: $vehicles, vehicle: $vehicle, errorMessage: $errorMessage)';
  }
}

/// @nodoc
abstract mixin class $AddVehicleStateCopyWith<$Res> {
  factory $AddVehicleStateCopyWith(
          AddVehicleState value, $Res Function(AddVehicleState) _then) =
      _$AddVehicleStateCopyWithImpl;
  @useResult
  $Res call(
      {bool isLoading,
      bool isAddSuccess,
      bool isEditSuccess,
      List<VehicleEntity> vehicles,
      VehicleDetailData? vehicle,
      String? errorMessage});

  $VehicleDetailDataCopyWith<$Res>? get vehicle;
}

/// @nodoc
class _$AddVehicleStateCopyWithImpl<$Res>
    implements $AddVehicleStateCopyWith<$Res> {
  _$AddVehicleStateCopyWithImpl(this._self, this._then);

  final AddVehicleState _self;
  final $Res Function(AddVehicleState) _then;

  /// Create a copy of AddVehicleState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isAddSuccess = null,
    Object? isEditSuccess = null,
    Object? vehicles = null,
    Object? vehicle = freezed,
    Object? errorMessage = freezed,
  }) {
    return _then(_self.copyWith(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isAddSuccess: null == isAddSuccess
          ? _self.isAddSuccess
          : isAddSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      isEditSuccess: null == isEditSuccess
          ? _self.isEditSuccess
          : isEditSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      vehicles: null == vehicles
          ? _self.vehicles
          : vehicles // ignore: cast_nullable_to_non_nullable
              as List<VehicleEntity>,
      vehicle: freezed == vehicle
          ? _self.vehicle
          : vehicle // ignore: cast_nullable_to_non_nullable
              as VehicleDetailData?,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of AddVehicleState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VehicleDetailDataCopyWith<$Res>? get vehicle {
    if (_self.vehicle == null) {
      return null;
    }

    return $VehicleDetailDataCopyWith<$Res>(_self.vehicle!, (value) {
      return _then(_self.copyWith(vehicle: value));
    });
  }
}

/// Adds pattern-matching-related methods to [AddVehicleState].
extension AddVehicleStatePatterns on AddVehicleState {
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
    TResult Function(_AddVehicleState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AddVehicleState() when $default != null:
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
    TResult Function(_AddVehicleState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddVehicleState():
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
    TResult? Function(_AddVehicleState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddVehicleState() when $default != null:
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
            bool isLoading,
            bool isAddSuccess,
            bool isEditSuccess,
            List<VehicleEntity> vehicles,
            VehicleDetailData? vehicle,
            String? errorMessage)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AddVehicleState() when $default != null:
        return $default(
            _that.isLoading,
            _that.isAddSuccess,
            _that.isEditSuccess,
            _that.vehicles,
            _that.vehicle,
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
    TResult Function(
            bool isLoading,
            bool isAddSuccess,
            bool isEditSuccess,
            List<VehicleEntity> vehicles,
            VehicleDetailData? vehicle,
            String? errorMessage)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddVehicleState():
        return $default(
            _that.isLoading,
            _that.isAddSuccess,
            _that.isEditSuccess,
            _that.vehicles,
            _that.vehicle,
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
    TResult? Function(
            bool isLoading,
            bool isAddSuccess,
            bool isEditSuccess,
            List<VehicleEntity> vehicles,
            VehicleDetailData? vehicle,
            String? errorMessage)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddVehicleState() when $default != null:
        return $default(
            _that.isLoading,
            _that.isAddSuccess,
            _that.isEditSuccess,
            _that.vehicles,
            _that.vehicle,
            _that.errorMessage);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _AddVehicleState implements AddVehicleState {
  const _AddVehicleState(
      {this.isLoading = false,
      this.isAddSuccess = false,
      this.isEditSuccess = false,
      final List<VehicleEntity> vehicles = const [],
      this.vehicle,
      this.errorMessage})
      : _vehicles = vehicles;

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isAddSuccess;
  @override
  @JsonKey()
  final bool isEditSuccess;
  final List<VehicleEntity> _vehicles;
  @override
  @JsonKey()
  List<VehicleEntity> get vehicles {
    if (_vehicles is EqualUnmodifiableListView) return _vehicles;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_vehicles);
  }

  @override
  final VehicleDetailData? vehicle;
  @override
  final String? errorMessage;

  /// Create a copy of AddVehicleState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AddVehicleStateCopyWith<_AddVehicleState> get copyWith =>
      __$AddVehicleStateCopyWithImpl<_AddVehicleState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AddVehicleState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isAddSuccess, isAddSuccess) ||
                other.isAddSuccess == isAddSuccess) &&
            (identical(other.isEditSuccess, isEditSuccess) ||
                other.isEditSuccess == isEditSuccess) &&
            const DeepCollectionEquality().equals(other._vehicles, _vehicles) &&
            (identical(other.vehicle, vehicle) || other.vehicle == vehicle) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      isLoading,
      isAddSuccess,
      isEditSuccess,
      const DeepCollectionEquality().hash(_vehicles),
      vehicle,
      errorMessage);

  @override
  String toString() {
    return 'AddVehicleState(isLoading: $isLoading, isAddSuccess: $isAddSuccess, isEditSuccess: $isEditSuccess, vehicles: $vehicles, vehicle: $vehicle, errorMessage: $errorMessage)';
  }
}

/// @nodoc
abstract mixin class _$AddVehicleStateCopyWith<$Res>
    implements $AddVehicleStateCopyWith<$Res> {
  factory _$AddVehicleStateCopyWith(
          _AddVehicleState value, $Res Function(_AddVehicleState) _then) =
      __$AddVehicleStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool isAddSuccess,
      bool isEditSuccess,
      List<VehicleEntity> vehicles,
      VehicleDetailData? vehicle,
      String? errorMessage});

  @override
  $VehicleDetailDataCopyWith<$Res>? get vehicle;
}

/// @nodoc
class __$AddVehicleStateCopyWithImpl<$Res>
    implements _$AddVehicleStateCopyWith<$Res> {
  __$AddVehicleStateCopyWithImpl(this._self, this._then);

  final _AddVehicleState _self;
  final $Res Function(_AddVehicleState) _then;

  /// Create a copy of AddVehicleState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? isLoading = null,
    Object? isAddSuccess = null,
    Object? isEditSuccess = null,
    Object? vehicles = null,
    Object? vehicle = freezed,
    Object? errorMessage = freezed,
  }) {
    return _then(_AddVehicleState(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isAddSuccess: null == isAddSuccess
          ? _self.isAddSuccess
          : isAddSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      isEditSuccess: null == isEditSuccess
          ? _self.isEditSuccess
          : isEditSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      vehicles: null == vehicles
          ? _self._vehicles
          : vehicles // ignore: cast_nullable_to_non_nullable
              as List<VehicleEntity>,
      vehicle: freezed == vehicle
          ? _self.vehicle
          : vehicle // ignore: cast_nullable_to_non_nullable
              as VehicleDetailData?,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of AddVehicleState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VehicleDetailDataCopyWith<$Res>? get vehicle {
    if (_self.vehicle == null) {
      return null;
    }

    return $VehicleDetailDataCopyWith<$Res>(_self.vehicle!, (value) {
      return _then(_self.copyWith(vehicle: value));
    });
  }
}

// dart format on
