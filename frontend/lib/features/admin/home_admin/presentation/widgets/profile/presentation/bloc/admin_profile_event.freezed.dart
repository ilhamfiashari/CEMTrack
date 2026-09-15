// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_profile_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AdminProfileEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is AdminProfileEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'AdminProfileEvent()';
  }
}

/// @nodoc
class $AdminProfileEventCopyWith<$Res> {
  $AdminProfileEventCopyWith(
      AdminProfileEvent _, $Res Function(AdminProfileEvent) __);
}

/// Adds pattern-matching-related methods to [AdminProfileEvent].
extension AdminProfileEventPatterns on AdminProfileEvent {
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
    TResult Function(_GetUserData value)? getUserData,
    TResult Function(_UpdateProfile value)? updateProfile,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GetUserData() when getUserData != null:
        return getUserData(_that);
      case _UpdateProfile() when updateProfile != null:
        return updateProfile(_that);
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
    required TResult Function(_GetUserData value) getUserData,
    required TResult Function(_UpdateProfile value) updateProfile,
  }) {
    final _that = this;
    switch (_that) {
      case _GetUserData():
        return getUserData(_that);
      case _UpdateProfile():
        return updateProfile(_that);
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
    TResult? Function(_GetUserData value)? getUserData,
    TResult? Function(_UpdateProfile value)? updateProfile,
  }) {
    final _that = this;
    switch (_that) {
      case _GetUserData() when getUserData != null:
        return getUserData(_that);
      case _UpdateProfile() when updateProfile != null:
        return updateProfile(_that);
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
    TResult Function()? getUserData,
    TResult Function(String name, XFile? photo, String? phone,
            String? dateOfBirth, String? gender, String? address)?
        updateProfile,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GetUserData() when getUserData != null:
        return getUserData();
      case _UpdateProfile() when updateProfile != null:
        return updateProfile(_that.name, _that.photo, _that.phone,
            _that.dateOfBirth, _that.gender, _that.address);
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
    required TResult Function() getUserData,
    required TResult Function(String name, XFile? photo, String? phone,
            String? dateOfBirth, String? gender, String? address)
        updateProfile,
  }) {
    final _that = this;
    switch (_that) {
      case _GetUserData():
        return getUserData();
      case _UpdateProfile():
        return updateProfile(_that.name, _that.photo, _that.phone,
            _that.dateOfBirth, _that.gender, _that.address);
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
    TResult? Function()? getUserData,
    TResult? Function(String name, XFile? photo, String? phone,
            String? dateOfBirth, String? gender, String? address)?
        updateProfile,
  }) {
    final _that = this;
    switch (_that) {
      case _GetUserData() when getUserData != null:
        return getUserData();
      case _UpdateProfile() when updateProfile != null:
        return updateProfile(_that.name, _that.photo, _that.phone,
            _that.dateOfBirth, _that.gender, _that.address);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _GetUserData implements AdminProfileEvent {
  const _GetUserData();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _GetUserData);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'AdminProfileEvent.getUserData()';
  }
}

/// @nodoc

class _UpdateProfile implements AdminProfileEvent {
  const _UpdateProfile(
      {required this.name,
      this.photo,
      this.phone,
      this.dateOfBirth,
      this.gender,
      this.address});

  final String name;
  final XFile? photo;
  final String? phone;
  final String? dateOfBirth;
  final String? gender;
  final String? address;

  /// Create a copy of AdminProfileEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UpdateProfileCopyWith<_UpdateProfile> get copyWith =>
      __$UpdateProfileCopyWithImpl<_UpdateProfile>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UpdateProfile &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.photo, photo) || other.photo == photo) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.dateOfBirth, dateOfBirth) ||
                other.dateOfBirth == dateOfBirth) &&
            (identical(other.gender, gender) || other.gender == gender) &&
            (identical(other.address, address) || other.address == address));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, name, photo, phone, dateOfBirth, gender, address);

  @override
  String toString() {
    return 'AdminProfileEvent.updateProfile(name: $name, photo: $photo, phone: $phone, dateOfBirth: $dateOfBirth, gender: $gender, address: $address)';
  }
}

/// @nodoc
abstract mixin class _$UpdateProfileCopyWith<$Res>
    implements $AdminProfileEventCopyWith<$Res> {
  factory _$UpdateProfileCopyWith(
          _UpdateProfile value, $Res Function(_UpdateProfile) _then) =
      __$UpdateProfileCopyWithImpl;
  @useResult
  $Res call(
      {String name,
      XFile? photo,
      String? phone,
      String? dateOfBirth,
      String? gender,
      String? address});
}

/// @nodoc
class __$UpdateProfileCopyWithImpl<$Res>
    implements _$UpdateProfileCopyWith<$Res> {
  __$UpdateProfileCopyWithImpl(this._self, this._then);

  final _UpdateProfile _self;
  final $Res Function(_UpdateProfile) _then;

  /// Create a copy of AdminProfileEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? name = null,
    Object? photo = freezed,
    Object? phone = freezed,
    Object? dateOfBirth = freezed,
    Object? gender = freezed,
    Object? address = freezed,
  }) {
    return _then(_UpdateProfile(
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      photo: freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as XFile?,
      phone: freezed == phone
          ? _self.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String?,
      dateOfBirth: freezed == dateOfBirth
          ? _self.dateOfBirth
          : dateOfBirth // ignore: cast_nullable_to_non_nullable
              as String?,
      gender: freezed == gender
          ? _self.gender
          : gender // ignore: cast_nullable_to_non_nullable
              as String?,
      address: freezed == address
          ? _self.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
