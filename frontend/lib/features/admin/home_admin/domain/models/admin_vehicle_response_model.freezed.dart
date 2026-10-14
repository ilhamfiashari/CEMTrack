// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_vehicle_response_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AdminVehicleResponseModel {
  @JsonKey(name: "summary")
  VehicleSummary get summary;
  @JsonKey(name: "data")
  List<VehicleData> get data;

  /// Create a copy of AdminVehicleResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AdminVehicleResponseModelCopyWith<AdminVehicleResponseModel> get copyWith =>
      _$AdminVehicleResponseModelCopyWithImpl<AdminVehicleResponseModel>(
          this as AdminVehicleResponseModel, _$identity);

  /// Serializes this AdminVehicleResponseModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AdminVehicleResponseModel &&
            (identical(other.summary, summary) || other.summary == summary) &&
            const DeepCollectionEquality().equals(other.data, data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, summary, const DeepCollectionEquality().hash(data));

  @override
  String toString() {
    return 'AdminVehicleResponseModel(summary: $summary, data: $data)';
  }
}

/// @nodoc
abstract mixin class $AdminVehicleResponseModelCopyWith<$Res> {
  factory $AdminVehicleResponseModelCopyWith(AdminVehicleResponseModel value,
          $Res Function(AdminVehicleResponseModel) _then) =
      _$AdminVehicleResponseModelCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "summary") VehicleSummary summary,
      @JsonKey(name: "data") List<VehicleData> data});

  $VehicleSummaryCopyWith<$Res> get summary;
}

/// @nodoc
class _$AdminVehicleResponseModelCopyWithImpl<$Res>
    implements $AdminVehicleResponseModelCopyWith<$Res> {
  _$AdminVehicleResponseModelCopyWithImpl(this._self, this._then);

  final AdminVehicleResponseModel _self;
  final $Res Function(AdminVehicleResponseModel) _then;

  /// Create a copy of AdminVehicleResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? summary = null,
    Object? data = null,
  }) {
    return _then(_self.copyWith(
      summary: null == summary
          ? _self.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as VehicleSummary,
      data: null == data
          ? _self.data
          : data // ignore: cast_nullable_to_non_nullable
              as List<VehicleData>,
    ));
  }

  /// Create a copy of AdminVehicleResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VehicleSummaryCopyWith<$Res> get summary {
    return $VehicleSummaryCopyWith<$Res>(_self.summary, (value) {
      return _then(_self.copyWith(summary: value));
    });
  }
}

/// Adds pattern-matching-related methods to [AdminVehicleResponseModel].
extension AdminVehicleResponseModelPatterns on AdminVehicleResponseModel {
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
    TResult Function(_AdminVehicleResponseModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AdminVehicleResponseModel() when $default != null:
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
    TResult Function(_AdminVehicleResponseModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AdminVehicleResponseModel():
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
    TResult? Function(_AdminVehicleResponseModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AdminVehicleResponseModel() when $default != null:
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
    TResult Function(@JsonKey(name: "summary") VehicleSummary summary,
            @JsonKey(name: "data") List<VehicleData> data)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AdminVehicleResponseModel() when $default != null:
        return $default(_that.summary, _that.data);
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
    TResult Function(@JsonKey(name: "summary") VehicleSummary summary,
            @JsonKey(name: "data") List<VehicleData> data)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AdminVehicleResponseModel():
        return $default(_that.summary, _that.data);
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
    TResult? Function(@JsonKey(name: "summary") VehicleSummary summary,
            @JsonKey(name: "data") List<VehicleData> data)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AdminVehicleResponseModel() when $default != null:
        return $default(_that.summary, _that.data);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _AdminVehicleResponseModel implements AdminVehicleResponseModel {
  const _AdminVehicleResponseModel(
      {@JsonKey(name: "summary") required this.summary,
      @JsonKey(name: "data") required final List<VehicleData> data})
      : _data = data;
  factory _AdminVehicleResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AdminVehicleResponseModelFromJson(json);

  @override
  @JsonKey(name: "summary")
  final VehicleSummary summary;
  final List<VehicleData> _data;
  @override
  @JsonKey(name: "data")
  List<VehicleData> get data {
    if (_data is EqualUnmodifiableListView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_data);
  }

  /// Create a copy of AdminVehicleResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AdminVehicleResponseModelCopyWith<_AdminVehicleResponseModel>
      get copyWith =>
          __$AdminVehicleResponseModelCopyWithImpl<_AdminVehicleResponseModel>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AdminVehicleResponseModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AdminVehicleResponseModel &&
            (identical(other.summary, summary) || other.summary == summary) &&
            const DeepCollectionEquality().equals(other._data, _data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, summary, const DeepCollectionEquality().hash(_data));

  @override
  String toString() {
    return 'AdminVehicleResponseModel(summary: $summary, data: $data)';
  }
}

/// @nodoc
abstract mixin class _$AdminVehicleResponseModelCopyWith<$Res>
    implements $AdminVehicleResponseModelCopyWith<$Res> {
  factory _$AdminVehicleResponseModelCopyWith(_AdminVehicleResponseModel value,
          $Res Function(_AdminVehicleResponseModel) _then) =
      __$AdminVehicleResponseModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "summary") VehicleSummary summary,
      @JsonKey(name: "data") List<VehicleData> data});

  @override
  $VehicleSummaryCopyWith<$Res> get summary;
}

/// @nodoc
class __$AdminVehicleResponseModelCopyWithImpl<$Res>
    implements _$AdminVehicleResponseModelCopyWith<$Res> {
  __$AdminVehicleResponseModelCopyWithImpl(this._self, this._then);

  final _AdminVehicleResponseModel _self;
  final $Res Function(_AdminVehicleResponseModel) _then;

  /// Create a copy of AdminVehicleResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? summary = null,
    Object? data = null,
  }) {
    return _then(_AdminVehicleResponseModel(
      summary: null == summary
          ? _self.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as VehicleSummary,
      data: null == data
          ? _self._data
          : data // ignore: cast_nullable_to_non_nullable
              as List<VehicleData>,
    ));
  }

  /// Create a copy of AdminVehicleResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VehicleSummaryCopyWith<$Res> get summary {
    return $VehicleSummaryCopyWith<$Res>(_self.summary, (value) {
      return _then(_self.copyWith(summary: value));
    });
  }
}

/// @nodoc
mixin _$VehicleSummary {
  @JsonKey(name: "total_vehicles")
  int get totalVehicles;
  @JsonKey(name: "active_vehicles")
  int get activeVehicles;
  @JsonKey(name: "inactive_vehicles")
  int get inactiveVehicles;
  @JsonKey(name: "total_distance_km")
  num get totalDistanceKm;

  /// Create a copy of VehicleSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VehicleSummaryCopyWith<VehicleSummary> get copyWith =>
      _$VehicleSummaryCopyWithImpl<VehicleSummary>(
          this as VehicleSummary, _$identity);

  /// Serializes this VehicleSummary to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VehicleSummary &&
            (identical(other.totalVehicles, totalVehicles) ||
                other.totalVehicles == totalVehicles) &&
            (identical(other.activeVehicles, activeVehicles) ||
                other.activeVehicles == activeVehicles) &&
            (identical(other.inactiveVehicles, inactiveVehicles) ||
                other.inactiveVehicles == inactiveVehicles) &&
            (identical(other.totalDistanceKm, totalDistanceKm) ||
                other.totalDistanceKm == totalDistanceKm));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, totalVehicles, activeVehicles,
      inactiveVehicles, totalDistanceKm);

  @override
  String toString() {
    return 'VehicleSummary(totalVehicles: $totalVehicles, activeVehicles: $activeVehicles, inactiveVehicles: $inactiveVehicles, totalDistanceKm: $totalDistanceKm)';
  }
}

/// @nodoc
abstract mixin class $VehicleSummaryCopyWith<$Res> {
  factory $VehicleSummaryCopyWith(
          VehicleSummary value, $Res Function(VehicleSummary) _then) =
      _$VehicleSummaryCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "total_vehicles") int totalVehicles,
      @JsonKey(name: "active_vehicles") int activeVehicles,
      @JsonKey(name: "inactive_vehicles") int inactiveVehicles,
      @JsonKey(name: "total_distance_km") num totalDistanceKm});
}

/// @nodoc
class _$VehicleSummaryCopyWithImpl<$Res>
    implements $VehicleSummaryCopyWith<$Res> {
  _$VehicleSummaryCopyWithImpl(this._self, this._then);

  final VehicleSummary _self;
  final $Res Function(VehicleSummary) _then;

  /// Create a copy of VehicleSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalVehicles = null,
    Object? activeVehicles = null,
    Object? inactiveVehicles = null,
    Object? totalDistanceKm = null,
  }) {
    return _then(_self.copyWith(
      totalVehicles: null == totalVehicles
          ? _self.totalVehicles
          : totalVehicles // ignore: cast_nullable_to_non_nullable
              as int,
      activeVehicles: null == activeVehicles
          ? _self.activeVehicles
          : activeVehicles // ignore: cast_nullable_to_non_nullable
              as int,
      inactiveVehicles: null == inactiveVehicles
          ? _self.inactiveVehicles
          : inactiveVehicles // ignore: cast_nullable_to_non_nullable
              as int,
      totalDistanceKm: null == totalDistanceKm
          ? _self.totalDistanceKm
          : totalDistanceKm // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// Adds pattern-matching-related methods to [VehicleSummary].
extension VehicleSummaryPatterns on VehicleSummary {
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
    TResult Function(_VehicleSummary value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleSummary() when $default != null:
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
    TResult Function(_VehicleSummary value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleSummary():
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
    TResult? Function(_VehicleSummary value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleSummary() when $default != null:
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
            @JsonKey(name: "total_vehicles") int totalVehicles,
            @JsonKey(name: "active_vehicles") int activeVehicles,
            @JsonKey(name: "inactive_vehicles") int inactiveVehicles,
            @JsonKey(name: "total_distance_km") num totalDistanceKm)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleSummary() when $default != null:
        return $default(_that.totalVehicles, _that.activeVehicles,
            _that.inactiveVehicles, _that.totalDistanceKm);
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
            @JsonKey(name: "total_vehicles") int totalVehicles,
            @JsonKey(name: "active_vehicles") int activeVehicles,
            @JsonKey(name: "inactive_vehicles") int inactiveVehicles,
            @JsonKey(name: "total_distance_km") num totalDistanceKm)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleSummary():
        return $default(_that.totalVehicles, _that.activeVehicles,
            _that.inactiveVehicles, _that.totalDistanceKm);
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
            @JsonKey(name: "total_vehicles") int totalVehicles,
            @JsonKey(name: "active_vehicles") int activeVehicles,
            @JsonKey(name: "inactive_vehicles") int inactiveVehicles,
            @JsonKey(name: "total_distance_km") num totalDistanceKm)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleSummary() when $default != null:
        return $default(_that.totalVehicles, _that.activeVehicles,
            _that.inactiveVehicles, _that.totalDistanceKm);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _VehicleSummary implements VehicleSummary {
  const _VehicleSummary(
      {@JsonKey(name: "total_vehicles") required this.totalVehicles,
      @JsonKey(name: "active_vehicles") required this.activeVehicles,
      @JsonKey(name: "inactive_vehicles") required this.inactiveVehicles,
      @JsonKey(name: "total_distance_km") required this.totalDistanceKm});
  factory _VehicleSummary.fromJson(Map<String, dynamic> json) =>
      _$VehicleSummaryFromJson(json);

  @override
  @JsonKey(name: "total_vehicles")
  final int totalVehicles;
  @override
  @JsonKey(name: "active_vehicles")
  final int activeVehicles;
  @override
  @JsonKey(name: "inactive_vehicles")
  final int inactiveVehicles;
  @override
  @JsonKey(name: "total_distance_km")
  final num totalDistanceKm;

  /// Create a copy of VehicleSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$VehicleSummaryCopyWith<_VehicleSummary> get copyWith =>
      __$VehicleSummaryCopyWithImpl<_VehicleSummary>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$VehicleSummaryToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VehicleSummary &&
            (identical(other.totalVehicles, totalVehicles) ||
                other.totalVehicles == totalVehicles) &&
            (identical(other.activeVehicles, activeVehicles) ||
                other.activeVehicles == activeVehicles) &&
            (identical(other.inactiveVehicles, inactiveVehicles) ||
                other.inactiveVehicles == inactiveVehicles) &&
            (identical(other.totalDistanceKm, totalDistanceKm) ||
                other.totalDistanceKm == totalDistanceKm));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, totalVehicles, activeVehicles,
      inactiveVehicles, totalDistanceKm);

  @override
  String toString() {
    return 'VehicleSummary(totalVehicles: $totalVehicles, activeVehicles: $activeVehicles, inactiveVehicles: $inactiveVehicles, totalDistanceKm: $totalDistanceKm)';
  }
}

/// @nodoc
abstract mixin class _$VehicleSummaryCopyWith<$Res>
    implements $VehicleSummaryCopyWith<$Res> {
  factory _$VehicleSummaryCopyWith(
          _VehicleSummary value, $Res Function(_VehicleSummary) _then) =
      __$VehicleSummaryCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "total_vehicles") int totalVehicles,
      @JsonKey(name: "active_vehicles") int activeVehicles,
      @JsonKey(name: "inactive_vehicles") int inactiveVehicles,
      @JsonKey(name: "total_distance_km") num totalDistanceKm});
}

/// @nodoc
class __$VehicleSummaryCopyWithImpl<$Res>
    implements _$VehicleSummaryCopyWith<$Res> {
  __$VehicleSummaryCopyWithImpl(this._self, this._then);

  final _VehicleSummary _self;
  final $Res Function(_VehicleSummary) _then;

  /// Create a copy of VehicleSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? totalVehicles = null,
    Object? activeVehicles = null,
    Object? inactiveVehicles = null,
    Object? totalDistanceKm = null,
  }) {
    return _then(_VehicleSummary(
      totalVehicles: null == totalVehicles
          ? _self.totalVehicles
          : totalVehicles // ignore: cast_nullable_to_non_nullable
              as int,
      activeVehicles: null == activeVehicles
          ? _self.activeVehicles
          : activeVehicles // ignore: cast_nullable_to_non_nullable
              as int,
      inactiveVehicles: null == inactiveVehicles
          ? _self.inactiveVehicles
          : inactiveVehicles // ignore: cast_nullable_to_non_nullable
              as int,
      totalDistanceKm: null == totalDistanceKm
          ? _self.totalDistanceKm
          : totalDistanceKm // ignore: cast_nullable_to_non_nullable
              as num,
    ));
  }
}

/// @nodoc
mixin _$VehicleData {
  @JsonKey(name: "id")
  int get id;
  @JsonKey(name: "plate_number")
  String get plateNumber;
  @JsonKey(name: "vehicle_name")
  String get vehicleName;
  @JsonKey(name: "owner_name")
  String get ownerName;
  @JsonKey(name: "status")
  String get status;
  @JsonKey(name: "photo")
  String? get photo;
  @JsonKey(name: "fuel_type")
  String get fuelType;
  @JsonKey(name: "created_at")
  DateTime? get createdAt;
  @JsonKey(name: "metrics")
  VehicleMetrics get metrics;

  /// Create a copy of VehicleData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VehicleDataCopyWith<VehicleData> get copyWith =>
      _$VehicleDataCopyWithImpl<VehicleData>(this as VehicleData, _$identity);

  /// Serializes this VehicleData to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VehicleData &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.plateNumber, plateNumber) ||
                other.plateNumber == plateNumber) &&
            (identical(other.vehicleName, vehicleName) ||
                other.vehicleName == vehicleName) &&
            (identical(other.ownerName, ownerName) ||
                other.ownerName == ownerName) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.photo, photo) || other.photo == photo) &&
            (identical(other.fuelType, fuelType) ||
                other.fuelType == fuelType) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.metrics, metrics) || other.metrics == metrics));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, plateNumber, vehicleName,
      ownerName, status, photo, fuelType, createdAt, metrics);

  @override
  String toString() {
    return 'VehicleData(id: $id, plateNumber: $plateNumber, vehicleName: $vehicleName, ownerName: $ownerName, status: $status, photo: $photo, fuelType: $fuelType, createdAt: $createdAt, metrics: $metrics)';
  }
}

/// @nodoc
abstract mixin class $VehicleDataCopyWith<$Res> {
  factory $VehicleDataCopyWith(
          VehicleData value, $Res Function(VehicleData) _then) =
      _$VehicleDataCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "id") int id,
      @JsonKey(name: "plate_number") String plateNumber,
      @JsonKey(name: "vehicle_name") String vehicleName,
      @JsonKey(name: "owner_name") String ownerName,
      @JsonKey(name: "status") String status,
      @JsonKey(name: "photo") String? photo,
      @JsonKey(name: "fuel_type") String fuelType,
      @JsonKey(name: "created_at") DateTime? createdAt,
      @JsonKey(name: "metrics") VehicleMetrics metrics});

  $VehicleMetricsCopyWith<$Res> get metrics;
}

/// @nodoc
class _$VehicleDataCopyWithImpl<$Res> implements $VehicleDataCopyWith<$Res> {
  _$VehicleDataCopyWithImpl(this._self, this._then);

  final VehicleData _self;
  final $Res Function(VehicleData) _then;

  /// Create a copy of VehicleData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? plateNumber = null,
    Object? vehicleName = null,
    Object? ownerName = null,
    Object? status = null,
    Object? photo = freezed,
    Object? fuelType = null,
    Object? createdAt = freezed,
    Object? metrics = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      plateNumber: null == plateNumber
          ? _self.plateNumber
          : plateNumber // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleName: null == vehicleName
          ? _self.vehicleName
          : vehicleName // ignore: cast_nullable_to_non_nullable
              as String,
      ownerName: null == ownerName
          ? _self.ownerName
          : ownerName // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      photo: freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as String?,
      fuelType: null == fuelType
          ? _self.fuelType
          : fuelType // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: freezed == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      metrics: null == metrics
          ? _self.metrics
          : metrics // ignore: cast_nullable_to_non_nullable
              as VehicleMetrics,
    ));
  }

  /// Create a copy of VehicleData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VehicleMetricsCopyWith<$Res> get metrics {
    return $VehicleMetricsCopyWith<$Res>(_self.metrics, (value) {
      return _then(_self.copyWith(metrics: value));
    });
  }
}

/// Adds pattern-matching-related methods to [VehicleData].
extension VehicleDataPatterns on VehicleData {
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
    TResult Function(_VehicleData value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleData() when $default != null:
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
    TResult Function(_VehicleData value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleData():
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
    TResult? Function(_VehicleData value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleData() when $default != null:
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
            @JsonKey(name: "id") int id,
            @JsonKey(name: "plate_number") String plateNumber,
            @JsonKey(name: "vehicle_name") String vehicleName,
            @JsonKey(name: "owner_name") String ownerName,
            @JsonKey(name: "status") String status,
            @JsonKey(name: "photo") String? photo,
            @JsonKey(name: "fuel_type") String fuelType,
            @JsonKey(name: "created_at") DateTime? createdAt,
            @JsonKey(name: "metrics") VehicleMetrics metrics)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleData() when $default != null:
        return $default(
            _that.id,
            _that.plateNumber,
            _that.vehicleName,
            _that.ownerName,
            _that.status,
            _that.photo,
            _that.fuelType,
            _that.createdAt,
            _that.metrics);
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
            @JsonKey(name: "id") int id,
            @JsonKey(name: "plate_number") String plateNumber,
            @JsonKey(name: "vehicle_name") String vehicleName,
            @JsonKey(name: "owner_name") String ownerName,
            @JsonKey(name: "status") String status,
            @JsonKey(name: "photo") String? photo,
            @JsonKey(name: "fuel_type") String fuelType,
            @JsonKey(name: "created_at") DateTime? createdAt,
            @JsonKey(name: "metrics") VehicleMetrics metrics)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleData():
        return $default(
            _that.id,
            _that.plateNumber,
            _that.vehicleName,
            _that.ownerName,
            _that.status,
            _that.photo,
            _that.fuelType,
            _that.createdAt,
            _that.metrics);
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
            @JsonKey(name: "id") int id,
            @JsonKey(name: "plate_number") String plateNumber,
            @JsonKey(name: "vehicle_name") String vehicleName,
            @JsonKey(name: "owner_name") String ownerName,
            @JsonKey(name: "status") String status,
            @JsonKey(name: "photo") String? photo,
            @JsonKey(name: "fuel_type") String fuelType,
            @JsonKey(name: "created_at") DateTime? createdAt,
            @JsonKey(name: "metrics") VehicleMetrics metrics)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleData() when $default != null:
        return $default(
            _that.id,
            _that.plateNumber,
            _that.vehicleName,
            _that.ownerName,
            _that.status,
            _that.photo,
            _that.fuelType,
            _that.createdAt,
            _that.metrics);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _VehicleData implements VehicleData {
  const _VehicleData(
      {@JsonKey(name: "id") required this.id,
      @JsonKey(name: "plate_number") required this.plateNumber,
      @JsonKey(name: "vehicle_name") required this.vehicleName,
      @JsonKey(name: "owner_name") required this.ownerName,
      @JsonKey(name: "status") required this.status,
      @JsonKey(name: "photo") this.photo,
      @JsonKey(name: "fuel_type") required this.fuelType,
      @JsonKey(name: "created_at") this.createdAt,
      @JsonKey(name: "metrics") required this.metrics});
  factory _VehicleData.fromJson(Map<String, dynamic> json) =>
      _$VehicleDataFromJson(json);

  @override
  @JsonKey(name: "id")
  final int id;
  @override
  @JsonKey(name: "plate_number")
  final String plateNumber;
  @override
  @JsonKey(name: "vehicle_name")
  final String vehicleName;
  @override
  @JsonKey(name: "owner_name")
  final String ownerName;
  @override
  @JsonKey(name: "status")
  final String status;
  @override
  @JsonKey(name: "photo")
  final String? photo;
  @override
  @JsonKey(name: "fuel_type")
  final String fuelType;
  @override
  @JsonKey(name: "created_at")
  final DateTime? createdAt;
  @override
  @JsonKey(name: "metrics")
  final VehicleMetrics metrics;

  /// Create a copy of VehicleData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$VehicleDataCopyWith<_VehicleData> get copyWith =>
      __$VehicleDataCopyWithImpl<_VehicleData>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$VehicleDataToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VehicleData &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.plateNumber, plateNumber) ||
                other.plateNumber == plateNumber) &&
            (identical(other.vehicleName, vehicleName) ||
                other.vehicleName == vehicleName) &&
            (identical(other.ownerName, ownerName) ||
                other.ownerName == ownerName) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.photo, photo) || other.photo == photo) &&
            (identical(other.fuelType, fuelType) ||
                other.fuelType == fuelType) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.metrics, metrics) || other.metrics == metrics));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, plateNumber, vehicleName,
      ownerName, status, photo, fuelType, createdAt, metrics);

  @override
  String toString() {
    return 'VehicleData(id: $id, plateNumber: $plateNumber, vehicleName: $vehicleName, ownerName: $ownerName, status: $status, photo: $photo, fuelType: $fuelType, createdAt: $createdAt, metrics: $metrics)';
  }
}

/// @nodoc
abstract mixin class _$VehicleDataCopyWith<$Res>
    implements $VehicleDataCopyWith<$Res> {
  factory _$VehicleDataCopyWith(
          _VehicleData value, $Res Function(_VehicleData) _then) =
      __$VehicleDataCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "id") int id,
      @JsonKey(name: "plate_number") String plateNumber,
      @JsonKey(name: "vehicle_name") String vehicleName,
      @JsonKey(name: "owner_name") String ownerName,
      @JsonKey(name: "status") String status,
      @JsonKey(name: "photo") String? photo,
      @JsonKey(name: "fuel_type") String fuelType,
      @JsonKey(name: "created_at") DateTime? createdAt,
      @JsonKey(name: "metrics") VehicleMetrics metrics});

  @override
  $VehicleMetricsCopyWith<$Res> get metrics;
}

/// @nodoc
class __$VehicleDataCopyWithImpl<$Res> implements _$VehicleDataCopyWith<$Res> {
  __$VehicleDataCopyWithImpl(this._self, this._then);

  final _VehicleData _self;
  final $Res Function(_VehicleData) _then;

  /// Create a copy of VehicleData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? plateNumber = null,
    Object? vehicleName = null,
    Object? ownerName = null,
    Object? status = null,
    Object? photo = freezed,
    Object? fuelType = null,
    Object? createdAt = freezed,
    Object? metrics = null,
  }) {
    return _then(_VehicleData(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      plateNumber: null == plateNumber
          ? _self.plateNumber
          : plateNumber // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleName: null == vehicleName
          ? _self.vehicleName
          : vehicleName // ignore: cast_nullable_to_non_nullable
              as String,
      ownerName: null == ownerName
          ? _self.ownerName
          : ownerName // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      photo: freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as String?,
      fuelType: null == fuelType
          ? _self.fuelType
          : fuelType // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: freezed == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      metrics: null == metrics
          ? _self.metrics
          : metrics // ignore: cast_nullable_to_non_nullable
              as VehicleMetrics,
    ));
  }

  /// Create a copy of VehicleData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VehicleMetricsCopyWith<$Res> get metrics {
    return $VehicleMetricsCopyWith<$Res>(_self.metrics, (value) {
      return _then(_self.copyWith(metrics: value));
    });
  }
}

/// @nodoc
mixin _$VehicleMetrics {
  @JsonKey(name: "co2_kg")
  double get co2Kg;
  @JsonKey(name: "ch4_kg")
  double get ch4Kg;
  @JsonKey(name: "n2o_kg")
  double get n2oKg;
  @JsonKey(name: "distance_km")
  double get distanceKm;
  @JsonKey(name: "trip_count")
  int get tripCount;
  @JsonKey(name: "total_emission_kg")
  double get totalEmissionKg; // <- Data baru
  @JsonKey(name: "avg_co2_kg")
  double get avgCo2Kg;

  /// Create a copy of VehicleMetrics
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VehicleMetricsCopyWith<VehicleMetrics> get copyWith =>
      _$VehicleMetricsCopyWithImpl<VehicleMetrics>(
          this as VehicleMetrics, _$identity);

  /// Serializes this VehicleMetrics to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VehicleMetrics &&
            (identical(other.co2Kg, co2Kg) || other.co2Kg == co2Kg) &&
            (identical(other.ch4Kg, ch4Kg) || other.ch4Kg == ch4Kg) &&
            (identical(other.n2oKg, n2oKg) || other.n2oKg == n2oKg) &&
            (identical(other.distanceKm, distanceKm) ||
                other.distanceKm == distanceKm) &&
            (identical(other.tripCount, tripCount) ||
                other.tripCount == tripCount) &&
            (identical(other.totalEmissionKg, totalEmissionKg) ||
                other.totalEmissionKg == totalEmissionKg) &&
            (identical(other.avgCo2Kg, avgCo2Kg) ||
                other.avgCo2Kg == avgCo2Kg));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, co2Kg, ch4Kg, n2oKg, distanceKm,
      tripCount, totalEmissionKg, avgCo2Kg);

  @override
  String toString() {
    return 'VehicleMetrics(co2Kg: $co2Kg, ch4Kg: $ch4Kg, n2oKg: $n2oKg, distanceKm: $distanceKm, tripCount: $tripCount, totalEmissionKg: $totalEmissionKg, avgCo2Kg: $avgCo2Kg)';
  }
}

/// @nodoc
abstract mixin class $VehicleMetricsCopyWith<$Res> {
  factory $VehicleMetricsCopyWith(
          VehicleMetrics value, $Res Function(VehicleMetrics) _then) =
      _$VehicleMetricsCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: "co2_kg") double co2Kg,
      @JsonKey(name: "ch4_kg") double ch4Kg,
      @JsonKey(name: "n2o_kg") double n2oKg,
      @JsonKey(name: "distance_km") double distanceKm,
      @JsonKey(name: "trip_count") int tripCount,
      @JsonKey(name: "total_emission_kg") double totalEmissionKg,
      @JsonKey(name: "avg_co2_kg") double avgCo2Kg});
}

/// @nodoc
class _$VehicleMetricsCopyWithImpl<$Res>
    implements $VehicleMetricsCopyWith<$Res> {
  _$VehicleMetricsCopyWithImpl(this._self, this._then);

  final VehicleMetrics _self;
  final $Res Function(VehicleMetrics) _then;

  /// Create a copy of VehicleMetrics
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? co2Kg = null,
    Object? ch4Kg = null,
    Object? n2oKg = null,
    Object? distanceKm = null,
    Object? tripCount = null,
    Object? totalEmissionKg = null,
    Object? avgCo2Kg = null,
  }) {
    return _then(_self.copyWith(
      co2Kg: null == co2Kg
          ? _self.co2Kg
          : co2Kg // ignore: cast_nullable_to_non_nullable
              as double,
      ch4Kg: null == ch4Kg
          ? _self.ch4Kg
          : ch4Kg // ignore: cast_nullable_to_non_nullable
              as double,
      n2oKg: null == n2oKg
          ? _self.n2oKg
          : n2oKg // ignore: cast_nullable_to_non_nullable
              as double,
      distanceKm: null == distanceKm
          ? _self.distanceKm
          : distanceKm // ignore: cast_nullable_to_non_nullable
              as double,
      tripCount: null == tripCount
          ? _self.tripCount
          : tripCount // ignore: cast_nullable_to_non_nullable
              as int,
      totalEmissionKg: null == totalEmissionKg
          ? _self.totalEmissionKg
          : totalEmissionKg // ignore: cast_nullable_to_non_nullable
              as double,
      avgCo2Kg: null == avgCo2Kg
          ? _self.avgCo2Kg
          : avgCo2Kg // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// Adds pattern-matching-related methods to [VehicleMetrics].
extension VehicleMetricsPatterns on VehicleMetrics {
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
    TResult Function(_VehicleMetrics value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleMetrics() when $default != null:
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
    TResult Function(_VehicleMetrics value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleMetrics():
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
    TResult? Function(_VehicleMetrics value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleMetrics() when $default != null:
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
            @JsonKey(name: "co2_kg") double co2Kg,
            @JsonKey(name: "ch4_kg") double ch4Kg,
            @JsonKey(name: "n2o_kg") double n2oKg,
            @JsonKey(name: "distance_km") double distanceKm,
            @JsonKey(name: "trip_count") int tripCount,
            @JsonKey(name: "total_emission_kg") double totalEmissionKg,
            @JsonKey(name: "avg_co2_kg") double avgCo2Kg)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleMetrics() when $default != null:
        return $default(_that.co2Kg, _that.ch4Kg, _that.n2oKg, _that.distanceKm,
            _that.tripCount, _that.totalEmissionKg, _that.avgCo2Kg);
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
            @JsonKey(name: "co2_kg") double co2Kg,
            @JsonKey(name: "ch4_kg") double ch4Kg,
            @JsonKey(name: "n2o_kg") double n2oKg,
            @JsonKey(name: "distance_km") double distanceKm,
            @JsonKey(name: "trip_count") int tripCount,
            @JsonKey(name: "total_emission_kg") double totalEmissionKg,
            @JsonKey(name: "avg_co2_kg") double avgCo2Kg)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleMetrics():
        return $default(_that.co2Kg, _that.ch4Kg, _that.n2oKg, _that.distanceKm,
            _that.tripCount, _that.totalEmissionKg, _that.avgCo2Kg);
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
            @JsonKey(name: "co2_kg") double co2Kg,
            @JsonKey(name: "ch4_kg") double ch4Kg,
            @JsonKey(name: "n2o_kg") double n2oKg,
            @JsonKey(name: "distance_km") double distanceKm,
            @JsonKey(name: "trip_count") int tripCount,
            @JsonKey(name: "total_emission_kg") double totalEmissionKg,
            @JsonKey(name: "avg_co2_kg") double avgCo2Kg)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleMetrics() when $default != null:
        return $default(_that.co2Kg, _that.ch4Kg, _that.n2oKg, _that.distanceKm,
            _that.tripCount, _that.totalEmissionKg, _that.avgCo2Kg);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _VehicleMetrics implements VehicleMetrics {
  const _VehicleMetrics(
      {@JsonKey(name: "co2_kg") required this.co2Kg,
      @JsonKey(name: "ch4_kg") required this.ch4Kg,
      @JsonKey(name: "n2o_kg") required this.n2oKg,
      @JsonKey(name: "distance_km") required this.distanceKm,
      @JsonKey(name: "trip_count") required this.tripCount,
      @JsonKey(name: "total_emission_kg") required this.totalEmissionKg,
      @JsonKey(name: "avg_co2_kg") required this.avgCo2Kg});
  factory _VehicleMetrics.fromJson(Map<String, dynamic> json) =>
      _$VehicleMetricsFromJson(json);

  @override
  @JsonKey(name: "co2_kg")
  final double co2Kg;
  @override
  @JsonKey(name: "ch4_kg")
  final double ch4Kg;
  @override
  @JsonKey(name: "n2o_kg")
  final double n2oKg;
  @override
  @JsonKey(name: "distance_km")
  final double distanceKm;
  @override
  @JsonKey(name: "trip_count")
  final int tripCount;
  @override
  @JsonKey(name: "total_emission_kg")
  final double totalEmissionKg;
// <- Data baru
  @override
  @JsonKey(name: "avg_co2_kg")
  final double avgCo2Kg;

  /// Create a copy of VehicleMetrics
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$VehicleMetricsCopyWith<_VehicleMetrics> get copyWith =>
      __$VehicleMetricsCopyWithImpl<_VehicleMetrics>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$VehicleMetricsToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VehicleMetrics &&
            (identical(other.co2Kg, co2Kg) || other.co2Kg == co2Kg) &&
            (identical(other.ch4Kg, ch4Kg) || other.ch4Kg == ch4Kg) &&
            (identical(other.n2oKg, n2oKg) || other.n2oKg == n2oKg) &&
            (identical(other.distanceKm, distanceKm) ||
                other.distanceKm == distanceKm) &&
            (identical(other.tripCount, tripCount) ||
                other.tripCount == tripCount) &&
            (identical(other.totalEmissionKg, totalEmissionKg) ||
                other.totalEmissionKg == totalEmissionKg) &&
            (identical(other.avgCo2Kg, avgCo2Kg) ||
                other.avgCo2Kg == avgCo2Kg));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, co2Kg, ch4Kg, n2oKg, distanceKm,
      tripCount, totalEmissionKg, avgCo2Kg);

  @override
  String toString() {
    return 'VehicleMetrics(co2Kg: $co2Kg, ch4Kg: $ch4Kg, n2oKg: $n2oKg, distanceKm: $distanceKm, tripCount: $tripCount, totalEmissionKg: $totalEmissionKg, avgCo2Kg: $avgCo2Kg)';
  }
}

/// @nodoc
abstract mixin class _$VehicleMetricsCopyWith<$Res>
    implements $VehicleMetricsCopyWith<$Res> {
  factory _$VehicleMetricsCopyWith(
          _VehicleMetrics value, $Res Function(_VehicleMetrics) _then) =
      __$VehicleMetricsCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: "co2_kg") double co2Kg,
      @JsonKey(name: "ch4_kg") double ch4Kg,
      @JsonKey(name: "n2o_kg") double n2oKg,
      @JsonKey(name: "distance_km") double distanceKm,
      @JsonKey(name: "trip_count") int tripCount,
      @JsonKey(name: "total_emission_kg") double totalEmissionKg,
      @JsonKey(name: "avg_co2_kg") double avgCo2Kg});
}

/// @nodoc
class __$VehicleMetricsCopyWithImpl<$Res>
    implements _$VehicleMetricsCopyWith<$Res> {
  __$VehicleMetricsCopyWithImpl(this._self, this._then);

  final _VehicleMetrics _self;
  final $Res Function(_VehicleMetrics) _then;

  /// Create a copy of VehicleMetrics
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? co2Kg = null,
    Object? ch4Kg = null,
    Object? n2oKg = null,
    Object? distanceKm = null,
    Object? tripCount = null,
    Object? totalEmissionKg = null,
    Object? avgCo2Kg = null,
  }) {
    return _then(_VehicleMetrics(
      co2Kg: null == co2Kg
          ? _self.co2Kg
          : co2Kg // ignore: cast_nullable_to_non_nullable
              as double,
      ch4Kg: null == ch4Kg
          ? _self.ch4Kg
          : ch4Kg // ignore: cast_nullable_to_non_nullable
              as double,
      n2oKg: null == n2oKg
          ? _self.n2oKg
          : n2oKg // ignore: cast_nullable_to_non_nullable
              as double,
      distanceKm: null == distanceKm
          ? _self.distanceKm
          : distanceKm // ignore: cast_nullable_to_non_nullable
              as double,
      tripCount: null == tripCount
          ? _self.tripCount
          : tripCount // ignore: cast_nullable_to_non_nullable
              as int,
      totalEmissionKg: null == totalEmissionKg
          ? _self.totalEmissionKg
          : totalEmissionKg // ignore: cast_nullable_to_non_nullable
              as double,
      avgCo2Kg: null == avgCo2Kg
          ? _self.avgCo2Kg
          : avgCo2Kg // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

// dart format on
