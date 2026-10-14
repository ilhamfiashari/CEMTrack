// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_vehicle_request_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AddVehicleRequestModel {
  @JsonKey(name: 'vehicle_name')
  String get vehicleName;
  @JsonKey(name: 'fuel_type')
  String get fueType;
  String get year;
  @JsonKey(name: 'engine_capacity')
  String get engineCapacity;
  String get status;
  @JsonKey(name: 'plate_number')
  String get plateNumber;
  @JsonKey(includeFromJson: false)
  XFile? get photo;

  /// Create a copy of AddVehicleRequestModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AddVehicleRequestModelCopyWith<AddVehicleRequestModel> get copyWith =>
      _$AddVehicleRequestModelCopyWithImpl<AddVehicleRequestModel>(
          this as AddVehicleRequestModel, _$identity);

  /// Serializes this AddVehicleRequestModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AddVehicleRequestModel &&
            (identical(other.vehicleName, vehicleName) ||
                other.vehicleName == vehicleName) &&
            (identical(other.fueType, fueType) || other.fueType == fueType) &&
            (identical(other.year, year) || other.year == year) &&
            (identical(other.engineCapacity, engineCapacity) ||
                other.engineCapacity == engineCapacity) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.plateNumber, plateNumber) ||
                other.plateNumber == plateNumber) &&
            (identical(other.photo, photo) || other.photo == photo));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, vehicleName, fueType, year,
      engineCapacity, status, plateNumber, photo);

  @override
  String toString() {
    return 'AddVehicleRequestModel(vehicleName: $vehicleName, fueType: $fueType, year: $year, engineCapacity: $engineCapacity, status: $status, plateNumber: $plateNumber, photo: $photo)';
  }
}

/// @nodoc
abstract mixin class $AddVehicleRequestModelCopyWith<$Res> {
  factory $AddVehicleRequestModelCopyWith(AddVehicleRequestModel value,
          $Res Function(AddVehicleRequestModel) _then) =
      _$AddVehicleRequestModelCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'vehicle_name') String vehicleName,
      @JsonKey(name: 'fuel_type') String fueType,
      String year,
      @JsonKey(name: 'engine_capacity') String engineCapacity,
      String status,
      @JsonKey(name: 'plate_number') String plateNumber,
      @JsonKey(includeFromJson: false) XFile? photo});
}

/// @nodoc
class _$AddVehicleRequestModelCopyWithImpl<$Res>
    implements $AddVehicleRequestModelCopyWith<$Res> {
  _$AddVehicleRequestModelCopyWithImpl(this._self, this._then);

  final AddVehicleRequestModel _self;
  final $Res Function(AddVehicleRequestModel) _then;

  /// Create a copy of AddVehicleRequestModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? vehicleName = null,
    Object? fueType = null,
    Object? year = null,
    Object? engineCapacity = null,
    Object? status = null,
    Object? plateNumber = null,
    Object? photo = freezed,
  }) {
    return _then(_self.copyWith(
      vehicleName: null == vehicleName
          ? _self.vehicleName
          : vehicleName // ignore: cast_nullable_to_non_nullable
              as String,
      fueType: null == fueType
          ? _self.fueType
          : fueType // ignore: cast_nullable_to_non_nullable
              as String,
      year: null == year
          ? _self.year
          : year // ignore: cast_nullable_to_non_nullable
              as String,
      engineCapacity: null == engineCapacity
          ? _self.engineCapacity
          : engineCapacity // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      plateNumber: null == plateNumber
          ? _self.plateNumber
          : plateNumber // ignore: cast_nullable_to_non_nullable
              as String,
      photo: freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as XFile?,
    ));
  }
}

/// Adds pattern-matching-related methods to [AddVehicleRequestModel].
extension AddVehicleRequestModelPatterns on AddVehicleRequestModel {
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
    TResult Function(_AddVehicleRequestModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AddVehicleRequestModel() when $default != null:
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
    TResult Function(_AddVehicleRequestModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddVehicleRequestModel():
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
    TResult? Function(_AddVehicleRequestModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddVehicleRequestModel() when $default != null:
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
            @JsonKey(name: 'vehicle_name') String vehicleName,
            @JsonKey(name: 'fuel_type') String fueType,
            String year,
            @JsonKey(name: 'engine_capacity') String engineCapacity,
            String status,
            @JsonKey(name: 'plate_number') String plateNumber,
            @JsonKey(includeFromJson: false) XFile? photo)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AddVehicleRequestModel() when $default != null:
        return $default(_that.vehicleName, _that.fueType, _that.year,
            _that.engineCapacity, _that.status, _that.plateNumber, _that.photo);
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
            @JsonKey(name: 'vehicle_name') String vehicleName,
            @JsonKey(name: 'fuel_type') String fueType,
            String year,
            @JsonKey(name: 'engine_capacity') String engineCapacity,
            String status,
            @JsonKey(name: 'plate_number') String plateNumber,
            @JsonKey(includeFromJson: false) XFile? photo)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddVehicleRequestModel():
        return $default(_that.vehicleName, _that.fueType, _that.year,
            _that.engineCapacity, _that.status, _that.plateNumber, _that.photo);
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
            @JsonKey(name: 'vehicle_name') String vehicleName,
            @JsonKey(name: 'fuel_type') String fueType,
            String year,
            @JsonKey(name: 'engine_capacity') String engineCapacity,
            String status,
            @JsonKey(name: 'plate_number') String plateNumber,
            @JsonKey(includeFromJson: false) XFile? photo)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddVehicleRequestModel() when $default != null:
        return $default(_that.vehicleName, _that.fueType, _that.year,
            _that.engineCapacity, _that.status, _that.plateNumber, _that.photo);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _AddVehicleRequestModel implements AddVehicleRequestModel {
  const _AddVehicleRequestModel(
      {@JsonKey(name: 'vehicle_name') required this.vehicleName,
      @JsonKey(name: 'fuel_type') required this.fueType,
      required this.year,
      @JsonKey(name: 'engine_capacity') required this.engineCapacity,
      required this.status,
      @JsonKey(name: 'plate_number') required this.plateNumber,
      @JsonKey(includeFromJson: false) this.photo});
  factory _AddVehicleRequestModel.fromJson(Map<String, dynamic> json) =>
      _$AddVehicleRequestModelFromJson(json);

  @override
  @JsonKey(name: 'vehicle_name')
  final String vehicleName;
  @override
  @JsonKey(name: 'fuel_type')
  final String fueType;
  @override
  final String year;
  @override
  @JsonKey(name: 'engine_capacity')
  final String engineCapacity;
  @override
  final String status;
  @override
  @JsonKey(name: 'plate_number')
  final String plateNumber;
  @override
  @JsonKey(includeFromJson: false)
  final XFile? photo;

  /// Create a copy of AddVehicleRequestModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AddVehicleRequestModelCopyWith<_AddVehicleRequestModel> get copyWith =>
      __$AddVehicleRequestModelCopyWithImpl<_AddVehicleRequestModel>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AddVehicleRequestModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AddVehicleRequestModel &&
            (identical(other.vehicleName, vehicleName) ||
                other.vehicleName == vehicleName) &&
            (identical(other.fueType, fueType) || other.fueType == fueType) &&
            (identical(other.year, year) || other.year == year) &&
            (identical(other.engineCapacity, engineCapacity) ||
                other.engineCapacity == engineCapacity) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.plateNumber, plateNumber) ||
                other.plateNumber == plateNumber) &&
            (identical(other.photo, photo) || other.photo == photo));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, vehicleName, fueType, year,
      engineCapacity, status, plateNumber, photo);

  @override
  String toString() {
    return 'AddVehicleRequestModel(vehicleName: $vehicleName, fueType: $fueType, year: $year, engineCapacity: $engineCapacity, status: $status, plateNumber: $plateNumber, photo: $photo)';
  }
}

/// @nodoc
abstract mixin class _$AddVehicleRequestModelCopyWith<$Res>
    implements $AddVehicleRequestModelCopyWith<$Res> {
  factory _$AddVehicleRequestModelCopyWith(_AddVehicleRequestModel value,
          $Res Function(_AddVehicleRequestModel) _then) =
      __$AddVehicleRequestModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'vehicle_name') String vehicleName,
      @JsonKey(name: 'fuel_type') String fueType,
      String year,
      @JsonKey(name: 'engine_capacity') String engineCapacity,
      String status,
      @JsonKey(name: 'plate_number') String plateNumber,
      @JsonKey(includeFromJson: false) XFile? photo});
}

/// @nodoc
class __$AddVehicleRequestModelCopyWithImpl<$Res>
    implements _$AddVehicleRequestModelCopyWith<$Res> {
  __$AddVehicleRequestModelCopyWithImpl(this._self, this._then);

  final _AddVehicleRequestModel _self;
  final $Res Function(_AddVehicleRequestModel) _then;

  /// Create a copy of AddVehicleRequestModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? vehicleName = null,
    Object? fueType = null,
    Object? year = null,
    Object? engineCapacity = null,
    Object? status = null,
    Object? plateNumber = null,
    Object? photo = freezed,
  }) {
    return _then(_AddVehicleRequestModel(
      vehicleName: null == vehicleName
          ? _self.vehicleName
          : vehicleName // ignore: cast_nullable_to_non_nullable
              as String,
      fueType: null == fueType
          ? _self.fueType
          : fueType // ignore: cast_nullable_to_non_nullable
              as String,
      year: null == year
          ? _self.year
          : year // ignore: cast_nullable_to_non_nullable
              as String,
      engineCapacity: null == engineCapacity
          ? _self.engineCapacity
          : engineCapacity // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      plateNumber: null == plateNumber
          ? _self.plateNumber
          : plateNumber // ignore: cast_nullable_to_non_nullable
              as String,
      photo: freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as XFile?,
    ));
  }
}

// dart format on
