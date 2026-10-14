// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_tracking_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HomeTrackingEntity {
  double? get distance;
  String? get duration;
  DateTime? get startTime;
  DateTime? get endTime;
  double? get co2;
  double? get n2o;
  double? get nmvoc;
  double? get eTotal;
  double? get speed;
  int? get vehicleId;
  String? get trafficCondition;
  double? get startLat;
  double? get startLng;
  double? get endLat;
  double? get endLng;
  String? get startLocationName;
  String? get endLocationName;
  double?
      get maxSpeed; // Jejak GPS penuh sepanjang trip (dari _routePoints), dipakai layar
// detail rute - cuma diisi saat isStop:true (bukan tiap update
// per-detik selama tracking berjalan, supaya payload live update tetap
// ringan).
  List<Map<String, double>>? get routePoints;

  /// Create a copy of HomeTrackingEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $HomeTrackingEntityCopyWith<HomeTrackingEntity> get copyWith =>
      _$HomeTrackingEntityCopyWithImpl<HomeTrackingEntity>(
          this as HomeTrackingEntity, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is HomeTrackingEntity &&
            (identical(other.distance, distance) ||
                other.distance == distance) &&
            (identical(other.duration, duration) ||
                other.duration == duration) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.endTime, endTime) || other.endTime == endTime) &&
            (identical(other.co2, co2) || other.co2 == co2) &&
            (identical(other.n2o, n2o) || other.n2o == n2o) &&
            (identical(other.nmvoc, nmvoc) || other.nmvoc == nmvoc) &&
            (identical(other.eTotal, eTotal) || other.eTotal == eTotal) &&
            (identical(other.speed, speed) || other.speed == speed) &&
            (identical(other.vehicleId, vehicleId) ||
                other.vehicleId == vehicleId) &&
            (identical(other.trafficCondition, trafficCondition) ||
                other.trafficCondition == trafficCondition) &&
            (identical(other.startLat, startLat) ||
                other.startLat == startLat) &&
            (identical(other.startLng, startLng) ||
                other.startLng == startLng) &&
            (identical(other.endLat, endLat) || other.endLat == endLat) &&
            (identical(other.endLng, endLng) || other.endLng == endLng) &&
            (identical(other.startLocationName, startLocationName) ||
                other.startLocationName == startLocationName) &&
            (identical(other.endLocationName, endLocationName) ||
                other.endLocationName == endLocationName) &&
            (identical(other.maxSpeed, maxSpeed) ||
                other.maxSpeed == maxSpeed) &&
            const DeepCollectionEquality()
                .equals(other.routePoints, routePoints));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        distance,
        duration,
        startTime,
        endTime,
        co2,
        n2o,
        nmvoc,
        eTotal,
        speed,
        vehicleId,
        trafficCondition,
        startLat,
        startLng,
        endLat,
        endLng,
        startLocationName,
        endLocationName,
        maxSpeed,
        const DeepCollectionEquality().hash(routePoints)
      ]);

  @override
  String toString() {
    return 'HomeTrackingEntity(distance: $distance, duration: $duration, startTime: $startTime, endTime: $endTime, co2: $co2, n2o: $n2o, nmvoc: $nmvoc, eTotal: $eTotal, speed: $speed, vehicleId: $vehicleId, trafficCondition: $trafficCondition, startLat: $startLat, startLng: $startLng, endLat: $endLat, endLng: $endLng, startLocationName: $startLocationName, endLocationName: $endLocationName, maxSpeed: $maxSpeed, routePoints: $routePoints)';
  }
}

/// @nodoc
abstract mixin class $HomeTrackingEntityCopyWith<$Res> {
  factory $HomeTrackingEntityCopyWith(
          HomeTrackingEntity value, $Res Function(HomeTrackingEntity) _then) =
      _$HomeTrackingEntityCopyWithImpl;
  @useResult
  $Res call(
      {double? distance,
      String? duration,
      DateTime? startTime,
      DateTime? endTime,
      double? co2,
      double? n2o,
      double? nmvoc,
      double? eTotal,
      double? speed,
      int? vehicleId,
      String? trafficCondition,
      double? startLat,
      double? startLng,
      double? endLat,
      double? endLng,
      String? startLocationName,
      String? endLocationName,
      double? maxSpeed,
      List<Map<String, double>>? routePoints});
}

/// @nodoc
class _$HomeTrackingEntityCopyWithImpl<$Res>
    implements $HomeTrackingEntityCopyWith<$Res> {
  _$HomeTrackingEntityCopyWithImpl(this._self, this._then);

  final HomeTrackingEntity _self;
  final $Res Function(HomeTrackingEntity) _then;

  /// Create a copy of HomeTrackingEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? distance = freezed,
    Object? duration = freezed,
    Object? startTime = freezed,
    Object? endTime = freezed,
    Object? co2 = freezed,
    Object? n2o = freezed,
    Object? nmvoc = freezed,
    Object? eTotal = freezed,
    Object? speed = freezed,
    Object? vehicleId = freezed,
    Object? trafficCondition = freezed,
    Object? startLat = freezed,
    Object? startLng = freezed,
    Object? endLat = freezed,
    Object? endLng = freezed,
    Object? startLocationName = freezed,
    Object? endLocationName = freezed,
    Object? maxSpeed = freezed,
    Object? routePoints = freezed,
  }) {
    return _then(_self.copyWith(
      distance: freezed == distance
          ? _self.distance
          : distance // ignore: cast_nullable_to_non_nullable
              as double?,
      duration: freezed == duration
          ? _self.duration
          : duration // ignore: cast_nullable_to_non_nullable
              as String?,
      startTime: freezed == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      endTime: freezed == endTime
          ? _self.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      co2: freezed == co2
          ? _self.co2
          : co2 // ignore: cast_nullable_to_non_nullable
              as double?,
      n2o: freezed == n2o
          ? _self.n2o
          : n2o // ignore: cast_nullable_to_non_nullable
              as double?,
      nmvoc: freezed == nmvoc
          ? _self.nmvoc
          : nmvoc // ignore: cast_nullable_to_non_nullable
              as double?,
      eTotal: freezed == eTotal
          ? _self.eTotal
          : eTotal // ignore: cast_nullable_to_non_nullable
              as double?,
      speed: freezed == speed
          ? _self.speed
          : speed // ignore: cast_nullable_to_non_nullable
              as double?,
      vehicleId: freezed == vehicleId
          ? _self.vehicleId
          : vehicleId // ignore: cast_nullable_to_non_nullable
              as int?,
      trafficCondition: freezed == trafficCondition
          ? _self.trafficCondition
          : trafficCondition // ignore: cast_nullable_to_non_nullable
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
      startLocationName: freezed == startLocationName
          ? _self.startLocationName
          : startLocationName // ignore: cast_nullable_to_non_nullable
              as String?,
      endLocationName: freezed == endLocationName
          ? _self.endLocationName
          : endLocationName // ignore: cast_nullable_to_non_nullable
              as String?,
      maxSpeed: freezed == maxSpeed
          ? _self.maxSpeed
          : maxSpeed // ignore: cast_nullable_to_non_nullable
              as double?,
      routePoints: freezed == routePoints
          ? _self.routePoints
          : routePoints // ignore: cast_nullable_to_non_nullable
              as List<Map<String, double>>?,
    ));
  }
}

/// Adds pattern-matching-related methods to [HomeTrackingEntity].
extension HomeTrackingEntityPatterns on HomeTrackingEntity {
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
    TResult Function(_HomeTrackingEntity value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HomeTrackingEntity() when $default != null:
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
    TResult Function(_HomeTrackingEntity value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HomeTrackingEntity():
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
    TResult? Function(_HomeTrackingEntity value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HomeTrackingEntity() when $default != null:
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
            double? distance,
            String? duration,
            DateTime? startTime,
            DateTime? endTime,
            double? co2,
            double? n2o,
            double? nmvoc,
            double? eTotal,
            double? speed,
            int? vehicleId,
            String? trafficCondition,
            double? startLat,
            double? startLng,
            double? endLat,
            double? endLng,
            String? startLocationName,
            String? endLocationName,
            double? maxSpeed,
            List<Map<String, double>>? routePoints)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HomeTrackingEntity() when $default != null:
        return $default(
            _that.distance,
            _that.duration,
            _that.startTime,
            _that.endTime,
            _that.co2,
            _that.n2o,
            _that.nmvoc,
            _that.eTotal,
            _that.speed,
            _that.vehicleId,
            _that.trafficCondition,
            _that.startLat,
            _that.startLng,
            _that.endLat,
            _that.endLng,
            _that.startLocationName,
            _that.endLocationName,
            _that.maxSpeed,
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
            double? distance,
            String? duration,
            DateTime? startTime,
            DateTime? endTime,
            double? co2,
            double? n2o,
            double? nmvoc,
            double? eTotal,
            double? speed,
            int? vehicleId,
            String? trafficCondition,
            double? startLat,
            double? startLng,
            double? endLat,
            double? endLng,
            String? startLocationName,
            String? endLocationName,
            double? maxSpeed,
            List<Map<String, double>>? routePoints)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HomeTrackingEntity():
        return $default(
            _that.distance,
            _that.duration,
            _that.startTime,
            _that.endTime,
            _that.co2,
            _that.n2o,
            _that.nmvoc,
            _that.eTotal,
            _that.speed,
            _that.vehicleId,
            _that.trafficCondition,
            _that.startLat,
            _that.startLng,
            _that.endLat,
            _that.endLng,
            _that.startLocationName,
            _that.endLocationName,
            _that.maxSpeed,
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
            double? distance,
            String? duration,
            DateTime? startTime,
            DateTime? endTime,
            double? co2,
            double? n2o,
            double? nmvoc,
            double? eTotal,
            double? speed,
            int? vehicleId,
            String? trafficCondition,
            double? startLat,
            double? startLng,
            double? endLat,
            double? endLng,
            String? startLocationName,
            String? endLocationName,
            double? maxSpeed,
            List<Map<String, double>>? routePoints)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HomeTrackingEntity() when $default != null:
        return $default(
            _that.distance,
            _that.duration,
            _that.startTime,
            _that.endTime,
            _that.co2,
            _that.n2o,
            _that.nmvoc,
            _that.eTotal,
            _that.speed,
            _that.vehicleId,
            _that.trafficCondition,
            _that.startLat,
            _that.startLng,
            _that.endLat,
            _that.endLng,
            _that.startLocationName,
            _that.endLocationName,
            _that.maxSpeed,
            _that.routePoints);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _HomeTrackingEntity extends HomeTrackingEntity {
  const _HomeTrackingEntity(
      {this.distance,
      this.duration,
      this.startTime,
      this.endTime,
      this.co2,
      this.n2o,
      this.nmvoc,
      this.eTotal,
      this.speed,
      this.vehicleId,
      this.trafficCondition,
      this.startLat,
      this.startLng,
      this.endLat,
      this.endLng,
      this.startLocationName,
      this.endLocationName,
      this.maxSpeed,
      final List<Map<String, double>>? routePoints})
      : _routePoints = routePoints,
        super._();

  @override
  final double? distance;
  @override
  final String? duration;
  @override
  final DateTime? startTime;
  @override
  final DateTime? endTime;
  @override
  final double? co2;
  @override
  final double? n2o;
  @override
  final double? nmvoc;
  @override
  final double? eTotal;
  @override
  final double? speed;
  @override
  final int? vehicleId;
  @override
  final String? trafficCondition;
  @override
  final double? startLat;
  @override
  final double? startLng;
  @override
  final double? endLat;
  @override
  final double? endLng;
  @override
  final String? startLocationName;
  @override
  final String? endLocationName;
  @override
  final double? maxSpeed;
// Jejak GPS penuh sepanjang trip (dari _routePoints), dipakai layar
// detail rute - cuma diisi saat isStop:true (bukan tiap update
// per-detik selama tracking berjalan, supaya payload live update tetap
// ringan).
  final List<Map<String, double>>? _routePoints;
// Jejak GPS penuh sepanjang trip (dari _routePoints), dipakai layar
// detail rute - cuma diisi saat isStop:true (bukan tiap update
// per-detik selama tracking berjalan, supaya payload live update tetap
// ringan).
  @override
  List<Map<String, double>>? get routePoints {
    final value = _routePoints;
    if (value == null) return null;
    if (_routePoints is EqualUnmodifiableListView) return _routePoints;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  /// Create a copy of HomeTrackingEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$HomeTrackingEntityCopyWith<_HomeTrackingEntity> get copyWith =>
      __$HomeTrackingEntityCopyWithImpl<_HomeTrackingEntity>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _HomeTrackingEntity &&
            (identical(other.distance, distance) ||
                other.distance == distance) &&
            (identical(other.duration, duration) ||
                other.duration == duration) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.endTime, endTime) || other.endTime == endTime) &&
            (identical(other.co2, co2) || other.co2 == co2) &&
            (identical(other.n2o, n2o) || other.n2o == n2o) &&
            (identical(other.nmvoc, nmvoc) || other.nmvoc == nmvoc) &&
            (identical(other.eTotal, eTotal) || other.eTotal == eTotal) &&
            (identical(other.speed, speed) || other.speed == speed) &&
            (identical(other.vehicleId, vehicleId) ||
                other.vehicleId == vehicleId) &&
            (identical(other.trafficCondition, trafficCondition) ||
                other.trafficCondition == trafficCondition) &&
            (identical(other.startLat, startLat) ||
                other.startLat == startLat) &&
            (identical(other.startLng, startLng) ||
                other.startLng == startLng) &&
            (identical(other.endLat, endLat) || other.endLat == endLat) &&
            (identical(other.endLng, endLng) || other.endLng == endLng) &&
            (identical(other.startLocationName, startLocationName) ||
                other.startLocationName == startLocationName) &&
            (identical(other.endLocationName, endLocationName) ||
                other.endLocationName == endLocationName) &&
            (identical(other.maxSpeed, maxSpeed) ||
                other.maxSpeed == maxSpeed) &&
            const DeepCollectionEquality()
                .equals(other._routePoints, _routePoints));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        distance,
        duration,
        startTime,
        endTime,
        co2,
        n2o,
        nmvoc,
        eTotal,
        speed,
        vehicleId,
        trafficCondition,
        startLat,
        startLng,
        endLat,
        endLng,
        startLocationName,
        endLocationName,
        maxSpeed,
        const DeepCollectionEquality().hash(_routePoints)
      ]);

  @override
  String toString() {
    return 'HomeTrackingEntity(distance: $distance, duration: $duration, startTime: $startTime, endTime: $endTime, co2: $co2, n2o: $n2o, nmvoc: $nmvoc, eTotal: $eTotal, speed: $speed, vehicleId: $vehicleId, trafficCondition: $trafficCondition, startLat: $startLat, startLng: $startLng, endLat: $endLat, endLng: $endLng, startLocationName: $startLocationName, endLocationName: $endLocationName, maxSpeed: $maxSpeed, routePoints: $routePoints)';
  }
}

/// @nodoc
abstract mixin class _$HomeTrackingEntityCopyWith<$Res>
    implements $HomeTrackingEntityCopyWith<$Res> {
  factory _$HomeTrackingEntityCopyWith(
          _HomeTrackingEntity value, $Res Function(_HomeTrackingEntity) _then) =
      __$HomeTrackingEntityCopyWithImpl;
  @override
  @useResult
  $Res call(
      {double? distance,
      String? duration,
      DateTime? startTime,
      DateTime? endTime,
      double? co2,
      double? n2o,
      double? nmvoc,
      double? eTotal,
      double? speed,
      int? vehicleId,
      String? trafficCondition,
      double? startLat,
      double? startLng,
      double? endLat,
      double? endLng,
      String? startLocationName,
      String? endLocationName,
      double? maxSpeed,
      List<Map<String, double>>? routePoints});
}

/// @nodoc
class __$HomeTrackingEntityCopyWithImpl<$Res>
    implements _$HomeTrackingEntityCopyWith<$Res> {
  __$HomeTrackingEntityCopyWithImpl(this._self, this._then);

  final _HomeTrackingEntity _self;
  final $Res Function(_HomeTrackingEntity) _then;

  /// Create a copy of HomeTrackingEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? distance = freezed,
    Object? duration = freezed,
    Object? startTime = freezed,
    Object? endTime = freezed,
    Object? co2 = freezed,
    Object? n2o = freezed,
    Object? nmvoc = freezed,
    Object? eTotal = freezed,
    Object? speed = freezed,
    Object? vehicleId = freezed,
    Object? trafficCondition = freezed,
    Object? startLat = freezed,
    Object? startLng = freezed,
    Object? endLat = freezed,
    Object? endLng = freezed,
    Object? startLocationName = freezed,
    Object? endLocationName = freezed,
    Object? maxSpeed = freezed,
    Object? routePoints = freezed,
  }) {
    return _then(_HomeTrackingEntity(
      distance: freezed == distance
          ? _self.distance
          : distance // ignore: cast_nullable_to_non_nullable
              as double?,
      duration: freezed == duration
          ? _self.duration
          : duration // ignore: cast_nullable_to_non_nullable
              as String?,
      startTime: freezed == startTime
          ? _self.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      endTime: freezed == endTime
          ? _self.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      co2: freezed == co2
          ? _self.co2
          : co2 // ignore: cast_nullable_to_non_nullable
              as double?,
      n2o: freezed == n2o
          ? _self.n2o
          : n2o // ignore: cast_nullable_to_non_nullable
              as double?,
      nmvoc: freezed == nmvoc
          ? _self.nmvoc
          : nmvoc // ignore: cast_nullable_to_non_nullable
              as double?,
      eTotal: freezed == eTotal
          ? _self.eTotal
          : eTotal // ignore: cast_nullable_to_non_nullable
              as double?,
      speed: freezed == speed
          ? _self.speed
          : speed // ignore: cast_nullable_to_non_nullable
              as double?,
      vehicleId: freezed == vehicleId
          ? _self.vehicleId
          : vehicleId // ignore: cast_nullable_to_non_nullable
              as int?,
      trafficCondition: freezed == trafficCondition
          ? _self.trafficCondition
          : trafficCondition // ignore: cast_nullable_to_non_nullable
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
      startLocationName: freezed == startLocationName
          ? _self.startLocationName
          : startLocationName // ignore: cast_nullable_to_non_nullable
              as String?,
      endLocationName: freezed == endLocationName
          ? _self.endLocationName
          : endLocationName // ignore: cast_nullable_to_non_nullable
              as String?,
      maxSpeed: freezed == maxSpeed
          ? _self.maxSpeed
          : maxSpeed // ignore: cast_nullable_to_non_nullable
              as double?,
      routePoints: freezed == routePoints
          ? _self._routePoints
          : routePoints // ignore: cast_nullable_to_non_nullable
              as List<Map<String, double>>?,
    ));
  }
}

// dart format on
