// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weekly_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WeeklyState {
  bool get isLoading;
  HistoryEntity? get history;
  String? get errorMessage;

  /// Create a copy of WeeklyState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $WeeklyStateCopyWith<WeeklyState> get copyWith =>
      _$WeeklyStateCopyWithImpl<WeeklyState>(this as WeeklyState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is WeeklyState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.history, history) || other.history == history) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, isLoading, history, errorMessage);

  @override
  String toString() {
    return 'WeeklyState(isLoading: $isLoading, history: $history, errorMessage: $errorMessage)';
  }
}

/// @nodoc
abstract mixin class $WeeklyStateCopyWith<$Res> {
  factory $WeeklyStateCopyWith(
          WeeklyState value, $Res Function(WeeklyState) _then) =
      _$WeeklyStateCopyWithImpl;
  @useResult
  $Res call({bool isLoading, HistoryEntity? history, String? errorMessage});
}

/// @nodoc
class _$WeeklyStateCopyWithImpl<$Res> implements $WeeklyStateCopyWith<$Res> {
  _$WeeklyStateCopyWithImpl(this._self, this._then);

  final WeeklyState _self;
  final $Res Function(WeeklyState) _then;

  /// Create a copy of WeeklyState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? history = freezed,
    Object? errorMessage = freezed,
  }) {
    return _then(_self.copyWith(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      history: freezed == history
          ? _self.history
          : history // ignore: cast_nullable_to_non_nullable
              as HistoryEntity?,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [WeeklyState].
extension WeeklyStatePatterns on WeeklyState {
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
    TResult Function(_WeeklyState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _WeeklyState() when $default != null:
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
    TResult Function(_WeeklyState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WeeklyState():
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
    TResult? Function(_WeeklyState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WeeklyState() when $default != null:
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
            bool isLoading, HistoryEntity? history, String? errorMessage)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _WeeklyState() when $default != null:
        return $default(_that.isLoading, _that.history, _that.errorMessage);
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
            bool isLoading, HistoryEntity? history, String? errorMessage)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WeeklyState():
        return $default(_that.isLoading, _that.history, _that.errorMessage);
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
            bool isLoading, HistoryEntity? history, String? errorMessage)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _WeeklyState() when $default != null:
        return $default(_that.isLoading, _that.history, _that.errorMessage);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _WeeklyState implements WeeklyState {
  const _WeeklyState({this.isLoading = false, this.history, this.errorMessage});

  @override
  @JsonKey()
  final bool isLoading;
  @override
  final HistoryEntity? history;
  @override
  final String? errorMessage;

  /// Create a copy of WeeklyState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$WeeklyStateCopyWith<_WeeklyState> get copyWith =>
      __$WeeklyStateCopyWithImpl<_WeeklyState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _WeeklyState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.history, history) || other.history == history) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, isLoading, history, errorMessage);

  @override
  String toString() {
    return 'WeeklyState(isLoading: $isLoading, history: $history, errorMessage: $errorMessage)';
  }
}

/// @nodoc
abstract mixin class _$WeeklyStateCopyWith<$Res>
    implements $WeeklyStateCopyWith<$Res> {
  factory _$WeeklyStateCopyWith(
          _WeeklyState value, $Res Function(_WeeklyState) _then) =
      __$WeeklyStateCopyWithImpl;
  @override
  @useResult
  $Res call({bool isLoading, HistoryEntity? history, String? errorMessage});
}

/// @nodoc
class __$WeeklyStateCopyWithImpl<$Res> implements _$WeeklyStateCopyWith<$Res> {
  __$WeeklyStateCopyWithImpl(this._self, this._then);

  final _WeeklyState _self;
  final $Res Function(_WeeklyState) _then;

  /// Create a copy of WeeklyState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? isLoading = null,
    Object? history = freezed,
    Object? errorMessage = freezed,
  }) {
    return _then(_WeeklyState(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      history: freezed == history
          ? _self.history
          : history // ignore: cast_nullable_to_non_nullable
              as HistoryEntity?,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
