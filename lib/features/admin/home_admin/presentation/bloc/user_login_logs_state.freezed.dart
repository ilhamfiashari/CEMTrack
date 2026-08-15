// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_login_logs_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserLoginLogsState {
  bool get isLoading;
  String? get errorMessage;
  LoginLogPageEntity get page;

  /// Create a copy of UserLoginLogsState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserLoginLogsStateCopyWith<UserLoginLogsState> get copyWith =>
      _$UserLoginLogsStateCopyWithImpl<UserLoginLogsState>(
          this as UserLoginLogsState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserLoginLogsState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.page, page) || other.page == page));
  }

  @override
  int get hashCode => Object.hash(runtimeType, isLoading, errorMessage, page);

  @override
  String toString() {
    return 'UserLoginLogsState(isLoading: $isLoading, errorMessage: $errorMessage, page: $page)';
  }
}

/// @nodoc
abstract mixin class $UserLoginLogsStateCopyWith<$Res> {
  factory $UserLoginLogsStateCopyWith(
          UserLoginLogsState value, $Res Function(UserLoginLogsState) _then) =
      _$UserLoginLogsStateCopyWithImpl;
  @useResult
  $Res call({bool isLoading, String? errorMessage, LoginLogPageEntity page});
}

/// @nodoc
class _$UserLoginLogsStateCopyWithImpl<$Res>
    implements $UserLoginLogsStateCopyWith<$Res> {
  _$UserLoginLogsStateCopyWithImpl(this._self, this._then);

  final UserLoginLogsState _self;
  final $Res Function(UserLoginLogsState) _then;

  /// Create a copy of UserLoginLogsState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? errorMessage = freezed,
    Object? page = null,
  }) {
    return _then(_self.copyWith(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      page: null == page
          ? _self.page
          : page // ignore: cast_nullable_to_non_nullable
              as LoginLogPageEntity,
    ));
  }
}

/// Adds pattern-matching-related methods to [UserLoginLogsState].
extension UserLoginLogsStatePatterns on UserLoginLogsState {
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
    TResult Function(_UserLoginLogsState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserLoginLogsState() when $default != null:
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
    TResult Function(_UserLoginLogsState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserLoginLogsState():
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
    TResult? Function(_UserLoginLogsState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserLoginLogsState() when $default != null:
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
            bool isLoading, String? errorMessage, LoginLogPageEntity page)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserLoginLogsState() when $default != null:
        return $default(_that.isLoading, _that.errorMessage, _that.page);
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
            bool isLoading, String? errorMessage, LoginLogPageEntity page)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserLoginLogsState():
        return $default(_that.isLoading, _that.errorMessage, _that.page);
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
            bool isLoading, String? errorMessage, LoginLogPageEntity page)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserLoginLogsState() when $default != null:
        return $default(_that.isLoading, _that.errorMessage, _that.page);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _UserLoginLogsState implements UserLoginLogsState {
  const _UserLoginLogsState(
      {this.isLoading = false, this.errorMessage, required this.page});

  @override
  @JsonKey()
  final bool isLoading;
  @override
  final String? errorMessage;
  @override
  final LoginLogPageEntity page;

  /// Create a copy of UserLoginLogsState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UserLoginLogsStateCopyWith<_UserLoginLogsState> get copyWith =>
      __$UserLoginLogsStateCopyWithImpl<_UserLoginLogsState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UserLoginLogsState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.page, page) || other.page == page));
  }

  @override
  int get hashCode => Object.hash(runtimeType, isLoading, errorMessage, page);

  @override
  String toString() {
    return 'UserLoginLogsState(isLoading: $isLoading, errorMessage: $errorMessage, page: $page)';
  }
}

/// @nodoc
abstract mixin class _$UserLoginLogsStateCopyWith<$Res>
    implements $UserLoginLogsStateCopyWith<$Res> {
  factory _$UserLoginLogsStateCopyWith(
          _UserLoginLogsState value, $Res Function(_UserLoginLogsState) _then) =
      __$UserLoginLogsStateCopyWithImpl;
  @override
  @useResult
  $Res call({bool isLoading, String? errorMessage, LoginLogPageEntity page});
}

/// @nodoc
class __$UserLoginLogsStateCopyWithImpl<$Res>
    implements _$UserLoginLogsStateCopyWith<$Res> {
  __$UserLoginLogsStateCopyWithImpl(this._self, this._then);

  final _UserLoginLogsState _self;
  final $Res Function(_UserLoginLogsState) _then;

  /// Create a copy of UserLoginLogsState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? isLoading = null,
    Object? errorMessage = freezed,
    Object? page = null,
  }) {
    return _then(_UserLoginLogsState(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      page: null == page
          ? _self.page
          : page // ignore: cast_nullable_to_non_nullable
              as LoginLogPageEntity,
    ));
  }
}

// dart format on
