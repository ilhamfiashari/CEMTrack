// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_profile_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AdminProfileState {
  bool get isLoading;
  bool get isProfileUpdated;
  UserEntity? get userData;
  String? get errorMessasge;

  /// Create a copy of AdminProfileState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AdminProfileStateCopyWith<AdminProfileState> get copyWith =>
      _$AdminProfileStateCopyWithImpl<AdminProfileState>(
          this as AdminProfileState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AdminProfileState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isProfileUpdated, isProfileUpdated) ||
                other.isProfileUpdated == isProfileUpdated) &&
            (identical(other.userData, userData) ||
                other.userData == userData) &&
            (identical(other.errorMessasge, errorMessasge) ||
                other.errorMessasge == errorMessasge));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, isLoading, isProfileUpdated, userData, errorMessasge);

  @override
  String toString() {
    return 'AdminProfileState(isLoading: $isLoading, isProfileUpdated: $isProfileUpdated, userData: $userData, errorMessasge: $errorMessasge)';
  }
}

/// @nodoc
abstract mixin class $AdminProfileStateCopyWith<$Res> {
  factory $AdminProfileStateCopyWith(
          AdminProfileState value, $Res Function(AdminProfileState) _then) =
      _$AdminProfileStateCopyWithImpl;
  @useResult
  $Res call(
      {bool isLoading,
      bool isProfileUpdated,
      UserEntity? userData,
      String? errorMessasge});
}

/// @nodoc
class _$AdminProfileStateCopyWithImpl<$Res>
    implements $AdminProfileStateCopyWith<$Res> {
  _$AdminProfileStateCopyWithImpl(this._self, this._then);

  final AdminProfileState _self;
  final $Res Function(AdminProfileState) _then;

  /// Create a copy of AdminProfileState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isProfileUpdated = null,
    Object? userData = freezed,
    Object? errorMessasge = freezed,
  }) {
    return _then(_self.copyWith(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isProfileUpdated: null == isProfileUpdated
          ? _self.isProfileUpdated
          : isProfileUpdated // ignore: cast_nullable_to_non_nullable
              as bool,
      userData: freezed == userData
          ? _self.userData
          : userData // ignore: cast_nullable_to_non_nullable
              as UserEntity?,
      errorMessasge: freezed == errorMessasge
          ? _self.errorMessasge
          : errorMessasge // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [AdminProfileState].
extension AdminProfileStatePatterns on AdminProfileState {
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
    TResult Function(_AdminProfileState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AdminProfileState() when $default != null:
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
    TResult Function(_AdminProfileState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AdminProfileState():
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
    TResult? Function(_AdminProfileState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AdminProfileState() when $default != null:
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
    TResult Function(bool isLoading, bool isProfileUpdated,
            UserEntity? userData, String? errorMessasge)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AdminProfileState() when $default != null:
        return $default(_that.isLoading, _that.isProfileUpdated, _that.userData,
            _that.errorMessasge);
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
    TResult Function(bool isLoading, bool isProfileUpdated,
            UserEntity? userData, String? errorMessasge)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AdminProfileState():
        return $default(_that.isLoading, _that.isProfileUpdated, _that.userData,
            _that.errorMessasge);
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
    TResult? Function(bool isLoading, bool isProfileUpdated,
            UserEntity? userData, String? errorMessasge)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AdminProfileState() when $default != null:
        return $default(_that.isLoading, _that.isProfileUpdated, _that.userData,
            _that.errorMessasge);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _AdminProfileState implements AdminProfileState {
  const _AdminProfileState(
      {this.isLoading = false,
      this.isProfileUpdated = false,
      this.userData,
      this.errorMessasge});

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isProfileUpdated;
  @override
  final UserEntity? userData;
  @override
  final String? errorMessasge;

  /// Create a copy of AdminProfileState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AdminProfileStateCopyWith<_AdminProfileState> get copyWith =>
      __$AdminProfileStateCopyWithImpl<_AdminProfileState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AdminProfileState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isProfileUpdated, isProfileUpdated) ||
                other.isProfileUpdated == isProfileUpdated) &&
            (identical(other.userData, userData) ||
                other.userData == userData) &&
            (identical(other.errorMessasge, errorMessasge) ||
                other.errorMessasge == errorMessasge));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, isLoading, isProfileUpdated, userData, errorMessasge);

  @override
  String toString() {
    return 'AdminProfileState(isLoading: $isLoading, isProfileUpdated: $isProfileUpdated, userData: $userData, errorMessasge: $errorMessasge)';
  }
}

/// @nodoc
abstract mixin class _$AdminProfileStateCopyWith<$Res>
    implements $AdminProfileStateCopyWith<$Res> {
  factory _$AdminProfileStateCopyWith(
          _AdminProfileState value, $Res Function(_AdminProfileState) _then) =
      __$AdminProfileStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool isProfileUpdated,
      UserEntity? userData,
      String? errorMessasge});
}

/// @nodoc
class __$AdminProfileStateCopyWithImpl<$Res>
    implements _$AdminProfileStateCopyWith<$Res> {
  __$AdminProfileStateCopyWithImpl(this._self, this._then);

  final _AdminProfileState _self;
  final $Res Function(_AdminProfileState) _then;

  /// Create a copy of AdminProfileState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? isLoading = null,
    Object? isProfileUpdated = null,
    Object? userData = freezed,
    Object? errorMessasge = freezed,
  }) {
    return _then(_AdminProfileState(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isProfileUpdated: null == isProfileUpdated
          ? _self.isProfileUpdated
          : isProfileUpdated // ignore: cast_nullable_to_non_nullable
              as bool,
      userData: freezed == userData
          ? _self.userData
          : userData // ignore: cast_nullable_to_non_nullable
              as UserEntity?,
      errorMessasge: freezed == errorMessasge
          ? _self.errorMessasge
          : errorMessasge // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
