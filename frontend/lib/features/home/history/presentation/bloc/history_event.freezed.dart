// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'history_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HistoryEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is HistoryEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'HistoryEvent()';
  }
}

/// @nodoc
class $HistoryEventCopyWith<$Res> {
  $HistoryEventCopyWith(HistoryEvent _, $Res Function(HistoryEvent) __);
}

/// Adds pattern-matching-related methods to [HistoryEvent].
extension HistoryEventPatterns on HistoryEvent {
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
    TResult Function(_GetHistory value)? getHistory,
    TResult Function(_FetchRecap value)? fetchRecap,
    TResult Function(_FilterTrend value)? filterTrend,
    TResult Function(_DeleteVehicle value)? deleteVehicle,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GetHistory() when getHistory != null:
        return getHistory(_that);
      case _FetchRecap() when fetchRecap != null:
        return fetchRecap(_that);
      case _FilterTrend() when filterTrend != null:
        return filterTrend(_that);
      case _DeleteVehicle() when deleteVehicle != null:
        return deleteVehicle(_that);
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
    required TResult Function(_GetHistory value) getHistory,
    required TResult Function(_FetchRecap value) fetchRecap,
    required TResult Function(_FilterTrend value) filterTrend,
    required TResult Function(_DeleteVehicle value) deleteVehicle,
  }) {
    final _that = this;
    switch (_that) {
      case _GetHistory():
        return getHistory(_that);
      case _FetchRecap():
        return fetchRecap(_that);
      case _FilterTrend():
        return filterTrend(_that);
      case _DeleteVehicle():
        return deleteVehicle(_that);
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
    TResult? Function(_GetHistory value)? getHistory,
    TResult? Function(_FetchRecap value)? fetchRecap,
    TResult? Function(_FilterTrend value)? filterTrend,
    TResult? Function(_DeleteVehicle value)? deleteVehicle,
  }) {
    final _that = this;
    switch (_that) {
      case _GetHistory() when getHistory != null:
        return getHistory(_that);
      case _FetchRecap() when fetchRecap != null:
        return fetchRecap(_that);
      case _FilterTrend() when filterTrend != null:
        return filterTrend(_that);
      case _DeleteVehicle() when deleteVehicle != null:
        return deleteVehicle(_that);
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
    TResult Function(String period, String? date)? getHistory,
    TResult Function()? fetchRecap,
    TResult Function(String period, String vehicleId, String? startDate,
            String? endDate)?
        filterTrend,
    TResult Function(int vehicleId)? deleteVehicle,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GetHistory() when getHistory != null:
        return getHistory(_that.period, _that.date);
      case _FetchRecap() when fetchRecap != null:
        return fetchRecap();
      case _FilterTrend() when filterTrend != null:
        return filterTrend(
            _that.period, _that.vehicleId, _that.startDate, _that.endDate);
      case _DeleteVehicle() when deleteVehicle != null:
        return deleteVehicle(_that.vehicleId);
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
    required TResult Function(String period, String? date) getHistory,
    required TResult Function() fetchRecap,
    required TResult Function(
            String period, String vehicleId, String? startDate, String? endDate)
        filterTrend,
    required TResult Function(int vehicleId) deleteVehicle,
  }) {
    final _that = this;
    switch (_that) {
      case _GetHistory():
        return getHistory(_that.period, _that.date);
      case _FetchRecap():
        return fetchRecap();
      case _FilterTrend():
        return filterTrend(
            _that.period, _that.vehicleId, _that.startDate, _that.endDate);
      case _DeleteVehicle():
        return deleteVehicle(_that.vehicleId);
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
    TResult? Function(String period, String? date)? getHistory,
    TResult? Function()? fetchRecap,
    TResult? Function(String period, String vehicleId, String? startDate,
            String? endDate)?
        filterTrend,
    TResult? Function(int vehicleId)? deleteVehicle,
  }) {
    final _that = this;
    switch (_that) {
      case _GetHistory() when getHistory != null:
        return getHistory(_that.period, _that.date);
      case _FetchRecap() when fetchRecap != null:
        return fetchRecap();
      case _FilterTrend() when filterTrend != null:
        return filterTrend(
            _that.period, _that.vehicleId, _that.startDate, _that.endDate);
      case _DeleteVehicle() when deleteVehicle != null:
        return deleteVehicle(_that.vehicleId);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _GetHistory implements HistoryEvent {
  const _GetHistory({this.period = 'daily', this.date});

  @JsonKey()
  final String period;
  final String? date;

  /// Create a copy of HistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$GetHistoryCopyWith<_GetHistory> get copyWith =>
      __$GetHistoryCopyWithImpl<_GetHistory>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _GetHistory &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.date, date) || other.date == date));
  }

  @override
  int get hashCode => Object.hash(runtimeType, period, date);

  @override
  String toString() {
    return 'HistoryEvent.getHistory(period: $period, date: $date)';
  }
}

/// @nodoc
abstract mixin class _$GetHistoryCopyWith<$Res>
    implements $HistoryEventCopyWith<$Res> {
  factory _$GetHistoryCopyWith(
          _GetHistory value, $Res Function(_GetHistory) _then) =
      __$GetHistoryCopyWithImpl;
  @useResult
  $Res call({String period, String? date});
}

/// @nodoc
class __$GetHistoryCopyWithImpl<$Res> implements _$GetHistoryCopyWith<$Res> {
  __$GetHistoryCopyWithImpl(this._self, this._then);

  final _GetHistory _self;
  final $Res Function(_GetHistory) _then;

  /// Create a copy of HistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? period = null,
    Object? date = freezed,
  }) {
    return _then(_GetHistory(
      period: null == period
          ? _self.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      date: freezed == date
          ? _self.date
          : date // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _FetchRecap implements HistoryEvent {
  const _FetchRecap();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _FetchRecap);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'HistoryEvent.fetchRecap()';
  }
}

/// @nodoc

class _FilterTrend implements HistoryEvent {
  const _FilterTrend(
      {required this.period,
      required this.vehicleId,
      this.startDate,
      this.endDate});

  final String period;
  final String vehicleId;
  final String? startDate;
  final String? endDate;

  /// Create a copy of HistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$FilterTrendCopyWith<_FilterTrend> get copyWith =>
      __$FilterTrendCopyWithImpl<_FilterTrend>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _FilterTrend &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.vehicleId, vehicleId) ||
                other.vehicleId == vehicleId) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, period, vehicleId, startDate, endDate);

  @override
  String toString() {
    return 'HistoryEvent.filterTrend(period: $period, vehicleId: $vehicleId, startDate: $startDate, endDate: $endDate)';
  }
}

/// @nodoc
abstract mixin class _$FilterTrendCopyWith<$Res>
    implements $HistoryEventCopyWith<$Res> {
  factory _$FilterTrendCopyWith(
          _FilterTrend value, $Res Function(_FilterTrend) _then) =
      __$FilterTrendCopyWithImpl;
  @useResult
  $Res call(
      {String period, String vehicleId, String? startDate, String? endDate});
}

/// @nodoc
class __$FilterTrendCopyWithImpl<$Res> implements _$FilterTrendCopyWith<$Res> {
  __$FilterTrendCopyWithImpl(this._self, this._then);

  final _FilterTrend _self;
  final $Res Function(_FilterTrend) _then;

  /// Create a copy of HistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? period = null,
    Object? vehicleId = null,
    Object? startDate = freezed,
    Object? endDate = freezed,
  }) {
    return _then(_FilterTrend(
      period: null == period
          ? _self.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleId: null == vehicleId
          ? _self.vehicleId
          : vehicleId // ignore: cast_nullable_to_non_nullable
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

/// @nodoc

class _DeleteVehicle implements HistoryEvent {
  const _DeleteVehicle({required this.vehicleId});

  final int vehicleId;

  /// Create a copy of HistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$DeleteVehicleCopyWith<_DeleteVehicle> get copyWith =>
      __$DeleteVehicleCopyWithImpl<_DeleteVehicle>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _DeleteVehicle &&
            (identical(other.vehicleId, vehicleId) ||
                other.vehicleId == vehicleId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, vehicleId);

  @override
  String toString() {
    return 'HistoryEvent.deleteVehicle(vehicleId: $vehicleId)';
  }
}

/// @nodoc
abstract mixin class _$DeleteVehicleCopyWith<$Res>
    implements $HistoryEventCopyWith<$Res> {
  factory _$DeleteVehicleCopyWith(
          _DeleteVehicle value, $Res Function(_DeleteVehicle) _then) =
      __$DeleteVehicleCopyWithImpl;
  @useResult
  $Res call({int vehicleId});
}

/// @nodoc
class __$DeleteVehicleCopyWithImpl<$Res>
    implements _$DeleteVehicleCopyWith<$Res> {
  __$DeleteVehicleCopyWithImpl(this._self, this._then);

  final _DeleteVehicle _self;
  final $Res Function(_DeleteVehicle) _then;

  /// Create a copy of HistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? vehicleId = null,
  }) {
    return _then(_DeleteVehicle(
      vehicleId: null == vehicleId
          ? _self.vehicleId
          : vehicleId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

// dart format on
