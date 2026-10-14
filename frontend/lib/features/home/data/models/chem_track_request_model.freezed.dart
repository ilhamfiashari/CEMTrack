// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chem_track_request_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChemTrackRequestModel {
  @JsonKey(name: 'vehicle_id')
  int get vehicleId;
  double get distance;
  String get duration;
  @JsonKey(name: 'start_time')
  String? get startTime;
  @JsonKey(name: 'end_time')
  String? get endTime;
  @JsonKey(name: 'avg_speed')
  double? get avgSpeed;
  double get co2;
  double get ch4;
  double get n2o;
  @JsonKey(name: 'traffic_condition')
  String get trafficCondition;
  @JsonKey(name: 'start_lat')
  double? get startLat;
  @JsonKey(name: 'start_lng')
  double? get startLng;
  @JsonKey(name: 'end_lat')
  double? get endLat;
  @JsonKey(name: 'end_lng')
  double? get endLng;
  @JsonKey(name: 'max_speed')
  double?
      get maxSpeed; // Nama lokasi hasil geocoder bawaan perangkat. Backend tetap
// me-resolve-nya sendiri dari lat/lng, tapi nama ini dipakai sebagai
// cadangan kalau geocoding di server gagal - tanpa ini, perjalanan bisa
// tersimpan tanpa nama lokasi sama sekali padahal aplikasi sudah tahu.
  @JsonKey(name: 'start_location_name')
  String? get startLocationName;
  @JsonKey(name: 'end_location_name')
  String? get endLocationName;
  @JsonKey(name: 'route_points')
  List<Map<String, double>>? get routePoints;

  /// Create a copy of ChemTrackRequestModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChemTrackRequestModelCopyWith<ChemTrackRequestModel> get copyWith =>
      _$ChemTrackRequestModelCopyWithImpl<ChemTrackRequestModel>(
          this as ChemTrackRequestModel, _$identity);

  /// Serializes this ChemTrackRequestModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ChemTrackRequestModel &&
            (identical(other.vehicleId, vehicleId) ||
                other.vehicleId == vehicleId) &&
            (identical(other.distance, distance) ||
                other.distance == distance) &&
            (identical(other.duration, duration) ||
                other.duration == duration) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.endTime, endTime) || other.endTime == endTime) &&
            (identical(other.avgSpeed, avgSpeed) ||
                other.avgSpeed == avgSpeed) &&
            (identical(other.co2, co2) || other.co2 == co2) &&
            (identical(other.ch4, ch4) || other.ch4 == ch4) &&
            (identical(other.n2o, n2o) || other.n2o == n2o) &&
            (identical(other.trafficCondition, trafficCondition) ||
                other.trafficCondition == trafficCondition) &&
            (identical(other.startLat, startLat) ||
                other.startLat == startLat) &&
            (identical(other.startLng, startLng) ||
                other.startLng == startLng) &&
            (identical(other.endLat, endLat) || other.endLat == endLat) &&
            (identical(other.endLng, endLng) || other.endLng == endLng) &&
            (identical(other.maxSpeed, maxSpeed) ||
                other.maxSpeed == maxSpeed) &&
            (identical(other.startLocationName, startLocationName) ||
                other.startLocationName == startLocationName) &&
            (identical(other.endLocationName, endLocationName) ||
                other.endLocationName == endLocationName) &&
            const DeepCollectionEquality()
                .equals(other.routePoints, routePoints));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      vehicleId,
      distance,
      duration,
      startTime,
      endTime,
      avgSpeed,
      co2,
      ch4,
      n2o,
      trafficCondition,
      startLat,
      startLng,
      endLat,
      endLng,
      maxSpeed,
      startLocationName,
      endLocationName,
      const DeepCollectionEquality().hash(routePoints));

  @override
  String toString() {
    return 'ChemTrackRequestModel(vehicleId: $vehicleId, distance: $distance, duration: $duration, startTime: $startTime, endTime: $endTime, avgSpeed: $avgSpeed, co2: $co2, ch4: $ch4, n2o: $n2o, trafficCondition: $trafficCondition, startLat: $startLat, startLng: $startLng, endLat: $endLat, endLng: $endLng, maxSpeed: $maxSpeed, startLocationName: $startLocationName, endLocationName: $endLocationName, routePoints: $routePoints)';
  }
}

/// @nodoc
abstract mixin class $ChemTrackRequestModelCopyWith<$Res> {
  factory $ChemTrackRequestModelCopyWith(ChemTrackRequestModel value,
          $Res Function(ChemTrackRequestModel) _then) =
      _$ChemTrackRequestModelCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'vehicle_id') int vehicleId,
      double distance,
      String duration,
      @JsonKey(name: 'start_time') String? startTime,
      @JsonKey(name: 'end_time') String? endTime,
      @JsonKey(name: 'avg_speed') double? avgSpeed,
      double co2,
      double ch4,
      double n2o,
      @JsonKey(name: 'traffic_condition') String trafficCondition,
      @JsonKey(name: 'start_lat') double? startLat,
      @JsonKey(name: 'start_lng') double? startLng,
      @JsonKey(name: 'end_lat') double? endLat,
      @JsonKey(name: 'end_lng') double? endLng,
      @JsonKey(name: 'max_speed') double? maxSpeed,
      @JsonKey(name: 'start_location_name') String? startLocationName,
      @JsonKey(name: 'end_location_name') String? endLocationName,
      @JsonKey(name: 'route_points') List<Map<String, double>>? routePoints});
}

/// @nodoc
class _$ChemTrackRequestModelCopyWithImpl<$Res>
    implements $ChemTrackRequestModelCopyWith<$Res> {
  _$ChemTrackRequestModelCopyWithImpl(this._self, this._then);

  final ChemTrackRequestModel _self;
  final $Res Function(ChemTrackRequestModel) _then;

  /// Create a copy of ChemTrackRequestModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? vehicleId = null,
    Object? distance = null,
    Object? duration = null,
    Object? startTime = freezed,
    Object? endTime = freezed,
    Object? avgSpeed = freezed,
    Object? co2 = null,
    Object? ch4 = null,
    Object? n2o = null,
    Object? trafficCondition = null,
    Object? startLat = freezed,
    Object? startLng = freezed,
    Object? endLat = freezed,
    Object? endLng = freezed,
    Object? maxSpeed = freezed,
    Object? startLocationName = freezed,
    Object? endLocationName = freezed,
    Object? routePoints = freezed,
  }) {
    return _then(_self.copyWith(
      vehicleId: null == vehicleId
          ? _self.vehicleId
          : vehicleId // ignore: cast_nullable_to_non_nullable
              as int,
      distance: null == distance
          ? _self.distance
          : distance // ignore: cast_nullable_to_non_nullable
              as double,
      duration: null == duration
          ? _self.duration
          : duration // ignore: cast_nullable_to_non_nullable
              as String,
      startTime: freezed == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String?,
      endTime: freezed == endTime
          ? _self.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as String?,
      avgSpeed: freezed == avgSpeed
          ? _self.avgSpeed
          : avgSpeed // ignore: cast_nullable_to_non_nullable
              as double?,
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
      trafficCondition: null == trafficCondition
          ? _self.trafficCondition
          : trafficCondition // ignore: cast_nullable_to_non_nullable
              as String,
      startLat: freezed == startLat
          ? _self.startLat
          : startLat // ignore: cast_nullable_to_non_nullable
              as double?,
      startLng: freezed == startLng
          ? _self.startLng
          : startLng // ignore: cast_nullable_to_non_nullable
              as double?,
      endLat: freezed == endLat
          ? _self.endLat
          : endLat // ignore: cast_nullable_to_non_nullable
              as double?,
      endLng: freezed == endLng
          ? _self.endLng
          : endLng // ignore: cast_nullable_to_non_nullable
              as double?,
      maxSpeed: freezed == maxSpeed
          ? _self.maxSpeed
          : maxSpeed // ignore: cast_nullable_to_non_nullable
              as double?,
      startLocationName: freezed == startLocationName
          ? _self.startLocationName
          : startLocationName // ignore: cast_nullable_to_non_nullable
              as String?,
      endLocationName: freezed == endLocationName
          ? _self.endLocationName
          : endLocationName // ignore: cast_nullable_to_non_nullable
              as String?,
      routePoints: freezed == routePoints
          ? _self.routePoints
          : routePoints // ignore: cast_nullable_to_non_nullable
              as List<Map<String, double>>?,
    ));
  }
}

/// Adds pattern-matching-related methods to [ChemTrackRequestModel].
extension ChemTrackRequestModelPatterns on ChemTrackRequestModel {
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
    TResult Function(_ChemTrackRequestModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ChemTrackRequestModel() when $default != null:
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
    TResult Function(_ChemTrackRequestModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ChemTrackRequestModel():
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
    TResult? Function(_ChemTrackRequestModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ChemTrackRequestModel() when $default != null:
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
            @JsonKey(name: 'vehicle_id') int vehicleId,
            double distance,
            String duration,
            @JsonKey(name: 'start_time') String? startTime,
            @JsonKey(name: 'end_time') String? endTime,
            @JsonKey(name: 'avg_speed') double? avgSpeed,
            double co2,
            double ch4,
            double n2o,
            @JsonKey(name: 'traffic_condition') String trafficCondition,
            @JsonKey(name: 'start_lat') double? startLat,
            @JsonKey(name: 'start_lng') double? startLng,
            @JsonKey(name: 'end_lat') double? endLat,
            @JsonKey(name: 'end_lng') double? endLng,
            @JsonKey(name: 'max_speed') double? maxSpeed,
            @JsonKey(name: 'start_location_name') String? startLocationName,
            @JsonKey(name: 'end_location_name') String? endLocationName,
            @JsonKey(name: 'route_points')
            List<Map<String, double>>? routePoints)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ChemTrackRequestModel() when $default != null:
        return $default(
            _that.vehicleId,
            _that.distance,
            _that.duration,
            _that.startTime,
            _that.endTime,
            _that.avgSpeed,
            _that.co2,
            _that.ch4,
            _that.n2o,
            _that.trafficCondition,
            _that.startLat,
            _that.startLng,
            _that.endLat,
            _that.endLng,
            _that.maxSpeed,
            _that.startLocationName,
            _that.endLocationName,
            _that.routePoints);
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
            @JsonKey(name: 'vehicle_id') int vehicleId,
            double distance,
            String duration,
            @JsonKey(name: 'start_time') String? startTime,
            @JsonKey(name: 'end_time') String? endTime,
            @JsonKey(name: 'avg_speed') double? avgSpeed,
            double co2,
            double ch4,
            double n2o,
            @JsonKey(name: 'traffic_condition') String trafficCondition,
            @JsonKey(name: 'start_lat') double? startLat,
            @JsonKey(name: 'start_lng') double? startLng,
            @JsonKey(name: 'end_lat') double? endLat,
            @JsonKey(name: 'end_lng') double? endLng,
            @JsonKey(name: 'max_speed') double? maxSpeed,
            @JsonKey(name: 'start_location_name') String? startLocationName,
            @JsonKey(name: 'end_location_name') String? endLocationName,
            @JsonKey(name: 'route_points')
            List<Map<String, double>>? routePoints)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ChemTrackRequestModel():
        return $default(
            _that.vehicleId,
            _that.distance,
            _that.duration,
            _that.startTime,
            _that.endTime,
            _that.avgSpeed,
            _that.co2,
            _that.ch4,
            _that.n2o,
            _that.trafficCondition,
            _that.startLat,
            _that.startLng,
            _that.endLat,
            _that.endLng,
            _that.maxSpeed,
            _that.startLocationName,
            _that.endLocationName,
            _that.routePoints);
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
            @JsonKey(name: 'vehicle_id') int vehicleId,
            double distance,
            String duration,
            @JsonKey(name: 'start_time') String? startTime,
            @JsonKey(name: 'end_time') String? endTime,
            @JsonKey(name: 'avg_speed') double? avgSpeed,
            double co2,
            double ch4,
            double n2o,
            @JsonKey(name: 'traffic_condition') String trafficCondition,
            @JsonKey(name: 'start_lat') double? startLat,
            @JsonKey(name: 'start_lng') double? startLng,
            @JsonKey(name: 'end_lat') double? endLat,
            @JsonKey(name: 'end_lng') double? endLng,
            @JsonKey(name: 'max_speed') double? maxSpeed,
            @JsonKey(name: 'start_location_name') String? startLocationName,
            @JsonKey(name: 'end_location_name') String? endLocationName,
            @JsonKey(name: 'route_points')
            List<Map<String, double>>? routePoints)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ChemTrackRequestModel() when $default != null:
        return $default(
            _that.vehicleId,
            _that.distance,
            _that.duration,
            _that.startTime,
            _that.endTime,
            _that.avgSpeed,
            _that.co2,
            _that.ch4,
            _that.n2o,
            _that.trafficCondition,
            _that.startLat,
            _that.startLng,
            _that.endLat,
            _that.endLng,
            _that.maxSpeed,
            _that.startLocationName,
            _that.endLocationName,
            _that.routePoints);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _ChemTrackRequestModel implements ChemTrackRequestModel {
  const _ChemTrackRequestModel(
      {@JsonKey(name: 'vehicle_id') required this.vehicleId,
      required this.distance,
      required this.duration,
      @JsonKey(name: 'start_time') this.startTime,
      @JsonKey(name: 'end_time') this.endTime,
      @JsonKey(name: 'avg_speed') this.avgSpeed,
      required this.co2,
      required this.ch4,
      required this.n2o,
      @JsonKey(name: 'traffic_condition') required this.trafficCondition,
      @JsonKey(name: 'start_lat') this.startLat,
      @JsonKey(name: 'start_lng') this.startLng,
      @JsonKey(name: 'end_lat') this.endLat,
      @JsonKey(name: 'end_lng') this.endLng,
      @JsonKey(name: 'max_speed') this.maxSpeed,
      @JsonKey(name: 'start_location_name') this.startLocationName,
      @JsonKey(name: 'end_location_name') this.endLocationName,
      @JsonKey(name: 'route_points')
      final List<Map<String, double>>? routePoints})
      : _routePoints = routePoints;
  factory _ChemTrackRequestModel.fromJson(Map<String, dynamic> json) =>
      _$ChemTrackRequestModelFromJson(json);

  @override
  @JsonKey(name: 'vehicle_id')
  final int vehicleId;
  @override
  final double distance;
  @override
  final String duration;
  @override
  @JsonKey(name: 'start_time')
  final String? startTime;
  @override
  @JsonKey(name: 'end_time')
  final String? endTime;
  @override
  @JsonKey(name: 'avg_speed')
  final double? avgSpeed;
  @override
  final double co2;
  @override
  final double ch4;
  @override
  final double n2o;
  @override
  @JsonKey(name: 'traffic_condition')
  final String trafficCondition;
  @override
  @JsonKey(name: 'start_lat')
  final double? startLat;
  @override
  @JsonKey(name: 'start_lng')
  final double? startLng;
  @override
  @JsonKey(name: 'end_lat')
  final double? endLat;
  @override
  @JsonKey(name: 'end_lng')
  final double? endLng;
  @override
  @JsonKey(name: 'max_speed')
  final double? maxSpeed;
// Nama lokasi hasil geocoder bawaan perangkat. Backend tetap
// me-resolve-nya sendiri dari lat/lng, tapi nama ini dipakai sebagai
// cadangan kalau geocoding di server gagal - tanpa ini, perjalanan bisa
// tersimpan tanpa nama lokasi sama sekali padahal aplikasi sudah tahu.
  @override
  @JsonKey(name: 'start_location_name')
  final String? startLocationName;
  @override
  @JsonKey(name: 'end_location_name')
  final String? endLocationName;
  final List<Map<String, double>>? _routePoints;
  @override
  @JsonKey(name: 'route_points')
  List<Map<String, double>>? get routePoints {
    final value = _routePoints;
    if (value == null) return null;
    if (_routePoints is EqualUnmodifiableListView) return _routePoints;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  /// Create a copy of ChemTrackRequestModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ChemTrackRequestModelCopyWith<_ChemTrackRequestModel> get copyWith =>
      __$ChemTrackRequestModelCopyWithImpl<_ChemTrackRequestModel>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$ChemTrackRequestModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ChemTrackRequestModel &&
            (identical(other.vehicleId, vehicleId) ||
                other.vehicleId == vehicleId) &&
            (identical(other.distance, distance) ||
                other.distance == distance) &&
            (identical(other.duration, duration) ||
                other.duration == duration) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.endTime, endTime) || other.endTime == endTime) &&
            (identical(other.avgSpeed, avgSpeed) ||
                other.avgSpeed == avgSpeed) &&
            (identical(other.co2, co2) || other.co2 == co2) &&
            (identical(other.ch4, ch4) || other.ch4 == ch4) &&
            (identical(other.n2o, n2o) || other.n2o == n2o) &&
            (identical(other.trafficCondition, trafficCondition) ||
                other.trafficCondition == trafficCondition) &&
            (identical(other.startLat, startLat) ||
                other.startLat == startLat) &&
            (identical(other.startLng, startLng) ||
                other.startLng == startLng) &&
            (identical(other.endLat, endLat) || other.endLat == endLat) &&
            (identical(other.endLng, endLng) || other.endLng == endLng) &&
            (identical(other.maxSpeed, maxSpeed) ||
                other.maxSpeed == maxSpeed) &&
            (identical(other.startLocationName, startLocationName) ||
                other.startLocationName == startLocationName) &&
            (identical(other.endLocationName, endLocationName) ||
                other.endLocationName == endLocationName) &&
            const DeepCollectionEquality()
                .equals(other._routePoints, _routePoints));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      vehicleId,
      distance,
      duration,
      startTime,
      endTime,
      avgSpeed,
      co2,
      ch4,
      n2o,
      trafficCondition,
      startLat,
      startLng,
      endLat,
      endLng,
      maxSpeed,
      startLocationName,
      endLocationName,
      const DeepCollectionEquality().hash(_routePoints));

  @override
  String toString() {
    return 'ChemTrackRequestModel(vehicleId: $vehicleId, distance: $distance, duration: $duration, startTime: $startTime, endTime: $endTime, avgSpeed: $avgSpeed, co2: $co2, ch4: $ch4, n2o: $n2o, trafficCondition: $trafficCondition, startLat: $startLat, startLng: $startLng, endLat: $endLat, endLng: $endLng, maxSpeed: $maxSpeed, startLocationName: $startLocationName, endLocationName: $endLocationName, routePoints: $routePoints)';
  }
}

/// @nodoc
abstract mixin class _$ChemTrackRequestModelCopyWith<$Res>
    implements $ChemTrackRequestModelCopyWith<$Res> {
  factory _$ChemTrackRequestModelCopyWith(_ChemTrackRequestModel value,
          $Res Function(_ChemTrackRequestModel) _then) =
      __$ChemTrackRequestModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'vehicle_id') int vehicleId,
      double distance,
      String duration,
      @JsonKey(name: 'start_time') String? startTime,
      @JsonKey(name: 'end_time') String? endTime,
      @JsonKey(name: 'avg_speed') double? avgSpeed,
      double co2,
      double ch4,
      double n2o,
      @JsonKey(name: 'traffic_condition') String trafficCondition,
      @JsonKey(name: 'start_lat') double? startLat,
      @JsonKey(name: 'start_lng') double? startLng,
      @JsonKey(name: 'end_lat') double? endLat,
      @JsonKey(name: 'end_lng') double? endLng,
      @JsonKey(name: 'max_speed') double? maxSpeed,
      @JsonKey(name: 'start_location_name') String? startLocationName,
      @JsonKey(name: 'end_location_name') String? endLocationName,
      @JsonKey(name: 'route_points') List<Map<String, double>>? routePoints});
}

/// @nodoc
class __$ChemTrackRequestModelCopyWithImpl<$Res>
    implements _$ChemTrackRequestModelCopyWith<$Res> {
  __$ChemTrackRequestModelCopyWithImpl(this._self, this._then);

  final _ChemTrackRequestModel _self;
  final $Res Function(_ChemTrackRequestModel) _then;

  /// Create a copy of ChemTrackRequestModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? vehicleId = null,
    Object? distance = null,
    Object? duration = null,
    Object? startTime = freezed,
    Object? endTime = freezed,
    Object? avgSpeed = freezed,
    Object? co2 = null,
    Object? ch4 = null,
    Object? n2o = null,
    Object? trafficCondition = null,
    Object? startLat = freezed,
    Object? startLng = freezed,
    Object? endLat = freezed,
    Object? endLng = freezed,
    Object? maxSpeed = freezed,
    Object? startLocationName = freezed,
    Object? endLocationName = freezed,
    Object? routePoints = freezed,
  }) {
    return _then(_ChemTrackRequestModel(
      vehicleId: null == vehicleId
          ? _self.vehicleId
          : vehicleId // ignore: cast_nullable_to_non_nullable
              as int,
      distance: null == distance
          ? _self.distance
          : distance // ignore: cast_nullable_to_non_nullable
              as double,
      duration: null == duration
          ? _self.duration
          : duration // ignore: cast_nullable_to_non_nullable
              as String,
      startTime: freezed == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String?,
      endTime: freezed == endTime
          ? _self.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as String?,
      avgSpeed: freezed == avgSpeed
          ? _self.avgSpeed
          : avgSpeed // ignore: cast_nullable_to_non_nullable
              as double?,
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
      trafficCondition: null == trafficCondition
          ? _self.trafficCondition
          : trafficCondition // ignore: cast_nullable_to_non_nullable
              as String,
      startLat: freezed == startLat
          ? _self.startLat
          : startLat // ignore: cast_nullable_to_non_nullable
              as double?,
      startLng: freezed == startLng
          ? _self.startLng
          : startLng // ignore: cast_nullable_to_non_nullable
              as double?,
      endLat: freezed == endLat
          ? _self.endLat
          : endLat // ignore: cast_nullable_to_non_nullable
              as double?,
      endLng: freezed == endLng
          ? _self.endLng
          : endLng // ignore: cast_nullable_to_non_nullable
              as double?,
      maxSpeed: freezed == maxSpeed
          ? _self.maxSpeed
          : maxSpeed // ignore: cast_nullable_to_non_nullable
              as double?,
      startLocationName: freezed == startLocationName
          ? _self.startLocationName
          : startLocationName // ignore: cast_nullable_to_non_nullable
              as String?,
      endLocationName: freezed == endLocationName
          ? _self.endLocationName
          : endLocationName // ignore: cast_nullable_to_non_nullable
              as String?,
      routePoints: freezed == routePoints
          ? _self._routePoints
          : routePoints // ignore: cast_nullable_to_non_nullable
              as List<Map<String, double>>?,
    ));
  }
}

// dart format on
