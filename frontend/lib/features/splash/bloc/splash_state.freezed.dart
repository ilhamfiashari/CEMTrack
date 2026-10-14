// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'splash_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SplashState {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is SplashState);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'SplashState()';
  }
}

/// @nodoc
class $SplashStateCopyWith<$Res> {
  $SplashStateCopyWith(SplashState _, $Res Function(SplashState) __);
}

/// Adds pattern-matching-related methods to [SplashState].
extension SplashStatePatterns on SplashState {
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
    TResult Function(_Initial value)? initial,
    TResult Function(_LoggedIn value)? loggedIn,
    TResult Function(_NotLoggedIn value)? notLoggedIn,
    TResult Function(_FirstOpenApp value)? firstOpenApp,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Initial() when initial != null:
        return initial(_that);
      case _LoggedIn() when loggedIn != null:
        return loggedIn(_that);
      case _NotLoggedIn() when notLoggedIn != null:
        return notLoggedIn(_that);
      case _FirstOpenApp() when firstOpenApp != null:
        return firstOpenApp(_that);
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
    required TResult Function(_Initial value) initial,
    required TResult Function(_LoggedIn value) loggedIn,
    required TResult Function(_NotLoggedIn value) notLoggedIn,
    required TResult Function(_FirstOpenApp value) firstOpenApp,
  }) {
    final _that = this;
    switch (_that) {
      case _Initial():
        return initial(_that);
      case _LoggedIn():
        return loggedIn(_that);
      case _NotLoggedIn():
        return notLoggedIn(_that);
      case _FirstOpenApp():
        return firstOpenApp(_that);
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
    TResult? Function(_Initial value)? initial,
    TResult? Function(_LoggedIn value)? loggedIn,
    TResult? Function(_NotLoggedIn value)? notLoggedIn,
    TResult? Function(_FirstOpenApp value)? firstOpenApp,
  }) {
    final _that = this;
    switch (_that) {
      case _Initial() when initial != null:
        return initial(_that);
      case _LoggedIn() when loggedIn != null:
        return loggedIn(_that);
      case _NotLoggedIn() when notLoggedIn != null:
        return notLoggedIn(_that);
      case _FirstOpenApp() when firstOpenApp != null:
        return firstOpenApp(_that);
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
    TResult Function()? initial,
    TResult Function(String? role)? loggedIn,
    TResult Function()? notLoggedIn,
    TResult Function()? firstOpenApp,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Initial() when initial != null:
        return initial();
      case _LoggedIn() when loggedIn != null:
        return loggedIn(_that.role);
      case _NotLoggedIn() when notLoggedIn != null:
        return notLoggedIn();
      case _FirstOpenApp() when firstOpenApp != null:
        return firstOpenApp();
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
    required TResult Function() initial,
    required TResult Function(String? role) loggedIn,
    required TResult Function() notLoggedIn,
    required TResult Function() firstOpenApp,
  }) {
    final _that = this;
    switch (_that) {
      case _Initial():
        return initial();
      case _LoggedIn():
        return loggedIn(_that.role);
      case _NotLoggedIn():
        return notLoggedIn();
      case _FirstOpenApp():
        return firstOpenApp();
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
    TResult? Function()? initial,
    TResult? Function(String? role)? loggedIn,
    TResult? Function()? notLoggedIn,
    TResult? Function()? firstOpenApp,
  }) {
    final _that = this;
    switch (_that) {
      case _Initial() when initial != null:
        return initial();
      case _LoggedIn() when loggedIn != null:
        return loggedIn(_that.role);
      case _NotLoggedIn() when notLoggedIn != null:
        return notLoggedIn();
      case _FirstOpenApp() when firstOpenApp != null:
        return firstOpenApp();
      case _:
        return null;
    }
  }
}

/// @nodoc

class _Initial implements SplashState {
  const _Initial();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _Initial);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'SplashState.initial()';
  }
}

/// @nodoc

class _LoggedIn implements SplashState {
  const _LoggedIn({this.role});

  final String? role;

  /// Create a copy of SplashState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$LoggedInCopyWith<_LoggedIn> get copyWith =>
      __$LoggedInCopyWithImpl<_LoggedIn>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _LoggedIn &&
            (identical(other.role, role) || other.role == role));
  }

  @override
  int get hashCode => Object.hash(runtimeType, role);

  @override
  String toString() {
    return 'SplashState.loggedIn(role: $role)';
  }
}

/// @nodoc
abstract mixin class _$LoggedInCopyWith<$Res>
    implements $SplashStateCopyWith<$Res> {
  factory _$LoggedInCopyWith(_LoggedIn value, $Res Function(_LoggedIn) _then) =
      __$LoggedInCopyWithImpl;
  @useResult
  $Res call({String? role});
}

/// @nodoc
class __$LoggedInCopyWithImpl<$Res> implements _$LoggedInCopyWith<$Res> {
  __$LoggedInCopyWithImpl(this._self, this._then);

  final _LoggedIn _self;
  final $Res Function(_LoggedIn) _then;

  /// Create a copy of SplashState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? role = freezed,
  }) {
    return _then(_LoggedIn(
      role: freezed == role
          ? _self.role
          : role // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _NotLoggedIn implements SplashState {
  const _NotLoggedIn();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _NotLoggedIn);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'SplashState.notLoggedIn()';
  }
}

/// @nodoc

class _FirstOpenApp implements SplashState {
  const _FirstOpenApp();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _FirstOpenApp);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'SplashState.firstOpenApp()';
  }
}

// dart format on
