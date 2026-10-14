// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vehicle_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VehicleEntity {
  int get id;
  @JsonKey(name: 'vehicle_name')
  String get vehicleName;
  String? get photo;
  @JsonKey(name: 'fuel_type')
  String get fuelType;
  @JsonKey(fromJson: _intFromJson)
  int get year;
  @JsonKey(name: 'engine_capacity', fromJson: _intFromJson)
  int get engineCapacity;
  String get status;
  @JsonKey(name: 'plate_number')
  String get plateNumber;

  /// Create a copy of VehicleEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VehicleEntityCopyWith<VehicleEntity> get copyWith =>
      _$VehicleEntityCopyWithImpl<VehicleEntity>(
          this as VehicleEntity, _$identity);

  /// Serializes this VehicleEntity to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VehicleEntity &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.vehicleName, vehicleName) ||
                other.vehicleName == vehicleName) &&
            (identical(other.photo, photo) || other.photo == photo) &&
            (identical(other.fuelType, fuelType) ||
                other.fuelType == fuelType) &&
            (identical(other.year, year) || other.year == year) &&
            (identical(other.engineCapacity, engineCapacity) ||
                other.engineCapacity == engineCapacity) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.plateNumber, plateNumber) ||
                other.plateNumber == plateNumber));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, vehicleName, photo, fuelType,
      year, engineCapacity, status, plateNumber);

  @override
  String toString() {
    return 'VehicleEntity(id: $id, vehicleName: $vehicleName, photo: $photo, fuelType: $fuelType, year: $year, engineCapacity: $engineCapacity, status: $status, plateNumber: $plateNumber)';
  }
}

/// @nodoc
abstract mixin class $VehicleEntityCopyWith<$Res> {
  factory $VehicleEntityCopyWith(
          VehicleEntity value, $Res Function(VehicleEntity) _then) =
      _$VehicleEntityCopyWithImpl;
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'vehicle_name') String vehicleName,
      String? photo,
      @JsonKey(name: 'fuel_type') String fuelType,
      @JsonKey(fromJson: _intFromJson) int year,
      @JsonKey(name: 'engine_capacity', fromJson: _intFromJson)
      int engineCapacity,
      String status,
      @JsonKey(name: 'plate_number') String plateNumber});
}

/// @nodoc
class _$VehicleEntityCopyWithImpl<$Res>
    implements $VehicleEntityCopyWith<$Res> {
  _$VehicleEntityCopyWithImpl(this._self, this._then);

  final VehicleEntity _self;
  final $Res Function(VehicleEntity) _then;

  /// Create a copy of VehicleEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? vehicleName = null,
    Object? photo = freezed,
    Object? fuelType = null,
    Object? year = null,
    Object? engineCapacity = null,
    Object? status = null,
    Object? plateNumber = null,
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
      year: null == year
          ? _self.year
          : year // ignore: cast_nullable_to_non_nullable
              as int,
      engineCapacity: null == engineCapacity
          ? _self.engineCapacity
          : engineCapacity // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      plateNumber: null == plateNumber
          ? _self.plateNumber
          : plateNumber // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [VehicleEntity].
extension VehicleEntityPatterns on VehicleEntity {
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
    TResult Function(_VehicleEntity value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleEntity() when $default != null:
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
    TResult Function(_VehicleEntity value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleEntity():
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
    TResult? Function(_VehicleEntity value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleEntity() when $default != null:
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
            @JsonKey(fromJson: _intFromJson) int year,
            @JsonKey(name: 'engine_capacity', fromJson: _intFromJson)
            int engineCapacity,
            String status,
            @JsonKey(name: 'plate_number') String plateNumber)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleEntity() when $default != null:
        return $default(
            _that.id,
            _that.vehicleName,
            _that.photo,
            _that.fuelType,
            _that.year,
            _that.engineCapacity,
            _that.status,
            _that.plateNumber);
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
            @JsonKey(fromJson: _intFromJson) int year,
            @JsonKey(name: 'engine_capacity', fromJson: _intFromJson)
            int engineCapacity,
            String status,
            @JsonKey(name: 'plate_number') String plateNumber)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleEntity():
        return $default(
            _that.id,
            _that.vehicleName,
            _that.photo,
            _that.fuelType,
            _that.year,
            _that.engineCapacity,
            _that.status,
            _that.plateNumber);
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
            @JsonKey(fromJson: _intFromJson) int year,
            @JsonKey(name: 'engine_capacity', fromJson: _intFromJson)
            int engineCapacity,
            String status,
            @JsonKey(name: 'plate_number') String plateNumber)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleEntity() when $default != null:
        return $default(
            _that.id,
            _that.vehicleName,
            _that.photo,
            _that.fuelType,
            _that.year,
            _that.engineCapacity,
            _that.status,
            _that.plateNumber);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _VehicleEntity implements VehicleEntity {
  const _VehicleEntity(
      {required this.id,
      @JsonKey(name: 'vehicle_name') required this.vehicleName,
      required this.photo,
      @JsonKey(name: 'fuel_type') required this.fuelType,
      @JsonKey(fromJson: _intFromJson) required this.year,
      @JsonKey(name: 'engine_capacity', fromJson: _intFromJson)
      required this.engineCapacity,
      required this.status,
      @JsonKey(name: 'plate_number') required this.plateNumber});
  factory _VehicleEntity.fromJson(Map<String, dynamic> json) =>
      _$VehicleEntityFromJson(json);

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
  @JsonKey(fromJson: _intFromJson)
  final int year;
  @override
  @JsonKey(name: 'engine_capacity', fromJson: _intFromJson)
  final int engineCapacity;
  @override
  final String status;
  @override
  @JsonKey(name: 'plate_number')
  final String plateNumber;

  /// Create a copy of VehicleEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$VehicleEntityCopyWith<_VehicleEntity> get copyWith =>
      __$VehicleEntityCopyWithImpl<_VehicleEntity>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$VehicleEntityToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VehicleEntity &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.vehicleName, vehicleName) ||
                other.vehicleName == vehicleName) &&
            (identical(other.photo, photo) || other.photo == photo) &&
            (identical(other.fuelType, fuelType) ||
                other.fuelType == fuelType) &&
            (identical(other.year, year) || other.year == year) &&
            (identical(other.engineCapacity, engineCapacity) ||
                other.engineCapacity == engineCapacity) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.plateNumber, plateNumber) ||
                other.plateNumber == plateNumber));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, vehicleName, photo, fuelType,
      year, engineCapacity, status, plateNumber);

  @override
  String toString() {
    return 'VehicleEntity(id: $id, vehicleName: $vehicleName, photo: $photo, fuelType: $fuelType, year: $year, engineCapacity: $engineCapacity, status: $status, plateNumber: $plateNumber)';
  }
}

/// @nodoc
abstract mixin class _$VehicleEntityCopyWith<$Res>
    implements $VehicleEntityCopyWith<$Res> {
  factory _$VehicleEntityCopyWith(
          _VehicleEntity value, $Res Function(_VehicleEntity) _then) =
      __$VehicleEntityCopyWithImpl;
  @override
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'vehicle_name') String vehicleName,
      String? photo,
      @JsonKey(name: 'fuel_type') String fuelType,
      @JsonKey(fromJson: _intFromJson) int year,
      @JsonKey(name: 'engine_capacity', fromJson: _intFromJson)
      int engineCapacity,
      String status,
      @JsonKey(name: 'plate_number') String plateNumber});
}

/// @nodoc
class __$VehicleEntityCopyWithImpl<$Res>
    implements _$VehicleEntityCopyWith<$Res> {
  __$VehicleEntityCopyWithImpl(this._self, this._then);

  final _VehicleEntity _self;
  final $Res Function(_VehicleEntity) _then;

  /// Create a copy of VehicleEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? vehicleName = null,
    Object? photo = freezed,
    Object? fuelType = null,
    Object? year = null,
    Object? engineCapacity = null,
    Object? status = null,
    Object? plateNumber = null,
  }) {
    return _then(_VehicleEntity(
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
      year: null == year
          ? _self.year
          : year // ignore: cast_nullable_to_non_nullable
              as int,
      engineCapacity: null == engineCapacity
          ? _self.engineCapacity
          : engineCapacity // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      plateNumber: null == plateNumber
          ? _self.plateNumber
          : plateNumber // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

// dart format on
