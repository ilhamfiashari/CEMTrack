// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip_detail_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TripDetailModel {
  int get id;
  @JsonKey(name: 'start_location_name')
  String? get startLocationName;
  @JsonKey(name: 'end_location_name')
  String? get endLocationName;
  @JsonKey(name: 'start_time')
  String? get startTime;
  @JsonKey(name: 'end_time')
  String? get endTime;
  @JsonKey(name: 'start_lat')
  double? get startLat;
  @JsonKey(name: 'start_lng')
  double? get startLng;
  @JsonKey(name: 'end_lat')
  double? get endLat;
  @JsonKey(name: 'end_lng')
  double? get endLng;
  @JsonKey(name: 'distance_km')
  double get distanceKm;
  @JsonKey(name: 'duration_minutes')
  int get durationMinutes;
  @JsonKey(name: 'avg_speed_kmh')
  double get avgSpeedKmh;
  @JsonKey(name: 'max_speed_kmh')
  double get maxSpeedKmh;
  @JsonKey(name: 'route_points')
  List<RoutePointModel> get routePoints;

  /// Create a copy of TripDetailModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TripDetailModelCopyWith<TripDetailModel> get copyWith =>
      _$TripDetailModelCopyWithImpl<TripDetailModel>(
          this as TripDetailModel, _$identity);

  /// Serializes this TripDetailModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TripDetailModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.startLocationName, startLocationName) ||
                other.startLocationName == startLocationName) &&
            (identical(other.endLocationName, endLocationName) ||
                other.endLocationName == endLocationName) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.endTime, endTime) || other.endTime == endTime) &&
            (identical(other.startLat, startLat) ||
                other.startLat == startLat) &&
            (identical(other.startLng, startLng) ||
                other.startLng == startLng) &&
            (identical(other.endLat, endLat) || other.endLat == endLat) &&
            (identical(other.endLng, endLng) || other.endLng == endLng) &&
            (identical(other.distanceKm, distanceKm) ||
                other.distanceKm == distanceKm) &&
            (identical(other.durationMinutes, durationMinutes) ||
                other.durationMinutes == durationMinutes) &&
            (identical(other.avgSpeedKmh, avgSpeedKmh) ||
                other.avgSpeedKmh == avgSpeedKmh) &&
            (identical(other.maxSpeedKmh, maxSpeedKmh) ||
                other.maxSpeedKmh == maxSpeedKmh) &&
            const DeepCollectionEquality()
                .equals(other.routePoints, routePoints));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      startLocationName,
      endLocationName,
      startTime,
      endTime,
      startLat,
      startLng,
      endLat,
      endLng,
      distanceKm,
      durationMinutes,
      avgSpeedKmh,
      maxSpeedKmh,
      const DeepCollectionEquality().hash(routePoints));

  @override
  String toString() {
    return 'TripDetailModel(id: $id, startLocationName: $startLocationName, endLocationName: $endLocationName, startTime: $startTime, endTime: $endTime, startLat: $startLat, startLng: $startLng, endLat: $endLat, endLng: $endLng, distanceKm: $distanceKm, durationMinutes: $durationMinutes, avgSpeedKmh: $avgSpeedKmh, maxSpeedKmh: $maxSpeedKmh, routePoints: $routePoints)';
  }
}

/// @nodoc
abstract mixin class $TripDetailModelCopyWith<$Res> {
  factory $TripDetailModelCopyWith(
          TripDetailModel value, $Res Function(TripDetailModel) _then) =
      _$TripDetailModelCopyWithImpl;
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'start_location_name') String? startLocationName,
      @JsonKey(name: 'end_location_name') String? endLocationName,
      @JsonKey(name: 'start_time') String? startTime,
      @JsonKey(name: 'end_time') String? endTime,
      @JsonKey(name: 'start_lat') double? startLat,
      @JsonKey(name: 'start_lng') double? startLng,
      @JsonKey(name: 'end_lat') double? endLat,
      @JsonKey(name: 'end_lng') double? endLng,
      @JsonKey(name: 'distance_km') double distanceKm,
      @JsonKey(name: 'duration_minutes') int durationMinutes,
      @JsonKey(name: 'avg_speed_kmh') double avgSpeedKmh,
      @JsonKey(name: 'max_speed_kmh') double maxSpeedKmh,
      @JsonKey(name: 'route_points') List<RoutePointModel> routePoints});
}

/// @nodoc
class _$TripDetailModelCopyWithImpl<$Res>
    implements $TripDetailModelCopyWith<$Res> {
  _$TripDetailModelCopyWithImpl(this._self, this._then);

  final TripDetailModel _self;
  final $Res Function(TripDetailModel) _then;

  /// Create a copy of TripDetailModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? startLocationName = freezed,
    Object? endLocationName = freezed,
    Object? startTime = freezed,
    Object? endTime = freezed,
    Object? startLat = freezed,
    Object? startLng = freezed,
    Object? endLat = freezed,
    Object? endLng = freezed,
    Object? distanceKm = null,
    Object? durationMinutes = null,
    Object? avgSpeedKmh = null,
    Object? maxSpeedKmh = null,
    Object? routePoints = null,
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
      startTime: freezed == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String?,
      endTime: freezed == endTime
          ? _self.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as String?,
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
      distanceKm: null == distanceKm
          ? _self.distanceKm
          : distanceKm // ignore: cast_nullable_to_non_nullable
              as double,
      durationMinutes: null == durationMinutes
          ? _self.durationMinutes
          : durationMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      avgSpeedKmh: null == avgSpeedKmh
          ? _self.avgSpeedKmh
          : avgSpeedKmh // ignore: cast_nullable_to_non_nullable
              as double,
      maxSpeedKmh: null == maxSpeedKmh
          ? _self.maxSpeedKmh
          : maxSpeedKmh // ignore: cast_nullable_to_non_nullable
              as double,
      routePoints: null == routePoints
          ? _self.routePoints
          : routePoints // ignore: cast_nullable_to_non_nullable
              as List<RoutePointModel>,
    ));
  }
}

/// Adds pattern-matching-related methods to [TripDetailModel].
extension TripDetailModelPatterns on TripDetailModel {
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
    TResult Function(_TripDetailModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TripDetailModel() when $default != null:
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
    TResult Function(_TripDetailModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TripDetailModel():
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
    TResult? Function(_TripDetailModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TripDetailModel() when $default != null:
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
            @JsonKey(name: 'start_time') String? startTime,
            @JsonKey(name: 'end_time') String? endTime,
            @JsonKey(name: 'start_lat') double? startLat,
            @JsonKey(name: 'start_lng') double? startLng,
            @JsonKey(name: 'end_lat') double? endLat,
            @JsonKey(name: 'end_lng') double? endLng,
            @JsonKey(name: 'distance_km') double distanceKm,
            @JsonKey(name: 'duration_minutes') int durationMinutes,
            @JsonKey(name: 'avg_speed_kmh') double avgSpeedKmh,
            @JsonKey(name: 'max_speed_kmh') double maxSpeedKmh,
            @JsonKey(name: 'route_points') List<RoutePointModel> routePoints)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TripDetailModel() when $default != null:
        return $default(
            _that.id,
            _that.startLocationName,
            _that.endLocationName,
            _that.startTime,
            _that.endTime,
            _that.startLat,
            _that.startLng,
            _that.endLat,
            _that.endLng,
            _that.distanceKm,
            _that.durationMinutes,
            _that.avgSpeedKmh,
            _that.maxSpeedKmh,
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
            int id,
            @JsonKey(name: 'start_location_name') String? startLocationName,
            @JsonKey(name: 'end_location_name') String? endLocationName,
            @JsonKey(name: 'start_time') String? startTime,
            @JsonKey(name: 'end_time') String? endTime,
            @JsonKey(name: 'start_lat') double? startLat,
            @JsonKey(name: 'start_lng') double? startLng,
            @JsonKey(name: 'end_lat') double? endLat,
            @JsonKey(name: 'end_lng') double? endLng,
            @JsonKey(name: 'distance_km') double distanceKm,
            @JsonKey(name: 'duration_minutes') int durationMinutes,
            @JsonKey(name: 'avg_speed_kmh') double avgSpeedKmh,
            @JsonKey(name: 'max_speed_kmh') double maxSpeedKmh,
            @JsonKey(name: 'route_points') List<RoutePointModel> routePoints)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TripDetailModel():
        return $default(
            _that.id,
            _that.startLocationName,
            _that.endLocationName,
            _that.startTime,
            _that.endTime,
            _that.startLat,
            _that.startLng,
            _that.endLat,
            _that.endLng,
            _that.distanceKm,
            _that.durationMinutes,
            _that.avgSpeedKmh,
            _that.maxSpeedKmh,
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
            int id,
            @JsonKey(name: 'start_location_name') String? startLocationName,
            @JsonKey(name: 'end_location_name') String? endLocationName,
            @JsonKey(name: 'start_time') String? startTime,
            @JsonKey(name: 'end_time') String? endTime,
            @JsonKey(name: 'start_lat') double? startLat,
            @JsonKey(name: 'start_lng') double? startLng,
            @JsonKey(name: 'end_lat') double? endLat,
            @JsonKey(name: 'end_lng') double? endLng,
            @JsonKey(name: 'distance_km') double distanceKm,
            @JsonKey(name: 'duration_minutes') int durationMinutes,
            @JsonKey(name: 'avg_speed_kmh') double avgSpeedKmh,
            @JsonKey(name: 'max_speed_kmh') double maxSpeedKmh,
            @JsonKey(name: 'route_points') List<RoutePointModel> routePoints)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TripDetailModel() when $default != null:
        return $default(
            _that.id,
            _that.startLocationName,
            _that.endLocationName,
            _that.startTime,
            _that.endTime,
            _that.startLat,
            _that.startLng,
            _that.endLat,
            _that.endLng,
            _that.distanceKm,
            _that.durationMinutes,
            _that.avgSpeedKmh,
            _that.maxSpeedKmh,
            _that.routePoints);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TripDetailModel extends TripDetailModel {
  const _TripDetailModel(
      {required this.id,
      @JsonKey(name: 'start_location_name') this.startLocationName,
      @JsonKey(name: 'end_location_name') this.endLocationName,
      @JsonKey(name: 'start_time') this.startTime,
      @JsonKey(name: 'end_time') this.endTime,
      @JsonKey(name: 'start_lat') this.startLat,
      @JsonKey(name: 'start_lng') this.startLng,
      @JsonKey(name: 'end_lat') this.endLat,
      @JsonKey(name: 'end_lng') this.endLng,
      @JsonKey(name: 'distance_km') required this.distanceKm,
      @JsonKey(name: 'duration_minutes') required this.durationMinutes,
      @JsonKey(name: 'avg_speed_kmh') required this.avgSpeedKmh,
      @JsonKey(name: 'max_speed_kmh') required this.maxSpeedKmh,
      @JsonKey(name: 'route_points')
      final List<RoutePointModel> routePoints = const <RoutePointModel>[]})
      : _routePoints = routePoints,
        super._();
  factory _TripDetailModel.fromJson(Map<String, dynamic> json) =>
      _$TripDetailModelFromJson(json);

  @override
  final int id;
  @override
  @JsonKey(name: 'start_location_name')
  final String? startLocationName;
  @override
  @JsonKey(name: 'end_location_name')
  final String? endLocationName;
  @override
  @JsonKey(name: 'start_time')
  final String? startTime;
  @override
  @JsonKey(name: 'end_time')
  final String? endTime;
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
  @JsonKey(name: 'distance_km')
  final double distanceKm;
  @override
  @JsonKey(name: 'duration_minutes')
  final int durationMinutes;
  @override
  @JsonKey(name: 'avg_speed_kmh')
  final double avgSpeedKmh;
  @override
  @JsonKey(name: 'max_speed_kmh')
  final double maxSpeedKmh;
  final List<RoutePointModel> _routePoints;
  @override
  @JsonKey(name: 'route_points')
  List<RoutePointModel> get routePoints {
    if (_routePoints is EqualUnmodifiableListView) return _routePoints;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_routePoints);
  }

  /// Create a copy of TripDetailModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TripDetailModelCopyWith<_TripDetailModel> get copyWith =>
      __$TripDetailModelCopyWithImpl<_TripDetailModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TripDetailModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TripDetailModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.startLocationName, startLocationName) ||
                other.startLocationName == startLocationName) &&
            (identical(other.endLocationName, endLocationName) ||
                other.endLocationName == endLocationName) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.endTime, endTime) || other.endTime == endTime) &&
            (identical(other.startLat, startLat) ||
                other.startLat == startLat) &&
            (identical(other.startLng, startLng) ||
                other.startLng == startLng) &&
            (identical(other.endLat, endLat) || other.endLat == endLat) &&
            (identical(other.endLng, endLng) || other.endLng == endLng) &&
            (identical(other.distanceKm, distanceKm) ||
                other.distanceKm == distanceKm) &&
            (identical(other.durationMinutes, durationMinutes) ||
                other.durationMinutes == durationMinutes) &&
            (identical(other.avgSpeedKmh, avgSpeedKmh) ||
                other.avgSpeedKmh == avgSpeedKmh) &&
            (identical(other.maxSpeedKmh, maxSpeedKmh) ||
                other.maxSpeedKmh == maxSpeedKmh) &&
            const DeepCollectionEquality()
                .equals(other._routePoints, _routePoints));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      startLocationName,
      endLocationName,
      startTime,
      endTime,
      startLat,
      startLng,
      endLat,
      endLng,
      distanceKm,
      durationMinutes,
      avgSpeedKmh,
      maxSpeedKmh,
      const DeepCollectionEquality().hash(_routePoints));

  @override
  String toString() {
    return 'TripDetailModel(id: $id, startLocationName: $startLocationName, endLocationName: $endLocationName, startTime: $startTime, endTime: $endTime, startLat: $startLat, startLng: $startLng, endLat: $endLat, endLng: $endLng, distanceKm: $distanceKm, durationMinutes: $durationMinutes, avgSpeedKmh: $avgSpeedKmh, maxSpeedKmh: $maxSpeedKmh, routePoints: $routePoints)';
  }
}

/// @nodoc
abstract mixin class _$TripDetailModelCopyWith<$Res>
    implements $TripDetailModelCopyWith<$Res> {
  factory _$TripDetailModelCopyWith(
          _TripDetailModel value, $Res Function(_TripDetailModel) _then) =
      __$TripDetailModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'start_location_name') String? startLocationName,
      @JsonKey(name: 'end_location_name') String? endLocationName,
      @JsonKey(name: 'start_time') String? startTime,
      @JsonKey(name: 'end_time') String? endTime,
      @JsonKey(name: 'start_lat') double? startLat,
      @JsonKey(name: 'start_lng') double? startLng,
      @JsonKey(name: 'end_lat') double? endLat,
      @JsonKey(name: 'end_lng') double? endLng,
      @JsonKey(name: 'distance_km') double distanceKm,
      @JsonKey(name: 'duration_minutes') int durationMinutes,
      @JsonKey(name: 'avg_speed_kmh') double avgSpeedKmh,
      @JsonKey(name: 'max_speed_kmh') double maxSpeedKmh,
      @JsonKey(name: 'route_points') List<RoutePointModel> routePoints});
}

/// @nodoc
class __$TripDetailModelCopyWithImpl<$Res>
    implements _$TripDetailModelCopyWith<$Res> {
  __$TripDetailModelCopyWithImpl(this._self, this._then);

  final _TripDetailModel _self;
  final $Res Function(_TripDetailModel) _then;

  /// Create a copy of TripDetailModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? startLocationName = freezed,
    Object? endLocationName = freezed,
    Object? startTime = freezed,
    Object? endTime = freezed,
    Object? startLat = freezed,
    Object? startLng = freezed,
    Object? endLat = freezed,
    Object? endLng = freezed,
    Object? distanceKm = null,
    Object? durationMinutes = null,
    Object? avgSpeedKmh = null,
    Object? maxSpeedKmh = null,
    Object? routePoints = null,
  }) {
    return _then(_TripDetailModel(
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
      startTime: freezed == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String?,
      endTime: freezed == endTime
          ? _self.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as String?,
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
      distanceKm: null == distanceKm
          ? _self.distanceKm
          : distanceKm // ignore: cast_nullable_to_non_nullable
              as double,
      durationMinutes: null == durationMinutes
          ? _self.durationMinutes
          : durationMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      avgSpeedKmh: null == avgSpeedKmh
          ? _self.avgSpeedKmh
          : avgSpeedKmh // ignore: cast_nullable_to_non_nullable
              as double,
      maxSpeedKmh: null == maxSpeedKmh
          ? _self.maxSpeedKmh
          : maxSpeedKmh // ignore: cast_nullable_to_non_nullable
              as double,
      routePoints: null == routePoints
          ? _self._routePoints
          : routePoints // ignore: cast_nullable_to_non_nullable
              as List<RoutePointModel>,
    ));
  }
}

/// @nodoc
mixin _$RoutePointModel {
  double get lat;
  double get lng;

  /// Create a copy of RoutePointModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RoutePointModelCopyWith<RoutePointModel> get copyWith =>
      _$RoutePointModelCopyWithImpl<RoutePointModel>(
          this as RoutePointModel, _$identity);

  /// Serializes this RoutePointModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RoutePointModel &&
            (identical(other.lat, lat) || other.lat == lat) &&
            (identical(other.lng, lng) || other.lng == lng));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, lat, lng);

  @override
  String toString() {
    return 'RoutePointModel(lat: $lat, lng: $lng)';
  }
}

/// @nodoc
abstract mixin class $RoutePointModelCopyWith<$Res> {
  factory $RoutePointModelCopyWith(
          RoutePointModel value, $Res Function(RoutePointModel) _then) =
      _$RoutePointModelCopyWithImpl;
  @useResult
  $Res call({double lat, double lng});
}

/// @nodoc
class _$RoutePointModelCopyWithImpl<$Res>
    implements $RoutePointModelCopyWith<$Res> {
  _$RoutePointModelCopyWithImpl(this._self, this._then);

  final RoutePointModel _self;
  final $Res Function(RoutePointModel) _then;

  /// Create a copy of RoutePointModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? lat = null,
    Object? lng = null,
  }) {
    return _then(_self.copyWith(
      lat: null == lat
          ? _self.lat
          : lat // ignore: cast_nullable_to_non_nullable
              as double,
      lng: null == lng
          ? _self.lng
          : lng // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// Adds pattern-matching-related methods to [RoutePointModel].
extension RoutePointModelPatterns on RoutePointModel {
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
    TResult Function(_RoutePointModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RoutePointModel() when $default != null:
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
    TResult Function(_RoutePointModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RoutePointModel():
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
    TResult? Function(_RoutePointModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RoutePointModel() when $default != null:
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
    TResult Function(double lat, double lng)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RoutePointModel() when $default != null:
        return $default(_that.lat, _that.lng);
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
    TResult Function(double lat, double lng) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RoutePointModel():
        return $default(_that.lat, _that.lng);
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
    TResult? Function(double lat, double lng)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RoutePointModel() when $default != null:
        return $default(_that.lat, _that.lng);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _RoutePointModel extends RoutePointModel {
  const _RoutePointModel({required this.lat, required this.lng}) : super._();
  factory _RoutePointModel.fromJson(Map<String, dynamic> json) =>
      _$RoutePointModelFromJson(json);

  @override
  final double lat;
  @override
  final double lng;

  /// Create a copy of RoutePointModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RoutePointModelCopyWith<_RoutePointModel> get copyWith =>
      __$RoutePointModelCopyWithImpl<_RoutePointModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$RoutePointModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _RoutePointModel &&
            (identical(other.lat, lat) || other.lat == lat) &&
            (identical(other.lng, lng) || other.lng == lng));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, lat, lng);

  @override
  String toString() {
    return 'RoutePointModel(lat: $lat, lng: $lng)';
  }
}

/// @nodoc
abstract mixin class _$RoutePointModelCopyWith<$Res>
    implements $RoutePointModelCopyWith<$Res> {
  factory _$RoutePointModelCopyWith(
          _RoutePointModel value, $Res Function(_RoutePointModel) _then) =
      __$RoutePointModelCopyWithImpl;
  @override
  @useResult
  $Res call({double lat, double lng});
}

/// @nodoc
class __$RoutePointModelCopyWithImpl<$Res>
    implements _$RoutePointModelCopyWith<$Res> {
  __$RoutePointModelCopyWithImpl(this._self, this._then);

  final _RoutePointModel _self;
  final $Res Function(_RoutePointModel) _then;

  /// Create a copy of RoutePointModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? lat = null,
    Object? lng = null,
  }) {
    return _then(_RoutePointModel(
      lat: null == lat
          ? _self.lat
          : lat // ignore: cast_nullable_to_non_nullable
              as double,
      lng: null == lng
          ? _self.lng
          : lng // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

// dart format on
