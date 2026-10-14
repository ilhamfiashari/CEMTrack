// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vehicle_detail_response_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VehicleDetailResponseModel {
  bool get success;
  String get message;
  VehicleDetailData? get data;

  /// Create a copy of VehicleDetailResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VehicleDetailResponseModelCopyWith<VehicleDetailResponseModel>
      get copyWith =>
          _$VehicleDetailResponseModelCopyWithImpl<VehicleDetailResponseModel>(
              this as VehicleDetailResponseModel, _$identity);

  /// Serializes this VehicleDetailResponseModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VehicleDetailResponseModel &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.data, data) || other.data == data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, success, message, data);

  @override
  String toString() {
    return 'VehicleDetailResponseModel(success: $success, message: $message, data: $data)';
  }
}

/// @nodoc
abstract mixin class $VehicleDetailResponseModelCopyWith<$Res> {
  factory $VehicleDetailResponseModelCopyWith(VehicleDetailResponseModel value,
          $Res Function(VehicleDetailResponseModel) _then) =
      _$VehicleDetailResponseModelCopyWithImpl;
  @useResult
  $Res call({bool success, String message, VehicleDetailData? data});

  $VehicleDetailDataCopyWith<$Res>? get data;
}

/// @nodoc
class _$VehicleDetailResponseModelCopyWithImpl<$Res>
    implements $VehicleDetailResponseModelCopyWith<$Res> {
  _$VehicleDetailResponseModelCopyWithImpl(this._self, this._then);

  final VehicleDetailResponseModel _self;
  final $Res Function(VehicleDetailResponseModel) _then;

  /// Create a copy of VehicleDetailResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = freezed,
  }) {
    return _then(_self.copyWith(
      success: null == success
          ? _self.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      data: freezed == data
          ? _self.data
          : data // ignore: cast_nullable_to_non_nullable
              as VehicleDetailData?,
    ));
  }

  /// Create a copy of VehicleDetailResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VehicleDetailDataCopyWith<$Res>? get data {
    if (_self.data == null) {
      return null;
    }

    return $VehicleDetailDataCopyWith<$Res>(_self.data!, (value) {
      return _then(_self.copyWith(data: value));
    });
  }
}

/// Adds pattern-matching-related methods to [VehicleDetailResponseModel].
extension VehicleDetailResponseModelPatterns on VehicleDetailResponseModel {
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
    TResult Function(_VehicleDetailResponseModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleDetailResponseModel() when $default != null:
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
    TResult Function(_VehicleDetailResponseModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleDetailResponseModel():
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
    TResult? Function(_VehicleDetailResponseModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleDetailResponseModel() when $default != null:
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
    TResult Function(bool success, String message, VehicleDetailData? data)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleDetailResponseModel() when $default != null:
        return $default(_that.success, _that.message, _that.data);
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
    TResult Function(bool success, String message, VehicleDetailData? data)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleDetailResponseModel():
        return $default(_that.success, _that.message, _that.data);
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
    TResult? Function(bool success, String message, VehicleDetailData? data)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleDetailResponseModel() when $default != null:
        return $default(_that.success, _that.message, _that.data);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _VehicleDetailResponseModel implements VehicleDetailResponseModel {
  const _VehicleDetailResponseModel(
      {required this.success, required this.message, required this.data});
  factory _VehicleDetailResponseModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleDetailResponseModelFromJson(json);

  @override
  final bool success;
  @override
  final String message;
  @override
  final VehicleDetailData? data;

  /// Create a copy of VehicleDetailResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$VehicleDetailResponseModelCopyWith<_VehicleDetailResponseModel>
      get copyWith => __$VehicleDetailResponseModelCopyWithImpl<
          _VehicleDetailResponseModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$VehicleDetailResponseModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VehicleDetailResponseModel &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.data, data) || other.data == data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, success, message, data);

  @override
  String toString() {
    return 'VehicleDetailResponseModel(success: $success, message: $message, data: $data)';
  }
}

/// @nodoc
abstract mixin class _$VehicleDetailResponseModelCopyWith<$Res>
    implements $VehicleDetailResponseModelCopyWith<$Res> {
  factory _$VehicleDetailResponseModelCopyWith(
          _VehicleDetailResponseModel value,
          $Res Function(_VehicleDetailResponseModel) _then) =
      __$VehicleDetailResponseModelCopyWithImpl;
  @override
  @useResult
  $Res call({bool success, String message, VehicleDetailData? data});

  @override
  $VehicleDetailDataCopyWith<$Res>? get data;
}

/// @nodoc
class __$VehicleDetailResponseModelCopyWithImpl<$Res>
    implements _$VehicleDetailResponseModelCopyWith<$Res> {
  __$VehicleDetailResponseModelCopyWithImpl(this._self, this._then);

  final _VehicleDetailResponseModel _self;
  final $Res Function(_VehicleDetailResponseModel) _then;

  /// Create a copy of VehicleDetailResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? data = freezed,
  }) {
    return _then(_VehicleDetailResponseModel(
      success: null == success
          ? _self.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      data: freezed == data
          ? _self.data
          : data // ignore: cast_nullable_to_non_nullable
              as VehicleDetailData?,
    ));
  }

  /// Create a copy of VehicleDetailResponseModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VehicleDetailDataCopyWith<$Res>? get data {
    if (_self.data == null) {
      return null;
    }

    return $VehicleDetailDataCopyWith<$Res>(_self.data!, (value) {
      return _then(_self.copyWith(data: value));
    });
  }
}

/// @nodoc
mixin _$VehicleDetailData {
  int get id;
  @JsonKey(name: 'user_id')
  int get userId;
  @JsonKey(name: 'vehicle_name')
  String get vehicleName;
  @JsonKey(name: 'fuel_type')
  String get fuelType;
  int get year;
  @JsonKey(name: 'engine_capacity')
  int get engineCapacity;
  String get status;
  @JsonKey(name: 'plate_number')
  String get plateNumber;
  String? get photo;

  /// Create a copy of VehicleDetailData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VehicleDetailDataCopyWith<VehicleDetailData> get copyWith =>
      _$VehicleDetailDataCopyWithImpl<VehicleDetailData>(
          this as VehicleDetailData, _$identity);

  /// Serializes this VehicleDetailData to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VehicleDetailData &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.vehicleName, vehicleName) ||
                other.vehicleName == vehicleName) &&
            (identical(other.fuelType, fuelType) ||
                other.fuelType == fuelType) &&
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
  int get hashCode => Object.hash(runtimeType, id, userId, vehicleName,
      fuelType, year, engineCapacity, status, plateNumber, photo);

  @override
  String toString() {
    return 'VehicleDetailData(id: $id, userId: $userId, vehicleName: $vehicleName, fuelType: $fuelType, year: $year, engineCapacity: $engineCapacity, status: $status, plateNumber: $plateNumber, photo: $photo)';
  }
}

/// @nodoc
abstract mixin class $VehicleDetailDataCopyWith<$Res> {
  factory $VehicleDetailDataCopyWith(
          VehicleDetailData value, $Res Function(VehicleDetailData) _then) =
      _$VehicleDetailDataCopyWithImpl;
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'user_id') int userId,
      @JsonKey(name: 'vehicle_name') String vehicleName,
      @JsonKey(name: 'fuel_type') String fuelType,
      int year,
      @JsonKey(name: 'engine_capacity') int engineCapacity,
      String status,
      @JsonKey(name: 'plate_number') String plateNumber,
      String? photo});
}

/// @nodoc
class _$VehicleDetailDataCopyWithImpl<$Res>
    implements $VehicleDetailDataCopyWith<$Res> {
  _$VehicleDetailDataCopyWithImpl(this._self, this._then);

  final VehicleDetailData _self;
  final $Res Function(VehicleDetailData) _then;

  /// Create a copy of VehicleDetailData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? vehicleName = null,
    Object? fuelType = null,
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
      userId: null == userId
          ? _self.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as int,
      vehicleName: null == vehicleName
          ? _self.vehicleName
          : vehicleName // ignore: cast_nullable_to_non_nullable
              as String,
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
      photo: freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [VehicleDetailData].
extension VehicleDetailDataPatterns on VehicleDetailData {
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
    TResult Function(_VehicleDetailData value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleDetailData() when $default != null:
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
    TResult Function(_VehicleDetailData value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleDetailData():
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
    TResult? Function(_VehicleDetailData value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleDetailData() when $default != null:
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
            @JsonKey(name: 'user_id') int userId,
            @JsonKey(name: 'vehicle_name') String vehicleName,
            @JsonKey(name: 'fuel_type') String fuelType,
            int year,
            @JsonKey(name: 'engine_capacity') int engineCapacity,
            String status,
            @JsonKey(name: 'plate_number') String plateNumber,
            String? photo)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleDetailData() when $default != null:
        return $default(
            _that.id,
            _that.userId,
            _that.vehicleName,
            _that.fuelType,
            _that.year,
            _that.engineCapacity,
            _that.status,
            _that.plateNumber,
            _that.photo);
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
            @JsonKey(name: 'user_id') int userId,
            @JsonKey(name: 'vehicle_name') String vehicleName,
            @JsonKey(name: 'fuel_type') String fuelType,
            int year,
            @JsonKey(name: 'engine_capacity') int engineCapacity,
            String status,
            @JsonKey(name: 'plate_number') String plateNumber,
            String? photo)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleDetailData():
        return $default(
            _that.id,
            _that.userId,
            _that.vehicleName,
            _that.fuelType,
            _that.year,
            _that.engineCapacity,
            _that.status,
            _that.plateNumber,
            _that.photo);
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
            @JsonKey(name: 'user_id') int userId,
            @JsonKey(name: 'vehicle_name') String vehicleName,
            @JsonKey(name: 'fuel_type') String fuelType,
            int year,
            @JsonKey(name: 'engine_capacity') int engineCapacity,
            String status,
            @JsonKey(name: 'plate_number') String plateNumber,
            String? photo)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleDetailData() when $default != null:
        return $default(
            _that.id,
            _that.userId,
            _that.vehicleName,
            _that.fuelType,
            _that.year,
            _that.engineCapacity,
            _that.status,
            _that.plateNumber,
            _that.photo);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _VehicleDetailData implements VehicleDetailData {
  const _VehicleDetailData(
      {required this.id,
      @JsonKey(name: 'user_id') required this.userId,
      @JsonKey(name: 'vehicle_name') required this.vehicleName,
      @JsonKey(name: 'fuel_type') required this.fuelType,
      required this.year,
      @JsonKey(name: 'engine_capacity') required this.engineCapacity,
      required this.status,
      @JsonKey(name: 'plate_number') required this.plateNumber,
      required this.photo});
  factory _VehicleDetailData.fromJson(Map<String, dynamic> json) =>
      _$VehicleDetailDataFromJson(json);

  @override
  final int id;
  @override
  @JsonKey(name: 'user_id')
  final int userId;
  @override
  @JsonKey(name: 'vehicle_name')
  final String vehicleName;
  @override
  @JsonKey(name: 'fuel_type')
  final String fuelType;
  @override
  final int year;
  @override
  @JsonKey(name: 'engine_capacity')
  final int engineCapacity;
  @override
  final String status;
  @override
  @JsonKey(name: 'plate_number')
  final String plateNumber;
  @override
  final String? photo;

  /// Create a copy of VehicleDetailData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$VehicleDetailDataCopyWith<_VehicleDetailData> get copyWith =>
      __$VehicleDetailDataCopyWithImpl<_VehicleDetailData>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$VehicleDetailDataToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VehicleDetailData &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.vehicleName, vehicleName) ||
                other.vehicleName == vehicleName) &&
            (identical(other.fuelType, fuelType) ||
                other.fuelType == fuelType) &&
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
  int get hashCode => Object.hash(runtimeType, id, userId, vehicleName,
      fuelType, year, engineCapacity, status, plateNumber, photo);

  @override
  String toString() {
    return 'VehicleDetailData(id: $id, userId: $userId, vehicleName: $vehicleName, fuelType: $fuelType, year: $year, engineCapacity: $engineCapacity, status: $status, plateNumber: $plateNumber, photo: $photo)';
  }
}

/// @nodoc
abstract mixin class _$VehicleDetailDataCopyWith<$Res>
    implements $VehicleDetailDataCopyWith<$Res> {
  factory _$VehicleDetailDataCopyWith(
          _VehicleDetailData value, $Res Function(_VehicleDetailData) _then) =
      __$VehicleDetailDataCopyWithImpl;
  @override
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'user_id') int userId,
      @JsonKey(name: 'vehicle_name') String vehicleName,
      @JsonKey(name: 'fuel_type') String fuelType,
      int year,
      @JsonKey(name: 'engine_capacity') int engineCapacity,
      String status,
      @JsonKey(name: 'plate_number') String plateNumber,
      String? photo});
}

/// @nodoc
class __$VehicleDetailDataCopyWithImpl<$Res>
    implements _$VehicleDetailDataCopyWith<$Res> {
  __$VehicleDetailDataCopyWithImpl(this._self, this._then);

  final _VehicleDetailData _self;
  final $Res Function(_VehicleDetailData) _then;

  /// Create a copy of VehicleDetailData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? vehicleName = null,
    Object? fuelType = null,
    Object? year = null,
    Object? engineCapacity = null,
    Object? status = null,
    Object? plateNumber = null,
    Object? photo = freezed,
  }) {
    return _then(_VehicleDetailData(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      userId: null == userId
          ? _self.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as int,
      vehicleName: null == vehicleName
          ? _self.vehicleName
          : vehicleName // ignore: cast_nullable_to_non_nullable
              as String,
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
      photo: freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
