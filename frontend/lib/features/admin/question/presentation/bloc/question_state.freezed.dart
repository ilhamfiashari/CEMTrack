// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'question_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QuestionState {
  bool get isLoading;
  bool get isOrderChanged;
  bool get isQuestionAdded;
  bool get isQuestionEdited;
  bool get isQuestionDeleted;
  List<QuestionData> get list;
  String? get errorMessage;

  /// Create a copy of QuestionState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QuestionStateCopyWith<QuestionState> get copyWith =>
      _$QuestionStateCopyWithImpl<QuestionState>(
          this as QuestionState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QuestionState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isOrderChanged, isOrderChanged) ||
                other.isOrderChanged == isOrderChanged) &&
            (identical(other.isQuestionAdded, isQuestionAdded) ||
                other.isQuestionAdded == isQuestionAdded) &&
            (identical(other.isQuestionEdited, isQuestionEdited) ||
                other.isQuestionEdited == isQuestionEdited) &&
            (identical(other.isQuestionDeleted, isQuestionDeleted) ||
                other.isQuestionDeleted == isQuestionDeleted) &&
            const DeepCollectionEquality().equals(other.list, list) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      isLoading,
      isOrderChanged,
      isQuestionAdded,
      isQuestionEdited,
      isQuestionDeleted,
      const DeepCollectionEquality().hash(list),
      errorMessage);

  @override
  String toString() {
    return 'QuestionState(isLoading: $isLoading, isOrderChanged: $isOrderChanged, isQuestionAdded: $isQuestionAdded, isQuestionEdited: $isQuestionEdited, isQuestionDeleted: $isQuestionDeleted, list: $list, errorMessage: $errorMessage)';
  }
}

/// @nodoc
abstract mixin class $QuestionStateCopyWith<$Res> {
  factory $QuestionStateCopyWith(
          QuestionState value, $Res Function(QuestionState) _then) =
      _$QuestionStateCopyWithImpl;
  @useResult
  $Res call(
      {bool isLoading,
      bool isOrderChanged,
      bool isQuestionAdded,
      bool isQuestionEdited,
      bool isQuestionDeleted,
      List<QuestionData> list,
      String? errorMessage});
}

/// @nodoc
class _$QuestionStateCopyWithImpl<$Res>
    implements $QuestionStateCopyWith<$Res> {
  _$QuestionStateCopyWithImpl(this._self, this._then);

  final QuestionState _self;
  final $Res Function(QuestionState) _then;

  /// Create a copy of QuestionState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isOrderChanged = null,
    Object? isQuestionAdded = null,
    Object? isQuestionEdited = null,
    Object? isQuestionDeleted = null,
    Object? list = null,
    Object? errorMessage = freezed,
  }) {
    return _then(_self.copyWith(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isOrderChanged: null == isOrderChanged
          ? _self.isOrderChanged
          : isOrderChanged // ignore: cast_nullable_to_non_nullable
              as bool,
      isQuestionAdded: null == isQuestionAdded
          ? _self.isQuestionAdded
          : isQuestionAdded // ignore: cast_nullable_to_non_nullable
              as bool,
      isQuestionEdited: null == isQuestionEdited
          ? _self.isQuestionEdited
          : isQuestionEdited // ignore: cast_nullable_to_non_nullable
              as bool,
      isQuestionDeleted: null == isQuestionDeleted
          ? _self.isQuestionDeleted
          : isQuestionDeleted // ignore: cast_nullable_to_non_nullable
              as bool,
      list: null == list
          ? _self.list
          : list // ignore: cast_nullable_to_non_nullable
              as List<QuestionData>,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [QuestionState].
extension QuestionStatePatterns on QuestionState {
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
    TResult Function(_QuestionState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QuestionState() when $default != null:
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
    TResult Function(_QuestionState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QuestionState():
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
    TResult? Function(_QuestionState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QuestionState() when $default != null:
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
            bool isLoading,
            bool isOrderChanged,
            bool isQuestionAdded,
            bool isQuestionEdited,
            bool isQuestionDeleted,
            List<QuestionData> list,
            String? errorMessage)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _QuestionState() when $default != null:
        return $default(
            _that.isLoading,
            _that.isOrderChanged,
            _that.isQuestionAdded,
            _that.isQuestionEdited,
            _that.isQuestionDeleted,
            _that.list,
            _that.errorMessage);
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
            bool isLoading,
            bool isOrderChanged,
            bool isQuestionAdded,
            bool isQuestionEdited,
            bool isQuestionDeleted,
            List<QuestionData> list,
            String? errorMessage)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QuestionState():
        return $default(
            _that.isLoading,
            _that.isOrderChanged,
            _that.isQuestionAdded,
            _that.isQuestionEdited,
            _that.isQuestionDeleted,
            _that.list,
            _that.errorMessage);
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
            bool isLoading,
            bool isOrderChanged,
            bool isQuestionAdded,
            bool isQuestionEdited,
            bool isQuestionDeleted,
            List<QuestionData> list,
            String? errorMessage)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _QuestionState() when $default != null:
        return $default(
            _that.isLoading,
            _that.isOrderChanged,
            _that.isQuestionAdded,
            _that.isQuestionEdited,
            _that.isQuestionDeleted,
            _that.list,
            _that.errorMessage);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _QuestionState implements QuestionState {
  const _QuestionState(
      {this.isLoading = false,
      this.isOrderChanged = false,
      this.isQuestionAdded = false,
      this.isQuestionEdited = false,
      this.isQuestionDeleted = false,
      final List<QuestionData> list = const [],
      this.errorMessage})
      : _list = list;

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isOrderChanged;
  @override
  @JsonKey()
  final bool isQuestionAdded;
  @override
  @JsonKey()
  final bool isQuestionEdited;
  @override
  @JsonKey()
  final bool isQuestionDeleted;
  final List<QuestionData> _list;
  @override
  @JsonKey()
  List<QuestionData> get list {
    if (_list is EqualUnmodifiableListView) return _list;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_list);
  }

  @override
  final String? errorMessage;

  /// Create a copy of QuestionState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$QuestionStateCopyWith<_QuestionState> get copyWith =>
      __$QuestionStateCopyWithImpl<_QuestionState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _QuestionState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isOrderChanged, isOrderChanged) ||
                other.isOrderChanged == isOrderChanged) &&
            (identical(other.isQuestionAdded, isQuestionAdded) ||
                other.isQuestionAdded == isQuestionAdded) &&
            (identical(other.isQuestionEdited, isQuestionEdited) ||
                other.isQuestionEdited == isQuestionEdited) &&
            (identical(other.isQuestionDeleted, isQuestionDeleted) ||
                other.isQuestionDeleted == isQuestionDeleted) &&
            const DeepCollectionEquality().equals(other._list, _list) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      isLoading,
      isOrderChanged,
      isQuestionAdded,
      isQuestionEdited,
      isQuestionDeleted,
      const DeepCollectionEquality().hash(_list),
      errorMessage);

  @override
  String toString() {
    return 'QuestionState(isLoading: $isLoading, isOrderChanged: $isOrderChanged, isQuestionAdded: $isQuestionAdded, isQuestionEdited: $isQuestionEdited, isQuestionDeleted: $isQuestionDeleted, list: $list, errorMessage: $errorMessage)';
  }
}

/// @nodoc
abstract mixin class _$QuestionStateCopyWith<$Res>
    implements $QuestionStateCopyWith<$Res> {
  factory _$QuestionStateCopyWith(
          _QuestionState value, $Res Function(_QuestionState) _then) =
      __$QuestionStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool isOrderChanged,
      bool isQuestionAdded,
      bool isQuestionEdited,
      bool isQuestionDeleted,
      List<QuestionData> list,
      String? errorMessage});
}

/// @nodoc
class __$QuestionStateCopyWithImpl<$Res>
    implements _$QuestionStateCopyWith<$Res> {
  __$QuestionStateCopyWithImpl(this._self, this._then);

  final _QuestionState _self;
  final $Res Function(_QuestionState) _then;

  /// Create a copy of QuestionState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? isLoading = null,
    Object? isOrderChanged = null,
    Object? isQuestionAdded = null,
    Object? isQuestionEdited = null,
    Object? isQuestionDeleted = null,
    Object? list = null,
    Object? errorMessage = freezed,
  }) {
    return _then(_QuestionState(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isOrderChanged: null == isOrderChanged
          ? _self.isOrderChanged
          : isOrderChanged // ignore: cast_nullable_to_non_nullable
              as bool,
      isQuestionAdded: null == isQuestionAdded
          ? _self.isQuestionAdded
          : isQuestionAdded // ignore: cast_nullable_to_non_nullable
              as bool,
      isQuestionEdited: null == isQuestionEdited
          ? _self.isQuestionEdited
          : isQuestionEdited // ignore: cast_nullable_to_non_nullable
              as bool,
      isQuestionDeleted: null == isQuestionDeleted
          ? _self.isQuestionDeleted
          : isQuestionDeleted // ignore: cast_nullable_to_non_nullable
              as bool,
      list: null == list
          ? _self._list
          : list // ignore: cast_nullable_to_non_nullable
              as List<QuestionData>,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
