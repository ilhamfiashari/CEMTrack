// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vehicle_history_summary_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VehicleHistorySummaryEntity {
  String get message;
  VehicleSummaryDataEntity get vehicle;
  HistorySummaryEntity get summary;
  TrendChartEntity get trendChart;

  /// Create a copy of VehicleHistorySummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VehicleHistorySummaryEntityCopyWith<VehicleHistorySummaryEntity>
      get copyWith => _$VehicleHistorySummaryEntityCopyWithImpl<
              VehicleHistorySummaryEntity>(
          this as VehicleHistorySummaryEntity, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VehicleHistorySummaryEntity &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.vehicle, vehicle) || other.vehicle == vehicle) &&
            (identical(other.summary, summary) || other.summary == summary) &&
            (identical(other.trendChart, trendChart) ||
                other.trendChart == trendChart));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, message, vehicle, summary, trendChart);

  @override
  String toString() {
    return 'VehicleHistorySummaryEntity(message: $message, vehicle: $vehicle, summary: $summary, trendChart: $trendChart)';
  }
}

/// @nodoc
abstract mixin class $VehicleHistorySummaryEntityCopyWith<$Res> {
  factory $VehicleHistorySummaryEntityCopyWith(
          VehicleHistorySummaryEntity value,
          $Res Function(VehicleHistorySummaryEntity) _then) =
      _$VehicleHistorySummaryEntityCopyWithImpl;
  @useResult
  $Res call(
      {String message,
      VehicleSummaryDataEntity vehicle,
      HistorySummaryEntity summary,
      TrendChartEntity trendChart});

  $VehicleSummaryDataEntityCopyWith<$Res> get vehicle;
  $HistorySummaryEntityCopyWith<$Res> get summary;
  $TrendChartEntityCopyWith<$Res> get trendChart;
}

/// @nodoc
class _$VehicleHistorySummaryEntityCopyWithImpl<$Res>
    implements $VehicleHistorySummaryEntityCopyWith<$Res> {
  _$VehicleHistorySummaryEntityCopyWithImpl(this._self, this._then);

  final VehicleHistorySummaryEntity _self;
  final $Res Function(VehicleHistorySummaryEntity) _then;

  /// Create a copy of VehicleHistorySummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
    Object? vehicle = null,
    Object? summary = null,
    Object? trendChart = null,
  }) {
    return _then(_self.copyWith(
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      vehicle: null == vehicle
          ? _self.vehicle
          : vehicle // ignore: cast_nullable_to_non_nullable
              as VehicleSummaryDataEntity,
      summary: null == summary
          ? _self.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as HistorySummaryEntity,
      trendChart: null == trendChart
          ? _self.trendChart
          : trendChart // ignore: cast_nullable_to_non_nullable
              as TrendChartEntity,
    ));
  }

  /// Create a copy of VehicleHistorySummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VehicleSummaryDataEntityCopyWith<$Res> get vehicle {
    return $VehicleSummaryDataEntityCopyWith<$Res>(_self.vehicle, (value) {
      return _then(_self.copyWith(vehicle: value));
    });
  }

  /// Create a copy of VehicleHistorySummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $HistorySummaryEntityCopyWith<$Res> get summary {
    return $HistorySummaryEntityCopyWith<$Res>(_self.summary, (value) {
      return _then(_self.copyWith(summary: value));
    });
  }

  /// Create a copy of VehicleHistorySummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TrendChartEntityCopyWith<$Res> get trendChart {
    return $TrendChartEntityCopyWith<$Res>(_self.trendChart, (value) {
      return _then(_self.copyWith(trendChart: value));
    });
  }
}

/// Adds pattern-matching-related methods to [VehicleHistorySummaryEntity].
extension VehicleHistorySummaryEntityPatterns on VehicleHistorySummaryEntity {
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
    TResult Function(_VehicleHistorySummaryEntity value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleHistorySummaryEntity() when $default != null:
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
    TResult Function(_VehicleHistorySummaryEntity value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleHistorySummaryEntity():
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
    TResult? Function(_VehicleHistorySummaryEntity value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleHistorySummaryEntity() when $default != null:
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
    TResult Function(String message, VehicleSummaryDataEntity vehicle,
            HistorySummaryEntity summary, TrendChartEntity trendChart)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleHistorySummaryEntity() when $default != null:
        return $default(
            _that.message, _that.vehicle, _that.summary, _that.trendChart);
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
    TResult Function(String message, VehicleSummaryDataEntity vehicle,
            HistorySummaryEntity summary, TrendChartEntity trendChart)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleHistorySummaryEntity():
        return $default(
            _that.message, _that.vehicle, _that.summary, _that.trendChart);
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
    TResult? Function(String message, VehicleSummaryDataEntity vehicle,
            HistorySummaryEntity summary, TrendChartEntity trendChart)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleHistorySummaryEntity() when $default != null:
        return $default(
            _that.message, _that.vehicle, _that.summary, _that.trendChart);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _VehicleHistorySummaryEntity implements VehicleHistorySummaryEntity {
  const _VehicleHistorySummaryEntity(
      {required this.message,
      required this.vehicle,
      required this.summary,
      required this.trendChart});

  @override
  final String message;
  @override
  final VehicleSummaryDataEntity vehicle;
  @override
  final HistorySummaryEntity summary;
  @override
  final TrendChartEntity trendChart;

  /// Create a copy of VehicleHistorySummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$VehicleHistorySummaryEntityCopyWith<_VehicleHistorySummaryEntity>
      get copyWith => __$VehicleHistorySummaryEntityCopyWithImpl<
          _VehicleHistorySummaryEntity>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VehicleHistorySummaryEntity &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.vehicle, vehicle) || other.vehicle == vehicle) &&
            (identical(other.summary, summary) || other.summary == summary) &&
            (identical(other.trendChart, trendChart) ||
                other.trendChart == trendChart));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, message, vehicle, summary, trendChart);

  @override
  String toString() {
    return 'VehicleHistorySummaryEntity(message: $message, vehicle: $vehicle, summary: $summary, trendChart: $trendChart)';
  }
}

/// @nodoc
abstract mixin class _$VehicleHistorySummaryEntityCopyWith<$Res>
    implements $VehicleHistorySummaryEntityCopyWith<$Res> {
  factory _$VehicleHistorySummaryEntityCopyWith(
          _VehicleHistorySummaryEntity value,
          $Res Function(_VehicleHistorySummaryEntity) _then) =
      __$VehicleHistorySummaryEntityCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String message,
      VehicleSummaryDataEntity vehicle,
      HistorySummaryEntity summary,
      TrendChartEntity trendChart});

  @override
  $VehicleSummaryDataEntityCopyWith<$Res> get vehicle;
  @override
  $HistorySummaryEntityCopyWith<$Res> get summary;
  @override
  $TrendChartEntityCopyWith<$Res> get trendChart;
}

/// @nodoc
class __$VehicleHistorySummaryEntityCopyWithImpl<$Res>
    implements _$VehicleHistorySummaryEntityCopyWith<$Res> {
  __$VehicleHistorySummaryEntityCopyWithImpl(this._self, this._then);

  final _VehicleHistorySummaryEntity _self;
  final $Res Function(_VehicleHistorySummaryEntity) _then;

  /// Create a copy of VehicleHistorySummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? message = null,
    Object? vehicle = null,
    Object? summary = null,
    Object? trendChart = null,
  }) {
    return _then(_VehicleHistorySummaryEntity(
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      vehicle: null == vehicle
          ? _self.vehicle
          : vehicle // ignore: cast_nullable_to_non_nullable
              as VehicleSummaryDataEntity,
      summary: null == summary
          ? _self.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as HistorySummaryEntity,
      trendChart: null == trendChart
          ? _self.trendChart
          : trendChart // ignore: cast_nullable_to_non_nullable
              as TrendChartEntity,
    ));
  }

  /// Create a copy of VehicleHistorySummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VehicleSummaryDataEntityCopyWith<$Res> get vehicle {
    return $VehicleSummaryDataEntityCopyWith<$Res>(_self.vehicle, (value) {
      return _then(_self.copyWith(vehicle: value));
    });
  }

  /// Create a copy of VehicleHistorySummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $HistorySummaryEntityCopyWith<$Res> get summary {
    return $HistorySummaryEntityCopyWith<$Res>(_self.summary, (value) {
      return _then(_self.copyWith(summary: value));
    });
  }

  /// Create a copy of VehicleHistorySummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TrendChartEntityCopyWith<$Res> get trendChart {
    return $TrendChartEntityCopyWith<$Res>(_self.trendChart, (value) {
      return _then(_self.copyWith(trendChart: value));
    });
  }
}

/// @nodoc
mixin _$VehicleSummaryDataEntity {
  int get id;
  String get name;
  String get plateNumber;
  String get fuelType;
  int get engineCapacity;
  int get year;
  String? get photo;
  String get status;

  /// Create a copy of VehicleSummaryDataEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VehicleSummaryDataEntityCopyWith<VehicleSummaryDataEntity> get copyWith =>
      _$VehicleSummaryDataEntityCopyWithImpl<VehicleSummaryDataEntity>(
          this as VehicleSummaryDataEntity, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VehicleSummaryDataEntity &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.plateNumber, plateNumber) ||
                other.plateNumber == plateNumber) &&
            (identical(other.fuelType, fuelType) ||
                other.fuelType == fuelType) &&
            (identical(other.engineCapacity, engineCapacity) ||
                other.engineCapacity == engineCapacity) &&
            (identical(other.year, year) || other.year == year) &&
            (identical(other.photo, photo) || other.photo == photo) &&
            (identical(other.status, status) || other.status == status));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, name, plateNumber, fuelType,
      engineCapacity, year, photo, status);

  @override
  String toString() {
    return 'VehicleSummaryDataEntity(id: $id, name: $name, plateNumber: $plateNumber, fuelType: $fuelType, engineCapacity: $engineCapacity, year: $year, photo: $photo, status: $status)';
  }
}

/// @nodoc
abstract mixin class $VehicleSummaryDataEntityCopyWith<$Res> {
  factory $VehicleSummaryDataEntityCopyWith(VehicleSummaryDataEntity value,
          $Res Function(VehicleSummaryDataEntity) _then) =
      _$VehicleSummaryDataEntityCopyWithImpl;
  @useResult
  $Res call(
      {int id,
      String name,
      String plateNumber,
      String fuelType,
      int engineCapacity,
      int year,
      String? photo,
      String status});
}

/// @nodoc
class _$VehicleSummaryDataEntityCopyWithImpl<$Res>
    implements $VehicleSummaryDataEntityCopyWith<$Res> {
  _$VehicleSummaryDataEntityCopyWithImpl(this._self, this._then);

  final VehicleSummaryDataEntity _self;
  final $Res Function(VehicleSummaryDataEntity) _then;

  /// Create a copy of VehicleSummaryDataEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? plateNumber = null,
    Object? fuelType = null,
    Object? engineCapacity = null,
    Object? year = null,
    Object? photo = freezed,
    Object? status = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      plateNumber: null == plateNumber
          ? _self.plateNumber
          : plateNumber // ignore: cast_nullable_to_non_nullable
              as String,
      fuelType: null == fuelType
          ? _self.fuelType
          : fuelType // ignore: cast_nullable_to_non_nullable
              as String,
      engineCapacity: null == engineCapacity
          ? _self.engineCapacity
          : engineCapacity // ignore: cast_nullable_to_non_nullable
              as int,
      year: null == year
          ? _self.year
          : year // ignore: cast_nullable_to_non_nullable
              as int,
      photo: freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as String?,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [VehicleSummaryDataEntity].
extension VehicleSummaryDataEntityPatterns on VehicleSummaryDataEntity {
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
    TResult Function(_VehicleSummaryDataEntity value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleSummaryDataEntity() when $default != null:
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
    TResult Function(_VehicleSummaryDataEntity value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleSummaryDataEntity():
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
    TResult? Function(_VehicleSummaryDataEntity value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleSummaryDataEntity() when $default != null:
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
    TResult Function(int id, String name, String plateNumber, String fuelType,
            int engineCapacity, int year, String? photo, String status)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleSummaryDataEntity() when $default != null:
        return $default(_that.id, _that.name, _that.plateNumber, _that.fuelType,
            _that.engineCapacity, _that.year, _that.photo, _that.status);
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
    TResult Function(int id, String name, String plateNumber, String fuelType,
            int engineCapacity, int year, String? photo, String status)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleSummaryDataEntity():
        return $default(_that.id, _that.name, _that.plateNumber, _that.fuelType,
            _that.engineCapacity, _that.year, _that.photo, _that.status);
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
    TResult? Function(int id, String name, String plateNumber, String fuelType,
            int engineCapacity, int year, String? photo, String status)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleSummaryDataEntity() when $default != null:
        return $default(_that.id, _that.name, _that.plateNumber, _that.fuelType,
            _that.engineCapacity, _that.year, _that.photo, _that.status);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _VehicleSummaryDataEntity implements VehicleSummaryDataEntity {
  const _VehicleSummaryDataEntity(
      {required this.id,
      required this.name,
      required this.plateNumber,
      required this.fuelType,
      required this.engineCapacity,
      required this.year,
      this.photo,
      this.status = 'aktif'});

  @override
  final int id;
  @override
  final String name;
  @override
  final String plateNumber;
  @override
  final String fuelType;
  @override
  final int engineCapacity;
  @override
  final int year;
  @override
  final String? photo;
  @override
  @JsonKey()
  final String status;

  /// Create a copy of VehicleSummaryDataEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$VehicleSummaryDataEntityCopyWith<_VehicleSummaryDataEntity> get copyWith =>
      __$VehicleSummaryDataEntityCopyWithImpl<_VehicleSummaryDataEntity>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VehicleSummaryDataEntity &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.plateNumber, plateNumber) ||
                other.plateNumber == plateNumber) &&
            (identical(other.fuelType, fuelType) ||
                other.fuelType == fuelType) &&
            (identical(other.engineCapacity, engineCapacity) ||
                other.engineCapacity == engineCapacity) &&
            (identical(other.year, year) || other.year == year) &&
            (identical(other.photo, photo) || other.photo == photo) &&
            (identical(other.status, status) || other.status == status));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, name, plateNumber, fuelType,
      engineCapacity, year, photo, status);

  @override
  String toString() {
    return 'VehicleSummaryDataEntity(id: $id, name: $name, plateNumber: $plateNumber, fuelType: $fuelType, engineCapacity: $engineCapacity, year: $year, photo: $photo, status: $status)';
  }
}

/// @nodoc
abstract mixin class _$VehicleSummaryDataEntityCopyWith<$Res>
    implements $VehicleSummaryDataEntityCopyWith<$Res> {
  factory _$VehicleSummaryDataEntityCopyWith(_VehicleSummaryDataEntity value,
          $Res Function(_VehicleSummaryDataEntity) _then) =
      __$VehicleSummaryDataEntityCopyWithImpl;
  @override
  @useResult
  $Res call(
      {int id,
      String name,
      String plateNumber,
      String fuelType,
      int engineCapacity,
      int year,
      String? photo,
      String status});
}

/// @nodoc
class __$VehicleSummaryDataEntityCopyWithImpl<$Res>
    implements _$VehicleSummaryDataEntityCopyWith<$Res> {
  __$VehicleSummaryDataEntityCopyWithImpl(this._self, this._then);

  final _VehicleSummaryDataEntity _self;
  final $Res Function(_VehicleSummaryDataEntity) _then;

  /// Create a copy of VehicleSummaryDataEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? plateNumber = null,
    Object? fuelType = null,
    Object? engineCapacity = null,
    Object? year = null,
    Object? photo = freezed,
    Object? status = null,
  }) {
    return _then(_VehicleSummaryDataEntity(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      plateNumber: null == plateNumber
          ? _self.plateNumber
          : plateNumber // ignore: cast_nullable_to_non_nullable
              as String,
      fuelType: null == fuelType
          ? _self.fuelType
          : fuelType // ignore: cast_nullable_to_non_nullable
              as String,
      engineCapacity: null == engineCapacity
          ? _self.engineCapacity
          : engineCapacity // ignore: cast_nullable_to_non_nullable
              as int,
      year: null == year
          ? _self.year
          : year // ignore: cast_nullable_to_non_nullable
              as int,
      photo: freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as String?,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
mixin _$HistorySummaryEntity {
  double get totalDistanceKm;
  int get totalDurationMinutes;
  String get dominantTraffic;
  EmissionSummaryEntity get emissions;

  /// Create a copy of HistorySummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $HistorySummaryEntityCopyWith<HistorySummaryEntity> get copyWith =>
      _$HistorySummaryEntityCopyWithImpl<HistorySummaryEntity>(
          this as HistorySummaryEntity, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is HistorySummaryEntity &&
            (identical(other.totalDistanceKm, totalDistanceKm) ||
                other.totalDistanceKm == totalDistanceKm) &&
            (identical(other.totalDurationMinutes, totalDurationMinutes) ||
                other.totalDurationMinutes == totalDurationMinutes) &&
            (identical(other.dominantTraffic, dominantTraffic) ||
                other.dominantTraffic == dominantTraffic) &&
            (identical(other.emissions, emissions) ||
                other.emissions == emissions));
  }

  @override
  int get hashCode => Object.hash(runtimeType, totalDistanceKm,
      totalDurationMinutes, dominantTraffic, emissions);

  @override
  String toString() {
    return 'HistorySummaryEntity(totalDistanceKm: $totalDistanceKm, totalDurationMinutes: $totalDurationMinutes, dominantTraffic: $dominantTraffic, emissions: $emissions)';
  }
}

/// @nodoc
abstract mixin class $HistorySummaryEntityCopyWith<$Res> {
  factory $HistorySummaryEntityCopyWith(HistorySummaryEntity value,
          $Res Function(HistorySummaryEntity) _then) =
      _$HistorySummaryEntityCopyWithImpl;
  @useResult
  $Res call(
      {double totalDistanceKm,
      int totalDurationMinutes,
      String dominantTraffic,
      EmissionSummaryEntity emissions});

  $EmissionSummaryEntityCopyWith<$Res> get emissions;
}

/// @nodoc
class _$HistorySummaryEntityCopyWithImpl<$Res>
    implements $HistorySummaryEntityCopyWith<$Res> {
  _$HistorySummaryEntityCopyWithImpl(this._self, this._then);

  final HistorySummaryEntity _self;
  final $Res Function(HistorySummaryEntity) _then;

  /// Create a copy of HistorySummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalDistanceKm = null,
    Object? totalDurationMinutes = null,
    Object? dominantTraffic = null,
    Object? emissions = null,
  }) {
    return _then(_self.copyWith(
      totalDistanceKm: null == totalDistanceKm
          ? _self.totalDistanceKm
          : totalDistanceKm // ignore: cast_nullable_to_non_nullable
              as double,
      totalDurationMinutes: null == totalDurationMinutes
          ? _self.totalDurationMinutes
          : totalDurationMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      dominantTraffic: null == dominantTraffic
          ? _self.dominantTraffic
          : dominantTraffic // ignore: cast_nullable_to_non_nullable
              as String,
      emissions: null == emissions
          ? _self.emissions
          : emissions // ignore: cast_nullable_to_non_nullable
              as EmissionSummaryEntity,
    ));
  }

  /// Create a copy of HistorySummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $EmissionSummaryEntityCopyWith<$Res> get emissions {
    return $EmissionSummaryEntityCopyWith<$Res>(_self.emissions, (value) {
      return _then(_self.copyWith(emissions: value));
    });
  }
}

/// Adds pattern-matching-related methods to [HistorySummaryEntity].
extension HistorySummaryEntityPatterns on HistorySummaryEntity {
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
    TResult Function(_HistorySummaryEntity value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HistorySummaryEntity() when $default != null:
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
    TResult Function(_HistorySummaryEntity value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistorySummaryEntity():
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
    TResult? Function(_HistorySummaryEntity value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistorySummaryEntity() when $default != null:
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
    TResult Function(double totalDistanceKm, int totalDurationMinutes,
            String dominantTraffic, EmissionSummaryEntity emissions)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HistorySummaryEntity() when $default != null:
        return $default(_that.totalDistanceKm, _that.totalDurationMinutes,
            _that.dominantTraffic, _that.emissions);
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
    TResult Function(double totalDistanceKm, int totalDurationMinutes,
            String dominantTraffic, EmissionSummaryEntity emissions)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistorySummaryEntity():
        return $default(_that.totalDistanceKm, _that.totalDurationMinutes,
            _that.dominantTraffic, _that.emissions);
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
    TResult? Function(double totalDistanceKm, int totalDurationMinutes,
            String dominantTraffic, EmissionSummaryEntity emissions)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistorySummaryEntity() when $default != null:
        return $default(_that.totalDistanceKm, _that.totalDurationMinutes,
            _that.dominantTraffic, _that.emissions);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _HistorySummaryEntity implements HistorySummaryEntity {
  const _HistorySummaryEntity(
      {required this.totalDistanceKm,
      required this.totalDurationMinutes,
      required this.dominantTraffic,
      required this.emissions});

  @override
  final double totalDistanceKm;
  @override
  final int totalDurationMinutes;
  @override
  final String dominantTraffic;
  @override
  final EmissionSummaryEntity emissions;

  /// Create a copy of HistorySummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$HistorySummaryEntityCopyWith<_HistorySummaryEntity> get copyWith =>
      __$HistorySummaryEntityCopyWithImpl<_HistorySummaryEntity>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _HistorySummaryEntity &&
            (identical(other.totalDistanceKm, totalDistanceKm) ||
                other.totalDistanceKm == totalDistanceKm) &&
            (identical(other.totalDurationMinutes, totalDurationMinutes) ||
                other.totalDurationMinutes == totalDurationMinutes) &&
            (identical(other.dominantTraffic, dominantTraffic) ||
                other.dominantTraffic == dominantTraffic) &&
            (identical(other.emissions, emissions) ||
                other.emissions == emissions));
  }

  @override
  int get hashCode => Object.hash(runtimeType, totalDistanceKm,
      totalDurationMinutes, dominantTraffic, emissions);

  @override
  String toString() {
    return 'HistorySummaryEntity(totalDistanceKm: $totalDistanceKm, totalDurationMinutes: $totalDurationMinutes, dominantTraffic: $dominantTraffic, emissions: $emissions)';
  }
}

/// @nodoc
abstract mixin class _$HistorySummaryEntityCopyWith<$Res>
    implements $HistorySummaryEntityCopyWith<$Res> {
  factory _$HistorySummaryEntityCopyWith(_HistorySummaryEntity value,
          $Res Function(_HistorySummaryEntity) _then) =
      __$HistorySummaryEntityCopyWithImpl;
  @override
  @useResult
  $Res call(
      {double totalDistanceKm,
      int totalDurationMinutes,
      String dominantTraffic,
      EmissionSummaryEntity emissions});

  @override
  $EmissionSummaryEntityCopyWith<$Res> get emissions;
}

/// @nodoc
class __$HistorySummaryEntityCopyWithImpl<$Res>
    implements _$HistorySummaryEntityCopyWith<$Res> {
  __$HistorySummaryEntityCopyWithImpl(this._self, this._then);

  final _HistorySummaryEntity _self;
  final $Res Function(_HistorySummaryEntity) _then;

  /// Create a copy of HistorySummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? totalDistanceKm = null,
    Object? totalDurationMinutes = null,
    Object? dominantTraffic = null,
    Object? emissions = null,
  }) {
    return _then(_HistorySummaryEntity(
      totalDistanceKm: null == totalDistanceKm
          ? _self.totalDistanceKm
          : totalDistanceKm // ignore: cast_nullable_to_non_nullable
              as double,
      totalDurationMinutes: null == totalDurationMinutes
          ? _self.totalDurationMinutes
          : totalDurationMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      dominantTraffic: null == dominantTraffic
          ? _self.dominantTraffic
          : dominantTraffic // ignore: cast_nullable_to_non_nullable
              as String,
      emissions: null == emissions
          ? _self.emissions
          : emissions // ignore: cast_nullable_to_non_nullable
              as EmissionSummaryEntity,
    ));
  }

  /// Create a copy of HistorySummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $EmissionSummaryEntityCopyWith<$Res> get emissions {
    return $EmissionSummaryEntityCopyWith<$Res>(_self.emissions, (value) {
      return _then(_self.copyWith(emissions: value));
    });
  }
}

/// @nodoc
mixin _$EmissionSummaryEntity {
  Co2DetailEntity get co2;
  GasDetailEntity get ch4;
  GasDetailEntity get n2o;

  /// Create a copy of EmissionSummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $EmissionSummaryEntityCopyWith<EmissionSummaryEntity> get copyWith =>
      _$EmissionSummaryEntityCopyWithImpl<EmissionSummaryEntity>(
          this as EmissionSummaryEntity, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is EmissionSummaryEntity &&
            (identical(other.co2, co2) || other.co2 == co2) &&
            (identical(other.ch4, ch4) || other.ch4 == ch4) &&
            (identical(other.n2o, n2o) || other.n2o == n2o));
  }

  @override
  int get hashCode => Object.hash(runtimeType, co2, ch4, n2o);

  @override
  String toString() {
    return 'EmissionSummaryEntity(co2: $co2, ch4: $ch4, n2o: $n2o)';
  }
}

/// @nodoc
abstract mixin class $EmissionSummaryEntityCopyWith<$Res> {
  factory $EmissionSummaryEntityCopyWith(EmissionSummaryEntity value,
          $Res Function(EmissionSummaryEntity) _then) =
      _$EmissionSummaryEntityCopyWithImpl;
  @useResult
  $Res call({Co2DetailEntity co2, GasDetailEntity ch4, GasDetailEntity n2o});

  $Co2DetailEntityCopyWith<$Res> get co2;
  $GasDetailEntityCopyWith<$Res> get ch4;
  $GasDetailEntityCopyWith<$Res> get n2o;
}

/// @nodoc
class _$EmissionSummaryEntityCopyWithImpl<$Res>
    implements $EmissionSummaryEntityCopyWith<$Res> {
  _$EmissionSummaryEntityCopyWithImpl(this._self, this._then);

  final EmissionSummaryEntity _self;
  final $Res Function(EmissionSummaryEntity) _then;

  /// Create a copy of EmissionSummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? co2 = null,
    Object? ch4 = null,
    Object? n2o = null,
  }) {
    return _then(_self.copyWith(
      co2: null == co2
          ? _self.co2
          : co2 // ignore: cast_nullable_to_non_nullable
              as Co2DetailEntity,
      ch4: null == ch4
          ? _self.ch4
          : ch4 // ignore: cast_nullable_to_non_nullable
              as GasDetailEntity,
      n2o: null == n2o
          ? _self.n2o
          : n2o // ignore: cast_nullable_to_non_nullable
              as GasDetailEntity,
    ));
  }

  /// Create a copy of EmissionSummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Co2DetailEntityCopyWith<$Res> get co2 {
    return $Co2DetailEntityCopyWith<$Res>(_self.co2, (value) {
      return _then(_self.copyWith(co2: value));
    });
  }

  /// Create a copy of EmissionSummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $GasDetailEntityCopyWith<$Res> get ch4 {
    return $GasDetailEntityCopyWith<$Res>(_self.ch4, (value) {
      return _then(_self.copyWith(ch4: value));
    });
  }

  /// Create a copy of EmissionSummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $GasDetailEntityCopyWith<$Res> get n2o {
    return $GasDetailEntityCopyWith<$Res>(_self.n2o, (value) {
      return _then(_self.copyWith(n2o: value));
    });
  }
}

/// Adds pattern-matching-related methods to [EmissionSummaryEntity].
extension EmissionSummaryEntityPatterns on EmissionSummaryEntity {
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
    TResult Function(_EmissionSummaryEntity value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _EmissionSummaryEntity() when $default != null:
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
    TResult Function(_EmissionSummaryEntity value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EmissionSummaryEntity():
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
    TResult? Function(_EmissionSummaryEntity value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EmissionSummaryEntity() when $default != null:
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
            Co2DetailEntity co2, GasDetailEntity ch4, GasDetailEntity n2o)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _EmissionSummaryEntity() when $default != null:
        return $default(_that.co2, _that.ch4, _that.n2o);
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
            Co2DetailEntity co2, GasDetailEntity ch4, GasDetailEntity n2o)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EmissionSummaryEntity():
        return $default(_that.co2, _that.ch4, _that.n2o);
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
            Co2DetailEntity co2, GasDetailEntity ch4, GasDetailEntity n2o)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EmissionSummaryEntity() when $default != null:
        return $default(_that.co2, _that.ch4, _that.n2o);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _EmissionSummaryEntity implements EmissionSummaryEntity {
  const _EmissionSummaryEntity(
      {required this.co2, required this.ch4, required this.n2o});

  @override
  final Co2DetailEntity co2;
  @override
  final GasDetailEntity ch4;
  @override
  final GasDetailEntity n2o;

  /// Create a copy of EmissionSummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$EmissionSummaryEntityCopyWith<_EmissionSummaryEntity> get copyWith =>
      __$EmissionSummaryEntityCopyWithImpl<_EmissionSummaryEntity>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _EmissionSummaryEntity &&
            (identical(other.co2, co2) || other.co2 == co2) &&
            (identical(other.ch4, ch4) || other.ch4 == ch4) &&
            (identical(other.n2o, n2o) || other.n2o == n2o));
  }

  @override
  int get hashCode => Object.hash(runtimeType, co2, ch4, n2o);

  @override
  String toString() {
    return 'EmissionSummaryEntity(co2: $co2, ch4: $ch4, n2o: $n2o)';
  }
}

/// @nodoc
abstract mixin class _$EmissionSummaryEntityCopyWith<$Res>
    implements $EmissionSummaryEntityCopyWith<$Res> {
  factory _$EmissionSummaryEntityCopyWith(_EmissionSummaryEntity value,
          $Res Function(_EmissionSummaryEntity) _then) =
      __$EmissionSummaryEntityCopyWithImpl;
  @override
  @useResult
  $Res call({Co2DetailEntity co2, GasDetailEntity ch4, GasDetailEntity n2o});

  @override
  $Co2DetailEntityCopyWith<$Res> get co2;
  @override
  $GasDetailEntityCopyWith<$Res> get ch4;
  @override
  $GasDetailEntityCopyWith<$Res> get n2o;
}

/// @nodoc
class __$EmissionSummaryEntityCopyWithImpl<$Res>
    implements _$EmissionSummaryEntityCopyWith<$Res> {
  __$EmissionSummaryEntityCopyWithImpl(this._self, this._then);

  final _EmissionSummaryEntity _self;
  final $Res Function(_EmissionSummaryEntity) _then;

  /// Create a copy of EmissionSummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? co2 = null,
    Object? ch4 = null,
    Object? n2o = null,
  }) {
    return _then(_EmissionSummaryEntity(
      co2: null == co2
          ? _self.co2
          : co2 // ignore: cast_nullable_to_non_nullable
              as Co2DetailEntity,
      ch4: null == ch4
          ? _self.ch4
          : ch4 // ignore: cast_nullable_to_non_nullable
              as GasDetailEntity,
      n2o: null == n2o
          ? _self.n2o
          : n2o // ignore: cast_nullable_to_non_nullable
              as GasDetailEntity,
    ));
  }

  /// Create a copy of EmissionSummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Co2DetailEntityCopyWith<$Res> get co2 {
    return $Co2DetailEntityCopyWith<$Res>(_self.co2, (value) {
      return _then(_self.copyWith(co2: value));
    });
  }

  /// Create a copy of EmissionSummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $GasDetailEntityCopyWith<$Res> get ch4 {
    return $GasDetailEntityCopyWith<$Res>(_self.ch4, (value) {
      return _then(_self.copyWith(ch4: value));
    });
  }

  /// Create a copy of EmissionSummaryEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $GasDetailEntityCopyWith<$Res> get n2o {
    return $GasDetailEntityCopyWith<$Res>(_self.n2o, (value) {
      return _then(_self.copyWith(n2o: value));
    });
  }
}

/// @nodoc
mixin _$Co2DetailEntity {
  double get value;
  String get unit;
  String get status;
  String get statusColor;

  /// Create a copy of Co2DetailEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $Co2DetailEntityCopyWith<Co2DetailEntity> get copyWith =>
      _$Co2DetailEntityCopyWithImpl<Co2DetailEntity>(
          this as Co2DetailEntity, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Co2DetailEntity &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.unit, unit) || other.unit == unit) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.statusColor, statusColor) ||
                other.statusColor == statusColor));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, value, unit, status, statusColor);

  @override
  String toString() {
    return 'Co2DetailEntity(value: $value, unit: $unit, status: $status, statusColor: $statusColor)';
  }
}

/// @nodoc
abstract mixin class $Co2DetailEntityCopyWith<$Res> {
  factory $Co2DetailEntityCopyWith(
          Co2DetailEntity value, $Res Function(Co2DetailEntity) _then) =
      _$Co2DetailEntityCopyWithImpl;
  @useResult
  $Res call({double value, String unit, String status, String statusColor});
}

/// @nodoc
class _$Co2DetailEntityCopyWithImpl<$Res>
    implements $Co2DetailEntityCopyWith<$Res> {
  _$Co2DetailEntityCopyWithImpl(this._self, this._then);

  final Co2DetailEntity _self;
  final $Res Function(Co2DetailEntity) _then;

  /// Create a copy of Co2DetailEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? value = null,
    Object? unit = null,
    Object? status = null,
    Object? statusColor = null,
  }) {
    return _then(_self.copyWith(
      value: null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
      unit: null == unit
          ? _self.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      statusColor: null == statusColor
          ? _self.statusColor
          : statusColor // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [Co2DetailEntity].
extension Co2DetailEntityPatterns on Co2DetailEntity {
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
    TResult Function(_Co2DetailEntity value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Co2DetailEntity() when $default != null:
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
    TResult Function(_Co2DetailEntity value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Co2DetailEntity():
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
    TResult? Function(_Co2DetailEntity value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Co2DetailEntity() when $default != null:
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
            double value, String unit, String status, String statusColor)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Co2DetailEntity() when $default != null:
        return $default(
            _that.value, _that.unit, _that.status, _that.statusColor);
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
            double value, String unit, String status, String statusColor)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Co2DetailEntity():
        return $default(
            _that.value, _that.unit, _that.status, _that.statusColor);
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
            double value, String unit, String status, String statusColor)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Co2DetailEntity() when $default != null:
        return $default(
            _that.value, _that.unit, _that.status, _that.statusColor);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _Co2DetailEntity implements Co2DetailEntity {
  const _Co2DetailEntity(
      {required this.value,
      required this.unit,
      required this.status,
      required this.statusColor});

  @override
  final double value;
  @override
  final String unit;
  @override
  final String status;
  @override
  final String statusColor;

  /// Create a copy of Co2DetailEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$Co2DetailEntityCopyWith<_Co2DetailEntity> get copyWith =>
      __$Co2DetailEntityCopyWithImpl<_Co2DetailEntity>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Co2DetailEntity &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.unit, unit) || other.unit == unit) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.statusColor, statusColor) ||
                other.statusColor == statusColor));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, value, unit, status, statusColor);

  @override
  String toString() {
    return 'Co2DetailEntity(value: $value, unit: $unit, status: $status, statusColor: $statusColor)';
  }
}

/// @nodoc
abstract mixin class _$Co2DetailEntityCopyWith<$Res>
    implements $Co2DetailEntityCopyWith<$Res> {
  factory _$Co2DetailEntityCopyWith(
          _Co2DetailEntity value, $Res Function(_Co2DetailEntity) _then) =
      __$Co2DetailEntityCopyWithImpl;
  @override
  @useResult
  $Res call({double value, String unit, String status, String statusColor});
}

/// @nodoc
class __$Co2DetailEntityCopyWithImpl<$Res>
    implements _$Co2DetailEntityCopyWith<$Res> {
  __$Co2DetailEntityCopyWithImpl(this._self, this._then);

  final _Co2DetailEntity _self;
  final $Res Function(_Co2DetailEntity) _then;

  /// Create a copy of Co2DetailEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? value = null,
    Object? unit = null,
    Object? status = null,
    Object? statusColor = null,
  }) {
    return _then(_Co2DetailEntity(
      value: null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
      unit: null == unit
          ? _self.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      statusColor: null == statusColor
          ? _self.statusColor
          : statusColor // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
mixin _$GasDetailEntity {
  double get value;
  String get unit;

  /// Create a copy of GasDetailEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GasDetailEntityCopyWith<GasDetailEntity> get copyWith =>
      _$GasDetailEntityCopyWithImpl<GasDetailEntity>(
          this as GasDetailEntity, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GasDetailEntity &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.unit, unit) || other.unit == unit));
  }

  @override
  int get hashCode => Object.hash(runtimeType, value, unit);

  @override
  String toString() {
    return 'GasDetailEntity(value: $value, unit: $unit)';
  }
}

/// @nodoc
abstract mixin class $GasDetailEntityCopyWith<$Res> {
  factory $GasDetailEntityCopyWith(
          GasDetailEntity value, $Res Function(GasDetailEntity) _then) =
      _$GasDetailEntityCopyWithImpl;
  @useResult
  $Res call({double value, String unit});
}

/// @nodoc
class _$GasDetailEntityCopyWithImpl<$Res>
    implements $GasDetailEntityCopyWith<$Res> {
  _$GasDetailEntityCopyWithImpl(this._self, this._then);

  final GasDetailEntity _self;
  final $Res Function(GasDetailEntity) _then;

  /// Create a copy of GasDetailEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? value = null,
    Object? unit = null,
  }) {
    return _then(_self.copyWith(
      value: null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
      unit: null == unit
          ? _self.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [GasDetailEntity].
extension GasDetailEntityPatterns on GasDetailEntity {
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
    TResult Function(_GasDetailEntity value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GasDetailEntity() when $default != null:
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
    TResult Function(_GasDetailEntity value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GasDetailEntity():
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
    TResult? Function(_GasDetailEntity value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GasDetailEntity() when $default != null:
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
    TResult Function(double value, String unit)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GasDetailEntity() when $default != null:
        return $default(_that.value, _that.unit);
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
    TResult Function(double value, String unit) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GasDetailEntity():
        return $default(_that.value, _that.unit);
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
    TResult? Function(double value, String unit)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GasDetailEntity() when $default != null:
        return $default(_that.value, _that.unit);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _GasDetailEntity implements GasDetailEntity {
  const _GasDetailEntity({required this.value, required this.unit});

  @override
  final double value;
  @override
  final String unit;

  /// Create a copy of GasDetailEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$GasDetailEntityCopyWith<_GasDetailEntity> get copyWith =>
      __$GasDetailEntityCopyWithImpl<_GasDetailEntity>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _GasDetailEntity &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.unit, unit) || other.unit == unit));
  }

  @override
  int get hashCode => Object.hash(runtimeType, value, unit);

  @override
  String toString() {
    return 'GasDetailEntity(value: $value, unit: $unit)';
  }
}

/// @nodoc
abstract mixin class _$GasDetailEntityCopyWith<$Res>
    implements $GasDetailEntityCopyWith<$Res> {
  factory _$GasDetailEntityCopyWith(
          _GasDetailEntity value, $Res Function(_GasDetailEntity) _then) =
      __$GasDetailEntityCopyWithImpl;
  @override
  @useResult
  $Res call({double value, String unit});
}

/// @nodoc
class __$GasDetailEntityCopyWithImpl<$Res>
    implements _$GasDetailEntityCopyWith<$Res> {
  __$GasDetailEntityCopyWithImpl(this._self, this._then);

  final _GasDetailEntity _self;
  final $Res Function(_GasDetailEntity) _then;

  /// Create a copy of GasDetailEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? value = null,
    Object? unit = null,
  }) {
    return _then(_GasDetailEntity(
      value: null == value
          ? _self.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
      unit: null == unit
          ? _self.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
mixin _$TrendChartEntity {
  String get filteredPeriod;
  List<TrendChartItemEntity> get data;

  /// Create a copy of TrendChartEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TrendChartEntityCopyWith<TrendChartEntity> get copyWith =>
      _$TrendChartEntityCopyWithImpl<TrendChartEntity>(
          this as TrendChartEntity, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TrendChartEntity &&
            (identical(other.filteredPeriod, filteredPeriod) ||
                other.filteredPeriod == filteredPeriod) &&
            const DeepCollectionEquality().equals(other.data, data));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, filteredPeriod, const DeepCollectionEquality().hash(data));

  @override
  String toString() {
    return 'TrendChartEntity(filteredPeriod: $filteredPeriod, data: $data)';
  }
}

/// @nodoc
abstract mixin class $TrendChartEntityCopyWith<$Res> {
  factory $TrendChartEntityCopyWith(
          TrendChartEntity value, $Res Function(TrendChartEntity) _then) =
      _$TrendChartEntityCopyWithImpl;
  @useResult
  $Res call({String filteredPeriod, List<TrendChartItemEntity> data});
}

/// @nodoc
class _$TrendChartEntityCopyWithImpl<$Res>
    implements $TrendChartEntityCopyWith<$Res> {
  _$TrendChartEntityCopyWithImpl(this._self, this._then);

  final TrendChartEntity _self;
  final $Res Function(TrendChartEntity) _then;

  /// Create a copy of TrendChartEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? filteredPeriod = null,
    Object? data = null,
  }) {
    return _then(_self.copyWith(
      filteredPeriod: null == filteredPeriod
          ? _self.filteredPeriod
          : filteredPeriod // ignore: cast_nullable_to_non_nullable
              as String,
      data: null == data
          ? _self.data
          : data // ignore: cast_nullable_to_non_nullable
              as List<TrendChartItemEntity>,
    ));
  }
}

/// Adds pattern-matching-related methods to [TrendChartEntity].
extension TrendChartEntityPatterns on TrendChartEntity {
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
    TResult Function(_TrendChartEntity value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrendChartEntity() when $default != null:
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
    TResult Function(_TrendChartEntity value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendChartEntity():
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
    TResult? Function(_TrendChartEntity value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendChartEntity() when $default != null:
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
    TResult Function(String filteredPeriod, List<TrendChartItemEntity> data)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrendChartEntity() when $default != null:
        return $default(_that.filteredPeriod, _that.data);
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
    TResult Function(String filteredPeriod, List<TrendChartItemEntity> data)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendChartEntity():
        return $default(_that.filteredPeriod, _that.data);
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
    TResult? Function(String filteredPeriod, List<TrendChartItemEntity> data)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendChartEntity() when $default != null:
        return $default(_that.filteredPeriod, _that.data);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _TrendChartEntity implements TrendChartEntity {
  const _TrendChartEntity(
      {required this.filteredPeriod,
      required final List<TrendChartItemEntity> data})
      : _data = data;

  @override
  final String filteredPeriod;
  final List<TrendChartItemEntity> _data;
  @override
  List<TrendChartItemEntity> get data {
    if (_data is EqualUnmodifiableListView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_data);
  }

  /// Create a copy of TrendChartEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TrendChartEntityCopyWith<_TrendChartEntity> get copyWith =>
      __$TrendChartEntityCopyWithImpl<_TrendChartEntity>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TrendChartEntity &&
            (identical(other.filteredPeriod, filteredPeriod) ||
                other.filteredPeriod == filteredPeriod) &&
            const DeepCollectionEquality().equals(other._data, _data));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, filteredPeriod, const DeepCollectionEquality().hash(_data));

  @override
  String toString() {
    return 'TrendChartEntity(filteredPeriod: $filteredPeriod, data: $data)';
  }
}

/// @nodoc
abstract mixin class _$TrendChartEntityCopyWith<$Res>
    implements $TrendChartEntityCopyWith<$Res> {
  factory _$TrendChartEntityCopyWith(
          _TrendChartEntity value, $Res Function(_TrendChartEntity) _then) =
      __$TrendChartEntityCopyWithImpl;
  @override
  @useResult
  $Res call({String filteredPeriod, List<TrendChartItemEntity> data});
}

/// @nodoc
class __$TrendChartEntityCopyWithImpl<$Res>
    implements _$TrendChartEntityCopyWith<$Res> {
  __$TrendChartEntityCopyWithImpl(this._self, this._then);

  final _TrendChartEntity _self;
  final $Res Function(_TrendChartEntity) _then;

  /// Create a copy of TrendChartEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? filteredPeriod = null,
    Object? data = null,
  }) {
    return _then(_TrendChartEntity(
      filteredPeriod: null == filteredPeriod
          ? _self.filteredPeriod
          : filteredPeriod // ignore: cast_nullable_to_non_nullable
              as String,
      data: null == data
          ? _self._data
          : data // ignore: cast_nullable_to_non_nullable
              as List<TrendChartItemEntity>,
    ));
  }
}

/// @nodoc
mixin _$TrendChartItemEntity {
  String get label;
  double get total;
  List<double> get breakdown;

  /// Create a copy of TrendChartItemEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TrendChartItemEntityCopyWith<TrendChartItemEntity> get copyWith =>
      _$TrendChartItemEntityCopyWithImpl<TrendChartItemEntity>(
          this as TrendChartItemEntity, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TrendChartItemEntity &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.total, total) || other.total == total) &&
            const DeepCollectionEquality().equals(other.breakdown, breakdown));
  }

  @override
  int get hashCode => Object.hash(runtimeType, label, total,
      const DeepCollectionEquality().hash(breakdown));

  @override
  String toString() {
    return 'TrendChartItemEntity(label: $label, total: $total, breakdown: $breakdown)';
  }
}

/// @nodoc
abstract mixin class $TrendChartItemEntityCopyWith<$Res> {
  factory $TrendChartItemEntityCopyWith(TrendChartItemEntity value,
          $Res Function(TrendChartItemEntity) _then) =
      _$TrendChartItemEntityCopyWithImpl;
  @useResult
  $Res call({String label, double total, List<double> breakdown});
}

/// @nodoc
class _$TrendChartItemEntityCopyWithImpl<$Res>
    implements $TrendChartItemEntityCopyWith<$Res> {
  _$TrendChartItemEntityCopyWithImpl(this._self, this._then);

  final TrendChartItemEntity _self;
  final $Res Function(TrendChartItemEntity) _then;

  /// Create a copy of TrendChartItemEntity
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
              as List<double>,
    ));
  }
}

/// Adds pattern-matching-related methods to [TrendChartItemEntity].
extension TrendChartItemEntityPatterns on TrendChartItemEntity {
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
    TResult Function(_TrendChartItemEntity value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrendChartItemEntity() when $default != null:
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
    TResult Function(_TrendChartItemEntity value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendChartItemEntity():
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
    TResult? Function(_TrendChartItemEntity value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendChartItemEntity() when $default != null:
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
    TResult Function(String label, double total, List<double> breakdown)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrendChartItemEntity() when $default != null:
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
    TResult Function(String label, double total, List<double> breakdown)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendChartItemEntity():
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
    TResult? Function(String label, double total, List<double> breakdown)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendChartItemEntity() when $default != null:
        return $default(_that.label, _that.total, _that.breakdown);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _TrendChartItemEntity implements TrendChartItemEntity {
  const _TrendChartItemEntity(
      {required this.label,
      required this.total,
      required final List<double> breakdown})
      : _breakdown = breakdown;

  @override
  final String label;
  @override
  final double total;
  final List<double> _breakdown;
  @override
  List<double> get breakdown {
    if (_breakdown is EqualUnmodifiableListView) return _breakdown;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_breakdown);
  }

  /// Create a copy of TrendChartItemEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TrendChartItemEntityCopyWith<_TrendChartItemEntity> get copyWith =>
      __$TrendChartItemEntityCopyWithImpl<_TrendChartItemEntity>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TrendChartItemEntity &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.total, total) || other.total == total) &&
            const DeepCollectionEquality()
                .equals(other._breakdown, _breakdown));
  }

  @override
  int get hashCode => Object.hash(runtimeType, label, total,
      const DeepCollectionEquality().hash(_breakdown));

  @override
  String toString() {
    return 'TrendChartItemEntity(label: $label, total: $total, breakdown: $breakdown)';
  }
}

/// @nodoc
abstract mixin class _$TrendChartItemEntityCopyWith<$Res>
    implements $TrendChartItemEntityCopyWith<$Res> {
  factory _$TrendChartItemEntityCopyWith(_TrendChartItemEntity value,
          $Res Function(_TrendChartItemEntity) _then) =
      __$TrendChartItemEntityCopyWithImpl;
  @override
  @useResult
  $Res call({String label, double total, List<double> breakdown});
}

/// @nodoc
class __$TrendChartItemEntityCopyWithImpl<$Res>
    implements _$TrendChartItemEntityCopyWith<$Res> {
  __$TrendChartItemEntityCopyWithImpl(this._self, this._then);

  final _TrendChartItemEntity _self;
  final $Res Function(_TrendChartItemEntity) _then;

  /// Create a copy of TrendChartItemEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? label = null,
    Object? total = null,
    Object? breakdown = null,
  }) {
    return _then(_TrendChartItemEntity(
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
              as List<double>,
    ));
  }
}

// dart format on
