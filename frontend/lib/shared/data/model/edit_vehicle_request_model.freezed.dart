// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'edit_vehicle_request_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EditVehicleRequestModel {
  int get id;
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

  /// Create a copy of EditVehicleRequestModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $EditVehicleRequestModelCopyWith<EditVehicleRequestModel> get copyWith =>
      _$EditVehicleRequestModelCopyWithImpl<EditVehicleRequestModel>(
          this as EditVehicleRequestModel, _$identity);

  /// Serializes this EditVehicleRequestModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is EditVehicleRequestModel &&
            (identical(other.id, id) || other.id == id) &&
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
  int get hashCode => Object.hash(runtimeType, id, vehicleName, fueType, year,
      engineCapacity, status, plateNumber, photo);

  @override
  String toString() {
    return 'EditVehicleRequestModel(id: $id, vehicleName: $vehicleName, fueType: $fueType, year: $year, engineCapacity: $engineCapacity, status: $status, plateNumber: $plateNumber, photo: $photo)';
  }
}

/// @nodoc
abstract mixin class $EditVehicleRequestModelCopyWith<$Res> {
  factory $EditVehicleRequestModelCopyWith(EditVehicleRequestModel value,
          $Res Function(EditVehicleRequestModel) _then) =
      _$EditVehicleRequestModelCopyWithImpl;
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'vehicle_name') String vehicleName,
      @JsonKey(name: 'fuel_type') String fueType,
      String year,
      @JsonKey(name: 'engine_capacity') String engineCapacity,
      String status,
      @JsonKey(name: 'plate_number') String plateNumber,
      @JsonKey(includeFromJson: false) XFile? photo});
}

/// @nodoc
class _$EditVehicleRequestModelCopyWithImpl<$Res>
    implements $EditVehicleRequestModelCopyWith<$Res> {
  _$EditVehicleRequestModelCopyWithImpl(this._self, this._then);

  final EditVehicleRequestModel _self;
  final $Res Function(EditVehicleRequestModel) _then;

  /// Create a copy of EditVehicleRequestModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? vehicleName = null,
    Object? fueType = null,
    Object? year = null,
    Object? engineCapacity = null,
    Object? status = null,
    Object? plateNumber = null,
    Object? photo = freezed,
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

/// Adds pattern-matching-related methods to [EditVehicleRequestModel].
extension EditVehicleRequestModelPatterns on EditVehicleRequestModel {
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
    TResult Function(_EditVehicleRequestModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _EditVehicleRequestModel() when $default != null:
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
    TResult Function(_EditVehicleRequestModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EditVehicleRequestModel():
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
    TResult? Function(_EditVehicleRequestModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _EditVehicleRequestModel() when $default != null:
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
      case _EditVehicleRequestModel() when $default != null:
        return $default(_that.id, _that.vehicleName, _that.fueType, _that.year,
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
            int id,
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
      case _EditVehicleRequestModel():
        return $default(_that.id, _that.vehicleName, _that.fueType, _that.year,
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
            int id,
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
      case _EditVehicleRequestModel() when $default != null:
        return $default(_that.id, _that.vehicleName, _that.fueType, _that.year,
            _that.engineCapacity, _that.status, _that.plateNumber, _that.photo);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _EditVehicleRequestModel implements EditVehicleRequestModel {
  const _EditVehicleRequestModel(
      {required this.id,
      @JsonKey(name: 'vehicle_name') required this.vehicleName,
      @JsonKey(name: 'fuel_type') required this.fueType,
      required this.year,
      @JsonKey(name: 'engine_capacity') required this.engineCapacity,
      required this.status,
      @JsonKey(name: 'plate_number') required this.plateNumber,
      @JsonKey(includeFromJson: false) this.photo});
  factory _EditVehicleRequestModel.fromJson(Map<String, dynamic> json) =>
      _$EditVehicleRequestModelFromJson(json);

  @override
  final int id;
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

  /// Create a copy of EditVehicleRequestModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$EditVehicleRequestModelCopyWith<_EditVehicleRequestModel> get copyWith =>
      __$EditVehicleRequestModelCopyWithImpl<_EditVehicleRequestModel>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$EditVehicleRequestModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _EditVehicleRequestModel &&
            (identical(other.id, id) || other.id == id) &&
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
  int get hashCode => Object.hash(runtimeType, id, vehicleName, fueType, year,
      engineCapacity, status, plateNumber, photo);

  @override
  String toString() {
    return 'EditVehicleRequestModel(id: $id, vehicleName: $vehicleName, fueType: $fueType, year: $year, engineCapacity: $engineCapacity, status: $status, plateNumber: $plateNumber, photo: $photo)';
  }
}

/// @nodoc
abstract mixin class _$EditVehicleRequestModelCopyWith<$Res>
    implements $EditVehicleRequestModelCopyWith<$Res> {
  factory _$EditVehicleRequestModelCopyWith(_EditVehicleRequestModel value,
          $Res Function(_EditVehicleRequestModel) _then) =
      __$EditVehicleRequestModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'vehicle_name') String vehicleName,
      @JsonKey(name: 'fuel_type') String fueType,
      String year,
      @JsonKey(name: 'engine_capacity') String engineCapacity,
      String status,
      @JsonKey(name: 'plate_number') String plateNumber,
      @JsonKey(includeFromJson: false) XFile? photo});
}

/// @nodoc
class __$EditVehicleRequestModelCopyWithImpl<$Res>
    implements _$EditVehicleRequestModelCopyWith<$Res> {
  __$EditVehicleRequestModelCopyWithImpl(this._self, this._then);

  final _EditVehicleRequestModel _self;
  final $Res Function(_EditVehicleRequestModel) _then;

  /// Create a copy of EditVehicleRequestModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? vehicleName = null,
    Object? fueType = null,
    Object? year = null,
    Object? engineCapacity = null,
    Object? status = null,
    Object? plateNumber = null,
    Object? photo = freezed,
  }) {
    return _then(_EditVehicleRequestModel(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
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
