// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dashboard_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DashboardEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is DashboardEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'DashboardEvent()';
  }
}

/// @nodoc
class $DashboardEventCopyWith<$Res> {
  $DashboardEventCopyWith(DashboardEvent _, $Res Function(DashboardEvent) __);
}

/// Adds pattern-matching-related methods to [DashboardEvent].
extension DashboardEventPatterns on DashboardEvent {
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
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_StartTracking value)? startTracking,
    TResult Function(_StopTracking value)? stopTracking,
    TResult Function(_UpdateTrackingData value)? updateTrackingData,
    TResult Function(_SetSelectedVehicle value)? setSelectedVehicle,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _StartTracking() when startTracking != null:
        return startTracking(_that);
      case _StopTracking() when stopTracking != null:
        return stopTracking(_that);
      case _UpdateTrackingData() when updateTrackingData != null:
        return updateTrackingData(_that);
      case _SetSelectedVehicle() when setSelectedVehicle != null:
        return setSelectedVehicle(_that);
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
  TResult map<TResult extends Object?>({
    required TResult Function(_StartTracking value) startTracking,
    required TResult Function(_StopTracking value) stopTracking,
    required TResult Function(_UpdateTrackingData value) updateTrackingData,
    required TResult Function(_SetSelectedVehicle value) setSelectedVehicle,
  }) {
    final _that = this;
    switch (_that) {
      case _StartTracking():
        return startTracking(_that);
      case _StopTracking():
        return stopTracking(_that);
      case _UpdateTrackingData():
        return updateTrackingData(_that);
      case _SetSelectedVehicle():
        return setSelectedVehicle(_that);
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
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_StartTracking value)? startTracking,
    TResult? Function(_StopTracking value)? stopTracking,
    TResult? Function(_UpdateTrackingData value)? updateTrackingData,
    TResult? Function(_SetSelectedVehicle value)? setSelectedVehicle,
  }) {
    final _that = this;
    switch (_that) {
      case _StartTracking() when startTracking != null:
        return startTracking(_that);
      case _StopTracking() when stopTracking != null:
        return stopTracking(_that);
      case _UpdateTrackingData() when updateTrackingData != null:
        return updateTrackingData(_that);
      case _SetSelectedVehicle() when setSelectedVehicle != null:
        return setSelectedVehicle(_that);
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
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? startTracking,
    TResult Function()? stopTracking,
    TResult Function(HomeTrackingEntity trackingEntity, bool isStop)?
        updateTrackingData,
    TResult Function(VehicleEntity vehicle)? setSelectedVehicle,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _StartTracking() when startTracking != null:
        return startTracking();
      case _StopTracking() when stopTracking != null:
        return stopTracking();
      case _UpdateTrackingData() when updateTrackingData != null:
        return updateTrackingData(_that.trackingEntity, _that.isStop);
      case _SetSelectedVehicle() when setSelectedVehicle != null:
        return setSelectedVehicle(_that.vehicle);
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
  TResult when<TResult extends Object?>({
    required TResult Function() startTracking,
    required TResult Function() stopTracking,
    required TResult Function(HomeTrackingEntity trackingEntity, bool isStop)
        updateTrackingData,
    required TResult Function(VehicleEntity vehicle) setSelectedVehicle,
  }) {
    final _that = this;
    switch (_that) {
      case _StartTracking():
        return startTracking();
      case _StopTracking():
        return stopTracking();
      case _UpdateTrackingData():
        return updateTrackingData(_that.trackingEntity, _that.isStop);
      case _SetSelectedVehicle():
        return setSelectedVehicle(_that.vehicle);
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
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? startTracking,
    TResult? Function()? stopTracking,
    TResult? Function(HomeTrackingEntity trackingEntity, bool isStop)?
        updateTrackingData,
    TResult? Function(VehicleEntity vehicle)? setSelectedVehicle,
  }) {
    final _that = this;
    switch (_that) {
      case _StartTracking() when startTracking != null:
        return startTracking();
      case _StopTracking() when stopTracking != null:
        return stopTracking();
      case _UpdateTrackingData() when updateTrackingData != null:
        return updateTrackingData(_that.trackingEntity, _that.isStop);
      case _SetSelectedVehicle() when setSelectedVehicle != null:
        return setSelectedVehicle(_that.vehicle);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _StartTracking implements DashboardEvent {
  const _StartTracking();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _StartTracking);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'DashboardEvent.startTracking()';
  }
}

/// @nodoc

class _StopTracking implements DashboardEvent {
  const _StopTracking();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _StopTracking);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'DashboardEvent.stopTracking()';
  }
}

/// @nodoc

class _UpdateTrackingData implements DashboardEvent {
  const _UpdateTrackingData(
      {required this.trackingEntity, required this.isStop});

  final HomeTrackingEntity trackingEntity;
  final bool isStop;

  /// Create a copy of DashboardEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UpdateTrackingDataCopyWith<_UpdateTrackingData> get copyWith =>
      __$UpdateTrackingDataCopyWithImpl<_UpdateTrackingData>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UpdateTrackingData &&
            (identical(other.trackingEntity, trackingEntity) ||
                other.trackingEntity == trackingEntity) &&
            (identical(other.isStop, isStop) || other.isStop == isStop));
  }

  @override
  int get hashCode => Object.hash(runtimeType, trackingEntity, isStop);

  @override
  String toString() {
    return 'DashboardEvent.updateTrackingData(trackingEntity: $trackingEntity, isStop: $isStop)';
  }
}

/// @nodoc
abstract mixin class _$UpdateTrackingDataCopyWith<$Res>
    implements $DashboardEventCopyWith<$Res> {
  factory _$UpdateTrackingDataCopyWith(
          _UpdateTrackingData value, $Res Function(_UpdateTrackingData) _then) =
      __$UpdateTrackingDataCopyWithImpl;
  @useResult
  $Res call({HomeTrackingEntity trackingEntity, bool isStop});

  $HomeTrackingEntityCopyWith<$Res> get trackingEntity;
}

/// @nodoc
class __$UpdateTrackingDataCopyWithImpl<$Res>
    implements _$UpdateTrackingDataCopyWith<$Res> {
  __$UpdateTrackingDataCopyWithImpl(this._self, this._then);

  final _UpdateTrackingData _self;
  final $Res Function(_UpdateTrackingData) _then;

  /// Create a copy of DashboardEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? trackingEntity = null,
    Object? isStop = null,
  }) {
    return _then(_UpdateTrackingData(
      trackingEntity: null == trackingEntity
          ? _self.trackingEntity
          : trackingEntity // ignore: cast_nullable_to_non_nullable
              as HomeTrackingEntity,
      isStop: null == isStop
          ? _self.isStop
          : isStop // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }

  /// Create a copy of DashboardEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $HomeTrackingEntityCopyWith<$Res> get trackingEntity {
    return $HomeTrackingEntityCopyWith<$Res>(_self.trackingEntity, (value) {
      return _then(_self.copyWith(trackingEntity: value));
    });
  }
}

/// @nodoc

class _SetSelectedVehicle implements DashboardEvent {
  const _SetSelectedVehicle({required this.vehicle});

  final VehicleEntity vehicle;

  /// Create a copy of DashboardEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SetSelectedVehicleCopyWith<_SetSelectedVehicle> get copyWith =>
      __$SetSelectedVehicleCopyWithImpl<_SetSelectedVehicle>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SetSelectedVehicle &&
            (identical(other.vehicle, vehicle) || other.vehicle == vehicle));
  }

  @override
  int get hashCode => Object.hash(runtimeType, vehicle);

  @override
  String toString() {
    return 'DashboardEvent.setSelectedVehicle(vehicle: $vehicle)';
  }
}

/// @nodoc
abstract mixin class _$SetSelectedVehicleCopyWith<$Res>
    implements $DashboardEventCopyWith<$Res> {
  factory _$SetSelectedVehicleCopyWith(
          _SetSelectedVehicle value, $Res Function(_SetSelectedVehicle) _then) =
      __$SetSelectedVehicleCopyWithImpl;
  @useResult
  $Res call({VehicleEntity vehicle});

  $VehicleEntityCopyWith<$Res> get vehicle;
}

/// @nodoc
class __$SetSelectedVehicleCopyWithImpl<$Res>
    implements _$SetSelectedVehicleCopyWith<$Res> {
  __$SetSelectedVehicleCopyWithImpl(this._self, this._then);

  final _SetSelectedVehicle _self;
  final $Res Function(_SetSelectedVehicle) _then;

  /// Create a copy of DashboardEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? vehicle = null,
  }) {
    return _then(_SetSelectedVehicle(
      vehicle: null == vehicle
          ? _self.vehicle
          : vehicle // ignore: cast_nullable_to_non_nullable
              as VehicleEntity,
    ));
  }

  /// Create a copy of DashboardEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VehicleEntityCopyWith<$Res> get vehicle {
    return $VehicleEntityCopyWith<$Res>(_self.vehicle, (value) {
      return _then(_self.copyWith(vehicle: value));
    });
  }
}

// dart format on
