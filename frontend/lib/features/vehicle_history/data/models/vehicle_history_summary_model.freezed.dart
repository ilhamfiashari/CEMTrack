// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vehicle_history_summary_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VehicleHistorySummaryModel {
  String get message;
  VehicleSummaryData get vehicle;
  HistorySummary get summary;
  @JsonKey(name: 'trend_chart')
  TrendChart get trendChart;

  /// Create a copy of VehicleHistorySummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VehicleHistorySummaryModelCopyWith<VehicleHistorySummaryModel>
      get copyWith =>
          _$VehicleHistorySummaryModelCopyWithImpl<VehicleHistorySummaryModel>(
              this as VehicleHistorySummaryModel, _$identity);

  /// Serializes this VehicleHistorySummaryModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VehicleHistorySummaryModel &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.vehicle, vehicle) || other.vehicle == vehicle) &&
            (identical(other.summary, summary) || other.summary == summary) &&
            (identical(other.trendChart, trendChart) ||
                other.trendChart == trendChart));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, message, vehicle, summary, trendChart);

  @override
  String toString() {
    return 'VehicleHistorySummaryModel(message: $message, vehicle: $vehicle, summary: $summary, trendChart: $trendChart)';
  }
}

/// @nodoc
abstract mixin class $VehicleHistorySummaryModelCopyWith<$Res> {
  factory $VehicleHistorySummaryModelCopyWith(VehicleHistorySummaryModel value,
          $Res Function(VehicleHistorySummaryModel) _then) =
      _$VehicleHistorySummaryModelCopyWithImpl;
  @useResult
  $Res call(
      {String message,
      VehicleSummaryData vehicle,
      HistorySummary summary,
      @JsonKey(name: 'trend_chart') TrendChart trendChart});

  $VehicleSummaryDataCopyWith<$Res> get vehicle;
  $HistorySummaryCopyWith<$Res> get summary;
  $TrendChartCopyWith<$Res> get trendChart;
}

/// @nodoc
class _$VehicleHistorySummaryModelCopyWithImpl<$Res>
    implements $VehicleHistorySummaryModelCopyWith<$Res> {
  _$VehicleHistorySummaryModelCopyWithImpl(this._self, this._then);

  final VehicleHistorySummaryModel _self;
  final $Res Function(VehicleHistorySummaryModel) _then;

  /// Create a copy of VehicleHistorySummaryModel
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
              as VehicleSummaryData,
      summary: null == summary
          ? _self.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as HistorySummary,
      trendChart: null == trendChart
          ? _self.trendChart
          : trendChart // ignore: cast_nullable_to_non_nullable
              as TrendChart,
    ));
  }

  /// Create a copy of VehicleHistorySummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VehicleSummaryDataCopyWith<$Res> get vehicle {
    return $VehicleSummaryDataCopyWith<$Res>(_self.vehicle, (value) {
      return _then(_self.copyWith(vehicle: value));
    });
  }

  /// Create a copy of VehicleHistorySummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $HistorySummaryCopyWith<$Res> get summary {
    return $HistorySummaryCopyWith<$Res>(_self.summary, (value) {
      return _then(_self.copyWith(summary: value));
    });
  }

  /// Create a copy of VehicleHistorySummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TrendChartCopyWith<$Res> get trendChart {
    return $TrendChartCopyWith<$Res>(_self.trendChart, (value) {
      return _then(_self.copyWith(trendChart: value));
    });
  }
}

/// Adds pattern-matching-related methods to [VehicleHistorySummaryModel].
extension VehicleHistorySummaryModelPatterns on VehicleHistorySummaryModel {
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
    TResult Function(_VehicleHistorySummaryModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleHistorySummaryModel() when $default != null:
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
    TResult Function(_VehicleHistorySummaryModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleHistorySummaryModel():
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
    TResult? Function(_VehicleHistorySummaryModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleHistorySummaryModel() when $default != null:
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
            String message,
            VehicleSummaryData vehicle,
            HistorySummary summary,
            @JsonKey(name: 'trend_chart') TrendChart trendChart)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleHistorySummaryModel() when $default != null:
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
    TResult Function(
            String message,
            VehicleSummaryData vehicle,
            HistorySummary summary,
            @JsonKey(name: 'trend_chart') TrendChart trendChart)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleHistorySummaryModel():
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
    TResult? Function(
            String message,
            VehicleSummaryData vehicle,
            HistorySummary summary,
            @JsonKey(name: 'trend_chart') TrendChart trendChart)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleHistorySummaryModel() when $default != null:
        return $default(
            _that.message, _that.vehicle, _that.summary, _that.trendChart);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _VehicleHistorySummaryModel extends VehicleHistorySummaryModel {
  const _VehicleHistorySummaryModel(
      {required this.message,
      required this.vehicle,
      required this.summary,
      @JsonKey(name: 'trend_chart') required this.trendChart})
      : super._();
  factory _VehicleHistorySummaryModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleHistorySummaryModelFromJson(json);

  @override
  final String message;
  @override
  final VehicleSummaryData vehicle;
  @override
  final HistorySummary summary;
  @override
  @JsonKey(name: 'trend_chart')
  final TrendChart trendChart;

  /// Create a copy of VehicleHistorySummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$VehicleHistorySummaryModelCopyWith<_VehicleHistorySummaryModel>
      get copyWith => __$VehicleHistorySummaryModelCopyWithImpl<
          _VehicleHistorySummaryModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$VehicleHistorySummaryModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VehicleHistorySummaryModel &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.vehicle, vehicle) || other.vehicle == vehicle) &&
            (identical(other.summary, summary) || other.summary == summary) &&
            (identical(other.trendChart, trendChart) ||
                other.trendChart == trendChart));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, message, vehicle, summary, trendChart);

  @override
  String toString() {
    return 'VehicleHistorySummaryModel(message: $message, vehicle: $vehicle, summary: $summary, trendChart: $trendChart)';
  }
}

/// @nodoc
abstract mixin class _$VehicleHistorySummaryModelCopyWith<$Res>
    implements $VehicleHistorySummaryModelCopyWith<$Res> {
  factory _$VehicleHistorySummaryModelCopyWith(
          _VehicleHistorySummaryModel value,
          $Res Function(_VehicleHistorySummaryModel) _then) =
      __$VehicleHistorySummaryModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String message,
      VehicleSummaryData vehicle,
      HistorySummary summary,
      @JsonKey(name: 'trend_chart') TrendChart trendChart});

  @override
  $VehicleSummaryDataCopyWith<$Res> get vehicle;
  @override
  $HistorySummaryCopyWith<$Res> get summary;
  @override
  $TrendChartCopyWith<$Res> get trendChart;
}

/// @nodoc
class __$VehicleHistorySummaryModelCopyWithImpl<$Res>
    implements _$VehicleHistorySummaryModelCopyWith<$Res> {
  __$VehicleHistorySummaryModelCopyWithImpl(this._self, this._then);

  final _VehicleHistorySummaryModel _self;
  final $Res Function(_VehicleHistorySummaryModel) _then;

  /// Create a copy of VehicleHistorySummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? message = null,
    Object? vehicle = null,
    Object? summary = null,
    Object? trendChart = null,
  }) {
    return _then(_VehicleHistorySummaryModel(
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      vehicle: null == vehicle
          ? _self.vehicle
          : vehicle // ignore: cast_nullable_to_non_nullable
              as VehicleSummaryData,
      summary: null == summary
          ? _self.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as HistorySummary,
      trendChart: null == trendChart
          ? _self.trendChart
          : trendChart // ignore: cast_nullable_to_non_nullable
              as TrendChart,
    ));
  }

  /// Create a copy of VehicleHistorySummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VehicleSummaryDataCopyWith<$Res> get vehicle {
    return $VehicleSummaryDataCopyWith<$Res>(_self.vehicle, (value) {
      return _then(_self.copyWith(vehicle: value));
    });
  }

  /// Create a copy of VehicleHistorySummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $HistorySummaryCopyWith<$Res> get summary {
    return $HistorySummaryCopyWith<$Res>(_self.summary, (value) {
      return _then(_self.copyWith(summary: value));
    });
  }

  /// Create a copy of VehicleHistorySummaryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TrendChartCopyWith<$Res> get trendChart {
    return $TrendChartCopyWith<$Res>(_self.trendChart, (value) {
      return _then(_self.copyWith(trendChart: value));
    });
  }
}

/// @nodoc
mixin _$VehicleSummaryData {
  int get id;
  String get name;
  @JsonKey(name: 'plate_number')
  String get plateNumber;
  @JsonKey(name: 'fuel_type')
  String get fuelType;
  @JsonKey(name: 'engine_capacity')
  int get engineCapacity;
  int get year;
  String? get photo;
  String get status;

  /// Create a copy of VehicleSummaryData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VehicleSummaryDataCopyWith<VehicleSummaryData> get copyWith =>
      _$VehicleSummaryDataCopyWithImpl<VehicleSummaryData>(
          this as VehicleSummaryData, _$identity);

  /// Serializes this VehicleSummaryData to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VehicleSummaryData &&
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

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, name, plateNumber, fuelType,
      engineCapacity, year, photo, status);

  @override
  String toString() {
    return 'VehicleSummaryData(id: $id, name: $name, plateNumber: $plateNumber, fuelType: $fuelType, engineCapacity: $engineCapacity, year: $year, photo: $photo, status: $status)';
  }
}

/// @nodoc
abstract mixin class $VehicleSummaryDataCopyWith<$Res> {
  factory $VehicleSummaryDataCopyWith(
          VehicleSummaryData value, $Res Function(VehicleSummaryData) _then) =
      _$VehicleSummaryDataCopyWithImpl;
  @useResult
  $Res call(
      {int id,
      String name,
      @JsonKey(name: 'plate_number') String plateNumber,
      @JsonKey(name: 'fuel_type') String fuelType,
      @JsonKey(name: 'engine_capacity') int engineCapacity,
      int year,
      String? photo,
      String status});
}

/// @nodoc
class _$VehicleSummaryDataCopyWithImpl<$Res>
    implements $VehicleSummaryDataCopyWith<$Res> {
  _$VehicleSummaryDataCopyWithImpl(this._self, this._then);

  final VehicleSummaryData _self;
  final $Res Function(VehicleSummaryData) _then;

  /// Create a copy of VehicleSummaryData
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

/// Adds pattern-matching-related methods to [VehicleSummaryData].
extension VehicleSummaryDataPatterns on VehicleSummaryData {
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
    TResult Function(_VehicleSummaryData value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleSummaryData() when $default != null:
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
    TResult Function(_VehicleSummaryData value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleSummaryData():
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
    TResult? Function(_VehicleSummaryData value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleSummaryData() when $default != null:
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
            String name,
            @JsonKey(name: 'plate_number') String plateNumber,
            @JsonKey(name: 'fuel_type') String fuelType,
            @JsonKey(name: 'engine_capacity') int engineCapacity,
            int year,
            String? photo,
            String status)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleSummaryData() when $default != null:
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
    TResult Function(
            int id,
            String name,
            @JsonKey(name: 'plate_number') String plateNumber,
            @JsonKey(name: 'fuel_type') String fuelType,
            @JsonKey(name: 'engine_capacity') int engineCapacity,
            int year,
            String? photo,
            String status)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleSummaryData():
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
    TResult? Function(
            int id,
            String name,
            @JsonKey(name: 'plate_number') String plateNumber,
            @JsonKey(name: 'fuel_type') String fuelType,
            @JsonKey(name: 'engine_capacity') int engineCapacity,
            int year,
            String? photo,
            String status)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleSummaryData() when $default != null:
        return $default(_that.id, _that.name, _that.plateNumber, _that.fuelType,
            _that.engineCapacity, _that.year, _that.photo, _that.status);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _VehicleSummaryData extends VehicleSummaryData {
  const _VehicleSummaryData(
      {required this.id,
      required this.name,
      @JsonKey(name: 'plate_number') required this.plateNumber,
      @JsonKey(name: 'fuel_type') required this.fuelType,
      @JsonKey(name: 'engine_capacity') required this.engineCapacity,
      required this.year,
      this.photo,
      this.status = 'aktif'})
      : super._();
  factory _VehicleSummaryData.fromJson(Map<String, dynamic> json) =>
      _$VehicleSummaryDataFromJson(json);

  @override
  final int id;
  @override
  final String name;
  @override
  @JsonKey(name: 'plate_number')
  final String plateNumber;
  @override
  @JsonKey(name: 'fuel_type')
  final String fuelType;
  @override
  @JsonKey(name: 'engine_capacity')
  final int engineCapacity;
  @override
  final int year;
  @override
  final String? photo;
  @override
  @JsonKey()
  final String status;

  /// Create a copy of VehicleSummaryData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$VehicleSummaryDataCopyWith<_VehicleSummaryData> get copyWith =>
      __$VehicleSummaryDataCopyWithImpl<_VehicleSummaryData>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$VehicleSummaryDataToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VehicleSummaryData &&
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

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, name, plateNumber, fuelType,
      engineCapacity, year, photo, status);

  @override
  String toString() {
    return 'VehicleSummaryData(id: $id, name: $name, plateNumber: $plateNumber, fuelType: $fuelType, engineCapacity: $engineCapacity, year: $year, photo: $photo, status: $status)';
  }
}

/// @nodoc
abstract mixin class _$VehicleSummaryDataCopyWith<$Res>
    implements $VehicleSummaryDataCopyWith<$Res> {
  factory _$VehicleSummaryDataCopyWith(
          _VehicleSummaryData value, $Res Function(_VehicleSummaryData) _then) =
      __$VehicleSummaryDataCopyWithImpl;
  @override
  @useResult
  $Res call(
      {int id,
      String name,
      @JsonKey(name: 'plate_number') String plateNumber,
      @JsonKey(name: 'fuel_type') String fuelType,
      @JsonKey(name: 'engine_capacity') int engineCapacity,
      int year,
      String? photo,
      String status});
}

/// @nodoc
class __$VehicleSummaryDataCopyWithImpl<$Res>
    implements _$VehicleSummaryDataCopyWith<$Res> {
  __$VehicleSummaryDataCopyWithImpl(this._self, this._then);

  final _VehicleSummaryData _self;
  final $Res Function(_VehicleSummaryData) _then;

  /// Create a copy of VehicleSummaryData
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
    return _then(_VehicleSummaryData(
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
mixin _$HistorySummary {
  @JsonKey(name: 'total_distance_km')
  double get totalDistanceKm;
  @JsonKey(name: 'total_duration_minutes')
  int get totalDurationMinutes;
  @JsonKey(name: 'dominant_traffic')
  String get dominantTraffic;
  EmissionSummary get emissions;

  /// Create a copy of HistorySummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $HistorySummaryCopyWith<HistorySummary> get copyWith =>
      _$HistorySummaryCopyWithImpl<HistorySummary>(
          this as HistorySummary, _$identity);

  /// Serializes this HistorySummary to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is HistorySummary &&
            (identical(other.totalDistanceKm, totalDistanceKm) ||
                other.totalDistanceKm == totalDistanceKm) &&
            (identical(other.totalDurationMinutes, totalDurationMinutes) ||
                other.totalDurationMinutes == totalDurationMinutes) &&
            (identical(other.dominantTraffic, dominantTraffic) ||
                other.dominantTraffic == dominantTraffic) &&
            (identical(other.emissions, emissions) ||
                other.emissions == emissions));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, totalDistanceKm,
      totalDurationMinutes, dominantTraffic, emissions);

  @override
  String toString() {
    return 'HistorySummary(totalDistanceKm: $totalDistanceKm, totalDurationMinutes: $totalDurationMinutes, dominantTraffic: $dominantTraffic, emissions: $emissions)';
  }
}

/// @nodoc
abstract mixin class $HistorySummaryCopyWith<$Res> {
  factory $HistorySummaryCopyWith(
          HistorySummary value, $Res Function(HistorySummary) _then) =
      _$HistorySummaryCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'total_distance_km') double totalDistanceKm,
      @JsonKey(name: 'total_duration_minutes') int totalDurationMinutes,
      @JsonKey(name: 'dominant_traffic') String dominantTraffic,
      EmissionSummary emissions});

  $EmissionSummaryCopyWith<$Res> get emissions;
}

/// @nodoc
class _$HistorySummaryCopyWithImpl<$Res>
    implements $HistorySummaryCopyWith<$Res> {
  _$HistorySummaryCopyWithImpl(this._self, this._then);

  final HistorySummary _self;
  final $Res Function(HistorySummary) _then;

  /// Create a copy of HistorySummary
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
              as EmissionSummary,
    ));
  }

  /// Create a copy of HistorySummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $EmissionSummaryCopyWith<$Res> get emissions {
    return $EmissionSummaryCopyWith<$Res>(_self.emissions, (value) {
      return _then(_self.copyWith(emissions: value));
    });
  }
}

/// Adds pattern-matching-related methods to [HistorySummary].
extension HistorySummaryPatterns on HistorySummary {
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
    TResult Function(_HistorySummary value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HistorySummary() when $default != null:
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
    TResult Function(_HistorySummary value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistorySummary():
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
    TResult? Function(_HistorySummary value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistorySummary() when $default != null:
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
            @JsonKey(name: 'total_distance_km') double totalDistanceKm,
            @JsonKey(name: 'total_duration_minutes') int totalDurationMinutes,
            @JsonKey(name: 'dominant_traffic') String dominantTraffic,
            EmissionSummary emissions)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HistorySummary() when $default != null:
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
    TResult Function(
            @JsonKey(name: 'total_distance_km') double totalDistanceKm,
            @JsonKey(name: 'total_duration_minutes') int totalDurationMinutes,
            @JsonKey(name: 'dominant_traffic') String dominantTraffic,
            EmissionSummary emissions)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistorySummary():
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
    TResult? Function(
            @JsonKey(name: 'total_distance_km') double totalDistanceKm,
            @JsonKey(name: 'total_duration_minutes') int totalDurationMinutes,
            @JsonKey(name: 'dominant_traffic') String dominantTraffic,
            EmissionSummary emissions)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistorySummary() when $default != null:
        return $default(_that.totalDistanceKm, _that.totalDurationMinutes,
            _that.dominantTraffic, _that.emissions);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _HistorySummary extends HistorySummary {
  const _HistorySummary(
      {@JsonKey(name: 'total_distance_km') required this.totalDistanceKm,
      @JsonKey(name: 'total_duration_minutes')
      required this.totalDurationMinutes,
      @JsonKey(name: 'dominant_traffic') required this.dominantTraffic,
      required this.emissions})
      : super._();
  factory _HistorySummary.fromJson(Map<String, dynamic> json) =>
      _$HistorySummaryFromJson(json);

  @override
  @JsonKey(name: 'total_distance_km')
  final double totalDistanceKm;
  @override
  @JsonKey(name: 'total_duration_minutes')
  final int totalDurationMinutes;
  @override
  @JsonKey(name: 'dominant_traffic')
  final String dominantTraffic;
  @override
  final EmissionSummary emissions;

  /// Create a copy of HistorySummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$HistorySummaryCopyWith<_HistorySummary> get copyWith =>
      __$HistorySummaryCopyWithImpl<_HistorySummary>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$HistorySummaryToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _HistorySummary &&
            (identical(other.totalDistanceKm, totalDistanceKm) ||
                other.totalDistanceKm == totalDistanceKm) &&
            (identical(other.totalDurationMinutes, totalDurationMinutes) ||
                other.totalDurationMinutes == totalDurationMinutes) &&
            (identical(other.dominantTraffic, dominantTraffic) ||
                other.dominantTraffic == dominantTraffic) &&
            (identical(other.emissions, emissions) ||
                other.emissions == emissions));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, totalDistanceKm,
      totalDurationMinutes, dominantTraffic, emissions);

  @override
  String toString() {
    return 'HistorySummary(totalDistanceKm: $totalDistanceKm, totalDurationMinutes: $totalDurationMinutes, dominantTraffic: $dominantTraffic, emissions: $emissions)';
  }
}

/// @nodoc
abstract mixin class _$HistorySummaryCopyWith<$Res>
    implements $HistorySummaryCopyWith<$Res> {
  factory _$HistorySummaryCopyWith(
          _HistorySummary value, $Res Function(_HistorySummary) _then) =
      __$HistorySummaryCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'total_distance_km') double totalDistanceKm,
      @JsonKey(name: 'total_duration_minutes') int totalDurationMinutes,
      @JsonKey(name: 'dominant_traffic') String dominantTraffic,
      EmissionSummary emissions});

  @override
  $EmissionSummaryCopyWith<$Res> get emissions;
}

/// @nodoc
class __$HistorySummaryCopyWithImpl<$Res>
    implements _$HistorySummaryCopyWith<$Res> {
  __$HistorySummaryCopyWithImpl(this._self, this._then);

  final _HistorySummary _self;
  final $Res Function(_HistorySummary) _then;

  /// Create a copy of HistorySummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? totalDistanceKm = null,
    Object? totalDurationMinutes = null,
    Object? dominantTraffic = null,
    Object? emissions = null,
  }) {
    return _then(_HistorySummary(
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
              as EmissionSummary,
    ));
  }

  /// Create a copy of HistorySummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $EmissionSummaryCopyWith<$Res> get emissions {
    return $EmissionSummaryCopyWith<$Res>(_self.emissions, (value) {
      return _then(_self.copyWith(emissions: value));
    });
  }
}

/// @nodoc
mixin _$EmissionSummary {
  Co2Detail get co2;
  GasDetail get ch4;
  GasDetail get n2o;

  /// Create a copy of EmissionSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $EmissionSummaryCopyWith<EmissionSummary> get copyWith =>
      _$EmissionSummaryCopyWithImpl<EmissionSummary>(
          this as EmissionSummary, _$identity);

  /// Serializes this EmissionSummary to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is EmissionSummary &&
            (identical(other.co2, co2) || other.co2 == co2) &&
            (identical(other.ch4, ch4) || other.ch4 == ch4) &&
            (identical(other.n2o, n2o) || other.n2o == n2o));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, co2, ch4, n2o);

  @override
  String toString() {
    return 'EmissionSummary(co2: $co2, ch4: $ch4, n2o: $n2o)';
  }
}

/// @nodoc
abstract mixin class $EmissionSummaryCopyWith<$Res> {
  factory $EmissionSummaryCopyWith(
          EmissionSummary value, $Res Function(EmissionSummary) _then) =
      _$EmissionSummaryCopyWithImpl;
  @useResult
  $Res call({Co2Detail co2, GasDetail ch4, GasDetail n2o});

  $Co2DetailCopyWith<$Res> get co2;
  $GasDetailCopyWith<$Res> get ch4;
  $GasDetailCopyWith<$Res> get n2o;
}

/// @nodoc
class _$EmissionSummaryCopyWithImpl<$Res>
    implements $EmissionSummaryCopyWith<$Res> {
  _$EmissionSummaryCopyWithImpl(this._self, this._then);

  final EmissionSummary _self;
  final $Res Function(EmissionSummary) _then;

  /// Create a copy of EmissionSummary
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
              as Co2Detail,
      ch4: null == ch4
          ? _self.ch4
          : ch4 // ignore: cast_nullable_to_non_nullable
              as GasDetail,
      n2o: null == n2o
          ? _self.n2o
          : n2o // ignore: cast_nullable_to_non_nullable
              as GasDetail,
    ));
  }

  /// Create a copy of EmissionSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Co2DetailCopyWith<$Res> get co2 {
    return $Co2DetailCopyWith<$Res>(_self.co2, (value) {
      return _then(_self.copyWith(co2: value));
    });
  }

  /// Create a copy of EmissionSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $GasDetailCopyWith<$Res> get ch4 {
    return $GasDetailCopyWith<$Res>(_self.ch4, (value) {
      return _then(_self.copyWith(ch4: value));
    });
  }

  /// Create a copy of EmissionSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $GasDetailCopyWith<$Res> get n2o {
    return $GasDetailCopyWith<$Res>(_self.n2o, (value) {
      return _then(_self.copyWith(n2o: value));
    });
  }
}

/// Adds pattern-matching-related methods to [EmissionSummary].
extension EmissionSummaryPatterns on EmissionSummary {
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
    TResult Function(_EmissionSummary value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _EmissionSummary() when $default != null:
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
    TResult Function(_EmissionSummary value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EmissionSummary():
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
    TResult? Function(_EmissionSummary value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EmissionSummary() when $default != null:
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
    TResult Function(Co2Detail co2, GasDetail ch4, GasDetail n2o)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _EmissionSummary() when $default != null:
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
    TResult Function(Co2Detail co2, GasDetail ch4, GasDetail n2o) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EmissionSummary():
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
    TResult? Function(Co2Detail co2, GasDetail ch4, GasDetail n2o)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EmissionSummary() when $default != null:
        return $default(_that.co2, _that.ch4, _that.n2o);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _EmissionSummary extends EmissionSummary {
  const _EmissionSummary(
      {required this.co2, required this.ch4, required this.n2o})
      : super._();
  factory _EmissionSummary.fromJson(Map<String, dynamic> json) =>
      _$EmissionSummaryFromJson(json);

  @override
  final Co2Detail co2;
  @override
  final GasDetail ch4;
  @override
  final GasDetail n2o;

  /// Create a copy of EmissionSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$EmissionSummaryCopyWith<_EmissionSummary> get copyWith =>
      __$EmissionSummaryCopyWithImpl<_EmissionSummary>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$EmissionSummaryToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _EmissionSummary &&
            (identical(other.co2, co2) || other.co2 == co2) &&
            (identical(other.ch4, ch4) || other.ch4 == ch4) &&
            (identical(other.n2o, n2o) || other.n2o == n2o));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, co2, ch4, n2o);

  @override
  String toString() {
    return 'EmissionSummary(co2: $co2, ch4: $ch4, n2o: $n2o)';
  }
}

/// @nodoc
abstract mixin class _$EmissionSummaryCopyWith<$Res>
    implements $EmissionSummaryCopyWith<$Res> {
  factory _$EmissionSummaryCopyWith(
          _EmissionSummary value, $Res Function(_EmissionSummary) _then) =
      __$EmissionSummaryCopyWithImpl;
  @override
  @useResult
  $Res call({Co2Detail co2, GasDetail ch4, GasDetail n2o});

  @override
  $Co2DetailCopyWith<$Res> get co2;
  @override
  $GasDetailCopyWith<$Res> get ch4;
  @override
  $GasDetailCopyWith<$Res> get n2o;
}

/// @nodoc
class __$EmissionSummaryCopyWithImpl<$Res>
    implements _$EmissionSummaryCopyWith<$Res> {
  __$EmissionSummaryCopyWithImpl(this._self, this._then);

  final _EmissionSummary _self;
  final $Res Function(_EmissionSummary) _then;

  /// Create a copy of EmissionSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? co2 = null,
    Object? ch4 = null,
    Object? n2o = null,
  }) {
    return _then(_EmissionSummary(
      co2: null == co2
          ? _self.co2
          : co2 // ignore: cast_nullable_to_non_nullable
              as Co2Detail,
      ch4: null == ch4
          ? _self.ch4
          : ch4 // ignore: cast_nullable_to_non_nullable
              as GasDetail,
      n2o: null == n2o
          ? _self.n2o
          : n2o // ignore: cast_nullable_to_non_nullable
              as GasDetail,
    ));
  }

  /// Create a copy of EmissionSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Co2DetailCopyWith<$Res> get co2 {
    return $Co2DetailCopyWith<$Res>(_self.co2, (value) {
      return _then(_self.copyWith(co2: value));
    });
  }

  /// Create a copy of EmissionSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $GasDetailCopyWith<$Res> get ch4 {
    return $GasDetailCopyWith<$Res>(_self.ch4, (value) {
      return _then(_self.copyWith(ch4: value));
    });
  }

  /// Create a copy of EmissionSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $GasDetailCopyWith<$Res> get n2o {
    return $GasDetailCopyWith<$Res>(_self.n2o, (value) {
      return _then(_self.copyWith(n2o: value));
    });
  }
}

/// @nodoc
mixin _$Co2Detail {
  double get value;
  String get unit;
  String get status;
  @JsonKey(name: 'status_color')
  String get statusColor;

  /// Create a copy of Co2Detail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $Co2DetailCopyWith<Co2Detail> get copyWith =>
      _$Co2DetailCopyWithImpl<Co2Detail>(this as Co2Detail, _$identity);

  /// Serializes this Co2Detail to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Co2Detail &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.unit, unit) || other.unit == unit) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.statusColor, statusColor) ||
                other.statusColor == statusColor));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, value, unit, status, statusColor);

  @override
  String toString() {
    return 'Co2Detail(value: $value, unit: $unit, status: $status, statusColor: $statusColor)';
  }
}

/// @nodoc
abstract mixin class $Co2DetailCopyWith<$Res> {
  factory $Co2DetailCopyWith(Co2Detail value, $Res Function(Co2Detail) _then) =
      _$Co2DetailCopyWithImpl;
  @useResult
  $Res call(
      {double value,
      String unit,
      String status,
      @JsonKey(name: 'status_color') String statusColor});
}

/// @nodoc
class _$Co2DetailCopyWithImpl<$Res> implements $Co2DetailCopyWith<$Res> {
  _$Co2DetailCopyWithImpl(this._self, this._then);

  final Co2Detail _self;
  final $Res Function(Co2Detail) _then;

  /// Create a copy of Co2Detail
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

/// Adds pattern-matching-related methods to [Co2Detail].
extension Co2DetailPatterns on Co2Detail {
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
    TResult Function(_Co2Detail value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Co2Detail() when $default != null:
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
    TResult Function(_Co2Detail value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Co2Detail():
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
    TResult? Function(_Co2Detail value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Co2Detail() when $default != null:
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
    TResult Function(double value, String unit, String status,
            @JsonKey(name: 'status_color') String statusColor)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Co2Detail() when $default != null:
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
    TResult Function(double value, String unit, String status,
            @JsonKey(name: 'status_color') String statusColor)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Co2Detail():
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
    TResult? Function(double value, String unit, String status,
            @JsonKey(name: 'status_color') String statusColor)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Co2Detail() when $default != null:
        return $default(
            _that.value, _that.unit, _that.status, _that.statusColor);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _Co2Detail extends Co2Detail {
  const _Co2Detail(
      {required this.value,
      required this.unit,
      required this.status,
      @JsonKey(name: 'status_color') required this.statusColor})
      : super._();
  factory _Co2Detail.fromJson(Map<String, dynamic> json) =>
      _$Co2DetailFromJson(json);

  @override
  final double value;
  @override
  final String unit;
  @override
  final String status;
  @override
  @JsonKey(name: 'status_color')
  final String statusColor;

  /// Create a copy of Co2Detail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$Co2DetailCopyWith<_Co2Detail> get copyWith =>
      __$Co2DetailCopyWithImpl<_Co2Detail>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$Co2DetailToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Co2Detail &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.unit, unit) || other.unit == unit) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.statusColor, statusColor) ||
                other.statusColor == statusColor));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, value, unit, status, statusColor);

  @override
  String toString() {
    return 'Co2Detail(value: $value, unit: $unit, status: $status, statusColor: $statusColor)';
  }
}

/// @nodoc
abstract mixin class _$Co2DetailCopyWith<$Res>
    implements $Co2DetailCopyWith<$Res> {
  factory _$Co2DetailCopyWith(
          _Co2Detail value, $Res Function(_Co2Detail) _then) =
      __$Co2DetailCopyWithImpl;
  @override
  @useResult
  $Res call(
      {double value,
      String unit,
      String status,
      @JsonKey(name: 'status_color') String statusColor});
}

/// @nodoc
class __$Co2DetailCopyWithImpl<$Res> implements _$Co2DetailCopyWith<$Res> {
  __$Co2DetailCopyWithImpl(this._self, this._then);

  final _Co2Detail _self;
  final $Res Function(_Co2Detail) _then;

  /// Create a copy of Co2Detail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? value = null,
    Object? unit = null,
    Object? status = null,
    Object? statusColor = null,
  }) {
    return _then(_Co2Detail(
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
mixin _$GasDetail {
  double get value;
  String get unit;

  /// Create a copy of GasDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GasDetailCopyWith<GasDetail> get copyWith =>
      _$GasDetailCopyWithImpl<GasDetail>(this as GasDetail, _$identity);

  /// Serializes this GasDetail to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GasDetail &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.unit, unit) || other.unit == unit));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, value, unit);

  @override
  String toString() {
    return 'GasDetail(value: $value, unit: $unit)';
  }
}

/// @nodoc
abstract mixin class $GasDetailCopyWith<$Res> {
  factory $GasDetailCopyWith(GasDetail value, $Res Function(GasDetail) _then) =
      _$GasDetailCopyWithImpl;
  @useResult
  $Res call({double value, String unit});
}

/// @nodoc
class _$GasDetailCopyWithImpl<$Res> implements $GasDetailCopyWith<$Res> {
  _$GasDetailCopyWithImpl(this._self, this._then);

  final GasDetail _self;
  final $Res Function(GasDetail) _then;

  /// Create a copy of GasDetail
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

/// Adds pattern-matching-related methods to [GasDetail].
extension GasDetailPatterns on GasDetail {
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
    TResult Function(_GasDetail value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GasDetail() when $default != null:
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
    TResult Function(_GasDetail value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GasDetail():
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
    TResult? Function(_GasDetail value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GasDetail() when $default != null:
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
      case _GasDetail() when $default != null:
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
      case _GasDetail():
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
      case _GasDetail() when $default != null:
        return $default(_that.value, _that.unit);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _GasDetail extends GasDetail {
  const _GasDetail({required this.value, required this.unit}) : super._();
  factory _GasDetail.fromJson(Map<String, dynamic> json) =>
      _$GasDetailFromJson(json);

  @override
  final double value;
  @override
  final String unit;

  /// Create a copy of GasDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$GasDetailCopyWith<_GasDetail> get copyWith =>
      __$GasDetailCopyWithImpl<_GasDetail>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$GasDetailToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _GasDetail &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.unit, unit) || other.unit == unit));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, value, unit);

  @override
  String toString() {
    return 'GasDetail(value: $value, unit: $unit)';
  }
}

/// @nodoc
abstract mixin class _$GasDetailCopyWith<$Res>
    implements $GasDetailCopyWith<$Res> {
  factory _$GasDetailCopyWith(
          _GasDetail value, $Res Function(_GasDetail) _then) =
      __$GasDetailCopyWithImpl;
  @override
  @useResult
  $Res call({double value, String unit});
}

/// @nodoc
class __$GasDetailCopyWithImpl<$Res> implements _$GasDetailCopyWith<$Res> {
  __$GasDetailCopyWithImpl(this._self, this._then);

  final _GasDetail _self;
  final $Res Function(_GasDetail) _then;

  /// Create a copy of GasDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? value = null,
    Object? unit = null,
  }) {
    return _then(_GasDetail(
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
mixin _$TrendChart {
  @JsonKey(name: 'filtered_period')
  String get filteredPeriod;
  List<TrendChartItem> get data;

  /// Create a copy of TrendChart
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TrendChartCopyWith<TrendChart> get copyWith =>
      _$TrendChartCopyWithImpl<TrendChart>(this as TrendChart, _$identity);

  /// Serializes this TrendChart to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TrendChart &&
            (identical(other.filteredPeriod, filteredPeriod) ||
                other.filteredPeriod == filteredPeriod) &&
            const DeepCollectionEquality().equals(other.data, data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, filteredPeriod, const DeepCollectionEquality().hash(data));

  @override
  String toString() {
    return 'TrendChart(filteredPeriod: $filteredPeriod, data: $data)';
  }
}

/// @nodoc
abstract mixin class $TrendChartCopyWith<$Res> {
  factory $TrendChartCopyWith(
          TrendChart value, $Res Function(TrendChart) _then) =
      _$TrendChartCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'filtered_period') String filteredPeriod,
      List<TrendChartItem> data});
}

/// @nodoc
class _$TrendChartCopyWithImpl<$Res> implements $TrendChartCopyWith<$Res> {
  _$TrendChartCopyWithImpl(this._self, this._then);

  final TrendChart _self;
  final $Res Function(TrendChart) _then;

  /// Create a copy of TrendChart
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
              as List<TrendChartItem>,
    ));
  }
}

/// Adds pattern-matching-related methods to [TrendChart].
extension TrendChartPatterns on TrendChart {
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
    TResult Function(_TrendChart value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrendChart() when $default != null:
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
    TResult Function(_TrendChart value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendChart():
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
    TResult? Function(_TrendChart value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendChart() when $default != null:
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
    TResult Function(@JsonKey(name: 'filtered_period') String filteredPeriod,
            List<TrendChartItem> data)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrendChart() when $default != null:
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
    TResult Function(@JsonKey(name: 'filtered_period') String filteredPeriod,
            List<TrendChartItem> data)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendChart():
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
    TResult? Function(@JsonKey(name: 'filtered_period') String filteredPeriod,
            List<TrendChartItem> data)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendChart() when $default != null:
        return $default(_that.filteredPeriod, _that.data);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TrendChart extends TrendChart {
  const _TrendChart(
      {@JsonKey(name: 'filtered_period') required this.filteredPeriod,
      required final List<TrendChartItem> data})
      : _data = data,
        super._();
  factory _TrendChart.fromJson(Map<String, dynamic> json) =>
      _$TrendChartFromJson(json);

  @override
  @JsonKey(name: 'filtered_period')
  final String filteredPeriod;
  final List<TrendChartItem> _data;
  @override
  List<TrendChartItem> get data {
    if (_data is EqualUnmodifiableListView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_data);
  }

  /// Create a copy of TrendChart
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TrendChartCopyWith<_TrendChart> get copyWith =>
      __$TrendChartCopyWithImpl<_TrendChart>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TrendChartToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TrendChart &&
            (identical(other.filteredPeriod, filteredPeriod) ||
                other.filteredPeriod == filteredPeriod) &&
            const DeepCollectionEquality().equals(other._data, _data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, filteredPeriod, const DeepCollectionEquality().hash(_data));

  @override
  String toString() {
    return 'TrendChart(filteredPeriod: $filteredPeriod, data: $data)';
  }
}

/// @nodoc
abstract mixin class _$TrendChartCopyWith<$Res>
    implements $TrendChartCopyWith<$Res> {
  factory _$TrendChartCopyWith(
          _TrendChart value, $Res Function(_TrendChart) _then) =
      __$TrendChartCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'filtered_period') String filteredPeriod,
      List<TrendChartItem> data});
}

/// @nodoc
class __$TrendChartCopyWithImpl<$Res> implements _$TrendChartCopyWith<$Res> {
  __$TrendChartCopyWithImpl(this._self, this._then);

  final _TrendChart _self;
  final $Res Function(_TrendChart) _then;

  /// Create a copy of TrendChart
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? filteredPeriod = null,
    Object? data = null,
  }) {
    return _then(_TrendChart(
      filteredPeriod: null == filteredPeriod
          ? _self.filteredPeriod
          : filteredPeriod // ignore: cast_nullable_to_non_nullable
              as String,
      data: null == data
          ? _self._data
          : data // ignore: cast_nullable_to_non_nullable
              as List<TrendChartItem>,
    ));
  }
}

/// @nodoc
mixin _$TrendChartItem {
  String get label;
  double get total;
  List<double> get breakdown;

  /// Create a copy of TrendChartItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TrendChartItemCopyWith<TrendChartItem> get copyWith =>
      _$TrendChartItemCopyWithImpl<TrendChartItem>(
          this as TrendChartItem, _$identity);

  /// Serializes this TrendChartItem to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TrendChartItem &&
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
    return 'TrendChartItem(label: $label, total: $total, breakdown: $breakdown)';
  }
}

/// @nodoc
abstract mixin class $TrendChartItemCopyWith<$Res> {
  factory $TrendChartItemCopyWith(
          TrendChartItem value, $Res Function(TrendChartItem) _then) =
      _$TrendChartItemCopyWithImpl;
  @useResult
  $Res call({String label, double total, List<double> breakdown});
}

/// @nodoc
class _$TrendChartItemCopyWithImpl<$Res>
    implements $TrendChartItemCopyWith<$Res> {
  _$TrendChartItemCopyWithImpl(this._self, this._then);

  final TrendChartItem _self;
  final $Res Function(TrendChartItem) _then;

  /// Create a copy of TrendChartItem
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

/// Adds pattern-matching-related methods to [TrendChartItem].
extension TrendChartItemPatterns on TrendChartItem {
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
    TResult Function(_TrendChartItem value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrendChartItem() when $default != null:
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
    TResult Function(_TrendChartItem value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendChartItem():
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
    TResult? Function(_TrendChartItem value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrendChartItem() when $default != null:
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
      case _TrendChartItem() when $default != null:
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
      case _TrendChartItem():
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
      case _TrendChartItem() when $default != null:
        return $default(_that.label, _that.total, _that.breakdown);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TrendChartItem extends TrendChartItem {
  const _TrendChartItem(
      {required this.label,
      required this.total,
      required final List<double> breakdown})
      : _breakdown = breakdown,
        super._();
  factory _TrendChartItem.fromJson(Map<String, dynamic> json) =>
      _$TrendChartItemFromJson(json);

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

  /// Create a copy of TrendChartItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TrendChartItemCopyWith<_TrendChartItem> get copyWith =>
      __$TrendChartItemCopyWithImpl<_TrendChartItem>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TrendChartItemToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TrendChartItem &&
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
    return 'TrendChartItem(label: $label, total: $total, breakdown: $breakdown)';
  }
}

/// @nodoc
abstract mixin class _$TrendChartItemCopyWith<$Res>
    implements $TrendChartItemCopyWith<$Res> {
  factory _$TrendChartItemCopyWith(
          _TrendChartItem value, $Res Function(_TrendChartItem) _then) =
      __$TrendChartItemCopyWithImpl;
  @override
  @useResult
  $Res call({String label, double total, List<double> breakdown});
}

/// @nodoc
class __$TrendChartItemCopyWithImpl<$Res>
    implements _$TrendChartItemCopyWith<$Res> {
  __$TrendChartItemCopyWithImpl(this._self, this._then);

  final _TrendChartItem _self;
  final $Res Function(_TrendChartItem) _then;

  /// Create a copy of TrendChartItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? label = null,
    Object? total = null,
    Object? breakdown = null,
  }) {
    return _then(_TrendChartItem(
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
