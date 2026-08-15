// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vehicle_trip_history_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VehicleTripModel {
  int get id;
  String get date;
  @JsonKey(name: 'date_label')
  String get dateLabel;
  @JsonKey(name: 'start_time')
  String? get startTime;
  @JsonKey(name: 'end_time')
  String? get endTime;
  @JsonKey(name: 'recorded_time')
  String get recordedTime;
  @JsonKey(name: 'distance_km')
  double get distanceKm;
  @JsonKey(name: 'avg_speed')
  double get avgSpeedKmh;
  @JsonKey(name: 'traffic_condition')
  String get trafficCondition;
  double get co2;
  double get ch4;
  double get n2o;
  @JsonKey(name: 'total_emission')
  double get totalEmission;
  @JsonKey(name: 'start_location_name')
  String? get startLocationName;
  @JsonKey(name: 'end_location_name')
  String? get endLocationName;

  /// Create a copy of VehicleTripModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VehicleTripModelCopyWith<VehicleTripModel> get copyWith =>
      _$VehicleTripModelCopyWithImpl<VehicleTripModel>(
          this as VehicleTripModel, _$identity);

  /// Serializes this VehicleTripModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VehicleTripModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.dateLabel, dateLabel) ||
                other.dateLabel == dateLabel) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.endTime, endTime) || other.endTime == endTime) &&
            (identical(other.recordedTime, recordedTime) ||
                other.recordedTime == recordedTime) &&
            (identical(other.distanceKm, distanceKm) ||
                other.distanceKm == distanceKm) &&
            (identical(other.avgSpeedKmh, avgSpeedKmh) ||
                other.avgSpeedKmh == avgSpeedKmh) &&
            (identical(other.trafficCondition, trafficCondition) ||
                other.trafficCondition == trafficCondition) &&
            (identical(other.co2, co2) || other.co2 == co2) &&
            (identical(other.ch4, ch4) || other.ch4 == ch4) &&
            (identical(other.n2o, n2o) || other.n2o == n2o) &&
            (identical(other.totalEmission, totalEmission) ||
                other.totalEmission == totalEmission) &&
            (identical(other.startLocationName, startLocationName) ||
                other.startLocationName == startLocationName) &&
            (identical(other.endLocationName, endLocationName) ||
                other.endLocationName == endLocationName));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      date,
      dateLabel,
      startTime,
      endTime,
      recordedTime,
      distanceKm,
      avgSpeedKmh,
      trafficCondition,
      co2,
      ch4,
      n2o,
      totalEmission,
      startLocationName,
      endLocationName);

  @override
  String toString() {
    return 'VehicleTripModel(id: $id, date: $date, dateLabel: $dateLabel, startTime: $startTime, endTime: $endTime, recordedTime: $recordedTime, distanceKm: $distanceKm, avgSpeedKmh: $avgSpeedKmh, trafficCondition: $trafficCondition, co2: $co2, ch4: $ch4, n2o: $n2o, totalEmission: $totalEmission, startLocationName: $startLocationName, endLocationName: $endLocationName)';
  }
}

/// @nodoc
abstract mixin class $VehicleTripModelCopyWith<$Res> {
  factory $VehicleTripModelCopyWith(
          VehicleTripModel value, $Res Function(VehicleTripModel) _then) =
      _$VehicleTripModelCopyWithImpl;
  @useResult
  $Res call(
      {int id,
      String date,
      @JsonKey(name: 'date_label') String dateLabel,
      @JsonKey(name: 'start_time') String? startTime,
      @JsonKey(name: 'end_time') String? endTime,
      @JsonKey(name: 'recorded_time') String recordedTime,
      @JsonKey(name: 'distance_km') double distanceKm,
      @JsonKey(name: 'avg_speed') double avgSpeedKmh,
      @JsonKey(name: 'traffic_condition') String trafficCondition,
      double co2,
      double ch4,
      double n2o,
      @JsonKey(name: 'total_emission') double totalEmission,
      @JsonKey(name: 'start_location_name') String? startLocationName,
      @JsonKey(name: 'end_location_name') String? endLocationName});
}

/// @nodoc
class _$VehicleTripModelCopyWithImpl<$Res>
    implements $VehicleTripModelCopyWith<$Res> {
  _$VehicleTripModelCopyWithImpl(this._self, this._then);

  final VehicleTripModel _self;
  final $Res Function(VehicleTripModel) _then;

  /// Create a copy of VehicleTripModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? date = null,
    Object? dateLabel = null,
    Object? startTime = freezed,
    Object? endTime = freezed,
    Object? recordedTime = null,
    Object? distanceKm = null,
    Object? avgSpeedKmh = null,
    Object? trafficCondition = null,
    Object? co2 = null,
    Object? ch4 = null,
    Object? n2o = null,
    Object? totalEmission = null,
    Object? startLocationName = freezed,
    Object? endLocationName = freezed,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      date: null == date
          ? _self.date
          : date // ignore: cast_nullable_to_non_nullable
              as String,
      dateLabel: null == dateLabel
          ? _self.dateLabel
          : dateLabel // ignore: cast_nullable_to_non_nullable
              as String,
      startTime: freezed == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String?,
      endTime: freezed == endTime
          ? _self.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as String?,
      recordedTime: null == recordedTime
          ? _self.recordedTime
          : recordedTime // ignore: cast_nullable_to_non_nullable
              as String,
      distanceKm: null == distanceKm
          ? _self.distanceKm
          : distanceKm // ignore: cast_nullable_to_non_nullable
              as double,
      avgSpeedKmh: null == avgSpeedKmh
          ? _self.avgSpeedKmh
          : avgSpeedKmh // ignore: cast_nullable_to_non_nullable
              as double,
      trafficCondition: null == trafficCondition
          ? _self.trafficCondition
          : trafficCondition // ignore: cast_nullable_to_non_nullable
              as String,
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
      totalEmission: null == totalEmission
          ? _self.totalEmission
          : totalEmission // ignore: cast_nullable_to_non_nullable
              as double,
      startLocationName: freezed == startLocationName
          ? _self.startLocationName
          : startLocationName // ignore: cast_nullable_to_non_nullable
              as String?,
      endLocationName: freezed == endLocationName
          ? _self.endLocationName
          : endLocationName // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [VehicleTripModel].
extension VehicleTripModelPatterns on VehicleTripModel {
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
    TResult Function(_VehicleTripModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleTripModel() when $default != null:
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
    TResult Function(_VehicleTripModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleTripModel():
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
    TResult? Function(_VehicleTripModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleTripModel() when $default != null:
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
            String date,
            @JsonKey(name: 'date_label') String dateLabel,
            @JsonKey(name: 'start_time') String? startTime,
            @JsonKey(name: 'end_time') String? endTime,
            @JsonKey(name: 'recorded_time') String recordedTime,
            @JsonKey(name: 'distance_km') double distanceKm,
            @JsonKey(name: 'avg_speed') double avgSpeedKmh,
            @JsonKey(name: 'traffic_condition') String trafficCondition,
            double co2,
            double ch4,
            double n2o,
            @JsonKey(name: 'total_emission') double totalEmission,
            @JsonKey(name: 'start_location_name') String? startLocationName,
            @JsonKey(name: 'end_location_name') String? endLocationName)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleTripModel() when $default != null:
        return $default(
            _that.id,
            _that.date,
            _that.dateLabel,
            _that.startTime,
            _that.endTime,
            _that.recordedTime,
            _that.distanceKm,
            _that.avgSpeedKmh,
            _that.trafficCondition,
            _that.co2,
            _that.ch4,
            _that.n2o,
            _that.totalEmission,
            _that.startLocationName,
            _that.endLocationName);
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
            String date,
            @JsonKey(name: 'date_label') String dateLabel,
            @JsonKey(name: 'start_time') String? startTime,
            @JsonKey(name: 'end_time') String? endTime,
            @JsonKey(name: 'recorded_time') String recordedTime,
            @JsonKey(name: 'distance_km') double distanceKm,
            @JsonKey(name: 'avg_speed') double avgSpeedKmh,
            @JsonKey(name: 'traffic_condition') String trafficCondition,
            double co2,
            double ch4,
            double n2o,
            @JsonKey(name: 'total_emission') double totalEmission,
            @JsonKey(name: 'start_location_name') String? startLocationName,
            @JsonKey(name: 'end_location_name') String? endLocationName)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleTripModel():
        return $default(
            _that.id,
            _that.date,
            _that.dateLabel,
            _that.startTime,
            _that.endTime,
            _that.recordedTime,
            _that.distanceKm,
            _that.avgSpeedKmh,
            _that.trafficCondition,
            _that.co2,
            _that.ch4,
            _that.n2o,
            _that.totalEmission,
            _that.startLocationName,
            _that.endLocationName);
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
            String date,
            @JsonKey(name: 'date_label') String dateLabel,
            @JsonKey(name: 'start_time') String? startTime,
            @JsonKey(name: 'end_time') String? endTime,
            @JsonKey(name: 'recorded_time') String recordedTime,
            @JsonKey(name: 'distance_km') double distanceKm,
            @JsonKey(name: 'avg_speed') double avgSpeedKmh,
            @JsonKey(name: 'traffic_condition') String trafficCondition,
            double co2,
            double ch4,
            double n2o,
            @JsonKey(name: 'total_emission') double totalEmission,
            @JsonKey(name: 'start_location_name') String? startLocationName,
            @JsonKey(name: 'end_location_name') String? endLocationName)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleTripModel() when $default != null:
        return $default(
            _that.id,
            _that.date,
            _that.dateLabel,
            _that.startTime,
            _that.endTime,
            _that.recordedTime,
            _that.distanceKm,
            _that.avgSpeedKmh,
            _that.trafficCondition,
            _that.co2,
            _that.ch4,
            _that.n2o,
            _that.totalEmission,
            _that.startLocationName,
            _that.endLocationName);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _VehicleTripModel extends VehicleTripModel {
  const _VehicleTripModel(
      {required this.id,
      required this.date,
      @JsonKey(name: 'date_label') required this.dateLabel,
      @JsonKey(name: 'start_time') this.startTime,
      @JsonKey(name: 'end_time') this.endTime,
      @JsonKey(name: 'recorded_time') required this.recordedTime,
      @JsonKey(name: 'distance_km') required this.distanceKm,
      @JsonKey(name: 'avg_speed') this.avgSpeedKmh = 0.0,
      @JsonKey(name: 'traffic_condition')
      this.trafficCondition = 'Tidak ada data',
      required this.co2,
      required this.ch4,
      required this.n2o,
      @JsonKey(name: 'total_emission') required this.totalEmission,
      @JsonKey(name: 'start_location_name') this.startLocationName,
      @JsonKey(name: 'end_location_name') this.endLocationName})
      : super._();
  factory _VehicleTripModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleTripModelFromJson(json);

  @override
  final int id;
  @override
  final String date;
  @override
  @JsonKey(name: 'date_label')
  final String dateLabel;
  @override
  @JsonKey(name: 'start_time')
  final String? startTime;
  @override
  @JsonKey(name: 'end_time')
  final String? endTime;
  @override
  @JsonKey(name: 'recorded_time')
  final String recordedTime;
  @override
  @JsonKey(name: 'distance_km')
  final double distanceKm;
  @override
  @JsonKey(name: 'avg_speed')
  final double avgSpeedKmh;
  @override
  @JsonKey(name: 'traffic_condition')
  final String trafficCondition;
  @override
  final double co2;
  @override
  final double ch4;
  @override
  final double n2o;
  @override
  @JsonKey(name: 'total_emission')
  final double totalEmission;
  @override
  @JsonKey(name: 'start_location_name')
  final String? startLocationName;
  @override
  @JsonKey(name: 'end_location_name')
  final String? endLocationName;

  /// Create a copy of VehicleTripModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$VehicleTripModelCopyWith<_VehicleTripModel> get copyWith =>
      __$VehicleTripModelCopyWithImpl<_VehicleTripModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$VehicleTripModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VehicleTripModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.dateLabel, dateLabel) ||
                other.dateLabel == dateLabel) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.endTime, endTime) || other.endTime == endTime) &&
            (identical(other.recordedTime, recordedTime) ||
                other.recordedTime == recordedTime) &&
            (identical(other.distanceKm, distanceKm) ||
                other.distanceKm == distanceKm) &&
            (identical(other.avgSpeedKmh, avgSpeedKmh) ||
                other.avgSpeedKmh == avgSpeedKmh) &&
            (identical(other.trafficCondition, trafficCondition) ||
                other.trafficCondition == trafficCondition) &&
            (identical(other.co2, co2) || other.co2 == co2) &&
            (identical(other.ch4, ch4) || other.ch4 == ch4) &&
            (identical(other.n2o, n2o) || other.n2o == n2o) &&
            (identical(other.totalEmission, totalEmission) ||
                other.totalEmission == totalEmission) &&
            (identical(other.startLocationName, startLocationName) ||
                other.startLocationName == startLocationName) &&
            (identical(other.endLocationName, endLocationName) ||
                other.endLocationName == endLocationName));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      date,
      dateLabel,
      startTime,
      endTime,
      recordedTime,
      distanceKm,
      avgSpeedKmh,
      trafficCondition,
      co2,
      ch4,
      n2o,
      totalEmission,
      startLocationName,
      endLocationName);

  @override
  String toString() {
    return 'VehicleTripModel(id: $id, date: $date, dateLabel: $dateLabel, startTime: $startTime, endTime: $endTime, recordedTime: $recordedTime, distanceKm: $distanceKm, avgSpeedKmh: $avgSpeedKmh, trafficCondition: $trafficCondition, co2: $co2, ch4: $ch4, n2o: $n2o, totalEmission: $totalEmission, startLocationName: $startLocationName, endLocationName: $endLocationName)';
  }
}

/// @nodoc
abstract mixin class _$VehicleTripModelCopyWith<$Res>
    implements $VehicleTripModelCopyWith<$Res> {
  factory _$VehicleTripModelCopyWith(
          _VehicleTripModel value, $Res Function(_VehicleTripModel) _then) =
      __$VehicleTripModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {int id,
      String date,
      @JsonKey(name: 'date_label') String dateLabel,
      @JsonKey(name: 'start_time') String? startTime,
      @JsonKey(name: 'end_time') String? endTime,
      @JsonKey(name: 'recorded_time') String recordedTime,
      @JsonKey(name: 'distance_km') double distanceKm,
      @JsonKey(name: 'avg_speed') double avgSpeedKmh,
      @JsonKey(name: 'traffic_condition') String trafficCondition,
      double co2,
      double ch4,
      double n2o,
      @JsonKey(name: 'total_emission') double totalEmission,
      @JsonKey(name: 'start_location_name') String? startLocationName,
      @JsonKey(name: 'end_location_name') String? endLocationName});
}

/// @nodoc
class __$VehicleTripModelCopyWithImpl<$Res>
    implements _$VehicleTripModelCopyWith<$Res> {
  __$VehicleTripModelCopyWithImpl(this._self, this._then);

  final _VehicleTripModel _self;
  final $Res Function(_VehicleTripModel) _then;

  /// Create a copy of VehicleTripModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? date = null,
    Object? dateLabel = null,
    Object? startTime = freezed,
    Object? endTime = freezed,
    Object? recordedTime = null,
    Object? distanceKm = null,
    Object? avgSpeedKmh = null,
    Object? trafficCondition = null,
    Object? co2 = null,
    Object? ch4 = null,
    Object? n2o = null,
    Object? totalEmission = null,
    Object? startLocationName = freezed,
    Object? endLocationName = freezed,
  }) {
    return _then(_VehicleTripModel(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      date: null == date
          ? _self.date
          : date // ignore: cast_nullable_to_non_nullable
              as String,
      dateLabel: null == dateLabel
          ? _self.dateLabel
          : dateLabel // ignore: cast_nullable_to_non_nullable
              as String,
      startTime: freezed == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String?,
      endTime: freezed == endTime
          ? _self.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as String?,
      recordedTime: null == recordedTime
          ? _self.recordedTime
          : recordedTime // ignore: cast_nullable_to_non_nullable
              as String,
      distanceKm: null == distanceKm
          ? _self.distanceKm
          : distanceKm // ignore: cast_nullable_to_non_nullable
              as double,
      avgSpeedKmh: null == avgSpeedKmh
          ? _self.avgSpeedKmh
          : avgSpeedKmh // ignore: cast_nullable_to_non_nullable
              as double,
      trafficCondition: null == trafficCondition
          ? _self.trafficCondition
          : trafficCondition // ignore: cast_nullable_to_non_nullable
              as String,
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
      totalEmission: null == totalEmission
          ? _self.totalEmission
          : totalEmission // ignore: cast_nullable_to_non_nullable
              as double,
      startLocationName: freezed == startLocationName
          ? _self.startLocationName
          : startLocationName // ignore: cast_nullable_to_non_nullable
              as String?,
      endLocationName: freezed == endLocationName
          ? _self.endLocationName
          : endLocationName // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
mixin _$VehicleTripPaginationModel {
  @JsonKey(name: 'current_page')
  int get currentPage;
  @JsonKey(name: 'per_page')
  int get perPage;
  int get total;
  @JsonKey(name: 'last_page')
  int get lastPage;

  /// Create a copy of VehicleTripPaginationModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VehicleTripPaginationModelCopyWith<VehicleTripPaginationModel>
      get copyWith =>
          _$VehicleTripPaginationModelCopyWithImpl<VehicleTripPaginationModel>(
              this as VehicleTripPaginationModel, _$identity);

  /// Serializes this VehicleTripPaginationModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VehicleTripPaginationModel &&
            (identical(other.currentPage, currentPage) ||
                other.currentPage == currentPage) &&
            (identical(other.perPage, perPage) || other.perPage == perPage) &&
            (identical(other.total, total) || other.total == total) &&
            (identical(other.lastPage, lastPage) ||
                other.lastPage == lastPage));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, currentPage, perPage, total, lastPage);

  @override
  String toString() {
    return 'VehicleTripPaginationModel(currentPage: $currentPage, perPage: $perPage, total: $total, lastPage: $lastPage)';
  }
}

/// @nodoc
abstract mixin class $VehicleTripPaginationModelCopyWith<$Res> {
  factory $VehicleTripPaginationModelCopyWith(VehicleTripPaginationModel value,
          $Res Function(VehicleTripPaginationModel) _then) =
      _$VehicleTripPaginationModelCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'current_page') int currentPage,
      @JsonKey(name: 'per_page') int perPage,
      int total,
      @JsonKey(name: 'last_page') int lastPage});
}

/// @nodoc
class _$VehicleTripPaginationModelCopyWithImpl<$Res>
    implements $VehicleTripPaginationModelCopyWith<$Res> {
  _$VehicleTripPaginationModelCopyWithImpl(this._self, this._then);

  final VehicleTripPaginationModel _self;
  final $Res Function(VehicleTripPaginationModel) _then;

  /// Create a copy of VehicleTripPaginationModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? currentPage = null,
    Object? perPage = null,
    Object? total = null,
    Object? lastPage = null,
  }) {
    return _then(_self.copyWith(
      currentPage: null == currentPage
          ? _self.currentPage
          : currentPage // ignore: cast_nullable_to_non_nullable
              as int,
      perPage: null == perPage
          ? _self.perPage
          : perPage // ignore: cast_nullable_to_non_nullable
              as int,
      total: null == total
          ? _self.total
          : total // ignore: cast_nullable_to_non_nullable
              as int,
      lastPage: null == lastPage
          ? _self.lastPage
          : lastPage // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [VehicleTripPaginationModel].
extension VehicleTripPaginationModelPatterns on VehicleTripPaginationModel {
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
    TResult Function(_VehicleTripPaginationModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleTripPaginationModel() when $default != null:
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
    TResult Function(_VehicleTripPaginationModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleTripPaginationModel():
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
    TResult? Function(_VehicleTripPaginationModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleTripPaginationModel() when $default != null:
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
            @JsonKey(name: 'current_page') int currentPage,
            @JsonKey(name: 'per_page') int perPage,
            int total,
            @JsonKey(name: 'last_page') int lastPage)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleTripPaginationModel() when $default != null:
        return $default(
            _that.currentPage, _that.perPage, _that.total, _that.lastPage);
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
            @JsonKey(name: 'current_page') int currentPage,
            @JsonKey(name: 'per_page') int perPage,
            int total,
            @JsonKey(name: 'last_page') int lastPage)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleTripPaginationModel():
        return $default(
            _that.currentPage, _that.perPage, _that.total, _that.lastPage);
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
            @JsonKey(name: 'current_page') int currentPage,
            @JsonKey(name: 'per_page') int perPage,
            int total,
            @JsonKey(name: 'last_page') int lastPage)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleTripPaginationModel() when $default != null:
        return $default(
            _that.currentPage, _that.perPage, _that.total, _that.lastPage);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _VehicleTripPaginationModel implements VehicleTripPaginationModel {
  const _VehicleTripPaginationModel(
      {@JsonKey(name: 'current_page') required this.currentPage,
      @JsonKey(name: 'per_page') required this.perPage,
      required this.total,
      @JsonKey(name: 'last_page') required this.lastPage});
  factory _VehicleTripPaginationModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleTripPaginationModelFromJson(json);

  @override
  @JsonKey(name: 'current_page')
  final int currentPage;
  @override
  @JsonKey(name: 'per_page')
  final int perPage;
  @override
  final int total;
  @override
  @JsonKey(name: 'last_page')
  final int lastPage;

  /// Create a copy of VehicleTripPaginationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$VehicleTripPaginationModelCopyWith<_VehicleTripPaginationModel>
      get copyWith => __$VehicleTripPaginationModelCopyWithImpl<
          _VehicleTripPaginationModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$VehicleTripPaginationModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VehicleTripPaginationModel &&
            (identical(other.currentPage, currentPage) ||
                other.currentPage == currentPage) &&
            (identical(other.perPage, perPage) || other.perPage == perPage) &&
            (identical(other.total, total) || other.total == total) &&
            (identical(other.lastPage, lastPage) ||
                other.lastPage == lastPage));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, currentPage, perPage, total, lastPage);

  @override
  String toString() {
    return 'VehicleTripPaginationModel(currentPage: $currentPage, perPage: $perPage, total: $total, lastPage: $lastPage)';
  }
}

/// @nodoc
abstract mixin class _$VehicleTripPaginationModelCopyWith<$Res>
    implements $VehicleTripPaginationModelCopyWith<$Res> {
  factory _$VehicleTripPaginationModelCopyWith(
          _VehicleTripPaginationModel value,
          $Res Function(_VehicleTripPaginationModel) _then) =
      __$VehicleTripPaginationModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'current_page') int currentPage,
      @JsonKey(name: 'per_page') int perPage,
      int total,
      @JsonKey(name: 'last_page') int lastPage});
}

/// @nodoc
class __$VehicleTripPaginationModelCopyWithImpl<$Res>
    implements _$VehicleTripPaginationModelCopyWith<$Res> {
  __$VehicleTripPaginationModelCopyWithImpl(this._self, this._then);

  final _VehicleTripPaginationModel _self;
  final $Res Function(_VehicleTripPaginationModel) _then;

  /// Create a copy of VehicleTripPaginationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? currentPage = null,
    Object? perPage = null,
    Object? total = null,
    Object? lastPage = null,
  }) {
    return _then(_VehicleTripPaginationModel(
      currentPage: null == currentPage
          ? _self.currentPage
          : currentPage // ignore: cast_nullable_to_non_nullable
              as int,
      perPage: null == perPage
          ? _self.perPage
          : perPage // ignore: cast_nullable_to_non_nullable
              as int,
      total: null == total
          ? _self.total
          : total // ignore: cast_nullable_to_non_nullable
              as int,
      lastPage: null == lastPage
          ? _self.lastPage
          : lastPage // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
mixin _$VehicleTripHistoryPageModel {
  List<VehicleTripModel> get data;
  VehicleTripPaginationModel get pagination;

  /// Create a copy of VehicleTripHistoryPageModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VehicleTripHistoryPageModelCopyWith<VehicleTripHistoryPageModel>
      get copyWith => _$VehicleTripHistoryPageModelCopyWithImpl<
              VehicleTripHistoryPageModel>(
          this as VehicleTripHistoryPageModel, _$identity);

  /// Serializes this VehicleTripHistoryPageModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VehicleTripHistoryPageModel &&
            const DeepCollectionEquality().equals(other.data, data) &&
            (identical(other.pagination, pagination) ||
                other.pagination == pagination));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, const DeepCollectionEquality().hash(data), pagination);

  @override
  String toString() {
    return 'VehicleTripHistoryPageModel(data: $data, pagination: $pagination)';
  }
}

/// @nodoc
abstract mixin class $VehicleTripHistoryPageModelCopyWith<$Res> {
  factory $VehicleTripHistoryPageModelCopyWith(
          VehicleTripHistoryPageModel value,
          $Res Function(VehicleTripHistoryPageModel) _then) =
      _$VehicleTripHistoryPageModelCopyWithImpl;
  @useResult
  $Res call(
      {List<VehicleTripModel> data, VehicleTripPaginationModel pagination});

  $VehicleTripPaginationModelCopyWith<$Res> get pagination;
}

/// @nodoc
class _$VehicleTripHistoryPageModelCopyWithImpl<$Res>
    implements $VehicleTripHistoryPageModelCopyWith<$Res> {
  _$VehicleTripHistoryPageModelCopyWithImpl(this._self, this._then);

  final VehicleTripHistoryPageModel _self;
  final $Res Function(VehicleTripHistoryPageModel) _then;

  /// Create a copy of VehicleTripHistoryPageModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? data = null,
    Object? pagination = null,
  }) {
    return _then(_self.copyWith(
      data: null == data
          ? _self.data
          : data // ignore: cast_nullable_to_non_nullable
              as List<VehicleTripModel>,
      pagination: null == pagination
          ? _self.pagination
          : pagination // ignore: cast_nullable_to_non_nullable
              as VehicleTripPaginationModel,
    ));
  }

  /// Create a copy of VehicleTripHistoryPageModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VehicleTripPaginationModelCopyWith<$Res> get pagination {
    return $VehicleTripPaginationModelCopyWith<$Res>(_self.pagination, (value) {
      return _then(_self.copyWith(pagination: value));
    });
  }
}

/// Adds pattern-matching-related methods to [VehicleTripHistoryPageModel].
extension VehicleTripHistoryPageModelPatterns on VehicleTripHistoryPageModel {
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
    TResult Function(_VehicleTripHistoryPageModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleTripHistoryPageModel() when $default != null:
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
    TResult Function(_VehicleTripHistoryPageModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleTripHistoryPageModel():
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
    TResult? Function(_VehicleTripHistoryPageModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleTripHistoryPageModel() when $default != null:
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
            List<VehicleTripModel> data, VehicleTripPaginationModel pagination)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleTripHistoryPageModel() when $default != null:
        return $default(_that.data, _that.pagination);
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
            List<VehicleTripModel> data, VehicleTripPaginationModel pagination)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleTripHistoryPageModel():
        return $default(_that.data, _that.pagination);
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
            List<VehicleTripModel> data, VehicleTripPaginationModel pagination)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleTripHistoryPageModel() when $default != null:
        return $default(_that.data, _that.pagination);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _VehicleTripHistoryPageModel extends VehicleTripHistoryPageModel {
  const _VehicleTripHistoryPageModel(
      {required final List<VehicleTripModel> data, required this.pagination})
      : _data = data,
        super._();
  factory _VehicleTripHistoryPageModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleTripHistoryPageModelFromJson(json);

  final List<VehicleTripModel> _data;
  @override
  List<VehicleTripModel> get data {
    if (_data is EqualUnmodifiableListView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_data);
  }

  @override
  final VehicleTripPaginationModel pagination;

  /// Create a copy of VehicleTripHistoryPageModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$VehicleTripHistoryPageModelCopyWith<_VehicleTripHistoryPageModel>
      get copyWith => __$VehicleTripHistoryPageModelCopyWithImpl<
          _VehicleTripHistoryPageModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$VehicleTripHistoryPageModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VehicleTripHistoryPageModel &&
            const DeepCollectionEquality().equals(other._data, _data) &&
            (identical(other.pagination, pagination) ||
                other.pagination == pagination));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, const DeepCollectionEquality().hash(_data), pagination);

  @override
  String toString() {
    return 'VehicleTripHistoryPageModel(data: $data, pagination: $pagination)';
  }
}

/// @nodoc
abstract mixin class _$VehicleTripHistoryPageModelCopyWith<$Res>
    implements $VehicleTripHistoryPageModelCopyWith<$Res> {
  factory _$VehicleTripHistoryPageModelCopyWith(
          _VehicleTripHistoryPageModel value,
          $Res Function(_VehicleTripHistoryPageModel) _then) =
      __$VehicleTripHistoryPageModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {List<VehicleTripModel> data, VehicleTripPaginationModel pagination});

  @override
  $VehicleTripPaginationModelCopyWith<$Res> get pagination;
}

/// @nodoc
class __$VehicleTripHistoryPageModelCopyWithImpl<$Res>
    implements _$VehicleTripHistoryPageModelCopyWith<$Res> {
  __$VehicleTripHistoryPageModelCopyWithImpl(this._self, this._then);

  final _VehicleTripHistoryPageModel _self;
  final $Res Function(_VehicleTripHistoryPageModel) _then;

  /// Create a copy of VehicleTripHistoryPageModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? data = null,
    Object? pagination = null,
  }) {
    return _then(_VehicleTripHistoryPageModel(
      data: null == data
          ? _self._data
          : data // ignore: cast_nullable_to_non_nullable
              as List<VehicleTripModel>,
      pagination: null == pagination
          ? _self.pagination
          : pagination // ignore: cast_nullable_to_non_nullable
              as VehicleTripPaginationModel,
    ));
  }

  /// Create a copy of VehicleTripHistoryPageModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VehicleTripPaginationModelCopyWith<$Res> get pagination {
    return $VehicleTripPaginationModelCopyWith<$Res>(_self.pagination, (value) {
      return _then(_self.copyWith(pagination: value));
    });
  }
}

// dart format on
