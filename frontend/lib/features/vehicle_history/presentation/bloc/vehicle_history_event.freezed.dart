// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vehicle_history_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VehicleHistoryEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is VehicleHistoryEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'VehicleHistoryEvent()';
  }
}

/// @nodoc
class $VehicleHistoryEventCopyWith<$Res> {
  $VehicleHistoryEventCopyWith(
      VehicleHistoryEvent _, $Res Function(VehicleHistoryEvent) __);
}

/// Adds pattern-matching-related methods to [VehicleHistoryEvent].
extension VehicleHistoryEventPatterns on VehicleHistoryEvent {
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
    TResult Function(_GetVehicleHistory value)? getVehicleHistory,
    TResult Function(_FilterPeriod value)? filterPeriod,
    TResult Function(_SetFilter value)? setFilter,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GetVehicleHistory() when getVehicleHistory != null:
        return getVehicleHistory(_that);
      case _FilterPeriod() when filterPeriod != null:
        return filterPeriod(_that);
      case _SetFilter() when setFilter != null:
        return setFilter(_that);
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
    required TResult Function(_GetVehicleHistory value) getVehicleHistory,
    required TResult Function(_FilterPeriod value) filterPeriod,
    required TResult Function(_SetFilter value) setFilter,
  }) {
    final _that = this;
    switch (_that) {
      case _GetVehicleHistory():
        return getVehicleHistory(_that);
      case _FilterPeriod():
        return filterPeriod(_that);
      case _SetFilter():
        return setFilter(_that);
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
    TResult? Function(_GetVehicleHistory value)? getVehicleHistory,
    TResult? Function(_FilterPeriod value)? filterPeriod,
    TResult? Function(_SetFilter value)? setFilter,
  }) {
    final _that = this;
    switch (_that) {
      case _GetVehicleHistory() when getVehicleHistory != null:
        return getVehicleHistory(_that);
      case _FilterPeriod() when filterPeriod != null:
        return filterPeriod(_that);
      case _SetFilter() when setFilter != null:
        return setFilter(_that);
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
    TResult Function(String vehicleId, String period)? getVehicleHistory,
    TResult Function(String vehicleId)? filterPeriod,
    TResult Function(String period, String? startDate, String? endDate)?
        setFilter,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GetVehicleHistory() when getVehicleHistory != null:
        return getVehicleHistory(_that.vehicleId, _that.period);
      case _FilterPeriod() when filterPeriod != null:
        return filterPeriod(_that.vehicleId);
      case _SetFilter() when setFilter != null:
        return setFilter(_that.period, _that.startDate, _that.endDate);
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
    required TResult Function(String vehicleId, String period)
        getVehicleHistory,
    required TResult Function(String vehicleId) filterPeriod,
    required TResult Function(String period, String? startDate, String? endDate)
        setFilter,
  }) {
    final _that = this;
    switch (_that) {
      case _GetVehicleHistory():
        return getVehicleHistory(_that.vehicleId, _that.period);
      case _FilterPeriod():
        return filterPeriod(_that.vehicleId);
      case _SetFilter():
        return setFilter(_that.period, _that.startDate, _that.endDate);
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
    TResult? Function(String vehicleId, String period)? getVehicleHistory,
    TResult? Function(String vehicleId)? filterPeriod,
    TResult? Function(String period, String? startDate, String? endDate)?
        setFilter,
  }) {
    final _that = this;
    switch (_that) {
      case _GetVehicleHistory() when getVehicleHistory != null:
        return getVehicleHistory(_that.vehicleId, _that.period);
      case _FilterPeriod() when filterPeriod != null:
        return filterPeriod(_that.vehicleId);
      case _SetFilter() when setFilter != null:
        return setFilter(_that.period, _that.startDate, _that.endDate);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _GetVehicleHistory implements VehicleHistoryEvent {
  const _GetVehicleHistory({required this.vehicleId, this.period = 'weekly'});

  final String vehicleId;
  @JsonKey()
  final String period;

  /// Create a copy of VehicleHistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$GetVehicleHistoryCopyWith<_GetVehicleHistory> get copyWith =>
      __$GetVehicleHistoryCopyWithImpl<_GetVehicleHistory>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _GetVehicleHistory &&
            (identical(other.vehicleId, vehicleId) ||
                other.vehicleId == vehicleId) &&
            (identical(other.period, period) || other.period == period));
  }

  @override
  int get hashCode => Object.hash(runtimeType, vehicleId, period);

  @override
  String toString() {
    return 'VehicleHistoryEvent.getVehicleHistory(vehicleId: $vehicleId, period: $period)';
  }
}

/// @nodoc
abstract mixin class _$GetVehicleHistoryCopyWith<$Res>
    implements $VehicleHistoryEventCopyWith<$Res> {
  factory _$GetVehicleHistoryCopyWith(
          _GetVehicleHistory value, $Res Function(_GetVehicleHistory) _then) =
      __$GetVehicleHistoryCopyWithImpl;
  @useResult
  $Res call({String vehicleId, String period});
}

/// @nodoc
class __$GetVehicleHistoryCopyWithImpl<$Res>
    implements _$GetVehicleHistoryCopyWith<$Res> {
  __$GetVehicleHistoryCopyWithImpl(this._self, this._then);

  final _GetVehicleHistory _self;
  final $Res Function(_GetVehicleHistory) _then;

  /// Create a copy of VehicleHistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? vehicleId = null,
    Object? period = null,
  }) {
    return _then(_GetVehicleHistory(
      vehicleId: null == vehicleId
          ? _self.vehicleId
          : vehicleId // ignore: cast_nullable_to_non_nullable
              as String,
      period: null == period
          ? _self.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _FilterPeriod implements VehicleHistoryEvent {
  const _FilterPeriod({required this.vehicleId});

  final String vehicleId;

  /// Create a copy of VehicleHistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$FilterPeriodCopyWith<_FilterPeriod> get copyWith =>
      __$FilterPeriodCopyWithImpl<_FilterPeriod>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _FilterPeriod &&
            (identical(other.vehicleId, vehicleId) ||
                other.vehicleId == vehicleId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, vehicleId);

  @override
  String toString() {
    return 'VehicleHistoryEvent.filterPeriod(vehicleId: $vehicleId)';
  }
}

/// @nodoc
abstract mixin class _$FilterPeriodCopyWith<$Res>
    implements $VehicleHistoryEventCopyWith<$Res> {
  factory _$FilterPeriodCopyWith(
          _FilterPeriod value, $Res Function(_FilterPeriod) _then) =
      __$FilterPeriodCopyWithImpl;
  @useResult
  $Res call({String vehicleId});
}

/// @nodoc
class __$FilterPeriodCopyWithImpl<$Res>
    implements _$FilterPeriodCopyWith<$Res> {
  __$FilterPeriodCopyWithImpl(this._self, this._then);

  final _FilterPeriod _self;
  final $Res Function(_FilterPeriod) _then;

  /// Create a copy of VehicleHistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? vehicleId = null,
  }) {
    return _then(_FilterPeriod(
      vehicleId: null == vehicleId
          ? _self.vehicleId
          : vehicleId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _SetFilter implements VehicleHistoryEvent {
  const _SetFilter({required this.period, this.startDate, this.endDate});

  final String period;
  final String? startDate;
  final String? endDate;

  /// Create a copy of VehicleHistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SetFilterCopyWith<_SetFilter> get copyWith =>
      __$SetFilterCopyWithImpl<_SetFilter>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SetFilter &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate));
  }

  @override
  int get hashCode => Object.hash(runtimeType, period, startDate, endDate);

  @override
  String toString() {
    return 'VehicleHistoryEvent.setFilter(period: $period, startDate: $startDate, endDate: $endDate)';
  }
}

/// @nodoc
abstract mixin class _$SetFilterCopyWith<$Res>
    implements $VehicleHistoryEventCopyWith<$Res> {
  factory _$SetFilterCopyWith(
          _SetFilter value, $Res Function(_SetFilter) _then) =
      __$SetFilterCopyWithImpl;
  @useResult
  $Res call({String period, String? startDate, String? endDate});
}

/// @nodoc
class __$SetFilterCopyWithImpl<$Res> implements _$SetFilterCopyWith<$Res> {
  __$SetFilterCopyWithImpl(this._self, this._then);

  final _SetFilter _self;
  final $Res Function(_SetFilter) _then;

  /// Create a copy of VehicleHistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? period = null,
    Object? startDate = freezed,
    Object? endDate = freezed,
  }) {
    return _then(_SetFilter(
      period: null == period
          ? _self.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      startDate: freezed == startDate
          ? _self.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as String?,
      endDate: freezed == endDate
          ? _self.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
