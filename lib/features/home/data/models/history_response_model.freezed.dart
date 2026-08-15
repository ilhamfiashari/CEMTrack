// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'history_response_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HistoryResponseModel {
  String get period;
  String? get date;
  HistoryTotalsModel? get totals;
  @JsonKey(name: 'history_list')
  List<HistoryItemModel>? get historyList;
  @JsonKey(name: 'total_co2')
  double? get totalCo2;
  @JsonKey(name: 'avg_co2_per_day')
  double? get avgCo2PerDay;
  @JsonKey(name: 'active_vehicles')
  int? get activeVehicles;
  @JsonKey(name: 'trend_emisi_co2')
  List<TrendDataModel>? get trendEmisiCo2;
  @JsonKey(name: 'emisi_per_kendaraan')
  List<VehicleEmissionModel>? get emisiPerKendaraan;

  /// Create a copy of HistoryResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $HistoryResponseModelCopyWith<HistoryResponseModel> get copyWith =>
      _$HistoryResponseModelCopyWithImpl<HistoryResponseModel>(
          this as HistoryResponseModel, _$identity);

  /// Serializes this HistoryResponseModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is HistoryResponseModel &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.totals, totals) || other.totals == totals) &&
            const DeepCollectionEquality()
                .equals(other.historyList, historyList) &&
            (identical(other.totalCo2, totalCo2) ||
                other.totalCo2 == totalCo2) &&
            (identical(other.avgCo2PerDay, avgCo2PerDay) ||
                other.avgCo2PerDay == avgCo2PerDay) &&
            (identical(other.activeVehicles, activeVehicles) ||
                other.activeVehicles == activeVehicles) &&
            const DeepCollectionEquality()
                .equals(other.trendEmisiCo2, trendEmisiCo2) &&
            const DeepCollectionEquality()
                .equals(other.emisiPerKendaraan, emisiPerKendaraan));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      period,
      date,
      totals,
      const DeepCollectionEquality().hash(historyList),
      totalCo2,
      avgCo2PerDay,
      activeVehicles,
      const DeepCollectionEquality().hash(trendEmisiCo2),
      const DeepCollectionEquality().hash(emisiPerKendaraan));

  @override
  String toString() {
    return 'HistoryResponseModel(period: $period, date: $date, totals: $totals, historyList: $historyList, totalCo2: $totalCo2, avgCo2PerDay: $avgCo2PerDay, activeVehicles: $activeVehicles, trendEmisiCo2: $trendEmisiCo2, emisiPerKendaraan: $emisiPerKendaraan)';
  }
}

/// @nodoc
abstract mixin class $HistoryResponseModelCopyWith<$Res> {
  factory $HistoryResponseModelCopyWith(HistoryResponseModel value,
          $Res Function(HistoryResponseModel) _then) =
      _$HistoryResponseModelCopyWithImpl;
  @useResult
  $Res call(
      {String period,
      String? date,
      HistoryTotalsModel? totals,
      @JsonKey(name: 'history_list') List<HistoryItemModel>? historyList,
      @JsonKey(name: 'total_co2') double? totalCo2,
      @JsonKey(name: 'avg_co2_per_day') double? avgCo2PerDay,
      @JsonKey(name: 'active_vehicles') int? activeVehicles,
      @JsonKey(name: 'trend_emisi_co2') List<TrendDataModel>? trendEmisiCo2,
      @JsonKey(name: 'emisi_per_kendaraan')
      List<VehicleEmissionModel>? emisiPerKendaraan});

  $HistoryTotalsModelCopyWith<$Res>? get totals;
}

/// @nodoc
class _$HistoryResponseModelCopyWithImpl<$Res>
    implements $HistoryResponseModelCopyWith<$Res> {
  _$HistoryResponseModelCopyWithImpl(this._self, this._then);

  final HistoryResponseModel _self;
  final $Res Function(HistoryResponseModel) _then;

  /// Create a copy of HistoryResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = null,
    Object? date = freezed,
    Object? totals = freezed,
    Object? historyList = freezed,
    Object? totalCo2 = freezed,
    Object? avgCo2PerDay = freezed,
    Object? activeVehicles = freezed,
    Object? trendEmisiCo2 = freezed,
    Object? emisiPerKendaraan = freezed,
  }) {
    return _then(_self.copyWith(
      period: null == period
          ? _self.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      date: freezed == date
          ? _self.date
          : date // ignore: cast_nullable_to_non_nullable
              as String?,
      totals: freezed == totals
          ? _self.totals
          : totals // ignore: cast_nullable_to_non_nullable
              as HistoryTotalsModel?,
      historyList: freezed == historyList
          ? _self.historyList
          : historyList // ignore: cast_nullable_to_non_nullable
              as List<HistoryItemModel>?,
      totalCo2: freezed == totalCo2
          ? _self.totalCo2
          : totalCo2 // ignore: cast_nullable_to_non_nullable
              as double?,
      avgCo2PerDay: freezed == avgCo2PerDay
          ? _self.avgCo2PerDay
          : avgCo2PerDay // ignore: cast_nullable_to_non_nullable
              as double?,
      activeVehicles: freezed == activeVehicles
          ? _self.activeVehicles
          : activeVehicles // ignore: cast_nullable_to_non_nullable
              as int?,
      trendEmisiCo2: freezed == trendEmisiCo2
          ? _self.trendEmisiCo2
          : trendEmisiCo2 // ignore: cast_nullable_to_non_nullable
              as List<TrendDataModel>?,
      emisiPerKendaraan: freezed == emisiPerKendaraan
          ? _self.emisiPerKendaraan
          : emisiPerKendaraan // ignore: cast_nullable_to_non_nullable
              as List<VehicleEmissionModel>?,
    ));
  }

  /// Create a copy of HistoryResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $HistoryTotalsModelCopyWith<$Res>? get totals {
    if (_self.totals == null) {
      return null;
    }

    return $HistoryTotalsModelCopyWith<$Res>(_self.totals!, (value) {
      return _then(_self.copyWith(totals: value));
    });
  }
}

/// Adds pattern-matching-related methods to [HistoryResponseModel].
extension HistoryResponseModelPatterns on HistoryResponseModel {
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
    TResult Function(_HistoryResponseModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HistoryResponseModel() when $default != null:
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
    TResult Function(_HistoryResponseModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryResponseModel():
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
    TResult? Function(_HistoryResponseModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryResponseModel() when $default != null:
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
            String period,
            String? date,
            HistoryTotalsModel? totals,
            @JsonKey(name: 'history_list') List<HistoryItemModel>? historyList,
            @JsonKey(name: 'total_co2') double? totalCo2,
            @JsonKey(name: 'avg_co2_per_day') double? avgCo2PerDay,
            @JsonKey(name: 'active_vehicles') int? activeVehicles,
            @JsonKey(name: 'trend_emisi_co2')
            List<TrendDataModel>? trendEmisiCo2,
            @JsonKey(name: 'emisi_per_kendaraan')
            List<VehicleEmissionModel>? emisiPerKendaraan)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HistoryResponseModel() when $default != null:
        return $default(
            _that.period,
            _that.date,
            _that.totals,
            _that.historyList,
            _that.totalCo2,
            _that.avgCo2PerDay,
            _that.activeVehicles,
            _that.trendEmisiCo2,
            _that.emisiPerKendaraan);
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
            String period,
            String? date,
            HistoryTotalsModel? totals,
            @JsonKey(name: 'history_list') List<HistoryItemModel>? historyList,
            @JsonKey(name: 'total_co2') double? totalCo2,
            @JsonKey(name: 'avg_co2_per_day') double? avgCo2PerDay,
            @JsonKey(name: 'active_vehicles') int? activeVehicles,
            @JsonKey(name: 'trend_emisi_co2')
            List<TrendDataModel>? trendEmisiCo2,
            @JsonKey(name: 'emisi_per_kendaraan')
            List<VehicleEmissionModel>? emisiPerKendaraan)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryResponseModel():
        return $default(
            _that.period,
            _that.date,
            _that.totals,
            _that.historyList,
            _that.totalCo2,
            _that.avgCo2PerDay,
            _that.activeVehicles,
            _that.trendEmisiCo2,
            _that.emisiPerKendaraan);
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
            String period,
            String? date,
            HistoryTotalsModel? totals,
            @JsonKey(name: 'history_list') List<HistoryItemModel>? historyList,
            @JsonKey(name: 'total_co2') double? totalCo2,
            @JsonKey(name: 'avg_co2_per_day') double? avgCo2PerDay,
            @JsonKey(name: 'active_vehicles') int? activeVehicles,
            @JsonKey(name: 'trend_emisi_co2')
            List<TrendDataModel>? trendEmisiCo2,
            @JsonKey(name: 'emisi_per_kendaraan')
            List<VehicleEmissionModel>? emisiPerKendaraan)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryResponseModel() when $default != null:
        return $default(
            _that.period,
            _that.date,
            _that.totals,
            _that.historyList,
            _that.totalCo2,
            _that.avgCo2PerDay,
            _that.activeVehicles,
            _that.trendEmisiCo2,
            _that.emisiPerKendaraan);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _HistoryResponseModel extends HistoryResponseModel {
  const _HistoryResponseModel(
      {required this.period,
      this.date,
      this.totals,
      @JsonKey(name: 'history_list') final List<HistoryItemModel>? historyList,
      @JsonKey(name: 'total_co2') this.totalCo2,
      @JsonKey(name: 'avg_co2_per_day') this.avgCo2PerDay,
      @JsonKey(name: 'active_vehicles') this.activeVehicles,
      @JsonKey(name: 'trend_emisi_co2')
      final List<TrendDataModel>? trendEmisiCo2,
      @JsonKey(name: 'emisi_per_kendaraan')
      final List<VehicleEmissionModel>? emisiPerKendaraan})
      : _historyList = historyList,
        _trendEmisiCo2 = trendEmisiCo2,
        _emisiPerKendaraan = emisiPerKendaraan,
        super._();
  factory _HistoryResponseModel.fromJson(Map<String, dynamic> json) =>
      _$HistoryResponseModelFromJson(json);

  @override
  final String period;
  @override
  final String? date;
  @override
  final HistoryTotalsModel? totals;
  final List<HistoryItemModel>? _historyList;
  @override
  @JsonKey(name: 'history_list')
  List<HistoryItemModel>? get historyList {
    final value = _historyList;
    if (value == null) return null;
    if (_historyList is EqualUnmodifiableListView) return _historyList;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  @JsonKey(name: 'total_co2')
  final double? totalCo2;
  @override
  @JsonKey(name: 'avg_co2_per_day')
  final double? avgCo2PerDay;
  @override
  @JsonKey(name: 'active_vehicles')
  final int? activeVehicles;
  final List<TrendDataModel>? _trendEmisiCo2;
  @override
  @JsonKey(name: 'trend_emisi_co2')
  List<TrendDataModel>? get trendEmisiCo2 {
    final value = _trendEmisiCo2;
    if (value == null) return null;
    if (_trendEmisiCo2 is EqualUnmodifiableListView) return _trendEmisiCo2;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  final List<VehicleEmissionModel>? _emisiPerKendaraan;
  @override
  @JsonKey(name: 'emisi_per_kendaraan')
  List<VehicleEmissionModel>? get emisiPerKendaraan {
    final value = _emisiPerKendaraan;
    if (value == null) return null;
    if (_emisiPerKendaraan is EqualUnmodifiableListView)
      return _emisiPerKendaraan;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  /// Create a copy of HistoryResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$HistoryResponseModelCopyWith<_HistoryResponseModel> get copyWith =>
      __$HistoryResponseModelCopyWithImpl<_HistoryResponseModel>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$HistoryResponseModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _HistoryResponseModel &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.totals, totals) || other.totals == totals) &&
            const DeepCollectionEquality()
                .equals(other._historyList, _historyList) &&
            (identical(other.totalCo2, totalCo2) ||
                other.totalCo2 == totalCo2) &&
            (identical(other.avgCo2PerDay, avgCo2PerDay) ||
                other.avgCo2PerDay == avgCo2PerDay) &&
            (identical(other.activeVehicles, activeVehicles) ||
                other.activeVehicles == activeVehicles) &&
            const DeepCollectionEquality()
                .equals(other._trendEmisiCo2, _trendEmisiCo2) &&
            const DeepCollectionEquality()
                .equals(other._emisiPerKendaraan, _emisiPerKendaraan));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      period,
      date,
      totals,
      const DeepCollectionEquality().hash(_historyList),
      totalCo2,
      avgCo2PerDay,
      activeVehicles,
      const DeepCollectionEquality().hash(_trendEmisiCo2),
      const DeepCollectionEquality().hash(_emisiPerKendaraan));

  @override
  String toString() {
    return 'HistoryResponseModel(period: $period, date: $date, totals: $totals, historyList: $historyList, totalCo2: $totalCo2, avgCo2PerDay: $avgCo2PerDay, activeVehicles: $activeVehicles, trendEmisiCo2: $trendEmisiCo2, emisiPerKendaraan: $emisiPerKendaraan)';
  }
}

/// @nodoc
abstract mixin class _$HistoryResponseModelCopyWith<$Res>
    implements $HistoryResponseModelCopyWith<$Res> {
  factory _$HistoryResponseModelCopyWith(_HistoryResponseModel value,
          $Res Function(_HistoryResponseModel) _then) =
      __$HistoryResponseModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String period,
      String? date,
      HistoryTotalsModel? totals,
      @JsonKey(name: 'history_list') List<HistoryItemModel>? historyList,
      @JsonKey(name: 'total_co2') double? totalCo2,
      @JsonKey(name: 'avg_co2_per_day') double? avgCo2PerDay,
      @JsonKey(name: 'active_vehicles') int? activeVehicles,
      @JsonKey(name: 'trend_emisi_co2') List<TrendDataModel>? trendEmisiCo2,
      @JsonKey(name: 'emisi_per_kendaraan')
      List<VehicleEmissionModel>? emisiPerKendaraan});

  @override
  $HistoryTotalsModelCopyWith<$Res>? get totals;
}

/// @nodoc
class __$HistoryResponseModelCopyWithImpl<$Res>
    implements _$HistoryResponseModelCopyWith<$Res> {
  __$HistoryResponseModelCopyWithImpl(this._self, this._then);

  final _HistoryResponseModel _self;
  final $Res Function(_HistoryResponseModel) _then;

  /// Create a copy of HistoryResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? period = null,
    Object? date = freezed,
    Object? totals = freezed,
    Object? historyList = freezed,
    Object? totalCo2 = freezed,
    Object? avgCo2PerDay = freezed,
    Object? activeVehicles = freezed,
    Object? trendEmisiCo2 = freezed,
    Object? emisiPerKendaraan = freezed,
  }) {
    return _then(_HistoryResponseModel(
      period: null == period
          ? _self.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      date: freezed == date
          ? _self.date
          : date // ignore: cast_nullable_to_non_nullable
              as String?,
      totals: freezed == totals
          ? _self.totals
          : totals // ignore: cast_nullable_to_non_nullable
              as HistoryTotalsModel?,
      historyList: freezed == historyList
          ? _self._historyList
          : historyList // ignore: cast_nullable_to_non_nullable
              as List<HistoryItemModel>?,
      totalCo2: freezed == totalCo2
          ? _self.totalCo2
          : totalCo2 // ignore: cast_nullable_to_non_nullable
              as double?,
      avgCo2PerDay: freezed == avgCo2PerDay
          ? _self.avgCo2PerDay
          : avgCo2PerDay // ignore: cast_nullable_to_non_nullable
              as double?,
      activeVehicles: freezed == activeVehicles
          ? _self.activeVehicles
          : activeVehicles // ignore: cast_nullable_to_non_nullable
              as int?,
      trendEmisiCo2: freezed == trendEmisiCo2
          ? _self._trendEmisiCo2
          : trendEmisiCo2 // ignore: cast_nullable_to_non_nullable
              as List<TrendDataModel>?,
      emisiPerKendaraan: freezed == emisiPerKendaraan
          ? _self._emisiPerKendaraan
          : emisiPerKendaraan // ignore: cast_nullable_to_non_nullable
              as List<VehicleEmissionModel>?,
    ));
  }

  /// Create a copy of HistoryResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $HistoryTotalsModelCopyWith<$Res>? get totals {
    if (_self.totals == null) {
      return null;
    }

    return $HistoryTotalsModelCopyWith<$Res>(_self.totals!, (value) {
      return _then(_self.copyWith(totals: value));
    });
  }
}

/// @nodoc
mixin _$HistoryTotalsModel {
  @JsonKey(name: 'total_distance')
  double get totalDistance;
  @JsonKey(name: 'total_time')
  String get totalTime;
  @JsonKey(name: 'total_co2_bensin')
  double get totalCo2Bensin;
  @JsonKey(name: 'total_co2_diesel')
  double get totalCo2Diesel;
  @JsonKey(name: 'total_ch4_bensin')
  double get totalCh4Bensin;
  @JsonKey(name: 'total_ch4_diesel')
  double get totalCh4Diesel;
  @JsonKey(name: 'total_n2o_bensin')
  double get totalN2oBensin;
  @JsonKey(name: 'total_n2o_diesel')
  double get totalN2oDiesel;

  /// Create a copy of HistoryTotalsModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $HistoryTotalsModelCopyWith<HistoryTotalsModel> get copyWith =>
      _$HistoryTotalsModelCopyWithImpl<HistoryTotalsModel>(
          this as HistoryTotalsModel, _$identity);

  /// Serializes this HistoryTotalsModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is HistoryTotalsModel &&
            (identical(other.totalDistance, totalDistance) ||
                other.totalDistance == totalDistance) &&
            (identical(other.totalTime, totalTime) ||
                other.totalTime == totalTime) &&
            (identical(other.totalCo2Bensin, totalCo2Bensin) ||
                other.totalCo2Bensin == totalCo2Bensin) &&
            (identical(other.totalCo2Diesel, totalCo2Diesel) ||
                other.totalCo2Diesel == totalCo2Diesel) &&
            (identical(other.totalCh4Bensin, totalCh4Bensin) ||
                other.totalCh4Bensin == totalCh4Bensin) &&
            (identical(other.totalCh4Diesel, totalCh4Diesel) ||
                other.totalCh4Diesel == totalCh4Diesel) &&
            (identical(other.totalN2oBensin, totalN2oBensin) ||
                other.totalN2oBensin == totalN2oBensin) &&
            (identical(other.totalN2oDiesel, totalN2oDiesel) ||
                other.totalN2oDiesel == totalN2oDiesel));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      totalDistance,
      totalTime,
      totalCo2Bensin,
      totalCo2Diesel,
      totalCh4Bensin,
      totalCh4Diesel,
      totalN2oBensin,
      totalN2oDiesel);

  @override
  String toString() {
    return 'HistoryTotalsModel(totalDistance: $totalDistance, totalTime: $totalTime, totalCo2Bensin: $totalCo2Bensin, totalCo2Diesel: $totalCo2Diesel, totalCh4Bensin: $totalCh4Bensin, totalCh4Diesel: $totalCh4Diesel, totalN2oBensin: $totalN2oBensin, totalN2oDiesel: $totalN2oDiesel)';
  }
}

/// @nodoc
abstract mixin class $HistoryTotalsModelCopyWith<$Res> {
  factory $HistoryTotalsModelCopyWith(
          HistoryTotalsModel value, $Res Function(HistoryTotalsModel) _then) =
      _$HistoryTotalsModelCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'total_distance') double totalDistance,
      @JsonKey(name: 'total_time') String totalTime,
      @JsonKey(name: 'total_co2_bensin') double totalCo2Bensin,
      @JsonKey(name: 'total_co2_diesel') double totalCo2Diesel,
      @JsonKey(name: 'total_ch4_bensin') double totalCh4Bensin,
      @JsonKey(name: 'total_ch4_diesel') double totalCh4Diesel,
      @JsonKey(name: 'total_n2o_bensin') double totalN2oBensin,
      @JsonKey(name: 'total_n2o_diesel') double totalN2oDiesel});
}

/// @nodoc
class _$HistoryTotalsModelCopyWithImpl<$Res>
    implements $HistoryTotalsModelCopyWith<$Res> {
  _$HistoryTotalsModelCopyWithImpl(this._self, this._then);

  final HistoryTotalsModel _self;
  final $Res Function(HistoryTotalsModel) _then;

  /// Create a copy of HistoryTotalsModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalDistance = null,
    Object? totalTime = null,
    Object? totalCo2Bensin = null,
    Object? totalCo2Diesel = null,
    Object? totalCh4Bensin = null,
    Object? totalCh4Diesel = null,
    Object? totalN2oBensin = null,
    Object? totalN2oDiesel = null,
  }) {
    return _then(_self.copyWith(
      totalDistance: null == totalDistance
          ? _self.totalDistance
          : totalDistance // ignore: cast_nullable_to_non_nullable
              as double,
      totalTime: null == totalTime
          ? _self.totalTime
          : totalTime // ignore: cast_nullable_to_non_nullable
              as String,
      totalCo2Bensin: null == totalCo2Bensin
          ? _self.totalCo2Bensin
          : totalCo2Bensin // ignore: cast_nullable_to_non_nullable
              as double,
      totalCo2Diesel: null == totalCo2Diesel
          ? _self.totalCo2Diesel
          : totalCo2Diesel // ignore: cast_nullable_to_non_nullable
              as double,
      totalCh4Bensin: null == totalCh4Bensin
          ? _self.totalCh4Bensin
          : totalCh4Bensin // ignore: cast_nullable_to_non_nullable
              as double,
      totalCh4Diesel: null == totalCh4Diesel
          ? _self.totalCh4Diesel
          : totalCh4Diesel // ignore: cast_nullable_to_non_nullable
              as double,
      totalN2oBensin: null == totalN2oBensin
          ? _self.totalN2oBensin
          : totalN2oBensin // ignore: cast_nullable_to_non_nullable
              as double,
      totalN2oDiesel: null == totalN2oDiesel
          ? _self.totalN2oDiesel
          : totalN2oDiesel // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// Adds pattern-matching-related methods to [HistoryTotalsModel].
extension HistoryTotalsModelPatterns on HistoryTotalsModel {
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
    TResult Function(_HistoryTotalsModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HistoryTotalsModel() when $default != null:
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
    TResult Function(_HistoryTotalsModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryTotalsModel():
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
    TResult? Function(_HistoryTotalsModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryTotalsModel() when $default != null:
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
            @JsonKey(name: 'total_distance') double totalDistance,
            @JsonKey(name: 'total_time') String totalTime,
            @JsonKey(name: 'total_co2_bensin') double totalCo2Bensin,
            @JsonKey(name: 'total_co2_diesel') double totalCo2Diesel,
            @JsonKey(name: 'total_ch4_bensin') double totalCh4Bensin,
            @JsonKey(name: 'total_ch4_diesel') double totalCh4Diesel,
            @JsonKey(name: 'total_n2o_bensin') double totalN2oBensin,
            @JsonKey(name: 'total_n2o_diesel') double totalN2oDiesel)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HistoryTotalsModel() when $default != null:
        return $default(
            _that.totalDistance,
            _that.totalTime,
            _that.totalCo2Bensin,
            _that.totalCo2Diesel,
            _that.totalCh4Bensin,
            _that.totalCh4Diesel,
            _that.totalN2oBensin,
            _that.totalN2oDiesel);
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
            @JsonKey(name: 'total_distance') double totalDistance,
            @JsonKey(name: 'total_time') String totalTime,
            @JsonKey(name: 'total_co2_bensin') double totalCo2Bensin,
            @JsonKey(name: 'total_co2_diesel') double totalCo2Diesel,
            @JsonKey(name: 'total_ch4_bensin') double totalCh4Bensin,
            @JsonKey(name: 'total_ch4_diesel') double totalCh4Diesel,
            @JsonKey(name: 'total_n2o_bensin') double totalN2oBensin,
            @JsonKey(name: 'total_n2o_diesel') double totalN2oDiesel)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryTotalsModel():
        return $default(
            _that.totalDistance,
            _that.totalTime,
            _that.totalCo2Bensin,
            _that.totalCo2Diesel,
            _that.totalCh4Bensin,
            _that.totalCh4Diesel,
            _that.totalN2oBensin,
            _that.totalN2oDiesel);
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
            @JsonKey(name: 'total_distance') double totalDistance,
            @JsonKey(name: 'total_time') String totalTime,
            @JsonKey(name: 'total_co2_bensin') double totalCo2Bensin,
            @JsonKey(name: 'total_co2_diesel') double totalCo2Diesel,
            @JsonKey(name: 'total_ch4_bensin') double totalCh4Bensin,
            @JsonKey(name: 'total_ch4_diesel') double totalCh4Diesel,
            @JsonKey(name: 'total_n2o_bensin') double totalN2oBensin,
            @JsonKey(name: 'total_n2o_diesel') double totalN2oDiesel)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryTotalsModel() when $default != null:
        return $default(
            _that.totalDistance,
            _that.totalTime,
            _that.totalCo2Bensin,
            _that.totalCo2Diesel,
            _that.totalCh4Bensin,
            _that.totalCh4Diesel,
            _that.totalN2oBensin,
            _that.totalN2oDiesel);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _HistoryTotalsModel extends HistoryTotalsModel {
  const _HistoryTotalsModel(
      {@JsonKey(name: 'total_distance') required this.totalDistance,
      @JsonKey(name: 'total_time') required this.totalTime,
      @JsonKey(name: 'total_co2_bensin') required this.totalCo2Bensin,
      @JsonKey(name: 'total_co2_diesel') required this.totalCo2Diesel,
      @JsonKey(name: 'total_ch4_bensin') required this.totalCh4Bensin,
      @JsonKey(name: 'total_ch4_diesel') required this.totalCh4Diesel,
      @JsonKey(name: 'total_n2o_bensin') required this.totalN2oBensin,
      @JsonKey(name: 'total_n2o_diesel') required this.totalN2oDiesel})
      : super._();
  factory _HistoryTotalsModel.fromJson(Map<String, dynamic> json) =>
      _$HistoryTotalsModelFromJson(json);

  @override
  @JsonKey(name: 'total_distance')
  final double totalDistance;
  @override
  @JsonKey(name: 'total_time')
  final String totalTime;
  @override
  @JsonKey(name: 'total_co2_bensin')
  final double totalCo2Bensin;
  @override
  @JsonKey(name: 'total_co2_diesel')
  final double totalCo2Diesel;
  @override
  @JsonKey(name: 'total_ch4_bensin')
  final double totalCh4Bensin;
  @override
  @JsonKey(name: 'total_ch4_diesel')
  final double totalCh4Diesel;
  @override
  @JsonKey(name: 'total_n2o_bensin')
  final double totalN2oBensin;
  @override
  @JsonKey(name: 'total_n2o_diesel')
  final double totalN2oDiesel;

  /// Create a copy of HistoryTotalsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$HistoryTotalsModelCopyWith<_HistoryTotalsModel> get copyWith =>
      __$HistoryTotalsModelCopyWithImpl<_HistoryTotalsModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$HistoryTotalsModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _HistoryTotalsModel &&
            (identical(other.totalDistance, totalDistance) ||
                other.totalDistance == totalDistance) &&
            (identical(other.totalTime, totalTime) ||
                other.totalTime == totalTime) &&
            (identical(other.totalCo2Bensin, totalCo2Bensin) ||
                other.totalCo2Bensin == totalCo2Bensin) &&
            (identical(other.totalCo2Diesel, totalCo2Diesel) ||
                other.totalCo2Diesel == totalCo2Diesel) &&
            (identical(other.totalCh4Bensin, totalCh4Bensin) ||
                other.totalCh4Bensin == totalCh4Bensin) &&
            (identical(other.totalCh4Diesel, totalCh4Diesel) ||
                other.totalCh4Diesel == totalCh4Diesel) &&
            (identical(other.totalN2oBensin, totalN2oBensin) ||
                other.totalN2oBensin == totalN2oBensin) &&
            (identical(other.totalN2oDiesel, totalN2oDiesel) ||
                other.totalN2oDiesel == totalN2oDiesel));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      totalDistance,
      totalTime,
      totalCo2Bensin,
      totalCo2Diesel,
      totalCh4Bensin,
      totalCh4Diesel,
      totalN2oBensin,
      totalN2oDiesel);

  @override
  String toString() {
    return 'HistoryTotalsModel(totalDistance: $totalDistance, totalTime: $totalTime, totalCo2Bensin: $totalCo2Bensin, totalCo2Diesel: $totalCo2Diesel, totalCh4Bensin: $totalCh4Bensin, totalCh4Diesel: $totalCh4Diesel, totalN2oBensin: $totalN2oBensin, totalN2oDiesel: $totalN2oDiesel)';
  }
}

/// @nodoc
abstract mixin class _$HistoryTotalsModelCopyWith<$Res>
    implements $HistoryTotalsModelCopyWith<$Res> {
  factory _$HistoryTotalsModelCopyWith(
          _HistoryTotalsModel value, $Res Function(_HistoryTotalsModel) _then) =
      __$HistoryTotalsModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'total_distance') double totalDistance,
      @JsonKey(name: 'total_time') String totalTime,
      @JsonKey(name: 'total_co2_bensin') double totalCo2Bensin,
      @JsonKey(name: 'total_co2_diesel') double totalCo2Diesel,
      @JsonKey(name: 'total_ch4_bensin') double totalCh4Bensin,
      @JsonKey(name: 'total_ch4_diesel') double totalCh4Diesel,
      @JsonKey(name: 'total_n2o_bensin') double totalN2oBensin,
      @JsonKey(name: 'total_n2o_diesel') double totalN2oDiesel});
}

/// @nodoc
class __$HistoryTotalsModelCopyWithImpl<$Res>
    implements _$HistoryTotalsModelCopyWith<$Res> {
  __$HistoryTotalsModelCopyWithImpl(this._self, this._then);

  final _HistoryTotalsModel _self;
  final $Res Function(_HistoryTotalsModel) _then;

  /// Create a copy of HistoryTotalsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? totalDistance = null,
    Object? totalTime = null,
    Object? totalCo2Bensin = null,
    Object? totalCo2Diesel = null,
    Object? totalCh4Bensin = null,
    Object? totalCh4Diesel = null,
    Object? totalN2oBensin = null,
    Object? totalN2oDiesel = null,
  }) {
    return _then(_HistoryTotalsModel(
      totalDistance: null == totalDistance
          ? _self.totalDistance
          : totalDistance // ignore: cast_nullable_to_non_nullable
              as double,
      totalTime: null == totalTime
          ? _self.totalTime
          : totalTime // ignore: cast_nullable_to_non_nullable
              as String,
      totalCo2Bensin: null == totalCo2Bensin
          ? _self.totalCo2Bensin
          : totalCo2Bensin // ignore: cast_nullable_to_non_nullable
              as double,
      totalCo2Diesel: null == totalCo2Diesel
          ? _self.totalCo2Diesel
          : totalCo2Diesel // ignore: cast_nullable_to_non_nullable
              as double,
      totalCh4Bensin: null == totalCh4Bensin
          ? _self.totalCh4Bensin
          : totalCh4Bensin // ignore: cast_nullable_to_non_nullable
              as double,
      totalCh4Diesel: null == totalCh4Diesel
          ? _self.totalCh4Diesel
          : totalCh4Diesel // ignore: cast_nullable_to_non_nullable
              as double,
      totalN2oBensin: null == totalN2oBensin
          ? _self.totalN2oBensin
          : totalN2oBensin // ignore: cast_nullable_to_non_nullable
              as double,
      totalN2oDiesel: null == totalN2oDiesel
          ? _self.totalN2oDiesel
          : totalN2oDiesel // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
mixin _$HistoryItemModel {
  @JsonKey(name: 'waktu_mulai')
  String get waktuMulai;
  @JsonKey(name: 'waktu_berakhir')
  String get waktuBerakhir;
  String get duration;
  @JsonKey(name: 'traffic_condition')
  String get trafficCondition;
  double get distance;
  @JsonKey(name: 'total_co2')
  double get totalCo2;

  /// Create a copy of HistoryItemModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $HistoryItemModelCopyWith<HistoryItemModel> get copyWith =>
      _$HistoryItemModelCopyWithImpl<HistoryItemModel>(
          this as HistoryItemModel, _$identity);

  /// Serializes this HistoryItemModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is HistoryItemModel &&
            (identical(other.waktuMulai, waktuMulai) ||
                other.waktuMulai == waktuMulai) &&
            (identical(other.waktuBerakhir, waktuBerakhir) ||
                other.waktuBerakhir == waktuBerakhir) &&
            (identical(other.duration, duration) ||
                other.duration == duration) &&
            (identical(other.trafficCondition, trafficCondition) ||
                other.trafficCondition == trafficCondition) &&
            (identical(other.distance, distance) ||
                other.distance == distance) &&
            (identical(other.totalCo2, totalCo2) ||
                other.totalCo2 == totalCo2));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, waktuMulai, waktuBerakhir,
      duration, trafficCondition, distance, totalCo2);

  @override
  String toString() {
    return 'HistoryItemModel(waktuMulai: $waktuMulai, waktuBerakhir: $waktuBerakhir, duration: $duration, trafficCondition: $trafficCondition, distance: $distance, totalCo2: $totalCo2)';
  }
}

/// @nodoc
abstract mixin class $HistoryItemModelCopyWith<$Res> {
  factory $HistoryItemModelCopyWith(
          HistoryItemModel value, $Res Function(HistoryItemModel) _then) =
      _$HistoryItemModelCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'waktu_mulai') String waktuMulai,
      @JsonKey(name: 'waktu_berakhir') String waktuBerakhir,
      String duration,
      @JsonKey(name: 'traffic_condition') String trafficCondition,
      double distance,
      @JsonKey(name: 'total_co2') double totalCo2});
}

/// @nodoc
class _$HistoryItemModelCopyWithImpl<$Res>
    implements $HistoryItemModelCopyWith<$Res> {
  _$HistoryItemModelCopyWithImpl(this._self, this._then);

  final HistoryItemModel _self;
  final $Res Function(HistoryItemModel) _then;

  /// Create a copy of HistoryItemModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? waktuMulai = null,
    Object? waktuBerakhir = null,
    Object? duration = null,
    Object? trafficCondition = null,
    Object? distance = null,
    Object? totalCo2 = null,
  }) {
    return _then(_self.copyWith(
      waktuMulai: null == waktuMulai
          ? _self.waktuMulai
          : waktuMulai // ignore: cast_nullable_to_non_nullable
              as String,
      waktuBerakhir: null == waktuBerakhir
          ? _self.waktuBerakhir
          : waktuBerakhir // ignore: cast_nullable_to_non_nullable
              as String,
      duration: null == duration
          ? _self.duration
          : duration // ignore: cast_nullable_to_non_nullable
              as String,
      trafficCondition: null == trafficCondition
          ? _self.trafficCondition
          : trafficCondition // ignore: cast_nullable_to_non_nullable
              as String,
      distance: null == distance
          ? _self.distance
          : distance // ignore: cast_nullable_to_non_nullable
              as double,
      totalCo2: null == totalCo2
          ? _self.totalCo2
          : totalCo2 // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// Adds pattern-matching-related methods to [HistoryItemModel].
extension HistoryItemModelPatterns on HistoryItemModel {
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
    TResult Function(_HistoryItemModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HistoryItemModel() when $default != null:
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
    TResult Function(_HistoryItemModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryItemModel():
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
    TResult? Function(_HistoryItemModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryItemModel() when $default != null:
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
            @JsonKey(name: 'waktu_mulai') String waktuMulai,
            @JsonKey(name: 'waktu_berakhir') String waktuBerakhir,
            String duration,
            @JsonKey(name: 'traffic_condition') String trafficCondition,
            double distance,
            @JsonKey(name: 'total_co2') double totalCo2)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HistoryItemModel() when $default != null:
        return $default(_that.waktuMulai, _that.waktuBerakhir, _that.duration,
            _that.trafficCondition, _that.distance, _that.totalCo2);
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
            @JsonKey(name: 'waktu_mulai') String waktuMulai,
            @JsonKey(name: 'waktu_berakhir') String waktuBerakhir,
            String duration,
            @JsonKey(name: 'traffic_condition') String trafficCondition,
            double distance,
            @JsonKey(name: 'total_co2') double totalCo2)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryItemModel():
        return $default(_that.waktuMulai, _that.waktuBerakhir, _that.duration,
            _that.trafficCondition, _that.distance, _that.totalCo2);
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
            @JsonKey(name: 'waktu_mulai') String waktuMulai,
            @JsonKey(name: 'waktu_berakhir') String waktuBerakhir,
            String duration,
            @JsonKey(name: 'traffic_condition') String trafficCondition,
            double distance,
            @JsonKey(name: 'total_co2') double totalCo2)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryItemModel() when $default != null:
        return $default(_that.waktuMulai, _that.waktuBerakhir, _that.duration,
            _that.trafficCondition, _that.distance, _that.totalCo2);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _HistoryItemModel extends HistoryItemModel {
  const _HistoryItemModel(
      {@JsonKey(name: 'waktu_mulai') required this.waktuMulai,
      @JsonKey(name: 'waktu_berakhir') required this.waktuBerakhir,
      required this.duration,
      @JsonKey(name: 'traffic_condition') required this.trafficCondition,
      required this.distance,
      @JsonKey(name: 'total_co2') required this.totalCo2})
      : super._();
  factory _HistoryItemModel.fromJson(Map<String, dynamic> json) =>
      _$HistoryItemModelFromJson(json);

  @override
  @JsonKey(name: 'waktu_mulai')
  final String waktuMulai;
  @override
  @JsonKey(name: 'waktu_berakhir')
  final String waktuBerakhir;
  @override
  final String duration;
  @override
  @JsonKey(name: 'traffic_condition')
  final String trafficCondition;
  @override
  final double distance;
  @override
  @JsonKey(name: 'total_co2')
  final double totalCo2;

  /// Create a copy of HistoryItemModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$HistoryItemModelCopyWith<_HistoryItemModel> get copyWith =>
      __$HistoryItemModelCopyWithImpl<_HistoryItemModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$HistoryItemModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _HistoryItemModel &&
            (identical(other.waktuMulai, waktuMulai) ||
                other.waktuMulai == waktuMulai) &&
            (identical(other.waktuBerakhir, waktuBerakhir) ||
                other.waktuBerakhir == waktuBerakhir) &&
            (identical(other.duration, duration) ||
                other.duration == duration) &&
            (identical(other.trafficCondition, trafficCondition) ||
                other.trafficCondition == trafficCondition) &&
            (identical(other.distance, distance) ||
                other.distance == distance) &&
            (identical(other.totalCo2, totalCo2) ||
                other.totalCo2 == totalCo2));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, waktuMulai, waktuBerakhir,
      duration, trafficCondition, distance, totalCo2);

  @override
  String toString() {
    return 'HistoryItemModel(waktuMulai: $waktuMulai, waktuBerakhir: $waktuBerakhir, duration: $duration, trafficCondition: $trafficCondition, distance: $distance, totalCo2: $totalCo2)';
  }
}

/// @nodoc
abstract mixin class _$HistoryItemModelCopyWith<$Res>
    implements $HistoryItemModelCopyWith<$Res> {
  factory _$HistoryItemModelCopyWith(
          _HistoryItemModel value, $Res Function(_HistoryItemModel) _then) =
      __$HistoryItemModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'waktu_mulai') String waktuMulai,
      @JsonKey(name: 'waktu_berakhir') String waktuBerakhir,
      String duration,
      @JsonKey(name: 'traffic_condition') String trafficCondition,
      double distance,
      @JsonKey(name: 'total_co2') double totalCo2});
}

/// @nodoc
class __$HistoryItemModelCopyWithImpl<$Res>
    implements _$HistoryItemModelCopyWith<$Res> {
  __$HistoryItemModelCopyWithImpl(this._self, this._then);

  final _HistoryItemModel _self;
  final $Res Function(_HistoryItemModel) _then;

  /// Create a copy of HistoryItemModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? waktuMulai = null,
    Object? waktuBerakhir = null,
    Object? duration = null,
    Object? trafficCondition = null,
    Object? distance = null,
    Object? totalCo2 = null,
  }) {
    return _then(_HistoryItemModel(
      waktuMulai: null == waktuMulai
          ? _self.waktuMulai
          : waktuMulai // ignore: cast_nullable_to_non_nullable
              as String,
      waktuBerakhir: null == waktuBerakhir
          ? _self.waktuBerakhir
          : waktuBerakhir // ignore: cast_nullable_to_non_nullable
              as String,
      duration: null == duration
          ? _self.duration
          : duration // ignore: cast_nullable_to_non_nullable
              as String,
      trafficCondition: null == trafficCondition
          ? _self.trafficCondition
          : trafficCondition // ignore: cast_nullable_to_non_nullable
              as String,
      distance: null == distance
          ? _self.distance
          : distance // ignore: cast_nullable_to_non_nullable
              as double,
      totalCo2: null == totalCo2
          ? _self.totalCo2
          : totalCo2 // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
mixin _$TrendDataModel {
  String get label;
  double get value;

  /// Create a copy of TrendDataModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TrendDataModelCopyWith<TrendDataModel> get copyWith =>
      _$TrendDataModelCopyWithImpl<TrendDataModel>(
          this as TrendDataModel, _$identity);

  /// Serializes this TrendDataModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TrendDataModel &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.value, value) || other.value == value));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, label, value);

  @override
  String toString() {
    return 'TrendDataModel(label: $label, value: $value)';
  }
}

/// @nodoc
abstract mixin class $TrendDataModelCopyWith<$Res> {
  factory $TrendDataModelCopyWith(
          TrendDataModel value, $Res Function(TrendDataModel) _then) =
      _$TrendDataModelCopyWithImpl;
  @useResult
  $Res call({String label, double value});
}

/// @nodoc
class _$TrendDataModelCopyWithImpl<$Res>
    implements $TrendDataModelCopyWith<$Res> {
  _$TrendDataModelCopyWithImpl(this._self, this._then);

  final TrendDataModel _self;
  final $Res Function(TrendDataModel) _then;

  /// Create a copy of TrendDataModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? label = null,
    Object? value = null,
  }) {
    return _then(_self.copyWith(
      label: null == label
          ? _self.label
          : label // ignore: cast_nullable_to_non_nullable
              as String,
      value: null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// Adds pattern-matching-related methods to [TrendDataModel].
extension TrendDataModelPatterns on TrendDataModel {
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
    TResult Function(_TrendDataModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrendDataModel() when $default != null:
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
    TResult Function(_TrendDataModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendDataModel():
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
    TResult? Function(_TrendDataModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendDataModel() when $default != null:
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
    TResult Function(String label, double value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrendDataModel() when $default != null:
        return $default(_that.label, _that.value);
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
    TResult Function(String label, double value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendDataModel():
        return $default(_that.label, _that.value);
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
    TResult? Function(String label, double value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendDataModel() when $default != null:
        return $default(_that.label, _that.value);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TrendDataModel extends TrendDataModel {
  const _TrendDataModel({required this.label, required this.value}) : super._();
  factory _TrendDataModel.fromJson(Map<String, dynamic> json) =>
      _$TrendDataModelFromJson(json);

  @override
  final String label;
  @override
  final double value;

  /// Create a copy of TrendDataModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TrendDataModelCopyWith<_TrendDataModel> get copyWith =>
      __$TrendDataModelCopyWithImpl<_TrendDataModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TrendDataModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TrendDataModel &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.value, value) || other.value == value));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, label, value);

  @override
  String toString() {
    return 'TrendDataModel(label: $label, value: $value)';
  }
}

/// @nodoc
abstract mixin class _$TrendDataModelCopyWith<$Res>
    implements $TrendDataModelCopyWith<$Res> {
  factory _$TrendDataModelCopyWith(
          _TrendDataModel value, $Res Function(_TrendDataModel) _then) =
      __$TrendDataModelCopyWithImpl;
  @override
  @useResult
  $Res call({String label, double value});
}

/// @nodoc
class __$TrendDataModelCopyWithImpl<$Res>
    implements _$TrendDataModelCopyWith<$Res> {
  __$TrendDataModelCopyWithImpl(this._self, this._then);

  final _TrendDataModel _self;
  final $Res Function(_TrendDataModel) _then;

  /// Create a copy of TrendDataModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? label = null,
    Object? value = null,
  }) {
    return _then(_TrendDataModel(
      label: null == label
          ? _self.label
          : label // ignore: cast_nullable_to_non_nullable
              as String,
      value: null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
mixin _$VehicleEmissionModel {
  @JsonKey(name: 'nama_kendaraan')
  String get namaKendaraan;
  double get jarak;
  @JsonKey(name: 'total_perjalanan')
  int get totalPerjalanan;
  @JsonKey(name: 'total_co2')
  double get totalCo2;
  String get persentase;

  /// Create a copy of VehicleEmissionModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VehicleEmissionModelCopyWith<VehicleEmissionModel> get copyWith =>
      _$VehicleEmissionModelCopyWithImpl<VehicleEmissionModel>(
          this as VehicleEmissionModel, _$identity);

  /// Serializes this VehicleEmissionModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VehicleEmissionModel &&
            (identical(other.namaKendaraan, namaKendaraan) ||
                other.namaKendaraan == namaKendaraan) &&
            (identical(other.jarak, jarak) || other.jarak == jarak) &&
            (identical(other.totalPerjalanan, totalPerjalanan) ||
                other.totalPerjalanan == totalPerjalanan) &&
            (identical(other.totalCo2, totalCo2) ||
                other.totalCo2 == totalCo2) &&
            (identical(other.persentase, persentase) ||
                other.persentase == persentase));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, namaKendaraan, jarak, totalPerjalanan, totalCo2, persentase);

  @override
  String toString() {
    return 'VehicleEmissionModel(namaKendaraan: $namaKendaraan, jarak: $jarak, totalPerjalanan: $totalPerjalanan, totalCo2: $totalCo2, persentase: $persentase)';
  }
}

/// @nodoc
abstract mixin class $VehicleEmissionModelCopyWith<$Res> {
  factory $VehicleEmissionModelCopyWith(VehicleEmissionModel value,
          $Res Function(VehicleEmissionModel) _then) =
      _$VehicleEmissionModelCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'nama_kendaraan') String namaKendaraan,
      double jarak,
      @JsonKey(name: 'total_perjalanan') int totalPerjalanan,
      @JsonKey(name: 'total_co2') double totalCo2,
      String persentase});
}

/// @nodoc
class _$VehicleEmissionModelCopyWithImpl<$Res>
    implements $VehicleEmissionModelCopyWith<$Res> {
  _$VehicleEmissionModelCopyWithImpl(this._self, this._then);

  final VehicleEmissionModel _self;
  final $Res Function(VehicleEmissionModel) _then;

  /// Create a copy of VehicleEmissionModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? namaKendaraan = null,
    Object? jarak = null,
    Object? totalPerjalanan = null,
    Object? totalCo2 = null,
    Object? persentase = null,
  }) {
    return _then(_self.copyWith(
      namaKendaraan: null == namaKendaraan
          ? _self.namaKendaraan
          : namaKendaraan // ignore: cast_nullable_to_non_nullable
              as String,
      jarak: null == jarak
          ? _self.jarak
          : jarak // ignore: cast_nullable_to_non_nullable
              as double,
      totalPerjalanan: null == totalPerjalanan
          ? _self.totalPerjalanan
          : totalPerjalanan // ignore: cast_nullable_to_non_nullable
              as int,
      totalCo2: null == totalCo2
          ? _self.totalCo2
          : totalCo2 // ignore: cast_nullable_to_non_nullable
              as double,
      persentase: null == persentase
          ? _self.persentase
          : persentase // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [VehicleEmissionModel].
extension VehicleEmissionModelPatterns on VehicleEmissionModel {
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
    TResult Function(_VehicleEmissionModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleEmissionModel() when $default != null:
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
    TResult Function(_VehicleEmissionModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleEmissionModel():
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
    TResult? Function(_VehicleEmissionModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleEmissionModel() when $default != null:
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
            @JsonKey(name: 'nama_kendaraan') String namaKendaraan,
            double jarak,
            @JsonKey(name: 'total_perjalanan') int totalPerjalanan,
            @JsonKey(name: 'total_co2') double totalCo2,
            String persentase)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleEmissionModel() when $default != null:
        return $default(_that.namaKendaraan, _that.jarak, _that.totalPerjalanan,
            _that.totalCo2, _that.persentase);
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
            @JsonKey(name: 'nama_kendaraan') String namaKendaraan,
            double jarak,
            @JsonKey(name: 'total_perjalanan') int totalPerjalanan,
            @JsonKey(name: 'total_co2') double totalCo2,
            String persentase)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleEmissionModel():
        return $default(_that.namaKendaraan, _that.jarak, _that.totalPerjalanan,
            _that.totalCo2, _that.persentase);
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
            @JsonKey(name: 'nama_kendaraan') String namaKendaraan,
            double jarak,
            @JsonKey(name: 'total_perjalanan') int totalPerjalanan,
            @JsonKey(name: 'total_co2') double totalCo2,
            String persentase)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleEmissionModel() when $default != null:
        return $default(_that.namaKendaraan, _that.jarak, _that.totalPerjalanan,
            _that.totalCo2, _that.persentase);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _VehicleEmissionModel extends VehicleEmissionModel {
  const _VehicleEmissionModel(
      {@JsonKey(name: 'nama_kendaraan') required this.namaKendaraan,
      required this.jarak,
      @JsonKey(name: 'total_perjalanan') required this.totalPerjalanan,
      @JsonKey(name: 'total_co2') required this.totalCo2,
      required this.persentase})
      : super._();
  factory _VehicleEmissionModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleEmissionModelFromJson(json);

  @override
  @JsonKey(name: 'nama_kendaraan')
  final String namaKendaraan;
  @override
  final double jarak;
  @override
  @JsonKey(name: 'total_perjalanan')
  final int totalPerjalanan;
  @override
  @JsonKey(name: 'total_co2')
  final double totalCo2;
  @override
  final String persentase;

  /// Create a copy of VehicleEmissionModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$VehicleEmissionModelCopyWith<_VehicleEmissionModel> get copyWith =>
      __$VehicleEmissionModelCopyWithImpl<_VehicleEmissionModel>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$VehicleEmissionModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VehicleEmissionModel &&
            (identical(other.namaKendaraan, namaKendaraan) ||
                other.namaKendaraan == namaKendaraan) &&
            (identical(other.jarak, jarak) || other.jarak == jarak) &&
            (identical(other.totalPerjalanan, totalPerjalanan) ||
                other.totalPerjalanan == totalPerjalanan) &&
            (identical(other.totalCo2, totalCo2) ||
                other.totalCo2 == totalCo2) &&
            (identical(other.persentase, persentase) ||
                other.persentase == persentase));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, namaKendaraan, jarak, totalPerjalanan, totalCo2, persentase);

  @override
  String toString() {
    return 'VehicleEmissionModel(namaKendaraan: $namaKendaraan, jarak: $jarak, totalPerjalanan: $totalPerjalanan, totalCo2: $totalCo2, persentase: $persentase)';
  }
}

/// @nodoc
abstract mixin class _$VehicleEmissionModelCopyWith<$Res>
    implements $VehicleEmissionModelCopyWith<$Res> {
  factory _$VehicleEmissionModelCopyWith(_VehicleEmissionModel value,
          $Res Function(_VehicleEmissionModel) _then) =
      __$VehicleEmissionModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'nama_kendaraan') String namaKendaraan,
      double jarak,
      @JsonKey(name: 'total_perjalanan') int totalPerjalanan,
      @JsonKey(name: 'total_co2') double totalCo2,
      String persentase});
}

/// @nodoc
class __$VehicleEmissionModelCopyWithImpl<$Res>
    implements _$VehicleEmissionModelCopyWith<$Res> {
  __$VehicleEmissionModelCopyWithImpl(this._self, this._then);

  final _VehicleEmissionModel _self;
  final $Res Function(_VehicleEmissionModel) _then;

  /// Create a copy of VehicleEmissionModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? namaKendaraan = null,
    Object? jarak = null,
    Object? totalPerjalanan = null,
    Object? totalCo2 = null,
    Object? persentase = null,
  }) {
    return _then(_VehicleEmissionModel(
      namaKendaraan: null == namaKendaraan
          ? _self.namaKendaraan
          : namaKendaraan // ignore: cast_nullable_to_non_nullable
              as String,
      jarak: null == jarak
          ? _self.jarak
          : jarak // ignore: cast_nullable_to_non_nullable
              as double,
      totalPerjalanan: null == totalPerjalanan
          ? _self.totalPerjalanan
          : totalPerjalanan // ignore: cast_nullable_to_non_nullable
              as int,
      totalCo2: null == totalCo2
          ? _self.totalCo2
          : totalCo2 // ignore: cast_nullable_to_non_nullable
              as double,
      persentase: null == persentase
          ? _self.persentase
          : persentase // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

// dart format on
