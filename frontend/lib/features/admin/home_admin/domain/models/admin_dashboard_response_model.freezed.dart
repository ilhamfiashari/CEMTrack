// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_dashboard_response_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AdminDashboardResponse {
  @JsonKey(name: "summary_cards")
  Map<String, double> get summaryCards;
  @JsonKey(name: "summary_trends")
  Map<String, SummaryTrend> get summaryTrends;
  @JsonKey(name: "total_emissions_kg")
  Map<String, TotalEmissionsKg> get totalEmissionsKg;
  @JsonKey(name: "distribution_per_gas_kg")
  Map<String, num> get distributionPerGasKg;
  @JsonKey(name: "emissions_chart")
  EmissionsChart get emissionsChart;
  @JsonKey(name: "top_vehicles")
  List<TopVehicle> get topVehicles;
  @JsonKey(name: "top_users")
  List<TopUser> get topUsers;

  /// Create a copy of AdminDashboardResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AdminDashboardResponseCopyWith<AdminDashboardResponse> get copyWith =>
      _$AdminDashboardResponseCopyWithImpl<AdminDashboardResponse>(
          this as AdminDashboardResponse, _$identity);

  /// Serializes this AdminDashboardResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AdminDashboardResponse &&
            const DeepCollectionEquality()
                .equals(other.summaryCards, summaryCards) &&
            const DeepCollectionEquality()
                .equals(other.summaryTrends, summaryTrends) &&
            const DeepCollectionEquality()
                .equals(other.totalEmissionsKg, totalEmissionsKg) &&
            const DeepCollectionEquality()
                .equals(other.distributionPerGasKg, distributionPerGasKg) &&
            (identical(other.emissionsChart, emissionsChart) ||
                other.emissionsChart == emissionsChart) &&
            const DeepCollectionEquality()
                .equals(other.topVehicles, topVehicles) &&
            const DeepCollectionEquality().equals(other.topUsers, topUsers));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(summaryCards),
      const DeepCollectionEquality().hash(summaryTrends),
      const DeepCollectionEquality().hash(totalEmissionsKg),
      const DeepCollectionEquality().hash(distributionPerGasKg),
      emissionsChart,
      const DeepCollectionEquality().hash(topVehicles),
      const DeepCollectionEquality().hash(topUsers));

  @override
  String toString() {
    return 'AdminDashboardResponse(summaryCards: $summaryCards, summaryTrends: $summaryTrends, totalEmissionsKg: $totalEmissionsKg, distributionPerGasKg: $distributionPerGasKg, emissionsChart: $emissionsChart, topVehicles: $topVehicles, topUsers: $topUsers)';
  }
}

/// @nodoc
abstract mixin class $AdminDashboardResponseCopyWith<$Res> {
  factory $AdminDashboardResponseCopyWith(AdminDashboardResponse value,
          $Res Function(AdminDashboardResponse) _then) =
      _$AdminDashboardResponseCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "summary_cards") Map<String, double> summaryCards,
      @JsonKey(name: "summary_trends") Map<String, SummaryTrend> summaryTrends,
      @JsonKey(name: "total_emissions_kg")
      Map<String, TotalEmissionsKg> totalEmissionsKg,
      @JsonKey(name: "distribution_per_gas_kg")
      Map<String, num> distributionPerGasKg,
      @JsonKey(name: "emissions_chart") EmissionsChart emissionsChart,
      @JsonKey(name: "top_vehicles") List<TopVehicle> topVehicles,
      @JsonKey(name: "top_users") List<TopUser> topUsers});

  $EmissionsChartCopyWith<$Res> get emissionsChart;
}

/// @nodoc
class _$AdminDashboardResponseCopyWithImpl<$Res>
    implements $AdminDashboardResponseCopyWith<$Res> {
  _$AdminDashboardResponseCopyWithImpl(this._self, this._then);

  final AdminDashboardResponse _self;
  final $Res Function(AdminDashboardResponse) _then;

  /// Create a copy of AdminDashboardResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? summaryCards = null,
    Object? summaryTrends = null,
    Object? totalEmissionsKg = null,
    Object? distributionPerGasKg = null,
    Object? emissionsChart = null,
    Object? topVehicles = null,
    Object? topUsers = null,
  }) {
    return _then(_self.copyWith(
      summaryCards: null == summaryCards
          ? _self.summaryCards
          : summaryCards // ignore: cast_nullable_to_non_nullable
              as Map<String, double>,
      summaryTrends: null == summaryTrends
          ? _self.summaryTrends
          : summaryTrends // ignore: cast_nullable_to_non_nullable
              as Map<String, SummaryTrend>,
      totalEmissionsKg: null == totalEmissionsKg
          ? _self.totalEmissionsKg
          : totalEmissionsKg // ignore: cast_nullable_to_non_nullable
              as Map<String, TotalEmissionsKg>,
      distributionPerGasKg: null == distributionPerGasKg
          ? _self.distributionPerGasKg
          : distributionPerGasKg // ignore: cast_nullable_to_non_nullable
              as Map<String, num>,
      emissionsChart: null == emissionsChart
          ? _self.emissionsChart
          : emissionsChart // ignore: cast_nullable_to_non_nullable
              as EmissionsChart,
      topVehicles: null == topVehicles
          ? _self.topVehicles
          : topVehicles // ignore: cast_nullable_to_non_nullable
              as List<TopVehicle>,
      topUsers: null == topUsers
          ? _self.topUsers
          : topUsers // ignore: cast_nullable_to_non_nullable
              as List<TopUser>,
    ));
  }

  /// Create a copy of AdminDashboardResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $EmissionsChartCopyWith<$Res> get emissionsChart {
    return $EmissionsChartCopyWith<$Res>(_self.emissionsChart, (value) {
      return _then(_self.copyWith(emissionsChart: value));
    });
  }
}

/// Adds pattern-matching-related methods to [AdminDashboardResponse].
extension AdminDashboardResponsePatterns on AdminDashboardResponse {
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
    TResult Function(_AdminDashboardResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AdminDashboardResponse() when $default != null:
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
    TResult Function(_AdminDashboardResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AdminDashboardResponse():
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
    TResult? Function(_AdminDashboardResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AdminDashboardResponse() when $default != null:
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
            @JsonKey(name: "summary_cards") Map<String, double> summaryCards,
            @JsonKey(name: "summary_trends")
            Map<String, SummaryTrend> summaryTrends,
            @JsonKey(name: "total_emissions_kg")
            Map<String, TotalEmissionsKg> totalEmissionsKg,
            @JsonKey(name: "distribution_per_gas_kg")
            Map<String, num> distributionPerGasKg,
            @JsonKey(name: "emissions_chart") EmissionsChart emissionsChart,
            @JsonKey(name: "top_vehicles") List<TopVehicle> topVehicles,
            @JsonKey(name: "top_users") List<TopUser> topUsers)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AdminDashboardResponse() when $default != null:
        return $default(
            _that.summaryCards,
            _that.summaryTrends,
            _that.totalEmissionsKg,
            _that.distributionPerGasKg,
            _that.emissionsChart,
            _that.topVehicles,
            _that.topUsers);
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
            @JsonKey(name: "summary_cards") Map<String, double> summaryCards,
            @JsonKey(name: "summary_trends")
            Map<String, SummaryTrend> summaryTrends,
            @JsonKey(name: "total_emissions_kg")
            Map<String, TotalEmissionsKg> totalEmissionsKg,
            @JsonKey(name: "distribution_per_gas_kg")
            Map<String, num> distributionPerGasKg,
            @JsonKey(name: "emissions_chart") EmissionsChart emissionsChart,
            @JsonKey(name: "top_vehicles") List<TopVehicle> topVehicles,
            @JsonKey(name: "top_users") List<TopUser> topUsers)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AdminDashboardResponse():
        return $default(
            _that.summaryCards,
            _that.summaryTrends,
            _that.totalEmissionsKg,
            _that.distributionPerGasKg,
            _that.emissionsChart,
            _that.topVehicles,
            _that.topUsers);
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
            @JsonKey(name: "summary_cards") Map<String, double> summaryCards,
            @JsonKey(name: "summary_trends")
            Map<String, SummaryTrend> summaryTrends,
            @JsonKey(name: "total_emissions_kg")
            Map<String, TotalEmissionsKg> totalEmissionsKg,
            @JsonKey(name: "distribution_per_gas_kg")
            Map<String, num> distributionPerGasKg,
            @JsonKey(name: "emissions_chart") EmissionsChart emissionsChart,
            @JsonKey(name: "top_vehicles") List<TopVehicle> topVehicles,
            @JsonKey(name: "top_users") List<TopUser> topUsers)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AdminDashboardResponse() when $default != null:
        return $default(
            _that.summaryCards,
            _that.summaryTrends,
            _that.totalEmissionsKg,
            _that.distributionPerGasKg,
            _that.emissionsChart,
            _that.topVehicles,
            _that.topUsers);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _AdminDashboardResponse implements AdminDashboardResponse {
  const _AdminDashboardResponse(
      {@JsonKey(name: "summary_cards")
      required final Map<String, double> summaryCards,
      @JsonKey(name: "summary_trends")
      final Map<String, SummaryTrend> summaryTrends = const {},
      @JsonKey(name: "total_emissions_kg")
      required final Map<String, TotalEmissionsKg> totalEmissionsKg,
      @JsonKey(name: "distribution_per_gas_kg")
      required final Map<String, num> distributionPerGasKg,
      @JsonKey(name: "emissions_chart") required this.emissionsChart,
      @JsonKey(name: "top_vehicles")
      required final List<TopVehicle> topVehicles,
      @JsonKey(name: "top_users") final List<TopUser> topUsers = const []})
      : _summaryCards = summaryCards,
        _summaryTrends = summaryTrends,
        _totalEmissionsKg = totalEmissionsKg,
        _distributionPerGasKg = distributionPerGasKg,
        _topVehicles = topVehicles,
        _topUsers = topUsers;
  factory _AdminDashboardResponse.fromJson(Map<String, dynamic> json) =>
      _$AdminDashboardResponseFromJson(json);

  final Map<String, double> _summaryCards;
  @override
  @JsonKey(name: "summary_cards")
  Map<String, double> get summaryCards {
    if (_summaryCards is EqualUnmodifiableMapView) return _summaryCards;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_summaryCards);
  }

  final Map<String, SummaryTrend> _summaryTrends;
  @override
  @JsonKey(name: "summary_trends")
  Map<String, SummaryTrend> get summaryTrends {
    if (_summaryTrends is EqualUnmodifiableMapView) return _summaryTrends;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_summaryTrends);
  }

  final Map<String, TotalEmissionsKg> _totalEmissionsKg;
  @override
  @JsonKey(name: "total_emissions_kg")
  Map<String, TotalEmissionsKg> get totalEmissionsKg {
    if (_totalEmissionsKg is EqualUnmodifiableMapView) return _totalEmissionsKg;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_totalEmissionsKg);
  }

  final Map<String, num> _distributionPerGasKg;
  @override
  @JsonKey(name: "distribution_per_gas_kg")
  Map<String, num> get distributionPerGasKg {
    if (_distributionPerGasKg is EqualUnmodifiableMapView)
      return _distributionPerGasKg;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_distributionPerGasKg);
  }

  @override
  @JsonKey(name: "emissions_chart")
  final EmissionsChart emissionsChart;
  final List<TopVehicle> _topVehicles;
  @override
  @JsonKey(name: "top_vehicles")
  List<TopVehicle> get topVehicles {
    if (_topVehicles is EqualUnmodifiableListView) return _topVehicles;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_topVehicles);
  }

  final List<TopUser> _topUsers;
  @override
  @JsonKey(name: "top_users")
  List<TopUser> get topUsers {
    if (_topUsers is EqualUnmodifiableListView) return _topUsers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_topUsers);
  }

  /// Create a copy of AdminDashboardResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AdminDashboardResponseCopyWith<_AdminDashboardResponse> get copyWith =>
      __$AdminDashboardResponseCopyWithImpl<_AdminDashboardResponse>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AdminDashboardResponseToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AdminDashboardResponse &&
            const DeepCollectionEquality()
                .equals(other._summaryCards, _summaryCards) &&
            const DeepCollectionEquality()
                .equals(other._summaryTrends, _summaryTrends) &&
            const DeepCollectionEquality()
                .equals(other._totalEmissionsKg, _totalEmissionsKg) &&
            const DeepCollectionEquality()
                .equals(other._distributionPerGasKg, _distributionPerGasKg) &&
            (identical(other.emissionsChart, emissionsChart) ||
                other.emissionsChart == emissionsChart) &&
            const DeepCollectionEquality()
                .equals(other._topVehicles, _topVehicles) &&
            const DeepCollectionEquality().equals(other._topUsers, _topUsers));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_summaryCards),
      const DeepCollectionEquality().hash(_summaryTrends),
      const DeepCollectionEquality().hash(_totalEmissionsKg),
      const DeepCollectionEquality().hash(_distributionPerGasKg),
      emissionsChart,
      const DeepCollectionEquality().hash(_topVehicles),
      const DeepCollectionEquality().hash(_topUsers));

  @override
  String toString() {
    return 'AdminDashboardResponse(summaryCards: $summaryCards, summaryTrends: $summaryTrends, totalEmissionsKg: $totalEmissionsKg, distributionPerGasKg: $distributionPerGasKg, emissionsChart: $emissionsChart, topVehicles: $topVehicles, topUsers: $topUsers)';
  }
}

/// @nodoc
abstract mixin class _$AdminDashboardResponseCopyWith<$Res>
    implements $AdminDashboardResponseCopyWith<$Res> {
  factory _$AdminDashboardResponseCopyWith(_AdminDashboardResponse value,
          $Res Function(_AdminDashboardResponse) _then) =
      __$AdminDashboardResponseCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "summary_cards") Map<String, double> summaryCards,
      @JsonKey(name: "summary_trends") Map<String, SummaryTrend> summaryTrends,
      @JsonKey(name: "total_emissions_kg")
      Map<String, TotalEmissionsKg> totalEmissionsKg,
      @JsonKey(name: "distribution_per_gas_kg")
      Map<String, num> distributionPerGasKg,
      @JsonKey(name: "emissions_chart") EmissionsChart emissionsChart,
      @JsonKey(name: "top_vehicles") List<TopVehicle> topVehicles,
      @JsonKey(name: "top_users") List<TopUser> topUsers});

  @override
  $EmissionsChartCopyWith<$Res> get emissionsChart;
}

/// @nodoc
class __$AdminDashboardResponseCopyWithImpl<$Res>
    implements _$AdminDashboardResponseCopyWith<$Res> {
  __$AdminDashboardResponseCopyWithImpl(this._self, this._then);

  final _AdminDashboardResponse _self;
  final $Res Function(_AdminDashboardResponse) _then;

  /// Create a copy of AdminDashboardResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? summaryCards = null,
    Object? summaryTrends = null,
    Object? totalEmissionsKg = null,
    Object? distributionPerGasKg = null,
    Object? emissionsChart = null,
    Object? topVehicles = null,
    Object? topUsers = null,
  }) {
    return _then(_AdminDashboardResponse(
      summaryCards: null == summaryCards
          ? _self._summaryCards
          : summaryCards // ignore: cast_nullable_to_non_nullable
              as Map<String, double>,
      summaryTrends: null == summaryTrends
          ? _self._summaryTrends
          : summaryTrends // ignore: cast_nullable_to_non_nullable
              as Map<String, SummaryTrend>,
      totalEmissionsKg: null == totalEmissionsKg
          ? _self._totalEmissionsKg
          : totalEmissionsKg // ignore: cast_nullable_to_non_nullable
              as Map<String, TotalEmissionsKg>,
      distributionPerGasKg: null == distributionPerGasKg
          ? _self._distributionPerGasKg
          : distributionPerGasKg // ignore: cast_nullable_to_non_nullable
              as Map<String, num>,
      emissionsChart: null == emissionsChart
          ? _self.emissionsChart
          : emissionsChart // ignore: cast_nullable_to_non_nullable
              as EmissionsChart,
      topVehicles: null == topVehicles
          ? _self._topVehicles
          : topVehicles // ignore: cast_nullable_to_non_nullable
              as List<TopVehicle>,
      topUsers: null == topUsers
          ? _self._topUsers
          : topUsers // ignore: cast_nullable_to_non_nullable
              as List<TopUser>,
    ));
  }

  /// Create a copy of AdminDashboardResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $EmissionsChartCopyWith<$Res> get emissionsChart {
    return $EmissionsChartCopyWith<$Res>(_self.emissionsChart, (value) {
      return _then(_self.copyWith(emissionsChart: value));
    });
  }
}

/// @nodoc
mixin _$SummaryTrend {
  @JsonKey(name: "change")
  num get change;
  @JsonKey(name: "label")
  String get label;
  @JsonKey(name: "is_direct_diff")
  bool get isDirectDiff;

  /// Create a copy of SummaryTrend
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SummaryTrendCopyWith<SummaryTrend> get copyWith =>
      _$SummaryTrendCopyWithImpl<SummaryTrend>(
          this as SummaryTrend, _$identity);

  /// Serializes this SummaryTrend to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SummaryTrend &&
            (identical(other.change, change) || other.change == change) &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.isDirectDiff, isDirectDiff) ||
                other.isDirectDiff == isDirectDiff));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, change, label, isDirectDiff);

  @override
  String toString() {
    return 'SummaryTrend(change: $change, label: $label, isDirectDiff: $isDirectDiff)';
  }
}

/// @nodoc
abstract mixin class $SummaryTrendCopyWith<$Res> {
  factory $SummaryTrendCopyWith(
          SummaryTrend value, $Res Function(SummaryTrend) _then) =
      _$SummaryTrendCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "change") num change,
      @JsonKey(name: "label") String label,
      @JsonKey(name: "is_direct_diff") bool isDirectDiff});
}

/// @nodoc
class _$SummaryTrendCopyWithImpl<$Res> implements $SummaryTrendCopyWith<$Res> {
  _$SummaryTrendCopyWithImpl(this._self, this._then);

  final SummaryTrend _self;
  final $Res Function(SummaryTrend) _then;

  /// Create a copy of SummaryTrend
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? change = null,
    Object? label = null,
    Object? isDirectDiff = null,
  }) {
    return _then(_self.copyWith(
      change: null == change
          ? _self.change
          : change // ignore: cast_nullable_to_non_nullable
              as num,
      label: null == label
          ? _self.label
          : label // ignore: cast_nullable_to_non_nullable
              as String,
      isDirectDiff: null == isDirectDiff
          ? _self.isDirectDiff
          : isDirectDiff // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [SummaryTrend].
extension SummaryTrendPatterns on SummaryTrend {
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
    TResult Function(_SummaryTrend value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SummaryTrend() when $default != null:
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
    TResult Function(_SummaryTrend value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SummaryTrend():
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
    TResult? Function(_SummaryTrend value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SummaryTrend() when $default != null:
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
            @JsonKey(name: "change") num change,
            @JsonKey(name: "label") String label,
            @JsonKey(name: "is_direct_diff") bool isDirectDiff)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SummaryTrend() when $default != null:
        return $default(_that.change, _that.label, _that.isDirectDiff);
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
            @JsonKey(name: "change") num change,
            @JsonKey(name: "label") String label,
            @JsonKey(name: "is_direct_diff") bool isDirectDiff)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SummaryTrend():
        return $default(_that.change, _that.label, _that.isDirectDiff);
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
            @JsonKey(name: "change") num change,
            @JsonKey(name: "label") String label,
            @JsonKey(name: "is_direct_diff") bool isDirectDiff)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SummaryTrend() when $default != null:
        return $default(_that.change, _that.label, _that.isDirectDiff);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _SummaryTrend implements SummaryTrend {
  const _SummaryTrend(
      {@JsonKey(name: "change") required this.change,
      @JsonKey(name: "label") required this.label,
      @JsonKey(name: "is_direct_diff") this.isDirectDiff = false});
  factory _SummaryTrend.fromJson(Map<String, dynamic> json) =>
      _$SummaryTrendFromJson(json);

  @override
  @JsonKey(name: "change")
  final num change;
  @override
  @JsonKey(name: "label")
  final String label;
  @override
  @JsonKey(name: "is_direct_diff")
  final bool isDirectDiff;

  /// Create a copy of SummaryTrend
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SummaryTrendCopyWith<_SummaryTrend> get copyWith =>
      __$SummaryTrendCopyWithImpl<_SummaryTrend>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$SummaryTrendToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SummaryTrend &&
            (identical(other.change, change) || other.change == change) &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.isDirectDiff, isDirectDiff) ||
                other.isDirectDiff == isDirectDiff));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, change, label, isDirectDiff);

  @override
  String toString() {
    return 'SummaryTrend(change: $change, label: $label, isDirectDiff: $isDirectDiff)';
  }
}

/// @nodoc
abstract mixin class _$SummaryTrendCopyWith<$Res>
    implements $SummaryTrendCopyWith<$Res> {
  factory _$SummaryTrendCopyWith(
          _SummaryTrend value, $Res Function(_SummaryTrend) _then) =
      __$SummaryTrendCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "change") num change,
      @JsonKey(name: "label") String label,
      @JsonKey(name: "is_direct_diff") bool isDirectDiff});
}

/// @nodoc
class __$SummaryTrendCopyWithImpl<$Res>
    implements _$SummaryTrendCopyWith<$Res> {
  __$SummaryTrendCopyWithImpl(this._self, this._then);

  final _SummaryTrend _self;
  final $Res Function(_SummaryTrend) _then;

  /// Create a copy of SummaryTrend
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? change = null,
    Object? label = null,
    Object? isDirectDiff = null,
  }) {
    return _then(_SummaryTrend(
      change: null == change
          ? _self.change
          : change // ignore: cast_nullable_to_non_nullable
              as num,
      label: null == label
          ? _self.label
          : label // ignore: cast_nullable_to_non_nullable
              as String,
      isDirectDiff: null == isDirectDiff
          ? _self.isDirectDiff
          : isDirectDiff // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
mixin _$EmissionsChart {
  @JsonKey(name: "labels")
  List<String> get labels;
  @JsonKey(name: "datasets")
  Map<String, Dataset> get datasets;

  /// Create a copy of EmissionsChart
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $EmissionsChartCopyWith<EmissionsChart> get copyWith =>
      _$EmissionsChartCopyWithImpl<EmissionsChart>(
          this as EmissionsChart, _$identity);

  /// Serializes this EmissionsChart to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is EmissionsChart &&
            const DeepCollectionEquality().equals(other.labels, labels) &&
            const DeepCollectionEquality().equals(other.datasets, datasets));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(labels),
      const DeepCollectionEquality().hash(datasets));

  @override
  String toString() {
    return 'EmissionsChart(labels: $labels, datasets: $datasets)';
  }
}

/// @nodoc
abstract mixin class $EmissionsChartCopyWith<$Res> {
  factory $EmissionsChartCopyWith(
          EmissionsChart value, $Res Function(EmissionsChart) _then) =
      _$EmissionsChartCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "labels") List<String> labels,
      @JsonKey(name: "datasets") Map<String, Dataset> datasets});
}

/// @nodoc
class _$EmissionsChartCopyWithImpl<$Res>
    implements $EmissionsChartCopyWith<$Res> {
  _$EmissionsChartCopyWithImpl(this._self, this._then);

  final EmissionsChart _self;
  final $Res Function(EmissionsChart) _then;

  /// Create a copy of EmissionsChart
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? labels = null,
    Object? datasets = null,
  }) {
    return _then(_self.copyWith(
      labels: null == labels
          ? _self.labels
          : labels // ignore: cast_nullable_to_non_nullable
              as List<String>,
      datasets: null == datasets
          ? _self.datasets
          : datasets // ignore: cast_nullable_to_non_nullable
              as Map<String, Dataset>,
    ));
  }
}

/// Adds pattern-matching-related methods to [EmissionsChart].
extension EmissionsChartPatterns on EmissionsChart {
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
    TResult Function(_EmissionsChart value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _EmissionsChart() when $default != null:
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
    TResult Function(_EmissionsChart value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EmissionsChart():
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
    TResult? Function(_EmissionsChart value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EmissionsChart() when $default != null:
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
    TResult Function(@JsonKey(name: "labels") List<String> labels,
            @JsonKey(name: "datasets") Map<String, Dataset> datasets)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _EmissionsChart() when $default != null:
        return $default(_that.labels, _that.datasets);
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
    TResult Function(@JsonKey(name: "labels") List<String> labels,
            @JsonKey(name: "datasets") Map<String, Dataset> datasets)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EmissionsChart():
        return $default(_that.labels, _that.datasets);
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
    TResult? Function(@JsonKey(name: "labels") List<String> labels,
            @JsonKey(name: "datasets") Map<String, Dataset> datasets)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EmissionsChart() when $default != null:
        return $default(_that.labels, _that.datasets);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _EmissionsChart implements EmissionsChart {
  const _EmissionsChart(
      {@JsonKey(name: "labels") required final List<String> labels,
      @JsonKey(name: "datasets") required final Map<String, Dataset> datasets})
      : _labels = labels,
        _datasets = datasets;
  factory _EmissionsChart.fromJson(Map<String, dynamic> json) =>
      _$EmissionsChartFromJson(json);

  final List<String> _labels;
  @override
  @JsonKey(name: "labels")
  List<String> get labels {
    if (_labels is EqualUnmodifiableListView) return _labels;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_labels);
  }

  final Map<String, Dataset> _datasets;
  @override
  @JsonKey(name: "datasets")
  Map<String, Dataset> get datasets {
    if (_datasets is EqualUnmodifiableMapView) return _datasets;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_datasets);
  }

  /// Create a copy of EmissionsChart
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$EmissionsChartCopyWith<_EmissionsChart> get copyWith =>
      __$EmissionsChartCopyWithImpl<_EmissionsChart>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$EmissionsChartToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _EmissionsChart &&
            const DeepCollectionEquality().equals(other._labels, _labels) &&
            const DeepCollectionEquality().equals(other._datasets, _datasets));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_labels),
      const DeepCollectionEquality().hash(_datasets));

  @override
  String toString() {
    return 'EmissionsChart(labels: $labels, datasets: $datasets)';
  }
}

/// @nodoc
abstract mixin class _$EmissionsChartCopyWith<$Res>
    implements $EmissionsChartCopyWith<$Res> {
  factory _$EmissionsChartCopyWith(
          _EmissionsChart value, $Res Function(_EmissionsChart) _then) =
      __$EmissionsChartCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "labels") List<String> labels,
      @JsonKey(name: "datasets") Map<String, Dataset> datasets});
}

/// @nodoc
class __$EmissionsChartCopyWithImpl<$Res>
    implements _$EmissionsChartCopyWith<$Res> {
  __$EmissionsChartCopyWithImpl(this._self, this._then);

  final _EmissionsChart _self;
  final $Res Function(_EmissionsChart) _then;

  /// Create a copy of EmissionsChart
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? labels = null,
    Object? datasets = null,
  }) {
    return _then(_EmissionsChart(
      labels: null == labels
          ? _self._labels
          : labels // ignore: cast_nullable_to_non_nullable
              as List<String>,
      datasets: null == datasets
          ? _self._datasets
          : datasets // ignore: cast_nullable_to_non_nullable
              as Map<String, Dataset>,
    ));
  }
}

/// @nodoc
mixin _$Dataset {
  @JsonKey(name: "diesel")
  List<double> get diesel;
  @JsonKey(name: "bensin")
  List<double> get bensin;

  /// Create a copy of Dataset
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $DatasetCopyWith<Dataset> get copyWith =>
      _$DatasetCopyWithImpl<Dataset>(this as Dataset, _$identity);

  /// Serializes this Dataset to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Dataset &&
            const DeepCollectionEquality().equals(other.diesel, diesel) &&
            const DeepCollectionEquality().equals(other.bensin, bensin));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(diesel),
      const DeepCollectionEquality().hash(bensin));

  @override
  String toString() {
    return 'Dataset(diesel: $diesel, bensin: $bensin)';
  }
}

/// @nodoc
abstract mixin class $DatasetCopyWith<$Res> {
  factory $DatasetCopyWith(Dataset value, $Res Function(Dataset) _then) =
      _$DatasetCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "diesel") List<double> diesel,
      @JsonKey(name: "bensin") List<double> bensin});
}

/// @nodoc
class _$DatasetCopyWithImpl<$Res> implements $DatasetCopyWith<$Res> {
  _$DatasetCopyWithImpl(this._self, this._then);

  final Dataset _self;
  final $Res Function(Dataset) _then;

  /// Create a copy of Dataset
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? diesel = null,
    Object? bensin = null,
  }) {
    return _then(_self.copyWith(
      diesel: null == diesel
          ? _self.diesel
          : diesel // ignore: cast_nullable_to_non_nullable
              as List<double>,
      bensin: null == bensin
          ? _self.bensin
          : bensin // ignore: cast_nullable_to_non_nullable
              as List<double>,
    ));
  }
}

/// Adds pattern-matching-related methods to [Dataset].
extension DatasetPatterns on Dataset {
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
    TResult Function(_Dataset value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Dataset() when $default != null:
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
    TResult Function(_Dataset value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Dataset():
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
    TResult? Function(_Dataset value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Dataset() when $default != null:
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
    TResult Function(@JsonKey(name: "diesel") List<double> diesel,
            @JsonKey(name: "bensin") List<double> bensin)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Dataset() when $default != null:
        return $default(_that.diesel, _that.bensin);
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
    TResult Function(@JsonKey(name: "diesel") List<double> diesel,
            @JsonKey(name: "bensin") List<double> bensin)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Dataset():
        return $default(_that.diesel, _that.bensin);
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
    TResult? Function(@JsonKey(name: "diesel") List<double> diesel,
            @JsonKey(name: "bensin") List<double> bensin)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Dataset() when $default != null:
        return $default(_that.diesel, _that.bensin);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _Dataset implements Dataset {
  const _Dataset(
      {@JsonKey(name: "diesel") required final List<double> diesel,
      @JsonKey(name: "bensin") required final List<double> bensin})
      : _diesel = diesel,
        _bensin = bensin;
  factory _Dataset.fromJson(Map<String, dynamic> json) =>
      _$DatasetFromJson(json);

  final List<double> _diesel;
  @override
  @JsonKey(name: "diesel")
  List<double> get diesel {
    if (_diesel is EqualUnmodifiableListView) return _diesel;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_diesel);
  }

  final List<double> _bensin;
  @override
  @JsonKey(name: "bensin")
  List<double> get bensin {
    if (_bensin is EqualUnmodifiableListView) return _bensin;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_bensin);
  }

  /// Create a copy of Dataset
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$DatasetCopyWith<_Dataset> get copyWith =>
      __$DatasetCopyWithImpl<_Dataset>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$DatasetToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Dataset &&
            const DeepCollectionEquality().equals(other._diesel, _diesel) &&
            const DeepCollectionEquality().equals(other._bensin, _bensin));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_diesel),
      const DeepCollectionEquality().hash(_bensin));

  @override
  String toString() {
    return 'Dataset(diesel: $diesel, bensin: $bensin)';
  }
}

/// @nodoc
abstract mixin class _$DatasetCopyWith<$Res> implements $DatasetCopyWith<$Res> {
  factory _$DatasetCopyWith(_Dataset value, $Res Function(_Dataset) _then) =
      __$DatasetCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "diesel") List<double> diesel,
      @JsonKey(name: "bensin") List<double> bensin});
}

/// @nodoc
class __$DatasetCopyWithImpl<$Res> implements _$DatasetCopyWith<$Res> {
  __$DatasetCopyWithImpl(this._self, this._then);

  final _Dataset _self;
  final $Res Function(_Dataset) _then;

  /// Create a copy of Dataset
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? diesel = null,
    Object? bensin = null,
  }) {
    return _then(_Dataset(
      diesel: null == diesel
          ? _self._diesel
          : diesel // ignore: cast_nullable_to_non_nullable
              as List<double>,
      bensin: null == bensin
          ? _self._bensin
          : bensin // ignore: cast_nullable_to_non_nullable
              as List<double>,
    ));
  }
}

/// @nodoc
mixin _$TopVehicle {
  @JsonKey(name: "name")
  String get name;
  @JsonKey(name: "total_emission_kg")
  num get totalEmissionKg;
  @JsonKey(name: "co2e_avg_kg")
  num get co2EAvgKg;
  @JsonKey(name: "photo")
  String?
      get photo; // Default 0 supaya tetap aman dibaca dari backend lama yang belum
// mengirim field ini.
  @JsonKey(name: "co2_kg")
  num get co2Kg;
  @JsonKey(name: "ch4_kg")
  num get ch4Kg;
  @JsonKey(name: "n2o_kg")
  num get n2oKg;

  /// Create a copy of TopVehicle
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TopVehicleCopyWith<TopVehicle> get copyWith =>
      _$TopVehicleCopyWithImpl<TopVehicle>(this as TopVehicle, _$identity);

  /// Serializes this TopVehicle to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TopVehicle &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.totalEmissionKg, totalEmissionKg) ||
                other.totalEmissionKg == totalEmissionKg) &&
            (identical(other.co2EAvgKg, co2EAvgKg) ||
                other.co2EAvgKg == co2EAvgKg) &&
            (identical(other.photo, photo) || other.photo == photo) &&
            (identical(other.co2Kg, co2Kg) || other.co2Kg == co2Kg) &&
            (identical(other.ch4Kg, ch4Kg) || other.ch4Kg == ch4Kg) &&
            (identical(other.n2oKg, n2oKg) || other.n2oKg == n2oKg));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, name, totalEmissionKg, co2EAvgKg,
      photo, co2Kg, ch4Kg, n2oKg);

  @override
  String toString() {
    return 'TopVehicle(name: $name, totalEmissionKg: $totalEmissionKg, co2EAvgKg: $co2EAvgKg, photo: $photo, co2Kg: $co2Kg, ch4Kg: $ch4Kg, n2oKg: $n2oKg)';
  }
}

/// @nodoc
abstract mixin class $TopVehicleCopyWith<$Res> {
  factory $TopVehicleCopyWith(
          TopVehicle value, $Res Function(TopVehicle) _then) =
      _$TopVehicleCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "name") String name,
      @JsonKey(name: "total_emission_kg") num totalEmissionKg,
      @JsonKey(name: "co2e_avg_kg") num co2EAvgKg,
      @JsonKey(name: "photo") String? photo,
      @JsonKey(name: "co2_kg") num co2Kg,
      @JsonKey(name: "ch4_kg") num ch4Kg,
      @JsonKey(name: "n2o_kg") num n2oKg});
}

/// @nodoc
class _$TopVehicleCopyWithImpl<$Res> implements $TopVehicleCopyWith<$Res> {
  _$TopVehicleCopyWithImpl(this._self, this._then);

  final TopVehicle _self;
  final $Res Function(TopVehicle) _then;

  /// Create a copy of TopVehicle
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? totalEmissionKg = null,
    Object? co2EAvgKg = null,
    Object? photo = freezed,
    Object? co2Kg = null,
    Object? ch4Kg = null,
    Object? n2oKg = null,
  }) {
    return _then(_self.copyWith(
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      totalEmissionKg: null == totalEmissionKg
          ? _self.totalEmissionKg
          : totalEmissionKg // ignore: cast_nullable_to_non_nullable
              as num,
      co2EAvgKg: null == co2EAvgKg
          ? _self.co2EAvgKg
          : co2EAvgKg // ignore: cast_nullable_to_non_nullable
              as num,
      photo: freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as String?,
      co2Kg: null == co2Kg
          ? _self.co2Kg
          : co2Kg // ignore: cast_nullable_to_non_nullable
              as num,
      ch4Kg: null == ch4Kg
          ? _self.ch4Kg
          : ch4Kg // ignore: cast_nullable_to_non_nullable
              as num,
      n2oKg: null == n2oKg
          ? _self.n2oKg
          : n2oKg // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// Adds pattern-matching-related methods to [TopVehicle].
extension TopVehiclePatterns on TopVehicle {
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
    TResult Function(_TopVehicle value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TopVehicle() when $default != null:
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
    TResult Function(_TopVehicle value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TopVehicle():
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
    TResult? Function(_TopVehicle value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TopVehicle() when $default != null:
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
            @JsonKey(name: "name") String name,
            @JsonKey(name: "total_emission_kg") num totalEmissionKg,
            @JsonKey(name: "co2e_avg_kg") num co2EAvgKg,
            @JsonKey(name: "photo") String? photo,
            @JsonKey(name: "co2_kg") num co2Kg,
            @JsonKey(name: "ch4_kg") num ch4Kg,
            @JsonKey(name: "n2o_kg") num n2oKg)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TopVehicle() when $default != null:
        return $default(_that.name, _that.totalEmissionKg, _that.co2EAvgKg,
            _that.photo, _that.co2Kg, _that.ch4Kg, _that.n2oKg);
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
            @JsonKey(name: "name") String name,
            @JsonKey(name: "total_emission_kg") num totalEmissionKg,
            @JsonKey(name: "co2e_avg_kg") num co2EAvgKg,
            @JsonKey(name: "photo") String? photo,
            @JsonKey(name: "co2_kg") num co2Kg,
            @JsonKey(name: "ch4_kg") num ch4Kg,
            @JsonKey(name: "n2o_kg") num n2oKg)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TopVehicle():
        return $default(_that.name, _that.totalEmissionKg, _that.co2EAvgKg,
            _that.photo, _that.co2Kg, _that.ch4Kg, _that.n2oKg);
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
            @JsonKey(name: "name") String name,
            @JsonKey(name: "total_emission_kg") num totalEmissionKg,
            @JsonKey(name: "co2e_avg_kg") num co2EAvgKg,
            @JsonKey(name: "photo") String? photo,
            @JsonKey(name: "co2_kg") num co2Kg,
            @JsonKey(name: "ch4_kg") num ch4Kg,
            @JsonKey(name: "n2o_kg") num n2oKg)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TopVehicle() when $default != null:
        return $default(_that.name, _that.totalEmissionKg, _that.co2EAvgKg,
            _that.photo, _that.co2Kg, _that.ch4Kg, _that.n2oKg);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TopVehicle implements TopVehicle {
  const _TopVehicle(
      {@JsonKey(name: "name") required this.name,
      @JsonKey(name: "total_emission_kg") required this.totalEmissionKg,
      @JsonKey(name: "co2e_avg_kg") required this.co2EAvgKg,
      @JsonKey(name: "photo") this.photo,
      @JsonKey(name: "co2_kg") this.co2Kg = 0,
      @JsonKey(name: "ch4_kg") this.ch4Kg = 0,
      @JsonKey(name: "n2o_kg") this.n2oKg = 0});
  factory _TopVehicle.fromJson(Map<String, dynamic> json) =>
      _$TopVehicleFromJson(json);

  @override
  @JsonKey(name: "name")
  final String name;
  @override
  @JsonKey(name: "total_emission_kg")
  final num totalEmissionKg;
  @override
  @JsonKey(name: "co2e_avg_kg")
  final num co2EAvgKg;
  @override
  @JsonKey(name: "photo")
  final String? photo;
// Default 0 supaya tetap aman dibaca dari backend lama yang belum
// mengirim field ini.
  @override
  @JsonKey(name: "co2_kg")
  final num co2Kg;
  @override
  @JsonKey(name: "ch4_kg")
  final num ch4Kg;
  @override
  @JsonKey(name: "n2o_kg")
  final num n2oKg;

  /// Create a copy of TopVehicle
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TopVehicleCopyWith<_TopVehicle> get copyWith =>
      __$TopVehicleCopyWithImpl<_TopVehicle>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TopVehicleToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TopVehicle &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.totalEmissionKg, totalEmissionKg) ||
                other.totalEmissionKg == totalEmissionKg) &&
            (identical(other.co2EAvgKg, co2EAvgKg) ||
                other.co2EAvgKg == co2EAvgKg) &&
            (identical(other.photo, photo) || other.photo == photo) &&
            (identical(other.co2Kg, co2Kg) || other.co2Kg == co2Kg) &&
            (identical(other.ch4Kg, ch4Kg) || other.ch4Kg == ch4Kg) &&
            (identical(other.n2oKg, n2oKg) || other.n2oKg == n2oKg));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, name, totalEmissionKg, co2EAvgKg,
      photo, co2Kg, ch4Kg, n2oKg);

  @override
  String toString() {
    return 'TopVehicle(name: $name, totalEmissionKg: $totalEmissionKg, co2EAvgKg: $co2EAvgKg, photo: $photo, co2Kg: $co2Kg, ch4Kg: $ch4Kg, n2oKg: $n2oKg)';
  }
}

/// @nodoc
abstract mixin class _$TopVehicleCopyWith<$Res>
    implements $TopVehicleCopyWith<$Res> {
  factory _$TopVehicleCopyWith(
          _TopVehicle value, $Res Function(_TopVehicle) _then) =
      __$TopVehicleCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "name") String name,
      @JsonKey(name: "total_emission_kg") num totalEmissionKg,
      @JsonKey(name: "co2e_avg_kg") num co2EAvgKg,
      @JsonKey(name: "photo") String? photo,
      @JsonKey(name: "co2_kg") num co2Kg,
      @JsonKey(name: "ch4_kg") num ch4Kg,
      @JsonKey(name: "n2o_kg") num n2oKg});
}

/// @nodoc
class __$TopVehicleCopyWithImpl<$Res> implements _$TopVehicleCopyWith<$Res> {
  __$TopVehicleCopyWithImpl(this._self, this._then);

  final _TopVehicle _self;
  final $Res Function(_TopVehicle) _then;

  /// Create a copy of TopVehicle
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? name = null,
    Object? totalEmissionKg = null,
    Object? co2EAvgKg = null,
    Object? photo = freezed,
    Object? co2Kg = null,
    Object? ch4Kg = null,
    Object? n2oKg = null,
  }) {
    return _then(_TopVehicle(
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      totalEmissionKg: null == totalEmissionKg
          ? _self.totalEmissionKg
          : totalEmissionKg // ignore: cast_nullable_to_non_nullable
              as num,
      co2EAvgKg: null == co2EAvgKg
          ? _self.co2EAvgKg
          : co2EAvgKg // ignore: cast_nullable_to_non_nullable
              as num,
      photo: freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as String?,
      co2Kg: null == co2Kg
          ? _self.co2Kg
          : co2Kg // ignore: cast_nullable_to_non_nullable
              as num,
      ch4Kg: null == ch4Kg
          ? _self.ch4Kg
          : ch4Kg // ignore: cast_nullable_to_non_nullable
              as num,
      n2oKg: null == n2oKg
          ? _self.n2oKg
          : n2oKg // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// @nodoc
mixin _$TopUser {
  @JsonKey(name: "name")
  String get name;
  @JsonKey(name: "total_emission_kg")
  num get totalEmissionKg;
  @JsonKey(name: "photo")
  String? get photo;
  @JsonKey(name: "co2_kg")
  num get co2Kg;
  @JsonKey(name: "ch4_kg")
  num get ch4Kg;
  @JsonKey(name: "n2o_kg")
  num get n2oKg;

  /// Create a copy of TopUser
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TopUserCopyWith<TopUser> get copyWith =>
      _$TopUserCopyWithImpl<TopUser>(this as TopUser, _$identity);

  /// Serializes this TopUser to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TopUser &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.totalEmissionKg, totalEmissionKg) ||
                other.totalEmissionKg == totalEmissionKg) &&
            (identical(other.photo, photo) || other.photo == photo) &&
            (identical(other.co2Kg, co2Kg) || other.co2Kg == co2Kg) &&
            (identical(other.ch4Kg, ch4Kg) || other.ch4Kg == ch4Kg) &&
            (identical(other.n2oKg, n2oKg) || other.n2oKg == n2oKg));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, name, totalEmissionKg, photo, co2Kg, ch4Kg, n2oKg);

  @override
  String toString() {
    return 'TopUser(name: $name, totalEmissionKg: $totalEmissionKg, photo: $photo, co2Kg: $co2Kg, ch4Kg: $ch4Kg, n2oKg: $n2oKg)';
  }
}

/// @nodoc
abstract mixin class $TopUserCopyWith<$Res> {
  factory $TopUserCopyWith(TopUser value, $Res Function(TopUser) _then) =
      _$TopUserCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "name") String name,
      @JsonKey(name: "total_emission_kg") num totalEmissionKg,
      @JsonKey(name: "photo") String? photo,
      @JsonKey(name: "co2_kg") num co2Kg,
      @JsonKey(name: "ch4_kg") num ch4Kg,
      @JsonKey(name: "n2o_kg") num n2oKg});
}

/// @nodoc
class _$TopUserCopyWithImpl<$Res> implements $TopUserCopyWith<$Res> {
  _$TopUserCopyWithImpl(this._self, this._then);

  final TopUser _self;
  final $Res Function(TopUser) _then;

  /// Create a copy of TopUser
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? totalEmissionKg = null,
    Object? photo = freezed,
    Object? co2Kg = null,
    Object? ch4Kg = null,
    Object? n2oKg = null,
  }) {
    return _then(_self.copyWith(
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      totalEmissionKg: null == totalEmissionKg
          ? _self.totalEmissionKg
          : totalEmissionKg // ignore: cast_nullable_to_non_nullable
              as num,
      photo: freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as String?,
      co2Kg: null == co2Kg
          ? _self.co2Kg
          : co2Kg // ignore: cast_nullable_to_non_nullable
              as num,
      ch4Kg: null == ch4Kg
          ? _self.ch4Kg
          : ch4Kg // ignore: cast_nullable_to_non_nullable
              as num,
      n2oKg: null == n2oKg
          ? _self.n2oKg
          : n2oKg // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// Adds pattern-matching-related methods to [TopUser].
extension TopUserPatterns on TopUser {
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
    TResult Function(_TopUser value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TopUser() when $default != null:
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
    TResult Function(_TopUser value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TopUser():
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
    TResult? Function(_TopUser value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TopUser() when $default != null:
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
            @JsonKey(name: "name") String name,
            @JsonKey(name: "total_emission_kg") num totalEmissionKg,
            @JsonKey(name: "photo") String? photo,
            @JsonKey(name: "co2_kg") num co2Kg,
            @JsonKey(name: "ch4_kg") num ch4Kg,
            @JsonKey(name: "n2o_kg") num n2oKg)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TopUser() when $default != null:
        return $default(_that.name, _that.totalEmissionKg, _that.photo,
            _that.co2Kg, _that.ch4Kg, _that.n2oKg);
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
            @JsonKey(name: "name") String name,
            @JsonKey(name: "total_emission_kg") num totalEmissionKg,
            @JsonKey(name: "photo") String? photo,
            @JsonKey(name: "co2_kg") num co2Kg,
            @JsonKey(name: "ch4_kg") num ch4Kg,
            @JsonKey(name: "n2o_kg") num n2oKg)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TopUser():
        return $default(_that.name, _that.totalEmissionKg, _that.photo,
            _that.co2Kg, _that.ch4Kg, _that.n2oKg);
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
            @JsonKey(name: "name") String name,
            @JsonKey(name: "total_emission_kg") num totalEmissionKg,
            @JsonKey(name: "photo") String? photo,
            @JsonKey(name: "co2_kg") num co2Kg,
            @JsonKey(name: "ch4_kg") num ch4Kg,
            @JsonKey(name: "n2o_kg") num n2oKg)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TopUser() when $default != null:
        return $default(_that.name, _that.totalEmissionKg, _that.photo,
            _that.co2Kg, _that.ch4Kg, _that.n2oKg);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TopUser implements TopUser {
  const _TopUser(
      {@JsonKey(name: "name") required this.name,
      @JsonKey(name: "total_emission_kg") required this.totalEmissionKg,
      @JsonKey(name: "photo") this.photo,
      @JsonKey(name: "co2_kg") this.co2Kg = 0,
      @JsonKey(name: "ch4_kg") this.ch4Kg = 0,
      @JsonKey(name: "n2o_kg") this.n2oKg = 0});
  factory _TopUser.fromJson(Map<String, dynamic> json) =>
      _$TopUserFromJson(json);

  @override
  @JsonKey(name: "name")
  final String name;
  @override
  @JsonKey(name: "total_emission_kg")
  final num totalEmissionKg;
  @override
  @JsonKey(name: "photo")
  final String? photo;
  @override
  @JsonKey(name: "co2_kg")
  final num co2Kg;
  @override
  @JsonKey(name: "ch4_kg")
  final num ch4Kg;
  @override
  @JsonKey(name: "n2o_kg")
  final num n2oKg;

  /// Create a copy of TopUser
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TopUserCopyWith<_TopUser> get copyWith =>
      __$TopUserCopyWithImpl<_TopUser>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TopUserToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TopUser &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.totalEmissionKg, totalEmissionKg) ||
                other.totalEmissionKg == totalEmissionKg) &&
            (identical(other.photo, photo) || other.photo == photo) &&
            (identical(other.co2Kg, co2Kg) || other.co2Kg == co2Kg) &&
            (identical(other.ch4Kg, ch4Kg) || other.ch4Kg == ch4Kg) &&
            (identical(other.n2oKg, n2oKg) || other.n2oKg == n2oKg));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, name, totalEmissionKg, photo, co2Kg, ch4Kg, n2oKg);

  @override
  String toString() {
    return 'TopUser(name: $name, totalEmissionKg: $totalEmissionKg, photo: $photo, co2Kg: $co2Kg, ch4Kg: $ch4Kg, n2oKg: $n2oKg)';
  }
}

/// @nodoc
abstract mixin class _$TopUserCopyWith<$Res> implements $TopUserCopyWith<$Res> {
  factory _$TopUserCopyWith(_TopUser value, $Res Function(_TopUser) _then) =
      __$TopUserCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "name") String name,
      @JsonKey(name: "total_emission_kg") num totalEmissionKg,
      @JsonKey(name: "photo") String? photo,
      @JsonKey(name: "co2_kg") num co2Kg,
      @JsonKey(name: "ch4_kg") num ch4Kg,
      @JsonKey(name: "n2o_kg") num n2oKg});
}

/// @nodoc
class __$TopUserCopyWithImpl<$Res> implements _$TopUserCopyWith<$Res> {
  __$TopUserCopyWithImpl(this._self, this._then);

  final _TopUser _self;
  final $Res Function(_TopUser) _then;

  /// Create a copy of TopUser
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? name = null,
    Object? totalEmissionKg = null,
    Object? photo = freezed,
    Object? co2Kg = null,
    Object? ch4Kg = null,
    Object? n2oKg = null,
  }) {
    return _then(_TopUser(
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      totalEmissionKg: null == totalEmissionKg
          ? _self.totalEmissionKg
          : totalEmissionKg // ignore: cast_nullable_to_non_nullable
              as num,
      photo: freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as String?,
      co2Kg: null == co2Kg
          ? _self.co2Kg
          : co2Kg // ignore: cast_nullable_to_non_nullable
              as num,
      ch4Kg: null == ch4Kg
          ? _self.ch4Kg
          : ch4Kg // ignore: cast_nullable_to_non_nullable
              as num,
      n2oKg: null == n2oKg
          ? _self.n2oKg
          : n2oKg // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// @nodoc
mixin _$TotalEmissionsKg {
  @JsonKey(name: "total")
  num get total;
  @JsonKey(name: "diesel")
  num get diesel;
  @JsonKey(name: "bensin")
  num get bensin;

  /// Create a copy of TotalEmissionsKg
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TotalEmissionsKgCopyWith<TotalEmissionsKg> get copyWith =>
      _$TotalEmissionsKgCopyWithImpl<TotalEmissionsKg>(
          this as TotalEmissionsKg, _$identity);

  /// Serializes this TotalEmissionsKg to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TotalEmissionsKg &&
            (identical(other.total, total) || other.total == total) &&
            (identical(other.diesel, diesel) || other.diesel == diesel) &&
            (identical(other.bensin, bensin) || other.bensin == bensin));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, total, diesel, bensin);

  @override
  String toString() {
    return 'TotalEmissionsKg(total: $total, diesel: $diesel, bensin: $bensin)';
  }
}

/// @nodoc
abstract mixin class $TotalEmissionsKgCopyWith<$Res> {
  factory $TotalEmissionsKgCopyWith(
          TotalEmissionsKg value, $Res Function(TotalEmissionsKg) _then) =
      _$TotalEmissionsKgCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "total") num total,
      @JsonKey(name: "diesel") num diesel,
      @JsonKey(name: "bensin") num bensin});
}

/// @nodoc
class _$TotalEmissionsKgCopyWithImpl<$Res>
    implements $TotalEmissionsKgCopyWith<$Res> {
  _$TotalEmissionsKgCopyWithImpl(this._self, this._then);

  final TotalEmissionsKg _self;
  final $Res Function(TotalEmissionsKg) _then;

  /// Create a copy of TotalEmissionsKg
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? total = null,
    Object? diesel = null,
    Object? bensin = null,
  }) {
    return _then(_self.copyWith(
      total: null == total
          ? _self.total
          : total // ignore: cast_nullable_to_non_nullable
              as num,
      diesel: null == diesel
          ? _self.diesel
          : diesel // ignore: cast_nullable_to_non_nullable
              as num,
      bensin: null == bensin
          ? _self.bensin
          : bensin // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// Adds pattern-matching-related methods to [TotalEmissionsKg].
extension TotalEmissionsKgPatterns on TotalEmissionsKg {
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
    TResult Function(_TotalEmissionsKg value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TotalEmissionsKg() when $default != null:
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
    TResult Function(_TotalEmissionsKg value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TotalEmissionsKg():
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
    TResult? Function(_TotalEmissionsKg value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TotalEmissionsKg() when $default != null:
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
            @JsonKey(name: "total") num total,
            @JsonKey(name: "diesel") num diesel,
            @JsonKey(name: "bensin") num bensin)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TotalEmissionsKg() when $default != null:
        return $default(_that.total, _that.diesel, _that.bensin);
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
            @JsonKey(name: "total") num total,
            @JsonKey(name: "diesel") num diesel,
            @JsonKey(name: "bensin") num bensin)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TotalEmissionsKg():
        return $default(_that.total, _that.diesel, _that.bensin);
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
            @JsonKey(name: "total") num total,
            @JsonKey(name: "diesel") num diesel,
            @JsonKey(name: "bensin") num bensin)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TotalEmissionsKg() when $default != null:
        return $default(_that.total, _that.diesel, _that.bensin);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TotalEmissionsKg implements TotalEmissionsKg {
  const _TotalEmissionsKg(
      {@JsonKey(name: "total") required this.total,
      @JsonKey(name: "diesel") required this.diesel,
      @JsonKey(name: "bensin") required this.bensin});
  factory _TotalEmissionsKg.fromJson(Map<String, dynamic> json) =>
      _$TotalEmissionsKgFromJson(json);

  @override
  @JsonKey(name: "total")
  final num total;
  @override
  @JsonKey(name: "diesel")
  final num diesel;
  @override
  @JsonKey(name: "bensin")
  final num bensin;

  /// Create a copy of TotalEmissionsKg
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TotalEmissionsKgCopyWith<_TotalEmissionsKg> get copyWith =>
      __$TotalEmissionsKgCopyWithImpl<_TotalEmissionsKg>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TotalEmissionsKgToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TotalEmissionsKg &&
            (identical(other.total, total) || other.total == total) &&
            (identical(other.diesel, diesel) || other.diesel == diesel) &&
            (identical(other.bensin, bensin) || other.bensin == bensin));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, total, diesel, bensin);

  @override
  String toString() {
    return 'TotalEmissionsKg(total: $total, diesel: $diesel, bensin: $bensin)';
  }
}

/// @nodoc
abstract mixin class _$TotalEmissionsKgCopyWith<$Res>
    implements $TotalEmissionsKgCopyWith<$Res> {
  factory _$TotalEmissionsKgCopyWith(
          _TotalEmissionsKg value, $Res Function(_TotalEmissionsKg) _then) =
      __$TotalEmissionsKgCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "total") num total,
      @JsonKey(name: "diesel") num diesel,
      @JsonKey(name: "bensin") num bensin});
}

/// @nodoc
class __$TotalEmissionsKgCopyWithImpl<$Res>
    implements _$TotalEmissionsKgCopyWith<$Res> {
  __$TotalEmissionsKgCopyWithImpl(this._self, this._then);

  final _TotalEmissionsKg _self;
  final $Res Function(_TotalEmissionsKg) _then;

  /// Create a copy of TotalEmissionsKg
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? total = null,
    Object? diesel = null,
    Object? bensin = null,
  }) {
    return _then(_TotalEmissionsKg(
      total: null == total
          ? _self.total
          : total // ignore: cast_nullable_to_non_nullable
              as num,
      diesel: null == diesel
          ? _self.diesel
          : diesel // ignore: cast_nullable_to_non_nullable
              as num,
      bensin: null == bensin
          ? _self.bensin
          : bensin // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

// dart format on
