// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'history_recap_response_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HistoryRecapResponseModel {
  SummaryRecapModel get summary;
  @JsonKey(name: 'weekly_stats')
  WeeklyStatsModel? get weeklyStats;
  InsightModel? get insight;
  @JsonKey(name: 'recent_trips')
  List<RecentTripModel> get recentTrips;
  List<VehicleRecapModel> get vehicles;
  TrendRecapModel get trend;

  /// Create a copy of HistoryRecapResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $HistoryRecapResponseModelCopyWith<HistoryRecapResponseModel> get copyWith =>
      _$HistoryRecapResponseModelCopyWithImpl<HistoryRecapResponseModel>(
          this as HistoryRecapResponseModel, _$identity);

  /// Serializes this HistoryRecapResponseModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is HistoryRecapResponseModel &&
            (identical(other.summary, summary) || other.summary == summary) &&
            (identical(other.weeklyStats, weeklyStats) ||
                other.weeklyStats == weeklyStats) &&
            (identical(other.insight, insight) || other.insight == insight) &&
            const DeepCollectionEquality()
                .equals(other.recentTrips, recentTrips) &&
            const DeepCollectionEquality().equals(other.vehicles, vehicles) &&
            (identical(other.trend, trend) || other.trend == trend));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      summary,
      weeklyStats,
      insight,
      const DeepCollectionEquality().hash(recentTrips),
      const DeepCollectionEquality().hash(vehicles),
      trend);

  @override
  String toString() {
    return 'HistoryRecapResponseModel(summary: $summary, weeklyStats: $weeklyStats, insight: $insight, recentTrips: $recentTrips, vehicles: $vehicles, trend: $trend)';
  }
}

/// @nodoc
abstract mixin class $HistoryRecapResponseModelCopyWith<$Res> {
  factory $HistoryRecapResponseModelCopyWith(HistoryRecapResponseModel value,
          $Res Function(HistoryRecapResponseModel) _then) =
      _$HistoryRecapResponseModelCopyWithImpl;
  @useResult
  $Res call(
      {SummaryRecapModel summary,
      @JsonKey(name: 'weekly_stats') WeeklyStatsModel? weeklyStats,
      InsightModel? insight,
      @JsonKey(name: 'recent_trips') List<RecentTripModel> recentTrips,
      List<VehicleRecapModel> vehicles,
      TrendRecapModel trend});

  $SummaryRecapModelCopyWith<$Res> get summary;
  $WeeklyStatsModelCopyWith<$Res>? get weeklyStats;
  $InsightModelCopyWith<$Res>? get insight;
  $TrendRecapModelCopyWith<$Res> get trend;
}

/// @nodoc
class _$HistoryRecapResponseModelCopyWithImpl<$Res>
    implements $HistoryRecapResponseModelCopyWith<$Res> {
  _$HistoryRecapResponseModelCopyWithImpl(this._self, this._then);

  final HistoryRecapResponseModel _self;
  final $Res Function(HistoryRecapResponseModel) _then;

  /// Create a copy of HistoryRecapResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? summary = null,
    Object? weeklyStats = freezed,
    Object? insight = freezed,
    Object? recentTrips = null,
    Object? vehicles = null,
    Object? trend = null,
  }) {
    return _then(_self.copyWith(
      summary: null == summary
          ? _self.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as SummaryRecapModel,
      weeklyStats: freezed == weeklyStats
          ? _self.weeklyStats
          : weeklyStats // ignore: cast_nullable_to_non_nullable
              as WeeklyStatsModel?,
      insight: freezed == insight
          ? _self.insight
          : insight // ignore: cast_nullable_to_non_nullable
              as InsightModel?,
      recentTrips: null == recentTrips
          ? _self.recentTrips
          : recentTrips // ignore: cast_nullable_to_non_nullable
              as List<RecentTripModel>,
      vehicles: null == vehicles
          ? _self.vehicles
          : vehicles // ignore: cast_nullable_to_non_nullable
              as List<VehicleRecapModel>,
      trend: null == trend
          ? _self.trend
          : trend // ignore: cast_nullable_to_non_nullable
              as TrendRecapModel,
    ));
  }

  /// Create a copy of HistoryRecapResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SummaryRecapModelCopyWith<$Res> get summary {
    return $SummaryRecapModelCopyWith<$Res>(_self.summary, (value) {
      return _then(_self.copyWith(summary: value));
    });
  }

  /// Create a copy of HistoryRecapResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $WeeklyStatsModelCopyWith<$Res>? get weeklyStats {
    if (_self.weeklyStats == null) {
      return null;
    }

    return $WeeklyStatsModelCopyWith<$Res>(_self.weeklyStats!, (value) {
      return _then(_self.copyWith(weeklyStats: value));
    });
  }

  /// Create a copy of HistoryRecapResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $InsightModelCopyWith<$Res>? get insight {
    if (_self.insight == null) {
      return null;
    }

    return $InsightModelCopyWith<$Res>(_self.insight!, (value) {
      return _then(_self.copyWith(insight: value));
    });
  }

  /// Create a copy of HistoryRecapResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TrendRecapModelCopyWith<$Res> get trend {
    return $TrendRecapModelCopyWith<$Res>(_self.trend, (value) {
      return _then(_self.copyWith(trend: value));
    });
  }
}

/// Adds pattern-matching-related methods to [HistoryRecapResponseModel].
extension HistoryRecapResponseModelPatterns on HistoryRecapResponseModel {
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
    TResult Function(_HistoryRecapResponseModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HistoryRecapResponseModel() when $default != null:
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
    TResult Function(_HistoryRecapResponseModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryRecapResponseModel():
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
    TResult? Function(_HistoryRecapResponseModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryRecapResponseModel() when $default != null:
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
            SummaryRecapModel summary,
            @JsonKey(name: 'weekly_stats') WeeklyStatsModel? weeklyStats,
            InsightModel? insight,
            @JsonKey(name: 'recent_trips') List<RecentTripModel> recentTrips,
            List<VehicleRecapModel> vehicles,
            TrendRecapModel trend)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HistoryRecapResponseModel() when $default != null:
        return $default(_that.summary, _that.weeklyStats, _that.insight,
            _that.recentTrips, _that.vehicles, _that.trend);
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
            SummaryRecapModel summary,
            @JsonKey(name: 'weekly_stats') WeeklyStatsModel? weeklyStats,
            InsightModel? insight,
            @JsonKey(name: 'recent_trips') List<RecentTripModel> recentTrips,
            List<VehicleRecapModel> vehicles,
            TrendRecapModel trend)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryRecapResponseModel():
        return $default(_that.summary, _that.weeklyStats, _that.insight,
            _that.recentTrips, _that.vehicles, _that.trend);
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
            SummaryRecapModel summary,
            @JsonKey(name: 'weekly_stats') WeeklyStatsModel? weeklyStats,
            InsightModel? insight,
            @JsonKey(name: 'recent_trips') List<RecentTripModel> recentTrips,
            List<VehicleRecapModel> vehicles,
            TrendRecapModel trend)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryRecapResponseModel() when $default != null:
        return $default(_that.summary, _that.weeklyStats, _that.insight,
            _that.recentTrips, _that.vehicles, _that.trend);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _HistoryRecapResponseModel extends HistoryRecapResponseModel {
  const _HistoryRecapResponseModel(
      {required this.summary,
      @JsonKey(name: 'weekly_stats') this.weeklyStats,
      this.insight,
      @JsonKey(name: 'recent_trips')
      final List<RecentTripModel> recentTrips = const [],
      required final List<VehicleRecapModel> vehicles,
      required this.trend})
      : _recentTrips = recentTrips,
        _vehicles = vehicles,
        super._();
  factory _HistoryRecapResponseModel.fromJson(Map<String, dynamic> json) =>
      _$HistoryRecapResponseModelFromJson(json);

  @override
  final SummaryRecapModel summary;
  @override
  @JsonKey(name: 'weekly_stats')
  final WeeklyStatsModel? weeklyStats;
  @override
  final InsightModel? insight;
  final List<RecentTripModel> _recentTrips;
  @override
  @JsonKey(name: 'recent_trips')
  List<RecentTripModel> get recentTrips {
    if (_recentTrips is EqualUnmodifiableListView) return _recentTrips;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_recentTrips);
  }

  final List<VehicleRecapModel> _vehicles;
  @override
  List<VehicleRecapModel> get vehicles {
    if (_vehicles is EqualUnmodifiableListView) return _vehicles;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_vehicles);
  }

  @override
  final TrendRecapModel trend;

  /// Create a copy of HistoryRecapResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$HistoryRecapResponseModelCopyWith<_HistoryRecapResponseModel>
      get copyWith =>
          __$HistoryRecapResponseModelCopyWithImpl<_HistoryRecapResponseModel>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$HistoryRecapResponseModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _HistoryRecapResponseModel &&
            (identical(other.summary, summary) || other.summary == summary) &&
            (identical(other.weeklyStats, weeklyStats) ||
                other.weeklyStats == weeklyStats) &&
            (identical(other.insight, insight) || other.insight == insight) &&
            const DeepCollectionEquality()
                .equals(other._recentTrips, _recentTrips) &&
            const DeepCollectionEquality().equals(other._vehicles, _vehicles) &&
            (identical(other.trend, trend) || other.trend == trend));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      summary,
      weeklyStats,
      insight,
      const DeepCollectionEquality().hash(_recentTrips),
      const DeepCollectionEquality().hash(_vehicles),
      trend);

  @override
  String toString() {
    return 'HistoryRecapResponseModel(summary: $summary, weeklyStats: $weeklyStats, insight: $insight, recentTrips: $recentTrips, vehicles: $vehicles, trend: $trend)';
  }
}

/// @nodoc
abstract mixin class _$HistoryRecapResponseModelCopyWith<$Res>
    implements $HistoryRecapResponseModelCopyWith<$Res> {
  factory _$HistoryRecapResponseModelCopyWith(_HistoryRecapResponseModel value,
          $Res Function(_HistoryRecapResponseModel) _then) =
      __$HistoryRecapResponseModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {SummaryRecapModel summary,
      @JsonKey(name: 'weekly_stats') WeeklyStatsModel? weeklyStats,
      InsightModel? insight,
      @JsonKey(name: 'recent_trips') List<RecentTripModel> recentTrips,
      List<VehicleRecapModel> vehicles,
      TrendRecapModel trend});

  @override
  $SummaryRecapModelCopyWith<$Res> get summary;
  @override
  $WeeklyStatsModelCopyWith<$Res>? get weeklyStats;
  @override
  $InsightModelCopyWith<$Res>? get insight;
  @override
  $TrendRecapModelCopyWith<$Res> get trend;
}

/// @nodoc
class __$HistoryRecapResponseModelCopyWithImpl<$Res>
    implements _$HistoryRecapResponseModelCopyWith<$Res> {
  __$HistoryRecapResponseModelCopyWithImpl(this._self, this._then);

  final _HistoryRecapResponseModel _self;
  final $Res Function(_HistoryRecapResponseModel) _then;

  /// Create a copy of HistoryRecapResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? summary = null,
    Object? weeklyStats = freezed,
    Object? insight = freezed,
    Object? recentTrips = null,
    Object? vehicles = null,
    Object? trend = null,
  }) {
    return _then(_HistoryRecapResponseModel(
      summary: null == summary
          ? _self.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as SummaryRecapModel,
      weeklyStats: freezed == weeklyStats
          ? _self.weeklyStats
          : weeklyStats // ignore: cast_nullable_to_non_nullable
              as WeeklyStatsModel?,
      insight: freezed == insight
          ? _self.insight
          : insight // ignore: cast_nullable_to_non_nullable
              as InsightModel?,
      recentTrips: null == recentTrips
          ? _self._recentTrips
          : recentTrips // ignore: cast_nullable_to_non_nullable
              as List<RecentTripModel>,
      vehicles: null == vehicles
          ? _self._vehicles
          : vehicles // ignore: cast_nullable_to_non_nullable
              as List<VehicleRecapModel>,
      trend: null == trend
          ? _self.trend
          : trend // ignore: cast_nullable_to_non_nullable
              as TrendRecapModel,
    ));
  }

  /// Create a copy of HistoryRecapResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SummaryRecapModelCopyWith<$Res> get summary {
    return $SummaryRecapModelCopyWith<$Res>(_self.summary, (value) {
      return _then(_self.copyWith(summary: value));
    });
  }

  /// Create a copy of HistoryRecapResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $WeeklyStatsModelCopyWith<$Res>? get weeklyStats {
    if (_self.weeklyStats == null) {
      return null;
    }

    return $WeeklyStatsModelCopyWith<$Res>(_self.weeklyStats!, (value) {
      return _then(_self.copyWith(weeklyStats: value));
    });
  }

  /// Create a copy of HistoryRecapResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $InsightModelCopyWith<$Res>? get insight {
    if (_self.insight == null) {
      return null;
    }

    return $InsightModelCopyWith<$Res>(_self.insight!, (value) {
      return _then(_self.copyWith(insight: value));
    });
  }

  /// Create a copy of HistoryRecapResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TrendRecapModelCopyWith<$Res> get trend {
    return $TrendRecapModelCopyWith<$Res>(_self.trend, (value) {
      return _then(_self.copyWith(trend: value));
    });
  }
}

/// @nodoc
mixin _$StatMetricModel {
  double get value;
  @JsonKey(name: 'change_pct')
  double get changePct;

  /// Create a copy of StatMetricModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $StatMetricModelCopyWith<StatMetricModel> get copyWith =>
      _$StatMetricModelCopyWithImpl<StatMetricModel>(
          this as StatMetricModel, _$identity);

  /// Serializes this StatMetricModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is StatMetricModel &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.changePct, changePct) ||
                other.changePct == changePct));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, value, changePct);

  @override
  String toString() {
    return 'StatMetricModel(value: $value, changePct: $changePct)';
  }
}

/// @nodoc
abstract mixin class $StatMetricModelCopyWith<$Res> {
  factory $StatMetricModelCopyWith(
          StatMetricModel value, $Res Function(StatMetricModel) _then) =
      _$StatMetricModelCopyWithImpl;
  @useResult
  $Res call({double value, @JsonKey(name: 'change_pct') double changePct});
}

/// @nodoc
class _$StatMetricModelCopyWithImpl<$Res>
    implements $StatMetricModelCopyWith<$Res> {
  _$StatMetricModelCopyWithImpl(this._self, this._then);

  final StatMetricModel _self;
  final $Res Function(StatMetricModel) _then;

  /// Create a copy of StatMetricModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? value = null,
    Object? changePct = null,
  }) {
    return _then(_self.copyWith(
      value: null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
      changePct: null == changePct
          ? _self.changePct
          : changePct // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// Adds pattern-matching-related methods to [StatMetricModel].
extension StatMetricModelPatterns on StatMetricModel {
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
    TResult Function(_StatMetricModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _StatMetricModel() when $default != null:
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
    TResult Function(_StatMetricModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _StatMetricModel():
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
    TResult? Function(_StatMetricModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _StatMetricModel() when $default != null:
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
            double value, @JsonKey(name: 'change_pct') double changePct)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _StatMetricModel() when $default != null:
        return $default(_that.value, _that.changePct);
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
            double value, @JsonKey(name: 'change_pct') double changePct)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _StatMetricModel():
        return $default(_that.value, _that.changePct);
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
            double value, @JsonKey(name: 'change_pct') double changePct)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _StatMetricModel() when $default != null:
        return $default(_that.value, _that.changePct);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _StatMetricModel extends StatMetricModel {
  const _StatMetricModel(
      {required this.value,
      @JsonKey(name: 'change_pct') required this.changePct})
      : super._();
  factory _StatMetricModel.fromJson(Map<String, dynamic> json) =>
      _$StatMetricModelFromJson(json);

  @override
  final double value;
  @override
  @JsonKey(name: 'change_pct')
  final double changePct;

  /// Create a copy of StatMetricModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$StatMetricModelCopyWith<_StatMetricModel> get copyWith =>
      __$StatMetricModelCopyWithImpl<_StatMetricModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$StatMetricModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _StatMetricModel &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.changePct, changePct) ||
                other.changePct == changePct));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, value, changePct);

  @override
  String toString() {
    return 'StatMetricModel(value: $value, changePct: $changePct)';
  }
}

/// @nodoc
abstract mixin class _$StatMetricModelCopyWith<$Res>
    implements $StatMetricModelCopyWith<$Res> {
  factory _$StatMetricModelCopyWith(
          _StatMetricModel value, $Res Function(_StatMetricModel) _then) =
      __$StatMetricModelCopyWithImpl;
  @override
  @useResult
  $Res call({double value, @JsonKey(name: 'change_pct') double changePct});
}

/// @nodoc
class __$StatMetricModelCopyWithImpl<$Res>
    implements _$StatMetricModelCopyWith<$Res> {
  __$StatMetricModelCopyWithImpl(this._self, this._then);

  final _StatMetricModel _self;
  final $Res Function(_StatMetricModel) _then;

  /// Create a copy of StatMetricModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? value = null,
    Object? changePct = null,
  }) {
    return _then(_StatMetricModel(
      value: null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
      changePct: null == changePct
          ? _self.changePct
          : changePct // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
mixin _$WeeklyStatsModel {
  @JsonKey(name: 'total_emission')
  TotalEmissionMetricModel get totalEmission;
  @JsonKey(name: 'total_trips')
  StatMetricModel get totalTrips;
  @JsonKey(name: 'total_distance')
  StatMetricModel get totalDistance;
  @JsonKey(name: 'avg_emission_per_km')
  StatMetricModel
      get avgEmissionPerKm; // Default (bukan required) - field ini baru ditambah belakangan, jadi
// kalau backend yang diakses belum di-deploy dengan perubahan ini,
// response-nya belum punya key ini sama sekali.
  @JsonKey(name: 'avg_speed')
  StatMetricModel get avgSpeed;
  @JsonKey(name: 'efficiency_score')
  StatMetricModel get efficiencyScore;

  /// Create a copy of WeeklyStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $WeeklyStatsModelCopyWith<WeeklyStatsModel> get copyWith =>
      _$WeeklyStatsModelCopyWithImpl<WeeklyStatsModel>(
          this as WeeklyStatsModel, _$identity);

  /// Serializes this WeeklyStatsModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is WeeklyStatsModel &&
            (identical(other.totalEmission, totalEmission) ||
                other.totalEmission == totalEmission) &&
            (identical(other.totalTrips, totalTrips) ||
                other.totalTrips == totalTrips) &&
            (identical(other.totalDistance, totalDistance) ||
                other.totalDistance == totalDistance) &&
            (identical(other.avgEmissionPerKm, avgEmissionPerKm) ||
                other.avgEmissionPerKm == avgEmissionPerKm) &&
            (identical(other.avgSpeed, avgSpeed) ||
                other.avgSpeed == avgSpeed) &&
            (identical(other.efficiencyScore, efficiencyScore) ||
                other.efficiencyScore == efficiencyScore));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, totalEmission, totalTrips,
      totalDistance, avgEmissionPerKm, avgSpeed, efficiencyScore);

  @override
  String toString() {
    return 'WeeklyStatsModel(totalEmission: $totalEmission, totalTrips: $totalTrips, totalDistance: $totalDistance, avgEmissionPerKm: $avgEmissionPerKm, avgSpeed: $avgSpeed, efficiencyScore: $efficiencyScore)';
  }
}

/// @nodoc
abstract mixin class $WeeklyStatsModelCopyWith<$Res> {
  factory $WeeklyStatsModelCopyWith(
          WeeklyStatsModel value, $Res Function(WeeklyStatsModel) _then) =
      _$WeeklyStatsModelCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'total_emission') TotalEmissionMetricModel totalEmission,
      @JsonKey(name: 'total_trips') StatMetricModel totalTrips,
      @JsonKey(name: 'total_distance') StatMetricModel totalDistance,
      @JsonKey(name: 'avg_emission_per_km') StatMetricModel avgEmissionPerKm,
      @JsonKey(name: 'avg_speed') StatMetricModel avgSpeed,
      @JsonKey(name: 'efficiency_score') StatMetricModel efficiencyScore});

  $TotalEmissionMetricModelCopyWith<$Res> get totalEmission;
  $StatMetricModelCopyWith<$Res> get totalTrips;
  $StatMetricModelCopyWith<$Res> get totalDistance;
  $StatMetricModelCopyWith<$Res> get avgEmissionPerKm;
  $StatMetricModelCopyWith<$Res> get avgSpeed;
  $StatMetricModelCopyWith<$Res> get efficiencyScore;
}

/// @nodoc
class _$WeeklyStatsModelCopyWithImpl<$Res>
    implements $WeeklyStatsModelCopyWith<$Res> {
  _$WeeklyStatsModelCopyWithImpl(this._self, this._then);

  final WeeklyStatsModel _self;
  final $Res Function(WeeklyStatsModel) _then;

  /// Create a copy of WeeklyStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalEmission = null,
    Object? totalTrips = null,
    Object? totalDistance = null,
    Object? avgEmissionPerKm = null,
    Object? avgSpeed = null,
    Object? efficiencyScore = null,
  }) {
    return _then(_self.copyWith(
      totalEmission: null == totalEmission
          ? _self.totalEmission
          : totalEmission // ignore: cast_nullable_to_non_nullable
              as TotalEmissionMetricModel,
      totalTrips: null == totalTrips
          ? _self.totalTrips
          : totalTrips // ignore: cast_nullable_to_non_nullable
              as StatMetricModel,
      totalDistance: null == totalDistance
          ? _self.totalDistance
          : totalDistance // ignore: cast_nullable_to_non_nullable
              as StatMetricModel,
      avgEmissionPerKm: null == avgEmissionPerKm
          ? _self.avgEmissionPerKm
          : avgEmissionPerKm // ignore: cast_nullable_to_non_nullable
              as StatMetricModel,
      avgSpeed: null == avgSpeed
          ? _self.avgSpeed
          : avgSpeed // ignore: cast_nullable_to_non_nullable
              as StatMetricModel,
      efficiencyScore: null == efficiencyScore
          ? _self.efficiencyScore
          : efficiencyScore // ignore: cast_nullable_to_non_nullable
              as StatMetricModel,
    ));
  }

  /// Create a copy of WeeklyStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TotalEmissionMetricModelCopyWith<$Res> get totalEmission {
    return $TotalEmissionMetricModelCopyWith<$Res>(_self.totalEmission,
        (value) {
      return _then(_self.copyWith(totalEmission: value));
    });
  }

  /// Create a copy of WeeklyStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StatMetricModelCopyWith<$Res> get totalTrips {
    return $StatMetricModelCopyWith<$Res>(_self.totalTrips, (value) {
      return _then(_self.copyWith(totalTrips: value));
    });
  }

  /// Create a copy of WeeklyStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StatMetricModelCopyWith<$Res> get totalDistance {
    return $StatMetricModelCopyWith<$Res>(_self.totalDistance, (value) {
      return _then(_self.copyWith(totalDistance: value));
    });
  }

  /// Create a copy of WeeklyStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StatMetricModelCopyWith<$Res> get avgEmissionPerKm {
    return $StatMetricModelCopyWith<$Res>(_self.avgEmissionPerKm, (value) {
      return _then(_self.copyWith(avgEmissionPerKm: value));
    });
  }

  /// Create a copy of WeeklyStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StatMetricModelCopyWith<$Res> get avgSpeed {
    return $StatMetricModelCopyWith<$Res>(_self.avgSpeed, (value) {
      return _then(_self.copyWith(avgSpeed: value));
    });
  }

  /// Create a copy of WeeklyStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StatMetricModelCopyWith<$Res> get efficiencyScore {
    return $StatMetricModelCopyWith<$Res>(_self.efficiencyScore, (value) {
      return _then(_self.copyWith(efficiencyScore: value));
    });
  }
}

/// Adds pattern-matching-related methods to [WeeklyStatsModel].
extension WeeklyStatsModelPatterns on WeeklyStatsModel {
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
    TResult Function(_WeeklyStatsModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _WeeklyStatsModel() when $default != null:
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
    TResult Function(_WeeklyStatsModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WeeklyStatsModel():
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
    TResult? Function(_WeeklyStatsModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WeeklyStatsModel() when $default != null:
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
            @JsonKey(name: 'total_emission')
            TotalEmissionMetricModel totalEmission,
            @JsonKey(name: 'total_trips') StatMetricModel totalTrips,
            @JsonKey(name: 'total_distance') StatMetricModel totalDistance,
            @JsonKey(name: 'avg_emission_per_km')
            StatMetricModel avgEmissionPerKm,
            @JsonKey(name: 'avg_speed') StatMetricModel avgSpeed,
            @JsonKey(name: 'efficiency_score') StatMetricModel efficiencyScore)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _WeeklyStatsModel() when $default != null:
        return $default(
            _that.totalEmission,
            _that.totalTrips,
            _that.totalDistance,
            _that.avgEmissionPerKm,
            _that.avgSpeed,
            _that.efficiencyScore);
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
            @JsonKey(name: 'total_emission')
            TotalEmissionMetricModel totalEmission,
            @JsonKey(name: 'total_trips') StatMetricModel totalTrips,
            @JsonKey(name: 'total_distance') StatMetricModel totalDistance,
            @JsonKey(name: 'avg_emission_per_km')
            StatMetricModel avgEmissionPerKm,
            @JsonKey(name: 'avg_speed') StatMetricModel avgSpeed,
            @JsonKey(name: 'efficiency_score') StatMetricModel efficiencyScore)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WeeklyStatsModel():
        return $default(
            _that.totalEmission,
            _that.totalTrips,
            _that.totalDistance,
            _that.avgEmissionPerKm,
            _that.avgSpeed,
            _that.efficiencyScore);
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
            @JsonKey(name: 'total_emission')
            TotalEmissionMetricModel totalEmission,
            @JsonKey(name: 'total_trips') StatMetricModel totalTrips,
            @JsonKey(name: 'total_distance') StatMetricModel totalDistance,
            @JsonKey(name: 'avg_emission_per_km')
            StatMetricModel avgEmissionPerKm,
            @JsonKey(name: 'avg_speed') StatMetricModel avgSpeed,
            @JsonKey(name: 'efficiency_score') StatMetricModel efficiencyScore)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WeeklyStatsModel() when $default != null:
        return $default(
            _that.totalEmission,
            _that.totalTrips,
            _that.totalDistance,
            _that.avgEmissionPerKm,
            _that.avgSpeed,
            _that.efficiencyScore);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _WeeklyStatsModel extends WeeklyStatsModel {
  const _WeeklyStatsModel(
      {@JsonKey(name: 'total_emission') required this.totalEmission,
      @JsonKey(name: 'total_trips') required this.totalTrips,
      @JsonKey(name: 'total_distance') required this.totalDistance,
      @JsonKey(name: 'avg_emission_per_km') required this.avgEmissionPerKm,
      @JsonKey(name: 'avg_speed')
      this.avgSpeed = const StatMetricModel(value: 0, changePct: 0),
      @JsonKey(name: 'efficiency_score')
      this.efficiencyScore = const StatMetricModel(value: 0, changePct: 0)})
      : super._();
  factory _WeeklyStatsModel.fromJson(Map<String, dynamic> json) =>
      _$WeeklyStatsModelFromJson(json);

  @override
  @JsonKey(name: 'total_emission')
  final TotalEmissionMetricModel totalEmission;
  @override
  @JsonKey(name: 'total_trips')
  final StatMetricModel totalTrips;
  @override
  @JsonKey(name: 'total_distance')
  final StatMetricModel totalDistance;
  @override
  @JsonKey(name: 'avg_emission_per_km')
  final StatMetricModel avgEmissionPerKm;
// Default (bukan required) - field ini baru ditambah belakangan, jadi
// kalau backend yang diakses belum di-deploy dengan perubahan ini,
// response-nya belum punya key ini sama sekali.
  @override
  @JsonKey(name: 'avg_speed')
  final StatMetricModel avgSpeed;
  @override
  @JsonKey(name: 'efficiency_score')
  final StatMetricModel efficiencyScore;

  /// Create a copy of WeeklyStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$WeeklyStatsModelCopyWith<_WeeklyStatsModel> get copyWith =>
      __$WeeklyStatsModelCopyWithImpl<_WeeklyStatsModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$WeeklyStatsModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _WeeklyStatsModel &&
            (identical(other.totalEmission, totalEmission) ||
                other.totalEmission == totalEmission) &&
            (identical(other.totalTrips, totalTrips) ||
                other.totalTrips == totalTrips) &&
            (identical(other.totalDistance, totalDistance) ||
                other.totalDistance == totalDistance) &&
            (identical(other.avgEmissionPerKm, avgEmissionPerKm) ||
                other.avgEmissionPerKm == avgEmissionPerKm) &&
            (identical(other.avgSpeed, avgSpeed) ||
                other.avgSpeed == avgSpeed) &&
            (identical(other.efficiencyScore, efficiencyScore) ||
                other.efficiencyScore == efficiencyScore));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, totalEmission, totalTrips,
      totalDistance, avgEmissionPerKm, avgSpeed, efficiencyScore);

  @override
  String toString() {
    return 'WeeklyStatsModel(totalEmission: $totalEmission, totalTrips: $totalTrips, totalDistance: $totalDistance, avgEmissionPerKm: $avgEmissionPerKm, avgSpeed: $avgSpeed, efficiencyScore: $efficiencyScore)';
  }
}

/// @nodoc
abstract mixin class _$WeeklyStatsModelCopyWith<$Res>
    implements $WeeklyStatsModelCopyWith<$Res> {
  factory _$WeeklyStatsModelCopyWith(
          _WeeklyStatsModel value, $Res Function(_WeeklyStatsModel) _then) =
      __$WeeklyStatsModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'total_emission') TotalEmissionMetricModel totalEmission,
      @JsonKey(name: 'total_trips') StatMetricModel totalTrips,
      @JsonKey(name: 'total_distance') StatMetricModel totalDistance,
      @JsonKey(name: 'avg_emission_per_km') StatMetricModel avgEmissionPerKm,
      @JsonKey(name: 'avg_speed') StatMetricModel avgSpeed,
      @JsonKey(name: 'efficiency_score') StatMetricModel efficiencyScore});

  @override
  $TotalEmissionMetricModelCopyWith<$Res> get totalEmission;
  @override
  $StatMetricModelCopyWith<$Res> get totalTrips;
  @override
  $StatMetricModelCopyWith<$Res> get totalDistance;
  @override
  $StatMetricModelCopyWith<$Res> get avgEmissionPerKm;
  @override
  $StatMetricModelCopyWith<$Res> get avgSpeed;
  @override
  $StatMetricModelCopyWith<$Res> get efficiencyScore;
}

/// @nodoc
class __$WeeklyStatsModelCopyWithImpl<$Res>
    implements _$WeeklyStatsModelCopyWith<$Res> {
  __$WeeklyStatsModelCopyWithImpl(this._self, this._then);

  final _WeeklyStatsModel _self;
  final $Res Function(_WeeklyStatsModel) _then;

  /// Create a copy of WeeklyStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? totalEmission = null,
    Object? totalTrips = null,
    Object? totalDistance = null,
    Object? avgEmissionPerKm = null,
    Object? avgSpeed = null,
    Object? efficiencyScore = null,
  }) {
    return _then(_WeeklyStatsModel(
      totalEmission: null == totalEmission
          ? _self.totalEmission
          : totalEmission // ignore: cast_nullable_to_non_nullable
              as TotalEmissionMetricModel,
      totalTrips: null == totalTrips
          ? _self.totalTrips
          : totalTrips // ignore: cast_nullable_to_non_nullable
              as StatMetricModel,
      totalDistance: null == totalDistance
          ? _self.totalDistance
          : totalDistance // ignore: cast_nullable_to_non_nullable
              as StatMetricModel,
      avgEmissionPerKm: null == avgEmissionPerKm
          ? _self.avgEmissionPerKm
          : avgEmissionPerKm // ignore: cast_nullable_to_non_nullable
              as StatMetricModel,
      avgSpeed: null == avgSpeed
          ? _self.avgSpeed
          : avgSpeed // ignore: cast_nullable_to_non_nullable
              as StatMetricModel,
      efficiencyScore: null == efficiencyScore
          ? _self.efficiencyScore
          : efficiencyScore // ignore: cast_nullable_to_non_nullable
              as StatMetricModel,
    ));
  }

  /// Create a copy of WeeklyStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TotalEmissionMetricModelCopyWith<$Res> get totalEmission {
    return $TotalEmissionMetricModelCopyWith<$Res>(_self.totalEmission,
        (value) {
      return _then(_self.copyWith(totalEmission: value));
    });
  }

  /// Create a copy of WeeklyStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StatMetricModelCopyWith<$Res> get totalTrips {
    return $StatMetricModelCopyWith<$Res>(_self.totalTrips, (value) {
      return _then(_self.copyWith(totalTrips: value));
    });
  }

  /// Create a copy of WeeklyStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StatMetricModelCopyWith<$Res> get totalDistance {
    return $StatMetricModelCopyWith<$Res>(_self.totalDistance, (value) {
      return _then(_self.copyWith(totalDistance: value));
    });
  }

  /// Create a copy of WeeklyStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StatMetricModelCopyWith<$Res> get avgEmissionPerKm {
    return $StatMetricModelCopyWith<$Res>(_self.avgEmissionPerKm, (value) {
      return _then(_self.copyWith(avgEmissionPerKm: value));
    });
  }

  /// Create a copy of WeeklyStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StatMetricModelCopyWith<$Res> get avgSpeed {
    return $StatMetricModelCopyWith<$Res>(_self.avgSpeed, (value) {
      return _then(_self.copyWith(avgSpeed: value));
    });
  }

  /// Create a copy of WeeklyStatsModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StatMetricModelCopyWith<$Res> get efficiencyScore {
    return $StatMetricModelCopyWith<$Res>(_self.efficiencyScore, (value) {
      return _then(_self.copyWith(efficiencyScore: value));
    });
  }
}

/// @nodoc
mixin _$TotalEmissionMetricModel {
  double get value;
  @JsonKey(name: 'change_pct')
  double get changePct;
  double get co2;
  double get ch4;
  double get n2o;

  /// Create a copy of TotalEmissionMetricModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TotalEmissionMetricModelCopyWith<TotalEmissionMetricModel> get copyWith =>
      _$TotalEmissionMetricModelCopyWithImpl<TotalEmissionMetricModel>(
          this as TotalEmissionMetricModel, _$identity);

  /// Serializes this TotalEmissionMetricModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TotalEmissionMetricModel &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.changePct, changePct) ||
                other.changePct == changePct) &&
            (identical(other.co2, co2) || other.co2 == co2) &&
            (identical(other.ch4, ch4) || other.ch4 == ch4) &&
            (identical(other.n2o, n2o) || other.n2o == n2o));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, value, changePct, co2, ch4, n2o);

  @override
  String toString() {
    return 'TotalEmissionMetricModel(value: $value, changePct: $changePct, co2: $co2, ch4: $ch4, n2o: $n2o)';
  }
}

/// @nodoc
abstract mixin class $TotalEmissionMetricModelCopyWith<$Res> {
  factory $TotalEmissionMetricModelCopyWith(TotalEmissionMetricModel value,
          $Res Function(TotalEmissionMetricModel) _then) =
      _$TotalEmissionMetricModelCopyWithImpl;
  @useResult
  $Res call(
      {double value,
      @JsonKey(name: 'change_pct') double changePct,
      double co2,
      double ch4,
      double n2o});
}

/// @nodoc
class _$TotalEmissionMetricModelCopyWithImpl<$Res>
    implements $TotalEmissionMetricModelCopyWith<$Res> {
  _$TotalEmissionMetricModelCopyWithImpl(this._self, this._then);

  final TotalEmissionMetricModel _self;
  final $Res Function(TotalEmissionMetricModel) _then;

  /// Create a copy of TotalEmissionMetricModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? value = null,
    Object? changePct = null,
    Object? co2 = null,
    Object? ch4 = null,
    Object? n2o = null,
  }) {
    return _then(_self.copyWith(
      value: null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
      changePct: null == changePct
          ? _self.changePct
          : changePct // ignore: cast_nullable_to_non_nullable
              as double,
      co2: null == co2
          ? _self.co2
          : co2 // ignore: cast_nullable_to_non_nullable
              as double,
      ch4: null == ch4
          ? _self.ch4
          : ch4 // ignore: cast_nullable_to_non_nullable
              as double,
      n2o: null == n2o
          ? _self.n2o
          : n2o // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// Adds pattern-matching-related methods to [TotalEmissionMetricModel].
extension TotalEmissionMetricModelPatterns on TotalEmissionMetricModel {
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
    TResult Function(_TotalEmissionMetricModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TotalEmissionMetricModel() when $default != null:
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
    TResult Function(_TotalEmissionMetricModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TotalEmissionMetricModel():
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
    TResult? Function(_TotalEmissionMetricModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TotalEmissionMetricModel() when $default != null:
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
            double value,
            @JsonKey(name: 'change_pct') double changePct,
            double co2,
            double ch4,
            double n2o)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TotalEmissionMetricModel() when $default != null:
        return $default(
            _that.value, _that.changePct, _that.co2, _that.ch4, _that.n2o);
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
            double value,
            @JsonKey(name: 'change_pct') double changePct,
            double co2,
            double ch4,
            double n2o)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TotalEmissionMetricModel():
        return $default(
            _that.value, _that.changePct, _that.co2, _that.ch4, _that.n2o);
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
            double value,
            @JsonKey(name: 'change_pct') double changePct,
            double co2,
            double ch4,
            double n2o)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TotalEmissionMetricModel() when $default != null:
        return $default(
            _that.value, _that.changePct, _that.co2, _that.ch4, _that.n2o);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TotalEmissionMetricModel extends TotalEmissionMetricModel {
  const _TotalEmissionMetricModel(
      {required this.value,
      @JsonKey(name: 'change_pct') required this.changePct,
      this.co2 = 0,
      this.ch4 = 0,
      this.n2o = 0})
      : super._();
  factory _TotalEmissionMetricModel.fromJson(Map<String, dynamic> json) =>
      _$TotalEmissionMetricModelFromJson(json);

  @override
  final double value;
  @override
  @JsonKey(name: 'change_pct')
  final double changePct;
  @override
  @JsonKey()
  final double co2;
  @override
  @JsonKey()
  final double ch4;
  @override
  @JsonKey()
  final double n2o;

  /// Create a copy of TotalEmissionMetricModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TotalEmissionMetricModelCopyWith<_TotalEmissionMetricModel> get copyWith =>
      __$TotalEmissionMetricModelCopyWithImpl<_TotalEmissionMetricModel>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TotalEmissionMetricModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TotalEmissionMetricModel &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.changePct, changePct) ||
                other.changePct == changePct) &&
            (identical(other.co2, co2) || other.co2 == co2) &&
            (identical(other.ch4, ch4) || other.ch4 == ch4) &&
            (identical(other.n2o, n2o) || other.n2o == n2o));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, value, changePct, co2, ch4, n2o);

  @override
  String toString() {
    return 'TotalEmissionMetricModel(value: $value, changePct: $changePct, co2: $co2, ch4: $ch4, n2o: $n2o)';
  }
}

/// @nodoc
abstract mixin class _$TotalEmissionMetricModelCopyWith<$Res>
    implements $TotalEmissionMetricModelCopyWith<$Res> {
  factory _$TotalEmissionMetricModelCopyWith(_TotalEmissionMetricModel value,
          $Res Function(_TotalEmissionMetricModel) _then) =
      __$TotalEmissionMetricModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {double value,
      @JsonKey(name: 'change_pct') double changePct,
      double co2,
      double ch4,
      double n2o});
}

/// @nodoc
class __$TotalEmissionMetricModelCopyWithImpl<$Res>
    implements _$TotalEmissionMetricModelCopyWith<$Res> {
  __$TotalEmissionMetricModelCopyWithImpl(this._self, this._then);

  final _TotalEmissionMetricModel _self;
  final $Res Function(_TotalEmissionMetricModel) _then;

  /// Create a copy of TotalEmissionMetricModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? value = null,
    Object? changePct = null,
    Object? co2 = null,
    Object? ch4 = null,
    Object? n2o = null,
  }) {
    return _then(_TotalEmissionMetricModel(
      value: null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
      changePct: null == changePct
          ? _self.changePct
          : changePct // ignore: cast_nullable_to_non_nullable
              as double,
      co2: null == co2
          ? _self.co2
          : co2 // ignore: cast_nullable_to_non_nullable
              as double,
      ch4: null == ch4
          ? _self.ch4
          : ch4 // ignore: cast_nullable_to_non_nullable
              as double,
      n2o: null == n2o
          ? _self.n2o
          : n2o // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
mixin _$PeakTripModel {
  @JsonKey(name: 'day_name')
  String get dayName;
  @JsonKey(name: 'time_of_day')
  String get timeOfDay;
  String get time;

  /// Create a copy of PeakTripModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PeakTripModelCopyWith<PeakTripModel> get copyWith =>
      _$PeakTripModelCopyWithImpl<PeakTripModel>(
          this as PeakTripModel, _$identity);

  /// Serializes this PeakTripModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PeakTripModel &&
            (identical(other.dayName, dayName) || other.dayName == dayName) &&
            (identical(other.timeOfDay, timeOfDay) ||
                other.timeOfDay == timeOfDay) &&
            (identical(other.time, time) || other.time == time));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, dayName, timeOfDay, time);

  @override
  String toString() {
    return 'PeakTripModel(dayName: $dayName, timeOfDay: $timeOfDay, time: $time)';
  }
}

/// @nodoc
abstract mixin class $PeakTripModelCopyWith<$Res> {
  factory $PeakTripModelCopyWith(
          PeakTripModel value, $Res Function(PeakTripModel) _then) =
      _$PeakTripModelCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'day_name') String dayName,
      @JsonKey(name: 'time_of_day') String timeOfDay,
      String time});
}

/// @nodoc
class _$PeakTripModelCopyWithImpl<$Res>
    implements $PeakTripModelCopyWith<$Res> {
  _$PeakTripModelCopyWithImpl(this._self, this._then);

  final PeakTripModel _self;
  final $Res Function(PeakTripModel) _then;

  /// Create a copy of PeakTripModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? dayName = null,
    Object? timeOfDay = null,
    Object? time = null,
  }) {
    return _then(_self.copyWith(
      dayName: null == dayName
          ? _self.dayName
          : dayName // ignore: cast_nullable_to_non_nullable
              as String,
      timeOfDay: null == timeOfDay
          ? _self.timeOfDay
          : timeOfDay // ignore: cast_nullable_to_non_nullable
              as String,
      time: null == time
          ? _self.time
          : time // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [PeakTripModel].
extension PeakTripModelPatterns on PeakTripModel {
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
    TResult Function(_PeakTripModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PeakTripModel() when $default != null:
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
    TResult Function(_PeakTripModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PeakTripModel():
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
    TResult? Function(_PeakTripModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PeakTripModel() when $default != null:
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
    TResult Function(@JsonKey(name: 'day_name') String dayName,
            @JsonKey(name: 'time_of_day') String timeOfDay, String time)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PeakTripModel() when $default != null:
        return $default(_that.dayName, _that.timeOfDay, _that.time);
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
    TResult Function(@JsonKey(name: 'day_name') String dayName,
            @JsonKey(name: 'time_of_day') String timeOfDay, String time)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PeakTripModel():
        return $default(_that.dayName, _that.timeOfDay, _that.time);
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
    TResult? Function(@JsonKey(name: 'day_name') String dayName,
            @JsonKey(name: 'time_of_day') String timeOfDay, String time)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PeakTripModel() when $default != null:
        return $default(_that.dayName, _that.timeOfDay, _that.time);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _PeakTripModel extends PeakTripModel {
  const _PeakTripModel(
      {@JsonKey(name: 'day_name') required this.dayName,
      @JsonKey(name: 'time_of_day') required this.timeOfDay,
      required this.time})
      : super._();
  factory _PeakTripModel.fromJson(Map<String, dynamic> json) =>
      _$PeakTripModelFromJson(json);

  @override
  @JsonKey(name: 'day_name')
  final String dayName;
  @override
  @JsonKey(name: 'time_of_day')
  final String timeOfDay;
  @override
  final String time;

  /// Create a copy of PeakTripModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PeakTripModelCopyWith<_PeakTripModel> get copyWith =>
      __$PeakTripModelCopyWithImpl<_PeakTripModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$PeakTripModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PeakTripModel &&
            (identical(other.dayName, dayName) || other.dayName == dayName) &&
            (identical(other.timeOfDay, timeOfDay) ||
                other.timeOfDay == timeOfDay) &&
            (identical(other.time, time) || other.time == time));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, dayName, timeOfDay, time);

  @override
  String toString() {
    return 'PeakTripModel(dayName: $dayName, timeOfDay: $timeOfDay, time: $time)';
  }
}

/// @nodoc
abstract mixin class _$PeakTripModelCopyWith<$Res>
    implements $PeakTripModelCopyWith<$Res> {
  factory _$PeakTripModelCopyWith(
          _PeakTripModel value, $Res Function(_PeakTripModel) _then) =
      __$PeakTripModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'day_name') String dayName,
      @JsonKey(name: 'time_of_day') String timeOfDay,
      String time});
}

/// @nodoc
class __$PeakTripModelCopyWithImpl<$Res>
    implements _$PeakTripModelCopyWith<$Res> {
  __$PeakTripModelCopyWithImpl(this._self, this._then);

  final _PeakTripModel _self;
  final $Res Function(_PeakTripModel) _then;

  /// Create a copy of PeakTripModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? dayName = null,
    Object? timeOfDay = null,
    Object? time = null,
  }) {
    return _then(_PeakTripModel(
      dayName: null == dayName
          ? _self.dayName
          : dayName // ignore: cast_nullable_to_non_nullable
              as String,
      timeOfDay: null == timeOfDay
          ? _self.timeOfDay
          : timeOfDay // ignore: cast_nullable_to_non_nullable
              as String,
      time: null == time
          ? _self.time
          : time // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
mixin _$InsightModel {
  @JsonKey(name: 'co2_change_pct')
  double get co2ChangePct;
  @JsonKey(name: 'peak_trip')
  PeakTripModel? get peakTrip;

  /// Create a copy of InsightModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $InsightModelCopyWith<InsightModel> get copyWith =>
      _$InsightModelCopyWithImpl<InsightModel>(
          this as InsightModel, _$identity);

  /// Serializes this InsightModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is InsightModel &&
            (identical(other.co2ChangePct, co2ChangePct) ||
                other.co2ChangePct == co2ChangePct) &&
            (identical(other.peakTrip, peakTrip) ||
                other.peakTrip == peakTrip));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, co2ChangePct, peakTrip);

  @override
  String toString() {
    return 'InsightModel(co2ChangePct: $co2ChangePct, peakTrip: $peakTrip)';
  }
}

/// @nodoc
abstract mixin class $InsightModelCopyWith<$Res> {
  factory $InsightModelCopyWith(
          InsightModel value, $Res Function(InsightModel) _then) =
      _$InsightModelCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'co2_change_pct') double co2ChangePct,
      @JsonKey(name: 'peak_trip') PeakTripModel? peakTrip});

  $PeakTripModelCopyWith<$Res>? get peakTrip;
}

/// @nodoc
class _$InsightModelCopyWithImpl<$Res> implements $InsightModelCopyWith<$Res> {
  _$InsightModelCopyWithImpl(this._self, this._then);

  final InsightModel _self;
  final $Res Function(InsightModel) _then;

  /// Create a copy of InsightModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? co2ChangePct = null,
    Object? peakTrip = freezed,
  }) {
    return _then(_self.copyWith(
      co2ChangePct: null == co2ChangePct
          ? _self.co2ChangePct
          : co2ChangePct // ignore: cast_nullable_to_non_nullable
              as double,
      peakTrip: freezed == peakTrip
          ? _self.peakTrip
          : peakTrip // ignore: cast_nullable_to_non_nullable
              as PeakTripModel?,
    ));
  }

  /// Create a copy of InsightModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PeakTripModelCopyWith<$Res>? get peakTrip {
    if (_self.peakTrip == null) {
      return null;
    }

    return $PeakTripModelCopyWith<$Res>(_self.peakTrip!, (value) {
      return _then(_self.copyWith(peakTrip: value));
    });
  }
}

/// Adds pattern-matching-related methods to [InsightModel].
extension InsightModelPatterns on InsightModel {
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
    TResult Function(_InsightModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _InsightModel() when $default != null:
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
    TResult Function(_InsightModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InsightModel():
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
    TResult? Function(_InsightModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InsightModel() when $default != null:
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
    TResult Function(@JsonKey(name: 'co2_change_pct') double co2ChangePct,
            @JsonKey(name: 'peak_trip') PeakTripModel? peakTrip)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _InsightModel() when $default != null:
        return $default(_that.co2ChangePct, _that.peakTrip);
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
    TResult Function(@JsonKey(name: 'co2_change_pct') double co2ChangePct,
            @JsonKey(name: 'peak_trip') PeakTripModel? peakTrip)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InsightModel():
        return $default(_that.co2ChangePct, _that.peakTrip);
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
    TResult? Function(@JsonKey(name: 'co2_change_pct') double co2ChangePct,
            @JsonKey(name: 'peak_trip') PeakTripModel? peakTrip)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InsightModel() when $default != null:
        return $default(_that.co2ChangePct, _that.peakTrip);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _InsightModel extends InsightModel {
  const _InsightModel(
      {@JsonKey(name: 'co2_change_pct') required this.co2ChangePct,
      @JsonKey(name: 'peak_trip') this.peakTrip})
      : super._();
  factory _InsightModel.fromJson(Map<String, dynamic> json) =>
      _$InsightModelFromJson(json);

  @override
  @JsonKey(name: 'co2_change_pct')
  final double co2ChangePct;
  @override
  @JsonKey(name: 'peak_trip')
  final PeakTripModel? peakTrip;

  /// Create a copy of InsightModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$InsightModelCopyWith<_InsightModel> get copyWith =>
      __$InsightModelCopyWithImpl<_InsightModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$InsightModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _InsightModel &&
            (identical(other.co2ChangePct, co2ChangePct) ||
                other.co2ChangePct == co2ChangePct) &&
            (identical(other.peakTrip, peakTrip) ||
                other.peakTrip == peakTrip));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, co2ChangePct, peakTrip);

  @override
  String toString() {
    return 'InsightModel(co2ChangePct: $co2ChangePct, peakTrip: $peakTrip)';
  }
}

/// @nodoc
abstract mixin class _$InsightModelCopyWith<$Res>
    implements $InsightModelCopyWith<$Res> {
  factory _$InsightModelCopyWith(
          _InsightModel value, $Res Function(_InsightModel) _then) =
      __$InsightModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'co2_change_pct') double co2ChangePct,
      @JsonKey(name: 'peak_trip') PeakTripModel? peakTrip});

  @override
  $PeakTripModelCopyWith<$Res>? get peakTrip;
}

/// @nodoc
class __$InsightModelCopyWithImpl<$Res>
    implements _$InsightModelCopyWith<$Res> {
  __$InsightModelCopyWithImpl(this._self, this._then);

  final _InsightModel _self;
  final $Res Function(_InsightModel) _then;

  /// Create a copy of InsightModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? co2ChangePct = null,
    Object? peakTrip = freezed,
  }) {
    return _then(_InsightModel(
      co2ChangePct: null == co2ChangePct
          ? _self.co2ChangePct
          : co2ChangePct // ignore: cast_nullable_to_non_nullable
              as double,
      peakTrip: freezed == peakTrip
          ? _self.peakTrip
          : peakTrip // ignore: cast_nullable_to_non_nullable
              as PeakTripModel?,
    ));
  }

  /// Create a copy of InsightModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PeakTripModelCopyWith<$Res>? get peakTrip {
    if (_self.peakTrip == null) {
      return null;
    }

    return $PeakTripModelCopyWith<$Res>(_self.peakTrip!, (value) {
      return _then(_self.copyWith(peakTrip: value));
    });
  }
}

/// @nodoc
mixin _$SummaryRecapModel {
  FuelSummaryModel get bensin;
  FuelSummaryModel get diesel;

  /// Create a copy of SummaryRecapModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SummaryRecapModelCopyWith<SummaryRecapModel> get copyWith =>
      _$SummaryRecapModelCopyWithImpl<SummaryRecapModel>(
          this as SummaryRecapModel, _$identity);

  /// Serializes this SummaryRecapModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SummaryRecapModel &&
            (identical(other.bensin, bensin) || other.bensin == bensin) &&
            (identical(other.diesel, diesel) || other.diesel == diesel));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, bensin, diesel);

  @override
  String toString() {
    return 'SummaryRecapModel(bensin: $bensin, diesel: $diesel)';
  }
}

/// @nodoc
abstract mixin class $SummaryRecapModelCopyWith<$Res> {
  factory $SummaryRecapModelCopyWith(
          SummaryRecapModel value, $Res Function(SummaryRecapModel) _then) =
      _$SummaryRecapModelCopyWithImpl;
  @useResult
  $Res call({FuelSummaryModel bensin, FuelSummaryModel diesel});

  $FuelSummaryModelCopyWith<$Res> get bensin;
  $FuelSummaryModelCopyWith<$Res> get diesel;
}

/// @nodoc
class _$SummaryRecapModelCopyWithImpl<$Res>
    implements $SummaryRecapModelCopyWith<$Res> {
  _$SummaryRecapModelCopyWithImpl(this._self, this._then);

  final SummaryRecapModel _self;
  final $Res Function(SummaryRecapModel) _then;

  /// Create a copy of SummaryRecapModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? bensin = null,
    Object? diesel = null,
  }) {
    return _then(_self.copyWith(
      bensin: null == bensin
          ? _self.bensin
          : bensin // ignore: cast_nullable_to_non_nullable
              as FuelSummaryModel,
      diesel: null == diesel
          ? _self.diesel
          : diesel // ignore: cast_nullable_to_non_nullable
              as FuelSummaryModel,
    ));
  }

  /// Create a copy of SummaryRecapModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $FuelSummaryModelCopyWith<$Res> get bensin {
    return $FuelSummaryModelCopyWith<$Res>(_self.bensin, (value) {
      return _then(_self.copyWith(bensin: value));
    });
  }

  /// Create a copy of SummaryRecapModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $FuelSummaryModelCopyWith<$Res> get diesel {
    return $FuelSummaryModelCopyWith<$Res>(_self.diesel, (value) {
      return _then(_self.copyWith(diesel: value));
    });
  }
}

/// Adds pattern-matching-related methods to [SummaryRecapModel].
extension SummaryRecapModelPatterns on SummaryRecapModel {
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
    TResult Function(_SummaryRecapModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SummaryRecapModel() when $default != null:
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
    TResult Function(_SummaryRecapModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SummaryRecapModel():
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
    TResult? Function(_SummaryRecapModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SummaryRecapModel() when $default != null:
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
    TResult Function(FuelSummaryModel bensin, FuelSummaryModel diesel)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SummaryRecapModel() when $default != null:
        return $default(_that.bensin, _that.diesel);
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
    TResult Function(FuelSummaryModel bensin, FuelSummaryModel diesel) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SummaryRecapModel():
        return $default(_that.bensin, _that.diesel);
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
    TResult? Function(FuelSummaryModel bensin, FuelSummaryModel diesel)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SummaryRecapModel() when $default != null:
        return $default(_that.bensin, _that.diesel);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _SummaryRecapModel extends SummaryRecapModel {
  const _SummaryRecapModel({required this.bensin, required this.diesel})
      : super._();
  factory _SummaryRecapModel.fromJson(Map<String, dynamic> json) =>
      _$SummaryRecapModelFromJson(json);

  @override
  final FuelSummaryModel bensin;
  @override
  final FuelSummaryModel diesel;

  /// Create a copy of SummaryRecapModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SummaryRecapModelCopyWith<_SummaryRecapModel> get copyWith =>
      __$SummaryRecapModelCopyWithImpl<_SummaryRecapModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$SummaryRecapModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SummaryRecapModel &&
            (identical(other.bensin, bensin) || other.bensin == bensin) &&
            (identical(other.diesel, diesel) || other.diesel == diesel));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, bensin, diesel);

  @override
  String toString() {
    return 'SummaryRecapModel(bensin: $bensin, diesel: $diesel)';
  }
}

/// @nodoc
abstract mixin class _$SummaryRecapModelCopyWith<$Res>
    implements $SummaryRecapModelCopyWith<$Res> {
  factory _$SummaryRecapModelCopyWith(
          _SummaryRecapModel value, $Res Function(_SummaryRecapModel) _then) =
      __$SummaryRecapModelCopyWithImpl;
  @override
  @useResult
  $Res call({FuelSummaryModel bensin, FuelSummaryModel diesel});

  @override
  $FuelSummaryModelCopyWith<$Res> get bensin;
  @override
  $FuelSummaryModelCopyWith<$Res> get diesel;
}

/// @nodoc
class __$SummaryRecapModelCopyWithImpl<$Res>
    implements _$SummaryRecapModelCopyWith<$Res> {
  __$SummaryRecapModelCopyWithImpl(this._self, this._then);

  final _SummaryRecapModel _self;
  final $Res Function(_SummaryRecapModel) _then;

  /// Create a copy of SummaryRecapModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? bensin = null,
    Object? diesel = null,
  }) {
    return _then(_SummaryRecapModel(
      bensin: null == bensin
          ? _self.bensin
          : bensin // ignore: cast_nullable_to_non_nullable
              as FuelSummaryModel,
      diesel: null == diesel
          ? _self.diesel
          : diesel // ignore: cast_nullable_to_non_nullable
              as FuelSummaryModel,
    ));
  }

  /// Create a copy of SummaryRecapModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $FuelSummaryModelCopyWith<$Res> get bensin {
    return $FuelSummaryModelCopyWith<$Res>(_self.bensin, (value) {
      return _then(_self.copyWith(bensin: value));
    });
  }

  /// Create a copy of SummaryRecapModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $FuelSummaryModelCopyWith<$Res> get diesel {
    return $FuelSummaryModelCopyWith<$Res>(_self.diesel, (value) {
      return _then(_self.copyWith(diesel: value));
    });
  }
}

/// @nodoc
mixin _$FuelSummaryModel {
  @JsonKey(name: 'fuel_name')
  String get fuelName;
  @JsonKey(name: 'rata_rata_harian')
  double get rataRataHarian;
  double get co2;
  double get ch4;
  double get n2o;

  /// Create a copy of FuelSummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FuelSummaryModelCopyWith<FuelSummaryModel> get copyWith =>
      _$FuelSummaryModelCopyWithImpl<FuelSummaryModel>(
          this as FuelSummaryModel, _$identity);

  /// Serializes this FuelSummaryModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FuelSummaryModel &&
            (identical(other.fuelName, fuelName) ||
                other.fuelName == fuelName) &&
            (identical(other.rataRataHarian, rataRataHarian) ||
                other.rataRataHarian == rataRataHarian) &&
            (identical(other.co2, co2) || other.co2 == co2) &&
            (identical(other.ch4, ch4) || other.ch4 == ch4) &&
            (identical(other.n2o, n2o) || other.n2o == n2o));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, fuelName, rataRataHarian, co2, ch4, n2o);

  @override
  String toString() {
    return 'FuelSummaryModel(fuelName: $fuelName, rataRataHarian: $rataRataHarian, co2: $co2, ch4: $ch4, n2o: $n2o)';
  }
}

/// @nodoc
abstract mixin class $FuelSummaryModelCopyWith<$Res> {
  factory $FuelSummaryModelCopyWith(
          FuelSummaryModel value, $Res Function(FuelSummaryModel) _then) =
      _$FuelSummaryModelCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'fuel_name') String fuelName,
      @JsonKey(name: 'rata_rata_harian') double rataRataHarian,
      double co2,
      double ch4,
      double n2o});
}

/// @nodoc
class _$FuelSummaryModelCopyWithImpl<$Res>
    implements $FuelSummaryModelCopyWith<$Res> {
  _$FuelSummaryModelCopyWithImpl(this._self, this._then);

  final FuelSummaryModel _self;
  final $Res Function(FuelSummaryModel) _then;

  /// Create a copy of FuelSummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? fuelName = null,
    Object? rataRataHarian = null,
    Object? co2 = null,
    Object? ch4 = null,
    Object? n2o = null,
  }) {
    return _then(_self.copyWith(
      fuelName: null == fuelName
          ? _self.fuelName
          : fuelName // ignore: cast_nullable_to_non_nullable
              as String,
      rataRataHarian: null == rataRataHarian
          ? _self.rataRataHarian
          : rataRataHarian // ignore: cast_nullable_to_non_nullable
              as double,
      co2: null == co2
          ? _self.co2
          : co2 // ignore: cast_nullable_to_non_nullable
              as double,
      ch4: null == ch4
          ? _self.ch4
          : ch4 // ignore: cast_nullable_to_non_nullable
              as double,
      n2o: null == n2o
          ? _self.n2o
          : n2o // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// Adds pattern-matching-related methods to [FuelSummaryModel].
extension FuelSummaryModelPatterns on FuelSummaryModel {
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
    TResult Function(_FuelSummaryModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _FuelSummaryModel() when $default != null:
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
    TResult Function(_FuelSummaryModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FuelSummaryModel():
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
    TResult? Function(_FuelSummaryModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FuelSummaryModel() when $default != null:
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
            @JsonKey(name: 'fuel_name') String fuelName,
            @JsonKey(name: 'rata_rata_harian') double rataRataHarian,
            double co2,
            double ch4,
            double n2o)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _FuelSummaryModel() when $default != null:
        return $default(_that.fuelName, _that.rataRataHarian, _that.co2,
            _that.ch4, _that.n2o);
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
            @JsonKey(name: 'fuel_name') String fuelName,
            @JsonKey(name: 'rata_rata_harian') double rataRataHarian,
            double co2,
            double ch4,
            double n2o)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FuelSummaryModel():
        return $default(_that.fuelName, _that.rataRataHarian, _that.co2,
            _that.ch4, _that.n2o);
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
            @JsonKey(name: 'fuel_name') String fuelName,
            @JsonKey(name: 'rata_rata_harian') double rataRataHarian,
            double co2,
            double ch4,
            double n2o)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FuelSummaryModel() when $default != null:
        return $default(_that.fuelName, _that.rataRataHarian, _that.co2,
            _that.ch4, _that.n2o);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _FuelSummaryModel extends FuelSummaryModel {
  const _FuelSummaryModel(
      {@JsonKey(name: 'fuel_name') required this.fuelName,
      @JsonKey(name: 'rata_rata_harian') required this.rataRataHarian,
      required this.co2,
      required this.ch4,
      required this.n2o})
      : super._();
  factory _FuelSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$FuelSummaryModelFromJson(json);

  @override
  @JsonKey(name: 'fuel_name')
  final String fuelName;
  @override
  @JsonKey(name: 'rata_rata_harian')
  final double rataRataHarian;
  @override
  final double co2;
  @override
  final double ch4;
  @override
  final double n2o;

  /// Create a copy of FuelSummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$FuelSummaryModelCopyWith<_FuelSummaryModel> get copyWith =>
      __$FuelSummaryModelCopyWithImpl<_FuelSummaryModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$FuelSummaryModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _FuelSummaryModel &&
            (identical(other.fuelName, fuelName) ||
                other.fuelName == fuelName) &&
            (identical(other.rataRataHarian, rataRataHarian) ||
                other.rataRataHarian == rataRataHarian) &&
            (identical(other.co2, co2) || other.co2 == co2) &&
            (identical(other.ch4, ch4) || other.ch4 == ch4) &&
            (identical(other.n2o, n2o) || other.n2o == n2o));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, fuelName, rataRataHarian, co2, ch4, n2o);

  @override
  String toString() {
    return 'FuelSummaryModel(fuelName: $fuelName, rataRataHarian: $rataRataHarian, co2: $co2, ch4: $ch4, n2o: $n2o)';
  }
}

/// @nodoc
abstract mixin class _$FuelSummaryModelCopyWith<$Res>
    implements $FuelSummaryModelCopyWith<$Res> {
  factory _$FuelSummaryModelCopyWith(
          _FuelSummaryModel value, $Res Function(_FuelSummaryModel) _then) =
      __$FuelSummaryModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'fuel_name') String fuelName,
      @JsonKey(name: 'rata_rata_harian') double rataRataHarian,
      double co2,
      double ch4,
      double n2o});
}

/// @nodoc
class __$FuelSummaryModelCopyWithImpl<$Res>
    implements _$FuelSummaryModelCopyWith<$Res> {
  __$FuelSummaryModelCopyWithImpl(this._self, this._then);

  final _FuelSummaryModel _self;
  final $Res Function(_FuelSummaryModel) _then;

  /// Create a copy of FuelSummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? fuelName = null,
    Object? rataRataHarian = null,
    Object? co2 = null,
    Object? ch4 = null,
    Object? n2o = null,
  }) {
    return _then(_FuelSummaryModel(
      fuelName: null == fuelName
          ? _self.fuelName
          : fuelName // ignore: cast_nullable_to_non_nullable
              as String,
      rataRataHarian: null == rataRataHarian
          ? _self.rataRataHarian
          : rataRataHarian // ignore: cast_nullable_to_non_nullable
              as double,
      co2: null == co2
          ? _self.co2
          : co2 // ignore: cast_nullable_to_non_nullable
              as double,
      ch4: null == ch4
          ? _self.ch4
          : ch4 // ignore: cast_nullable_to_non_nullable
              as double,
      n2o: null == n2o
          ? _self.n2o
          : n2o // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
mixin _$RecentTripModel {
  int get id;
  @JsonKey(name: 'start_location_name')
  String? get startLocationName;
  @JsonKey(name: 'end_location_name')
  String? get endLocationName;
  @JsonKey(name: 'distance_km')
  double get distanceKm;
  @JsonKey(name: 'duration_minutes')
  int get durationMinutes;
  @JsonKey(name: 'date_label')
  String get dateLabel;
  @JsonKey(name: 'total_emission_gram')
  double get totalEmissionGram;
  @JsonKey(name: 'co2_gram')
  double get co2Gram;
  @JsonKey(name: 'ch4_gram')
  double get ch4Gram;
  @JsonKey(name: 'n2o_gram')
  double get n2oGram;

  /// Create a copy of RecentTripModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RecentTripModelCopyWith<RecentTripModel> get copyWith =>
      _$RecentTripModelCopyWithImpl<RecentTripModel>(
          this as RecentTripModel, _$identity);

  /// Serializes this RecentTripModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RecentTripModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.startLocationName, startLocationName) ||
                other.startLocationName == startLocationName) &&
            (identical(other.endLocationName, endLocationName) ||
                other.endLocationName == endLocationName) &&
            (identical(other.distanceKm, distanceKm) ||
                other.distanceKm == distanceKm) &&
            (identical(other.durationMinutes, durationMinutes) ||
                other.durationMinutes == durationMinutes) &&
            (identical(other.dateLabel, dateLabel) ||
                other.dateLabel == dateLabel) &&
            (identical(other.totalEmissionGram, totalEmissionGram) ||
                other.totalEmissionGram == totalEmissionGram) &&
            (identical(other.co2Gram, co2Gram) || other.co2Gram == co2Gram) &&
            (identical(other.ch4Gram, ch4Gram) || other.ch4Gram == ch4Gram) &&
            (identical(other.n2oGram, n2oGram) || other.n2oGram == n2oGram));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      startLocationName,
      endLocationName,
      distanceKm,
      durationMinutes,
      dateLabel,
      totalEmissionGram,
      co2Gram,
      ch4Gram,
      n2oGram);

  @override
  String toString() {
    return 'RecentTripModel(id: $id, startLocationName: $startLocationName, endLocationName: $endLocationName, distanceKm: $distanceKm, durationMinutes: $durationMinutes, dateLabel: $dateLabel, totalEmissionGram: $totalEmissionGram, co2Gram: $co2Gram, ch4Gram: $ch4Gram, n2oGram: $n2oGram)';
  }
}

/// @nodoc
abstract mixin class $RecentTripModelCopyWith<$Res> {
  factory $RecentTripModelCopyWith(
          RecentTripModel value, $Res Function(RecentTripModel) _then) =
      _$RecentTripModelCopyWithImpl;
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'start_location_name') String? startLocationName,
      @JsonKey(name: 'end_location_name') String? endLocationName,
      @JsonKey(name: 'distance_km') double distanceKm,
      @JsonKey(name: 'duration_minutes') int durationMinutes,
      @JsonKey(name: 'date_label') String dateLabel,
      @JsonKey(name: 'total_emission_gram') double totalEmissionGram,
      @JsonKey(name: 'co2_gram') double co2Gram,
      @JsonKey(name: 'ch4_gram') double ch4Gram,
      @JsonKey(name: 'n2o_gram') double n2oGram});
}

/// @nodoc
class _$RecentTripModelCopyWithImpl<$Res>
    implements $RecentTripModelCopyWith<$Res> {
  _$RecentTripModelCopyWithImpl(this._self, this._then);

  final RecentTripModel _self;
  final $Res Function(RecentTripModel) _then;

  /// Create a copy of RecentTripModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? startLocationName = freezed,
    Object? endLocationName = freezed,
    Object? distanceKm = null,
    Object? durationMinutes = null,
    Object? dateLabel = null,
    Object? totalEmissionGram = null,
    Object? co2Gram = null,
    Object? ch4Gram = null,
    Object? n2oGram = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      startLocationName: freezed == startLocationName
          ? _self.startLocationName
          : startLocationName // ignore: cast_nullable_to_non_nullable
              as String?,
      endLocationName: freezed == endLocationName
          ? _self.endLocationName
          : endLocationName // ignore: cast_nullable_to_non_nullable
              as String?,
      distanceKm: null == distanceKm
          ? _self.distanceKm
          : distanceKm // ignore: cast_nullable_to_non_nullable
              as double,
      durationMinutes: null == durationMinutes
          ? _self.durationMinutes
          : durationMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      dateLabel: null == dateLabel
          ? _self.dateLabel
          : dateLabel // ignore: cast_nullable_to_non_nullable
              as String,
      totalEmissionGram: null == totalEmissionGram
          ? _self.totalEmissionGram
          : totalEmissionGram // ignore: cast_nullable_to_non_nullable
              as double,
      co2Gram: null == co2Gram
          ? _self.co2Gram
          : co2Gram // ignore: cast_nullable_to_non_nullable
              as double,
      ch4Gram: null == ch4Gram
          ? _self.ch4Gram
          : ch4Gram // ignore: cast_nullable_to_non_nullable
              as double,
      n2oGram: null == n2oGram
          ? _self.n2oGram
          : n2oGram // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// Adds pattern-matching-related methods to [RecentTripModel].
extension RecentTripModelPatterns on RecentTripModel {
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
    TResult Function(_RecentTripModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RecentTripModel() when $default != null:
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
    TResult Function(_RecentTripModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecentTripModel():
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
    TResult? Function(_RecentTripModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecentTripModel() when $default != null:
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
            @JsonKey(name: 'start_location_name') String? startLocationName,
            @JsonKey(name: 'end_location_name') String? endLocationName,
            @JsonKey(name: 'distance_km') double distanceKm,
            @JsonKey(name: 'duration_minutes') int durationMinutes,
            @JsonKey(name: 'date_label') String dateLabel,
            @JsonKey(name: 'total_emission_gram') double totalEmissionGram,
            @JsonKey(name: 'co2_gram') double co2Gram,
            @JsonKey(name: 'ch4_gram') double ch4Gram,
            @JsonKey(name: 'n2o_gram') double n2oGram)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RecentTripModel() when $default != null:
        return $default(
            _that.id,
            _that.startLocationName,
            _that.endLocationName,
            _that.distanceKm,
            _that.durationMinutes,
            _that.dateLabel,
            _that.totalEmissionGram,
            _that.co2Gram,
            _that.ch4Gram,
            _that.n2oGram);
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
            @JsonKey(name: 'start_location_name') String? startLocationName,
            @JsonKey(name: 'end_location_name') String? endLocationName,
            @JsonKey(name: 'distance_km') double distanceKm,
            @JsonKey(name: 'duration_minutes') int durationMinutes,
            @JsonKey(name: 'date_label') String dateLabel,
            @JsonKey(name: 'total_emission_gram') double totalEmissionGram,
            @JsonKey(name: 'co2_gram') double co2Gram,
            @JsonKey(name: 'ch4_gram') double ch4Gram,
            @JsonKey(name: 'n2o_gram') double n2oGram)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecentTripModel():
        return $default(
            _that.id,
            _that.startLocationName,
            _that.endLocationName,
            _that.distanceKm,
            _that.durationMinutes,
            _that.dateLabel,
            _that.totalEmissionGram,
            _that.co2Gram,
            _that.ch4Gram,
            _that.n2oGram);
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
            @JsonKey(name: 'start_location_name') String? startLocationName,
            @JsonKey(name: 'end_location_name') String? endLocationName,
            @JsonKey(name: 'distance_km') double distanceKm,
            @JsonKey(name: 'duration_minutes') int durationMinutes,
            @JsonKey(name: 'date_label') String dateLabel,
            @JsonKey(name: 'total_emission_gram') double totalEmissionGram,
            @JsonKey(name: 'co2_gram') double co2Gram,
            @JsonKey(name: 'ch4_gram') double ch4Gram,
            @JsonKey(name: 'n2o_gram') double n2oGram)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecentTripModel() when $default != null:
        return $default(
            _that.id,
            _that.startLocationName,
            _that.endLocationName,
            _that.distanceKm,
            _that.durationMinutes,
            _that.dateLabel,
            _that.totalEmissionGram,
            _that.co2Gram,
            _that.ch4Gram,
            _that.n2oGram);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _RecentTripModel extends RecentTripModel {
  const _RecentTripModel(
      {required this.id,
      @JsonKey(name: 'start_location_name') this.startLocationName,
      @JsonKey(name: 'end_location_name') this.endLocationName,
      @JsonKey(name: 'distance_km') required this.distanceKm,
      @JsonKey(name: 'duration_minutes') required this.durationMinutes,
      @JsonKey(name: 'date_label') required this.dateLabel,
      @JsonKey(name: 'total_emission_gram') required this.totalEmissionGram,
      @JsonKey(name: 'co2_gram') this.co2Gram = 0,
      @JsonKey(name: 'ch4_gram') this.ch4Gram = 0,
      @JsonKey(name: 'n2o_gram') this.n2oGram = 0})
      : super._();
  factory _RecentTripModel.fromJson(Map<String, dynamic> json) =>
      _$RecentTripModelFromJson(json);

  @override
  final int id;
  @override
  @JsonKey(name: 'start_location_name')
  final String? startLocationName;
  @override
  @JsonKey(name: 'end_location_name')
  final String? endLocationName;
  @override
  @JsonKey(name: 'distance_km')
  final double distanceKm;
  @override
  @JsonKey(name: 'duration_minutes')
  final int durationMinutes;
  @override
  @JsonKey(name: 'date_label')
  final String dateLabel;
  @override
  @JsonKey(name: 'total_emission_gram')
  final double totalEmissionGram;
  @override
  @JsonKey(name: 'co2_gram')
  final double co2Gram;
  @override
  @JsonKey(name: 'ch4_gram')
  final double ch4Gram;
  @override
  @JsonKey(name: 'n2o_gram')
  final double n2oGram;

  /// Create a copy of RecentTripModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RecentTripModelCopyWith<_RecentTripModel> get copyWith =>
      __$RecentTripModelCopyWithImpl<_RecentTripModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$RecentTripModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _RecentTripModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.startLocationName, startLocationName) ||
                other.startLocationName == startLocationName) &&
            (identical(other.endLocationName, endLocationName) ||
                other.endLocationName == endLocationName) &&
            (identical(other.distanceKm, distanceKm) ||
                other.distanceKm == distanceKm) &&
            (identical(other.durationMinutes, durationMinutes) ||
                other.durationMinutes == durationMinutes) &&
            (identical(other.dateLabel, dateLabel) ||
                other.dateLabel == dateLabel) &&
            (identical(other.totalEmissionGram, totalEmissionGram) ||
                other.totalEmissionGram == totalEmissionGram) &&
            (identical(other.co2Gram, co2Gram) || other.co2Gram == co2Gram) &&
            (identical(other.ch4Gram, ch4Gram) || other.ch4Gram == ch4Gram) &&
            (identical(other.n2oGram, n2oGram) || other.n2oGram == n2oGram));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      startLocationName,
      endLocationName,
      distanceKm,
      durationMinutes,
      dateLabel,
      totalEmissionGram,
      co2Gram,
      ch4Gram,
      n2oGram);

  @override
  String toString() {
    return 'RecentTripModel(id: $id, startLocationName: $startLocationName, endLocationName: $endLocationName, distanceKm: $distanceKm, durationMinutes: $durationMinutes, dateLabel: $dateLabel, totalEmissionGram: $totalEmissionGram, co2Gram: $co2Gram, ch4Gram: $ch4Gram, n2oGram: $n2oGram)';
  }
}

/// @nodoc
abstract mixin class _$RecentTripModelCopyWith<$Res>
    implements $RecentTripModelCopyWith<$Res> {
  factory _$RecentTripModelCopyWith(
          _RecentTripModel value, $Res Function(_RecentTripModel) _then) =
      __$RecentTripModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'start_location_name') String? startLocationName,
      @JsonKey(name: 'end_location_name') String? endLocationName,
      @JsonKey(name: 'distance_km') double distanceKm,
      @JsonKey(name: 'duration_minutes') int durationMinutes,
      @JsonKey(name: 'date_label') String dateLabel,
      @JsonKey(name: 'total_emission_gram') double totalEmissionGram,
      @JsonKey(name: 'co2_gram') double co2Gram,
      @JsonKey(name: 'ch4_gram') double ch4Gram,
      @JsonKey(name: 'n2o_gram') double n2oGram});
}

/// @nodoc
class __$RecentTripModelCopyWithImpl<$Res>
    implements _$RecentTripModelCopyWith<$Res> {
  __$RecentTripModelCopyWithImpl(this._self, this._then);

  final _RecentTripModel _self;
  final $Res Function(_RecentTripModel) _then;

  /// Create a copy of RecentTripModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? startLocationName = freezed,
    Object? endLocationName = freezed,
    Object? distanceKm = null,
    Object? durationMinutes = null,
    Object? dateLabel = null,
    Object? totalEmissionGram = null,
    Object? co2Gram = null,
    Object? ch4Gram = null,
    Object? n2oGram = null,
  }) {
    return _then(_RecentTripModel(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      startLocationName: freezed == startLocationName
          ? _self.startLocationName
          : startLocationName // ignore: cast_nullable_to_non_nullable
              as String?,
      endLocationName: freezed == endLocationName
          ? _self.endLocationName
          : endLocationName // ignore: cast_nullable_to_non_nullable
              as String?,
      distanceKm: null == distanceKm
          ? _self.distanceKm
          : distanceKm // ignore: cast_nullable_to_non_nullable
              as double,
      durationMinutes: null == durationMinutes
          ? _self.durationMinutes
          : durationMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      dateLabel: null == dateLabel
          ? _self.dateLabel
          : dateLabel // ignore: cast_nullable_to_non_nullable
              as String,
      totalEmissionGram: null == totalEmissionGram
          ? _self.totalEmissionGram
          : totalEmissionGram // ignore: cast_nullable_to_non_nullable
              as double,
      co2Gram: null == co2Gram
          ? _self.co2Gram
          : co2Gram // ignore: cast_nullable_to_non_nullable
              as double,
      ch4Gram: null == ch4Gram
          ? _self.ch4Gram
          : ch4Gram // ignore: cast_nullable_to_non_nullable
              as double,
      n2oGram: null == n2oGram
          ? _self.n2oGram
          : n2oGram // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
mixin _$VehicleRecapModel {
  int get id;
  @JsonKey(name: 'vehicle_name')
  String get vehicleName;
  String? get photo;
  @JsonKey(name: 'fuel_type')
  String get fuelType;
  @JsonKey(name: 'plate_number')
  String? get plateNumber;
  @JsonKey(name: 'status')
  String get status;
  @JsonKey(name: 'rata_rata_harian')
  double get rataRataHarian;
  @JsonKey(name: 'co2_harian')
  double get co2Harian;
  @JsonKey(name: 'ch4_harian')
  double get ch4Harian;
  @JsonKey(name: 'n2o_harian')
  double get n2oHarian;
  int? get year;
  @JsonKey(name: 'fuel_consumption')
  double? get fuelConsumption;
  @JsonKey(name: 'emission_per_100km')
  double? get emissionPer100km;

  /// Create a copy of VehicleRecapModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VehicleRecapModelCopyWith<VehicleRecapModel> get copyWith =>
      _$VehicleRecapModelCopyWithImpl<VehicleRecapModel>(
          this as VehicleRecapModel, _$identity);

  /// Serializes this VehicleRecapModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VehicleRecapModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.vehicleName, vehicleName) ||
                other.vehicleName == vehicleName) &&
            (identical(other.photo, photo) || other.photo == photo) &&
            (identical(other.fuelType, fuelType) ||
                other.fuelType == fuelType) &&
            (identical(other.plateNumber, plateNumber) ||
                other.plateNumber == plateNumber) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.rataRataHarian, rataRataHarian) ||
                other.rataRataHarian == rataRataHarian) &&
            (identical(other.co2Harian, co2Harian) ||
                other.co2Harian == co2Harian) &&
            (identical(other.ch4Harian, ch4Harian) ||
                other.ch4Harian == ch4Harian) &&
            (identical(other.n2oHarian, n2oHarian) ||
                other.n2oHarian == n2oHarian) &&
            (identical(other.year, year) || other.year == year) &&
            (identical(other.fuelConsumption, fuelConsumption) ||
                other.fuelConsumption == fuelConsumption) &&
            (identical(other.emissionPer100km, emissionPer100km) ||
                other.emissionPer100km == emissionPer100km));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      vehicleName,
      photo,
      fuelType,
      plateNumber,
      status,
      rataRataHarian,
      co2Harian,
      ch4Harian,
      n2oHarian,
      year,
      fuelConsumption,
      emissionPer100km);

  @override
  String toString() {
    return 'VehicleRecapModel(id: $id, vehicleName: $vehicleName, photo: $photo, fuelType: $fuelType, plateNumber: $plateNumber, status: $status, rataRataHarian: $rataRataHarian, co2Harian: $co2Harian, ch4Harian: $ch4Harian, n2oHarian: $n2oHarian, year: $year, fuelConsumption: $fuelConsumption, emissionPer100km: $emissionPer100km)';
  }
}

/// @nodoc
abstract mixin class $VehicleRecapModelCopyWith<$Res> {
  factory $VehicleRecapModelCopyWith(
          VehicleRecapModel value, $Res Function(VehicleRecapModel) _then) =
      _$VehicleRecapModelCopyWithImpl;
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'vehicle_name') String vehicleName,
      String? photo,
      @JsonKey(name: 'fuel_type') String fuelType,
      @JsonKey(name: 'plate_number') String? plateNumber,
      @JsonKey(name: 'status') String status,
      @JsonKey(name: 'rata_rata_harian') double rataRataHarian,
      @JsonKey(name: 'co2_harian') double co2Harian,
      @JsonKey(name: 'ch4_harian') double ch4Harian,
      @JsonKey(name: 'n2o_harian') double n2oHarian,
      int? year,
      @JsonKey(name: 'fuel_consumption') double? fuelConsumption,
      @JsonKey(name: 'emission_per_100km') double? emissionPer100km});
}

/// @nodoc
class _$VehicleRecapModelCopyWithImpl<$Res>
    implements $VehicleRecapModelCopyWith<$Res> {
  _$VehicleRecapModelCopyWithImpl(this._self, this._then);

  final VehicleRecapModel _self;
  final $Res Function(VehicleRecapModel) _then;

  /// Create a copy of VehicleRecapModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? vehicleName = null,
    Object? photo = freezed,
    Object? fuelType = null,
    Object? plateNumber = freezed,
    Object? status = null,
    Object? rataRataHarian = null,
    Object? co2Harian = null,
    Object? ch4Harian = null,
    Object? n2oHarian = null,
    Object? year = freezed,
    Object? fuelConsumption = freezed,
    Object? emissionPer100km = freezed,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      vehicleName: null == vehicleName
          ? _self.vehicleName
          : vehicleName // ignore: cast_nullable_to_non_nullable
              as String,
      photo: freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as String?,
      fuelType: null == fuelType
          ? _self.fuelType
          : fuelType // ignore: cast_nullable_to_non_nullable
              as String,
      plateNumber: freezed == plateNumber
          ? _self.plateNumber
          : plateNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      rataRataHarian: null == rataRataHarian
          ? _self.rataRataHarian
          : rataRataHarian // ignore: cast_nullable_to_non_nullable
              as double,
      co2Harian: null == co2Harian
          ? _self.co2Harian
          : co2Harian // ignore: cast_nullable_to_non_nullable
              as double,
      ch4Harian: null == ch4Harian
          ? _self.ch4Harian
          : ch4Harian // ignore: cast_nullable_to_non_nullable
              as double,
      n2oHarian: null == n2oHarian
          ? _self.n2oHarian
          : n2oHarian // ignore: cast_nullable_to_non_nullable
              as double,
      year: freezed == year
          ? _self.year
          : year // ignore: cast_nullable_to_non_nullable
              as int?,
      fuelConsumption: freezed == fuelConsumption
          ? _self.fuelConsumption
          : fuelConsumption // ignore: cast_nullable_to_non_nullable
              as double?,
      emissionPer100km: freezed == emissionPer100km
          ? _self.emissionPer100km
          : emissionPer100km // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

/// Adds pattern-matching-related methods to [VehicleRecapModel].
extension VehicleRecapModelPatterns on VehicleRecapModel {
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
    TResult Function(_VehicleRecapModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleRecapModel() when $default != null:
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
    TResult Function(_VehicleRecapModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleRecapModel():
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
    TResult? Function(_VehicleRecapModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleRecapModel() when $default != null:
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
            @JsonKey(name: 'vehicle_name') String vehicleName,
            String? photo,
            @JsonKey(name: 'fuel_type') String fuelType,
            @JsonKey(name: 'plate_number') String? plateNumber,
            @JsonKey(name: 'status') String status,
            @JsonKey(name: 'rata_rata_harian') double rataRataHarian,
            @JsonKey(name: 'co2_harian') double co2Harian,
            @JsonKey(name: 'ch4_harian') double ch4Harian,
            @JsonKey(name: 'n2o_harian') double n2oHarian,
            int? year,
            @JsonKey(name: 'fuel_consumption') double? fuelConsumption,
            @JsonKey(name: 'emission_per_100km') double? emissionPer100km)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleRecapModel() when $default != null:
        return $default(
            _that.id,
            _that.vehicleName,
            _that.photo,
            _that.fuelType,
            _that.plateNumber,
            _that.status,
            _that.rataRataHarian,
            _that.co2Harian,
            _that.ch4Harian,
            _that.n2oHarian,
            _that.year,
            _that.fuelConsumption,
            _that.emissionPer100km);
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
            @JsonKey(name: 'vehicle_name') String vehicleName,
            String? photo,
            @JsonKey(name: 'fuel_type') String fuelType,
            @JsonKey(name: 'plate_number') String? plateNumber,
            @JsonKey(name: 'status') String status,
            @JsonKey(name: 'rata_rata_harian') double rataRataHarian,
            @JsonKey(name: 'co2_harian') double co2Harian,
            @JsonKey(name: 'ch4_harian') double ch4Harian,
            @JsonKey(name: 'n2o_harian') double n2oHarian,
            int? year,
            @JsonKey(name: 'fuel_consumption') double? fuelConsumption,
            @JsonKey(name: 'emission_per_100km') double? emissionPer100km)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleRecapModel():
        return $default(
            _that.id,
            _that.vehicleName,
            _that.photo,
            _that.fuelType,
            _that.plateNumber,
            _that.status,
            _that.rataRataHarian,
            _that.co2Harian,
            _that.ch4Harian,
            _that.n2oHarian,
            _that.year,
            _that.fuelConsumption,
            _that.emissionPer100km);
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
            @JsonKey(name: 'vehicle_name') String vehicleName,
            String? photo,
            @JsonKey(name: 'fuel_type') String fuelType,
            @JsonKey(name: 'plate_number') String? plateNumber,
            @JsonKey(name: 'status') String status,
            @JsonKey(name: 'rata_rata_harian') double rataRataHarian,
            @JsonKey(name: 'co2_harian') double co2Harian,
            @JsonKey(name: 'ch4_harian') double ch4Harian,
            @JsonKey(name: 'n2o_harian') double n2oHarian,
            int? year,
            @JsonKey(name: 'fuel_consumption') double? fuelConsumption,
            @JsonKey(name: 'emission_per_100km') double? emissionPer100km)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleRecapModel() when $default != null:
        return $default(
            _that.id,
            _that.vehicleName,
            _that.photo,
            _that.fuelType,
            _that.plateNumber,
            _that.status,
            _that.rataRataHarian,
            _that.co2Harian,
            _that.ch4Harian,
            _that.n2oHarian,
            _that.year,
            _that.fuelConsumption,
            _that.emissionPer100km);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _VehicleRecapModel extends VehicleRecapModel {
  const _VehicleRecapModel(
      {required this.id,
      @JsonKey(name: 'vehicle_name') required this.vehicleName,
      this.photo,
      @JsonKey(name: 'fuel_type') required this.fuelType,
      @JsonKey(name: 'plate_number') this.plateNumber,
      @JsonKey(name: 'status') this.status = 'aktif',
      @JsonKey(name: 'rata_rata_harian') required this.rataRataHarian,
      @JsonKey(name: 'co2_harian') required this.co2Harian,
      @JsonKey(name: 'ch4_harian') required this.ch4Harian,
      @JsonKey(name: 'n2o_harian') required this.n2oHarian,
      this.year,
      @JsonKey(name: 'fuel_consumption') this.fuelConsumption,
      @JsonKey(name: 'emission_per_100km') this.emissionPer100km})
      : super._();
  factory _VehicleRecapModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleRecapModelFromJson(json);

  @override
  final int id;
  @override
  @JsonKey(name: 'vehicle_name')
  final String vehicleName;
  @override
  final String? photo;
  @override
  @JsonKey(name: 'fuel_type')
  final String fuelType;
  @override
  @JsonKey(name: 'plate_number')
  final String? plateNumber;
  @override
  @JsonKey(name: 'status')
  final String status;
  @override
  @JsonKey(name: 'rata_rata_harian')
  final double rataRataHarian;
  @override
  @JsonKey(name: 'co2_harian')
  final double co2Harian;
  @override
  @JsonKey(name: 'ch4_harian')
  final double ch4Harian;
  @override
  @JsonKey(name: 'n2o_harian')
  final double n2oHarian;
  @override
  final int? year;
  @override
  @JsonKey(name: 'fuel_consumption')
  final double? fuelConsumption;
  @override
  @JsonKey(name: 'emission_per_100km')
  final double? emissionPer100km;

  /// Create a copy of VehicleRecapModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$VehicleRecapModelCopyWith<_VehicleRecapModel> get copyWith =>
      __$VehicleRecapModelCopyWithImpl<_VehicleRecapModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$VehicleRecapModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VehicleRecapModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.vehicleName, vehicleName) ||
                other.vehicleName == vehicleName) &&
            (identical(other.photo, photo) || other.photo == photo) &&
            (identical(other.fuelType, fuelType) ||
                other.fuelType == fuelType) &&
            (identical(other.plateNumber, plateNumber) ||
                other.plateNumber == plateNumber) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.rataRataHarian, rataRataHarian) ||
                other.rataRataHarian == rataRataHarian) &&
            (identical(other.co2Harian, co2Harian) ||
                other.co2Harian == co2Harian) &&
            (identical(other.ch4Harian, ch4Harian) ||
                other.ch4Harian == ch4Harian) &&
            (identical(other.n2oHarian, n2oHarian) ||
                other.n2oHarian == n2oHarian) &&
            (identical(other.year, year) || other.year == year) &&
            (identical(other.fuelConsumption, fuelConsumption) ||
                other.fuelConsumption == fuelConsumption) &&
            (identical(other.emissionPer100km, emissionPer100km) ||
                other.emissionPer100km == emissionPer100km));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      vehicleName,
      photo,
      fuelType,
      plateNumber,
      status,
      rataRataHarian,
      co2Harian,
      ch4Harian,
      n2oHarian,
      year,
      fuelConsumption,
      emissionPer100km);

  @override
  String toString() {
    return 'VehicleRecapModel(id: $id, vehicleName: $vehicleName, photo: $photo, fuelType: $fuelType, plateNumber: $plateNumber, status: $status, rataRataHarian: $rataRataHarian, co2Harian: $co2Harian, ch4Harian: $ch4Harian, n2oHarian: $n2oHarian, year: $year, fuelConsumption: $fuelConsumption, emissionPer100km: $emissionPer100km)';
  }
}

/// @nodoc
abstract mixin class _$VehicleRecapModelCopyWith<$Res>
    implements $VehicleRecapModelCopyWith<$Res> {
  factory _$VehicleRecapModelCopyWith(
          _VehicleRecapModel value, $Res Function(_VehicleRecapModel) _then) =
      __$VehicleRecapModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'vehicle_name') String vehicleName,
      String? photo,
      @JsonKey(name: 'fuel_type') String fuelType,
      @JsonKey(name: 'plate_number') String? plateNumber,
      @JsonKey(name: 'status') String status,
      @JsonKey(name: 'rata_rata_harian') double rataRataHarian,
      @JsonKey(name: 'co2_harian') double co2Harian,
      @JsonKey(name: 'ch4_harian') double ch4Harian,
      @JsonKey(name: 'n2o_harian') double n2oHarian,
      int? year,
      @JsonKey(name: 'fuel_consumption') double? fuelConsumption,
      @JsonKey(name: 'emission_per_100km') double? emissionPer100km});
}

/// @nodoc
class __$VehicleRecapModelCopyWithImpl<$Res>
    implements _$VehicleRecapModelCopyWith<$Res> {
  __$VehicleRecapModelCopyWithImpl(this._self, this._then);

  final _VehicleRecapModel _self;
  final $Res Function(_VehicleRecapModel) _then;

  /// Create a copy of VehicleRecapModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? vehicleName = null,
    Object? photo = freezed,
    Object? fuelType = null,
    Object? plateNumber = freezed,
    Object? status = null,
    Object? rataRataHarian = null,
    Object? co2Harian = null,
    Object? ch4Harian = null,
    Object? n2oHarian = null,
    Object? year = freezed,
    Object? fuelConsumption = freezed,
    Object? emissionPer100km = freezed,
  }) {
    return _then(_VehicleRecapModel(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      vehicleName: null == vehicleName
          ? _self.vehicleName
          : vehicleName // ignore: cast_nullable_to_non_nullable
              as String,
      photo: freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as String?,
      fuelType: null == fuelType
          ? _self.fuelType
          : fuelType // ignore: cast_nullable_to_non_nullable
              as String,
      plateNumber: freezed == plateNumber
          ? _self.plateNumber
          : plateNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      rataRataHarian: null == rataRataHarian
          ? _self.rataRataHarian
          : rataRataHarian // ignore: cast_nullable_to_non_nullable
              as double,
      co2Harian: null == co2Harian
          ? _self.co2Harian
          : co2Harian // ignore: cast_nullable_to_non_nullable
              as double,
      ch4Harian: null == ch4Harian
          ? _self.ch4Harian
          : ch4Harian // ignore: cast_nullable_to_non_nullable
              as double,
      n2oHarian: null == n2oHarian
          ? _self.n2oHarian
          : n2oHarian // ignore: cast_nullable_to_non_nullable
              as double,
      year: freezed == year
          ? _self.year
          : year // ignore: cast_nullable_to_non_nullable
              as int?,
      fuelConsumption: freezed == fuelConsumption
          ? _self.fuelConsumption
          : fuelConsumption // ignore: cast_nullable_to_non_nullable
              as double?,
      emissionPer100km: freezed == emissionPer100km
          ? _self.emissionPer100km
          : emissionPer100km // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

/// @nodoc
mixin _$TrendRecapModel {
  String get period;
  @JsonKey(name: 'vehicle_filter')
  String get vehicleFilter;
  List<TrendItemModel> get co2;
  List<TrendItemModel> get ch4;
  List<TrendItemModel>
      get n2o; // Default ke list kosong (bukan required) - field ini baru ditambah
// belakangan, jadi kalau backend yang diakses belum di-deploy dengan
// perubahan ini, response-nya belum punya key ini sama sekali. Tanpa
// default, parsing JSON bakal crash total (termasuk co2/ch4/n2o yang
// sudah lama ada) gara-gara satu field baru yang belum sinkron.
  List<TrendItemModel> get distance;
  @JsonKey(name: 'avg_speed')
  List<TrendItemModel> get avgSpeed;
  @JsonKey(name: 'efficiency_score')
  List<TrendItemModel> get efficiencyScore;

  /// Create a copy of TrendRecapModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TrendRecapModelCopyWith<TrendRecapModel> get copyWith =>
      _$TrendRecapModelCopyWithImpl<TrendRecapModel>(
          this as TrendRecapModel, _$identity);

  /// Serializes this TrendRecapModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TrendRecapModel &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.vehicleFilter, vehicleFilter) ||
                other.vehicleFilter == vehicleFilter) &&
            const DeepCollectionEquality().equals(other.co2, co2) &&
            const DeepCollectionEquality().equals(other.ch4, ch4) &&
            const DeepCollectionEquality().equals(other.n2o, n2o) &&
            const DeepCollectionEquality().equals(other.distance, distance) &&
            const DeepCollectionEquality().equals(other.avgSpeed, avgSpeed) &&
            const DeepCollectionEquality()
                .equals(other.efficiencyScore, efficiencyScore));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      period,
      vehicleFilter,
      const DeepCollectionEquality().hash(co2),
      const DeepCollectionEquality().hash(ch4),
      const DeepCollectionEquality().hash(n2o),
      const DeepCollectionEquality().hash(distance),
      const DeepCollectionEquality().hash(avgSpeed),
      const DeepCollectionEquality().hash(efficiencyScore));

  @override
  String toString() {
    return 'TrendRecapModel(period: $period, vehicleFilter: $vehicleFilter, co2: $co2, ch4: $ch4, n2o: $n2o, distance: $distance, avgSpeed: $avgSpeed, efficiencyScore: $efficiencyScore)';
  }
}

/// @nodoc
abstract mixin class $TrendRecapModelCopyWith<$Res> {
  factory $TrendRecapModelCopyWith(
          TrendRecapModel value, $Res Function(TrendRecapModel) _then) =
      _$TrendRecapModelCopyWithImpl;
  @useResult
  $Res call(
      {String period,
      @JsonKey(name: 'vehicle_filter') String vehicleFilter,
      List<TrendItemModel> co2,
      List<TrendItemModel> ch4,
      List<TrendItemModel> n2o,
      List<TrendItemModel> distance,
      @JsonKey(name: 'avg_speed') List<TrendItemModel> avgSpeed,
      @JsonKey(name: 'efficiency_score') List<TrendItemModel> efficiencyScore});
}

/// @nodoc
class _$TrendRecapModelCopyWithImpl<$Res>
    implements $TrendRecapModelCopyWith<$Res> {
  _$TrendRecapModelCopyWithImpl(this._self, this._then);

  final TrendRecapModel _self;
  final $Res Function(TrendRecapModel) _then;

  /// Create a copy of TrendRecapModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = null,
    Object? vehicleFilter = null,
    Object? co2 = null,
    Object? ch4 = null,
    Object? n2o = null,
    Object? distance = null,
    Object? avgSpeed = null,
    Object? efficiencyScore = null,
  }) {
    return _then(_self.copyWith(
      period: null == period
          ? _self.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleFilter: null == vehicleFilter
          ? _self.vehicleFilter
          : vehicleFilter // ignore: cast_nullable_to_non_nullable
              as String,
      co2: null == co2
          ? _self.co2
          : co2 // ignore: cast_nullable_to_non_nullable
              as List<TrendItemModel>,
      ch4: null == ch4
          ? _self.ch4
          : ch4 // ignore: cast_nullable_to_non_nullable
              as List<TrendItemModel>,
      n2o: null == n2o
          ? _self.n2o
          : n2o // ignore: cast_nullable_to_non_nullable
              as List<TrendItemModel>,
      distance: null == distance
          ? _self.distance
          : distance // ignore: cast_nullable_to_non_nullable
              as List<TrendItemModel>,
      avgSpeed: null == avgSpeed
          ? _self.avgSpeed
          : avgSpeed // ignore: cast_nullable_to_non_nullable
              as List<TrendItemModel>,
      efficiencyScore: null == efficiencyScore
          ? _self.efficiencyScore
          : efficiencyScore // ignore: cast_nullable_to_non_nullable
              as List<TrendItemModel>,
    ));
  }
}

/// Adds pattern-matching-related methods to [TrendRecapModel].
extension TrendRecapModelPatterns on TrendRecapModel {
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
    TResult Function(_TrendRecapModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrendRecapModel() when $default != null:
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
    TResult Function(_TrendRecapModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendRecapModel():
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
    TResult? Function(_TrendRecapModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendRecapModel() when $default != null:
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
            @JsonKey(name: 'vehicle_filter') String vehicleFilter,
            List<TrendItemModel> co2,
            List<TrendItemModel> ch4,
            List<TrendItemModel> n2o,
            List<TrendItemModel> distance,
            @JsonKey(name: 'avg_speed') List<TrendItemModel> avgSpeed,
            @JsonKey(name: 'efficiency_score')
            List<TrendItemModel> efficiencyScore)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrendRecapModel() when $default != null:
        return $default(_that.period, _that.vehicleFilter, _that.co2, _that.ch4,
            _that.n2o, _that.distance, _that.avgSpeed, _that.efficiencyScore);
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
            @JsonKey(name: 'vehicle_filter') String vehicleFilter,
            List<TrendItemModel> co2,
            List<TrendItemModel> ch4,
            List<TrendItemModel> n2o,
            List<TrendItemModel> distance,
            @JsonKey(name: 'avg_speed') List<TrendItemModel> avgSpeed,
            @JsonKey(name: 'efficiency_score')
            List<TrendItemModel> efficiencyScore)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendRecapModel():
        return $default(_that.period, _that.vehicleFilter, _that.co2, _that.ch4,
            _that.n2o, _that.distance, _that.avgSpeed, _that.efficiencyScore);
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
            @JsonKey(name: 'vehicle_filter') String vehicleFilter,
            List<TrendItemModel> co2,
            List<TrendItemModel> ch4,
            List<TrendItemModel> n2o,
            List<TrendItemModel> distance,
            @JsonKey(name: 'avg_speed') List<TrendItemModel> avgSpeed,
            @JsonKey(name: 'efficiency_score')
            List<TrendItemModel> efficiencyScore)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendRecapModel() when $default != null:
        return $default(_that.period, _that.vehicleFilter, _that.co2, _that.ch4,
            _that.n2o, _that.distance, _that.avgSpeed, _that.efficiencyScore);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TrendRecapModel extends TrendRecapModel {
  const _TrendRecapModel(
      {required this.period,
      @JsonKey(name: 'vehicle_filter') required this.vehicleFilter,
      required final List<TrendItemModel> co2,
      required final List<TrendItemModel> ch4,
      required final List<TrendItemModel> n2o,
      final List<TrendItemModel> distance = const <TrendItemModel>[],
      @JsonKey(name: 'avg_speed')
      final List<TrendItemModel> avgSpeed = const <TrendItemModel>[],
      @JsonKey(name: 'efficiency_score')
      final List<TrendItemModel> efficiencyScore = const <TrendItemModel>[]})
      : _co2 = co2,
        _ch4 = ch4,
        _n2o = n2o,
        _distance = distance,
        _avgSpeed = avgSpeed,
        _efficiencyScore = efficiencyScore,
        super._();
  factory _TrendRecapModel.fromJson(Map<String, dynamic> json) =>
      _$TrendRecapModelFromJson(json);

  @override
  final String period;
  @override
  @JsonKey(name: 'vehicle_filter')
  final String vehicleFilter;
  final List<TrendItemModel> _co2;
  @override
  List<TrendItemModel> get co2 {
    if (_co2 is EqualUnmodifiableListView) return _co2;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_co2);
  }

  final List<TrendItemModel> _ch4;
  @override
  List<TrendItemModel> get ch4 {
    if (_ch4 is EqualUnmodifiableListView) return _ch4;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_ch4);
  }

  final List<TrendItemModel> _n2o;
  @override
  List<TrendItemModel> get n2o {
    if (_n2o is EqualUnmodifiableListView) return _n2o;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_n2o);
  }

// Default ke list kosong (bukan required) - field ini baru ditambah
// belakangan, jadi kalau backend yang diakses belum di-deploy dengan
// perubahan ini, response-nya belum punya key ini sama sekali. Tanpa
// default, parsing JSON bakal crash total (termasuk co2/ch4/n2o yang
// sudah lama ada) gara-gara satu field baru yang belum sinkron.
  final List<TrendItemModel> _distance;
// Default ke list kosong (bukan required) - field ini baru ditambah
// belakangan, jadi kalau backend yang diakses belum di-deploy dengan
// perubahan ini, response-nya belum punya key ini sama sekali. Tanpa
// default, parsing JSON bakal crash total (termasuk co2/ch4/n2o yang
// sudah lama ada) gara-gara satu field baru yang belum sinkron.
  @override
  @JsonKey()
  List<TrendItemModel> get distance {
    if (_distance is EqualUnmodifiableListView) return _distance;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_distance);
  }

  final List<TrendItemModel> _avgSpeed;
  @override
  @JsonKey(name: 'avg_speed')
  List<TrendItemModel> get avgSpeed {
    if (_avgSpeed is EqualUnmodifiableListView) return _avgSpeed;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_avgSpeed);
  }

  final List<TrendItemModel> _efficiencyScore;
  @override
  @JsonKey(name: 'efficiency_score')
  List<TrendItemModel> get efficiencyScore {
    if (_efficiencyScore is EqualUnmodifiableListView) return _efficiencyScore;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_efficiencyScore);
  }

  /// Create a copy of TrendRecapModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TrendRecapModelCopyWith<_TrendRecapModel> get copyWith =>
      __$TrendRecapModelCopyWithImpl<_TrendRecapModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TrendRecapModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TrendRecapModel &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.vehicleFilter, vehicleFilter) ||
                other.vehicleFilter == vehicleFilter) &&
            const DeepCollectionEquality().equals(other._co2, _co2) &&
            const DeepCollectionEquality().equals(other._ch4, _ch4) &&
            const DeepCollectionEquality().equals(other._n2o, _n2o) &&
            const DeepCollectionEquality().equals(other._distance, _distance) &&
            const DeepCollectionEquality().equals(other._avgSpeed, _avgSpeed) &&
            const DeepCollectionEquality()
                .equals(other._efficiencyScore, _efficiencyScore));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      period,
      vehicleFilter,
      const DeepCollectionEquality().hash(_co2),
      const DeepCollectionEquality().hash(_ch4),
      const DeepCollectionEquality().hash(_n2o),
      const DeepCollectionEquality().hash(_distance),
      const DeepCollectionEquality().hash(_avgSpeed),
      const DeepCollectionEquality().hash(_efficiencyScore));

  @override
  String toString() {
    return 'TrendRecapModel(period: $period, vehicleFilter: $vehicleFilter, co2: $co2, ch4: $ch4, n2o: $n2o, distance: $distance, avgSpeed: $avgSpeed, efficiencyScore: $efficiencyScore)';
  }
}

/// @nodoc
abstract mixin class _$TrendRecapModelCopyWith<$Res>
    implements $TrendRecapModelCopyWith<$Res> {
  factory _$TrendRecapModelCopyWith(
          _TrendRecapModel value, $Res Function(_TrendRecapModel) _then) =
      __$TrendRecapModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String period,
      @JsonKey(name: 'vehicle_filter') String vehicleFilter,
      List<TrendItemModel> co2,
      List<TrendItemModel> ch4,
      List<TrendItemModel> n2o,
      List<TrendItemModel> distance,
      @JsonKey(name: 'avg_speed') List<TrendItemModel> avgSpeed,
      @JsonKey(name: 'efficiency_score') List<TrendItemModel> efficiencyScore});
}

/// @nodoc
class __$TrendRecapModelCopyWithImpl<$Res>
    implements _$TrendRecapModelCopyWith<$Res> {
  __$TrendRecapModelCopyWithImpl(this._self, this._then);

  final _TrendRecapModel _self;
  final $Res Function(_TrendRecapModel) _then;

  /// Create a copy of TrendRecapModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? period = null,
    Object? vehicleFilter = null,
    Object? co2 = null,
    Object? ch4 = null,
    Object? n2o = null,
    Object? distance = null,
    Object? avgSpeed = null,
    Object? efficiencyScore = null,
  }) {
    return _then(_TrendRecapModel(
      period: null == period
          ? _self.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleFilter: null == vehicleFilter
          ? _self.vehicleFilter
          : vehicleFilter // ignore: cast_nullable_to_non_nullable
              as String,
      co2: null == co2
          ? _self._co2
          : co2 // ignore: cast_nullable_to_non_nullable
              as List<TrendItemModel>,
      ch4: null == ch4
          ? _self._ch4
          : ch4 // ignore: cast_nullable_to_non_nullable
              as List<TrendItemModel>,
      n2o: null == n2o
          ? _self._n2o
          : n2o // ignore: cast_nullable_to_non_nullable
              as List<TrendItemModel>,
      distance: null == distance
          ? _self._distance
          : distance // ignore: cast_nullable_to_non_nullable
              as List<TrendItemModel>,
      avgSpeed: null == avgSpeed
          ? _self._avgSpeed
          : avgSpeed // ignore: cast_nullable_to_non_nullable
              as List<TrendItemModel>,
      efficiencyScore: null == efficiencyScore
          ? _self._efficiencyScore
          : efficiencyScore // ignore: cast_nullable_to_non_nullable
              as List<TrendItemModel>,
    ));
  }
}

/// @nodoc
mixin _$TrendItemModel {
  String get label;
  double get total;
  List<TrendBreakdownModel> get breakdown;

  /// Create a copy of TrendItemModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TrendItemModelCopyWith<TrendItemModel> get copyWith =>
      _$TrendItemModelCopyWithImpl<TrendItemModel>(
          this as TrendItemModel, _$identity);

  /// Serializes this TrendItemModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TrendItemModel &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.total, total) || other.total == total) &&
            const DeepCollectionEquality().equals(other.breakdown, breakdown));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, label, total,
      const DeepCollectionEquality().hash(breakdown));

  @override
  String toString() {
    return 'TrendItemModel(label: $label, total: $total, breakdown: $breakdown)';
  }
}

/// @nodoc
abstract mixin class $TrendItemModelCopyWith<$Res> {
  factory $TrendItemModelCopyWith(
          TrendItemModel value, $Res Function(TrendItemModel) _then) =
      _$TrendItemModelCopyWithImpl;
  @useResult
  $Res call({String label, double total, List<TrendBreakdownModel> breakdown});
}

/// @nodoc
class _$TrendItemModelCopyWithImpl<$Res>
    implements $TrendItemModelCopyWith<$Res> {
  _$TrendItemModelCopyWithImpl(this._self, this._then);

  final TrendItemModel _self;
  final $Res Function(TrendItemModel) _then;

  /// Create a copy of TrendItemModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? label = null,
    Object? total = null,
    Object? breakdown = null,
  }) {
    return _then(_self.copyWith(
      label: null == label
          ? _self.label
          : label // ignore: cast_nullable_to_non_nullable
              as String,
      total: null == total
          ? _self.total
          : total // ignore: cast_nullable_to_non_nullable
              as double,
      breakdown: null == breakdown
          ? _self.breakdown
          : breakdown // ignore: cast_nullable_to_non_nullable
              as List<TrendBreakdownModel>,
    ));
  }
}

/// Adds pattern-matching-related methods to [TrendItemModel].
extension TrendItemModelPatterns on TrendItemModel {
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
    TResult Function(_TrendItemModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrendItemModel() when $default != null:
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
    TResult Function(_TrendItemModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendItemModel():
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
    TResult? Function(_TrendItemModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendItemModel() when $default != null:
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
            String label, double total, List<TrendBreakdownModel> breakdown)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrendItemModel() when $default != null:
        return $default(_that.label, _that.total, _that.breakdown);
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
            String label, double total, List<TrendBreakdownModel> breakdown)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendItemModel():
        return $default(_that.label, _that.total, _that.breakdown);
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
            String label, double total, List<TrendBreakdownModel> breakdown)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendItemModel() when $default != null:
        return $default(_that.label, _that.total, _that.breakdown);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TrendItemModel extends TrendItemModel {
  const _TrendItemModel(
      {required this.label,
      required this.total,
      required final List<TrendBreakdownModel> breakdown})
      : _breakdown = breakdown,
        super._();
  factory _TrendItemModel.fromJson(Map<String, dynamic> json) =>
      _$TrendItemModelFromJson(json);

  @override
  final String label;
  @override
  final double total;
  final List<TrendBreakdownModel> _breakdown;
  @override
  List<TrendBreakdownModel> get breakdown {
    if (_breakdown is EqualUnmodifiableListView) return _breakdown;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_breakdown);
  }

  /// Create a copy of TrendItemModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TrendItemModelCopyWith<_TrendItemModel> get copyWith =>
      __$TrendItemModelCopyWithImpl<_TrendItemModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TrendItemModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TrendItemModel &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.total, total) || other.total == total) &&
            const DeepCollectionEquality()
                .equals(other._breakdown, _breakdown));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, label, total,
      const DeepCollectionEquality().hash(_breakdown));

  @override
  String toString() {
    return 'TrendItemModel(label: $label, total: $total, breakdown: $breakdown)';
  }
}

/// @nodoc
abstract mixin class _$TrendItemModelCopyWith<$Res>
    implements $TrendItemModelCopyWith<$Res> {
  factory _$TrendItemModelCopyWith(
          _TrendItemModel value, $Res Function(_TrendItemModel) _then) =
      __$TrendItemModelCopyWithImpl;
  @override
  @useResult
  $Res call({String label, double total, List<TrendBreakdownModel> breakdown});
}

/// @nodoc
class __$TrendItemModelCopyWithImpl<$Res>
    implements _$TrendItemModelCopyWith<$Res> {
  __$TrendItemModelCopyWithImpl(this._self, this._then);

  final _TrendItemModel _self;
  final $Res Function(_TrendItemModel) _then;

  /// Create a copy of TrendItemModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? label = null,
    Object? total = null,
    Object? breakdown = null,
  }) {
    return _then(_TrendItemModel(
      label: null == label
          ? _self.label
          : label // ignore: cast_nullable_to_non_nullable
              as String,
      total: null == total
          ? _self.total
          : total // ignore: cast_nullable_to_non_nullable
              as double,
      breakdown: null == breakdown
          ? _self._breakdown
          : breakdown // ignore: cast_nullable_to_non_nullable
              as List<TrendBreakdownModel>,
    ));
  }
}

/// @nodoc
mixin _$TrendBreakdownModel {
  @JsonKey(name: 'vehicle_name')
  String get vehicleName;
  @JsonKey(name: 'fuel_type')
  String get fuelType;
  double get value;

  /// Create a copy of TrendBreakdownModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TrendBreakdownModelCopyWith<TrendBreakdownModel> get copyWith =>
      _$TrendBreakdownModelCopyWithImpl<TrendBreakdownModel>(
          this as TrendBreakdownModel, _$identity);

  /// Serializes this TrendBreakdownModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TrendBreakdownModel &&
            (identical(other.vehicleName, vehicleName) ||
                other.vehicleName == vehicleName) &&
            (identical(other.fuelType, fuelType) ||
                other.fuelType == fuelType) &&
            (identical(other.value, value) || other.value == value));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, vehicleName, fuelType, value);

  @override
  String toString() {
    return 'TrendBreakdownModel(vehicleName: $vehicleName, fuelType: $fuelType, value: $value)';
  }
}

/// @nodoc
abstract mixin class $TrendBreakdownModelCopyWith<$Res> {
  factory $TrendBreakdownModelCopyWith(
          TrendBreakdownModel value, $Res Function(TrendBreakdownModel) _then) =
      _$TrendBreakdownModelCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'vehicle_name') String vehicleName,
      @JsonKey(name: 'fuel_type') String fuelType,
      double value});
}

/// @nodoc
class _$TrendBreakdownModelCopyWithImpl<$Res>
    implements $TrendBreakdownModelCopyWith<$Res> {
  _$TrendBreakdownModelCopyWithImpl(this._self, this._then);

  final TrendBreakdownModel _self;
  final $Res Function(TrendBreakdownModel) _then;

  /// Create a copy of TrendBreakdownModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? vehicleName = null,
    Object? fuelType = null,
    Object? value = null,
  }) {
    return _then(_self.copyWith(
      vehicleName: null == vehicleName
          ? _self.vehicleName
          : vehicleName // ignore: cast_nullable_to_non_nullable
              as String,
      fuelType: null == fuelType
          ? _self.fuelType
          : fuelType // ignore: cast_nullable_to_non_nullable
              as String,
      value: null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// Adds pattern-matching-related methods to [TrendBreakdownModel].
extension TrendBreakdownModelPatterns on TrendBreakdownModel {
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
    TResult Function(_TrendBreakdownModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrendBreakdownModel() when $default != null:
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
    TResult Function(_TrendBreakdownModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendBreakdownModel():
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
    TResult? Function(_TrendBreakdownModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendBreakdownModel() when $default != null:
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
    TResult Function(@JsonKey(name: 'vehicle_name') String vehicleName,
            @JsonKey(name: 'fuel_type') String fuelType, double value)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrendBreakdownModel() when $default != null:
        return $default(_that.vehicleName, _that.fuelType, _that.value);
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
    TResult Function(@JsonKey(name: 'vehicle_name') String vehicleName,
            @JsonKey(name: 'fuel_type') String fuelType, double value)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendBreakdownModel():
        return $default(_that.vehicleName, _that.fuelType, _that.value);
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
    TResult? Function(@JsonKey(name: 'vehicle_name') String vehicleName,
            @JsonKey(name: 'fuel_type') String fuelType, double value)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendBreakdownModel() when $default != null:
        return $default(_that.vehicleName, _that.fuelType, _that.value);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TrendBreakdownModel extends TrendBreakdownModel {
  const _TrendBreakdownModel(
      {@JsonKey(name: 'vehicle_name') required this.vehicleName,
      @JsonKey(name: 'fuel_type') required this.fuelType,
      required this.value})
      : super._();
  factory _TrendBreakdownModel.fromJson(Map<String, dynamic> json) =>
      _$TrendBreakdownModelFromJson(json);

  @override
  @JsonKey(name: 'vehicle_name')
  final String vehicleName;
  @override
  @JsonKey(name: 'fuel_type')
  final String fuelType;
  @override
  final double value;

  /// Create a copy of TrendBreakdownModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TrendBreakdownModelCopyWith<_TrendBreakdownModel> get copyWith =>
      __$TrendBreakdownModelCopyWithImpl<_TrendBreakdownModel>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TrendBreakdownModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TrendBreakdownModel &&
            (identical(other.vehicleName, vehicleName) ||
                other.vehicleName == vehicleName) &&
            (identical(other.fuelType, fuelType) ||
                other.fuelType == fuelType) &&
            (identical(other.value, value) || other.value == value));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, vehicleName, fuelType, value);

  @override
  String toString() {
    return 'TrendBreakdownModel(vehicleName: $vehicleName, fuelType: $fuelType, value: $value)';
  }
}

/// @nodoc
abstract mixin class _$TrendBreakdownModelCopyWith<$Res>
    implements $TrendBreakdownModelCopyWith<$Res> {
  factory _$TrendBreakdownModelCopyWith(_TrendBreakdownModel value,
          $Res Function(_TrendBreakdownModel) _then) =
      __$TrendBreakdownModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'vehicle_name') String vehicleName,
      @JsonKey(name: 'fuel_type') String fuelType,
      double value});
}

/// @nodoc
class __$TrendBreakdownModelCopyWithImpl<$Res>
    implements _$TrendBreakdownModelCopyWith<$Res> {
  __$TrendBreakdownModelCopyWithImpl(this._self, this._then);

  final _TrendBreakdownModel _self;
  final $Res Function(_TrendBreakdownModel) _then;

  /// Create a copy of TrendBreakdownModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? vehicleName = null,
    Object? fuelType = null,
    Object? value = null,
  }) {
    return _then(_TrendBreakdownModel(
      vehicleName: null == vehicleName
          ? _self.vehicleName
          : vehicleName // ignore: cast_nullable_to_non_nullable
              as String,
      fuelType: null == fuelType
          ? _self.fuelType
          : fuelType // ignore: cast_nullable_to_non_nullable
              as String,
      value: null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

// dart format on
