// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'edit_vehicle_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EditVehicleEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is EditVehicleEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'EditVehicleEvent()';
  }
}

/// @nodoc
class $EditVehicleEventCopyWith<$Res> {
  $EditVehicleEventCopyWith(
      EditVehicleEvent _, $Res Function(EditVehicleEvent) __);
}

/// Adds pattern-matching-related methods to [EditVehicleEvent].
extension EditVehicleEventPatterns on EditVehicleEvent {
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
  TResult maybeMap<TResult extends Object?>({
    TResult Function(FetchVehicle value)? fetchVehicle,
    TResult Function(EditVehicle value)? editVehicle,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case FetchVehicle() when fetchVehicle != null:
        return fetchVehicle(_that);
      case EditVehicle() when editVehicle != null:
        return editVehicle(_that);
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
  TResult map<TResult extends Object?>({
    required TResult Function(FetchVehicle value) fetchVehicle,
    required TResult Function(EditVehicle value) editVehicle,
  }) {
    final _that = this;
    switch (_that) {
      case FetchVehicle():
        return fetchVehicle(_that);
      case EditVehicle():
        return editVehicle(_that);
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
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(FetchVehicle value)? fetchVehicle,
    TResult? Function(EditVehicle value)? editVehicle,
  }) {
    final _that = this;
    switch (_that) {
      case FetchVehicle() when fetchVehicle != null:
        return fetchVehicle(_that);
      case EditVehicle() when editVehicle != null:
        return editVehicle(_that);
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
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int vehicleId)? fetchVehicle,
    TResult Function(EditVehicleRequestModel request)? editVehicle,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case FetchVehicle() when fetchVehicle != null:
        return fetchVehicle(_that.vehicleId);
      case EditVehicle() when editVehicle != null:
        return editVehicle(_that.request);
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
  TResult when<TResult extends Object?>({
    required TResult Function(int vehicleId) fetchVehicle,
    required TResult Function(EditVehicleRequestModel request) editVehicle,
  }) {
    final _that = this;
    switch (_that) {
      case FetchVehicle():
        return fetchVehicle(_that.vehicleId);
      case EditVehicle():
        return editVehicle(_that.request);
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
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int vehicleId)? fetchVehicle,
    TResult? Function(EditVehicleRequestModel request)? editVehicle,
  }) {
    final _that = this;
    switch (_that) {
      case FetchVehicle() when fetchVehicle != null:
        return fetchVehicle(_that.vehicleId);
      case EditVehicle() when editVehicle != null:
        return editVehicle(_that.request);
      case _:
        return null;
    }
  }
}

/// @nodoc

class FetchVehicle implements EditVehicleEvent {
  const FetchVehicle({required this.vehicleId});

  final int vehicleId;

  /// Create a copy of EditVehicleEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FetchVehicleCopyWith<FetchVehicle> get copyWith =>
      _$FetchVehicleCopyWithImpl<FetchVehicle>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FetchVehicle &&
            (identical(other.vehicleId, vehicleId) ||
                other.vehicleId == vehicleId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, vehicleId);

  @override
  String toString() {
    return 'EditVehicleEvent.fetchVehicle(vehicleId: $vehicleId)';
  }
}

/// @nodoc
abstract mixin class $FetchVehicleCopyWith<$Res>
    implements $EditVehicleEventCopyWith<$Res> {
  factory $FetchVehicleCopyWith(
          FetchVehicle value, $Res Function(FetchVehicle) _then) =
      _$FetchVehicleCopyWithImpl;
  @useResult
  $Res call({int vehicleId});
}

/// @nodoc
class _$FetchVehicleCopyWithImpl<$Res> implements $FetchVehicleCopyWith<$Res> {
  _$FetchVehicleCopyWithImpl(this._self, this._then);

  final FetchVehicle _self;
  final $Res Function(FetchVehicle) _then;

  /// Create a copy of EditVehicleEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? vehicleId = null,
  }) {
    return _then(FetchVehicle(
      vehicleId: null == vehicleId
          ? _self.vehicleId
          : vehicleId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class EditVehicle implements EditVehicleEvent {
  const EditVehicle({required this.request});

  final EditVehicleRequestModel request;

  /// Create a copy of EditVehicleEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $EditVehicleCopyWith<EditVehicle> get copyWith =>
      _$EditVehicleCopyWithImpl<EditVehicle>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is EditVehicle &&
            (identical(other.request, request) || other.request == request));
  }

  @override
  int get hashCode => Object.hash(runtimeType, request);

  @override
  String toString() {
    return 'EditVehicleEvent.editVehicle(request: $request)';
  }
}

/// @nodoc
abstract mixin class $EditVehicleCopyWith<$Res>
    implements $EditVehicleEventCopyWith<$Res> {
  factory $EditVehicleCopyWith(
          EditVehicle value, $Res Function(EditVehicle) _then) =
      _$EditVehicleCopyWithImpl;
  @useResult
  $Res call({EditVehicleRequestModel request});

  $EditVehicleRequestModelCopyWith<$Res> get request;
}

/// @nodoc
class _$EditVehicleCopyWithImpl<$Res> implements $EditVehicleCopyWith<$Res> {
  _$EditVehicleCopyWithImpl(this._self, this._then);

  final EditVehicle _self;
  final $Res Function(EditVehicle) _then;

  /// Create a copy of EditVehicleEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? request = null,
  }) {
    return _then(EditVehicle(
      request: null == request
          ? _self.request
          : request // ignore: cast_nullable_to_non_nullable
              as EditVehicleRequestModel,
    ));
  }

  /// Create a copy of EditVehicleEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $EditVehicleRequestModelCopyWith<$Res> get request {
    return $EditVehicleRequestModelCopyWith<$Res>(_self.request, (value) {
      return _then(_self.copyWith(request: value));
    });
  }
}

// dart format on
