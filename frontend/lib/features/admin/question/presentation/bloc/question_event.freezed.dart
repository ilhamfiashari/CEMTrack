// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'question_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QuestionEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is QuestionEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'QuestionEvent()';
  }
}

/// @nodoc
class $QuestionEventCopyWith<$Res> {
  $QuestionEventCopyWith(QuestionEvent _, $Res Function(QuestionEvent) __);
}

/// Adds pattern-matching-related methods to [QuestionEvent].
extension QuestionEventPatterns on QuestionEvent {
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
    TResult Function(_Started value)? started,
    TResult Function(_ChangeOrder value)? changeOrder,
    TResult Function(_AddQuestion value)? addQuestion,
    TResult Function(_EditQuestion value)? editQuestion,
    TResult Function(_DeleteQuestion value)? deleteQuestion,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started(_that);
      case _ChangeOrder() when changeOrder != null:
        return changeOrder(_that);
      case _AddQuestion() when addQuestion != null:
        return addQuestion(_that);
      case _EditQuestion() when editQuestion != null:
        return editQuestion(_that);
      case _DeleteQuestion() when deleteQuestion != null:
        return deleteQuestion(_that);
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
    required TResult Function(_Started value) started,
    required TResult Function(_ChangeOrder value) changeOrder,
    required TResult Function(_AddQuestion value) addQuestion,
    required TResult Function(_EditQuestion value) editQuestion,
    required TResult Function(_DeleteQuestion value) deleteQuestion,
  }) {
    final _that = this;
    switch (_that) {
      case _Started():
        return started(_that);
      case _ChangeOrder():
        return changeOrder(_that);
      case _AddQuestion():
        return addQuestion(_that);
      case _EditQuestion():
        return editQuestion(_that);
      case _DeleteQuestion():
        return deleteQuestion(_that);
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
    TResult? Function(_Started value)? started,
    TResult? Function(_ChangeOrder value)? changeOrder,
    TResult? Function(_AddQuestion value)? addQuestion,
    TResult? Function(_EditQuestion value)? editQuestion,
    TResult? Function(_DeleteQuestion value)? deleteQuestion,
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started(_that);
      case _ChangeOrder() when changeOrder != null:
        return changeOrder(_that);
      case _AddQuestion() when addQuestion != null:
        return addQuestion(_that);
      case _EditQuestion() when editQuestion != null:
        return editQuestion(_that);
      case _DeleteQuestion() when deleteQuestion != null:
        return deleteQuestion(_that);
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
    TResult Function()? started,
    TResult Function(List<int> ids)? changeOrder,
    TResult Function(String title, String description)? addQuestion,
    TResult Function(int id, String title, String description)? editQuestion,
    TResult Function(int id)? deleteQuestion,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started();
      case _ChangeOrder() when changeOrder != null:
        return changeOrder(_that.ids);
      case _AddQuestion() when addQuestion != null:
        return addQuestion(_that.title, _that.description);
      case _EditQuestion() when editQuestion != null:
        return editQuestion(_that.id, _that.title, _that.description);
      case _DeleteQuestion() when deleteQuestion != null:
        return deleteQuestion(_that.id);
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
    required TResult Function() started,
    required TResult Function(List<int> ids) changeOrder,
    required TResult Function(String title, String description) addQuestion,
    required TResult Function(int id, String title, String description)
        editQuestion,
    required TResult Function(int id) deleteQuestion,
  }) {
    final _that = this;
    switch (_that) {
      case _Started():
        return started();
      case _ChangeOrder():
        return changeOrder(_that.ids);
      case _AddQuestion():
        return addQuestion(_that.title, _that.description);
      case _EditQuestion():
        return editQuestion(_that.id, _that.title, _that.description);
      case _DeleteQuestion():
        return deleteQuestion(_that.id);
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
    TResult? Function()? started,
    TResult? Function(List<int> ids)? changeOrder,
    TResult? Function(String title, String description)? addQuestion,
    TResult? Function(int id, String title, String description)? editQuestion,
    TResult? Function(int id)? deleteQuestion,
  }) {
    final _that = this;
    switch (_that) {
      case _Started() when started != null:
        return started();
      case _ChangeOrder() when changeOrder != null:
        return changeOrder(_that.ids);
      case _AddQuestion() when addQuestion != null:
        return addQuestion(_that.title, _that.description);
      case _EditQuestion() when editQuestion != null:
        return editQuestion(_that.id, _that.title, _that.description);
      case _DeleteQuestion() when deleteQuestion != null:
        return deleteQuestion(_that.id);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _Started implements QuestionEvent {
  const _Started();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _Started);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'QuestionEvent.started()';
  }
}

/// @nodoc

class _ChangeOrder implements QuestionEvent {
  const _ChangeOrder({required final List<int> ids}) : _ids = ids;

  final List<int> _ids;
  List<int> get ids {
    if (_ids is EqualUnmodifiableListView) return _ids;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_ids);
  }

  /// Create a copy of QuestionEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ChangeOrderCopyWith<_ChangeOrder> get copyWith =>
      __$ChangeOrderCopyWithImpl<_ChangeOrder>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ChangeOrder &&
            const DeepCollectionEquality().equals(other._ids, _ids));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_ids));

  @override
  String toString() {
    return 'QuestionEvent.changeOrder(ids: $ids)';
  }
}

/// @nodoc
abstract mixin class _$ChangeOrderCopyWith<$Res>
    implements $QuestionEventCopyWith<$Res> {
  factory _$ChangeOrderCopyWith(
          _ChangeOrder value, $Res Function(_ChangeOrder) _then) =
      __$ChangeOrderCopyWithImpl;
  @useResult
  $Res call({List<int> ids});
}

/// @nodoc
class __$ChangeOrderCopyWithImpl<$Res> implements _$ChangeOrderCopyWith<$Res> {
  __$ChangeOrderCopyWithImpl(this._self, this._then);

  final _ChangeOrder _self;
  final $Res Function(_ChangeOrder) _then;

  /// Create a copy of QuestionEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? ids = null,
  }) {
    return _then(_ChangeOrder(
      ids: null == ids
          ? _self._ids
          : ids // ignore: cast_nullable_to_non_nullable
              as List<int>,
    ));
  }
}

/// @nodoc

class _AddQuestion implements QuestionEvent {
  const _AddQuestion({required this.title, required this.description});

  final String title;
  final String description;

  /// Create a copy of QuestionEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AddQuestionCopyWith<_AddQuestion> get copyWith =>
      __$AddQuestionCopyWithImpl<_AddQuestion>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AddQuestion &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description));
  }

  @override
  int get hashCode => Object.hash(runtimeType, title, description);

  @override
  String toString() {
    return 'QuestionEvent.addQuestion(title: $title, description: $description)';
  }
}

/// @nodoc
abstract mixin class _$AddQuestionCopyWith<$Res>
    implements $QuestionEventCopyWith<$Res> {
  factory _$AddQuestionCopyWith(
          _AddQuestion value, $Res Function(_AddQuestion) _then) =
      __$AddQuestionCopyWithImpl;
  @useResult
  $Res call({String title, String description});
}

/// @nodoc
class __$AddQuestionCopyWithImpl<$Res> implements _$AddQuestionCopyWith<$Res> {
  __$AddQuestionCopyWithImpl(this._self, this._then);

  final _AddQuestion _self;
  final $Res Function(_AddQuestion) _then;

  /// Create a copy of QuestionEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? title = null,
    Object? description = null,
  }) {
    return _then(_AddQuestion(
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _EditQuestion implements QuestionEvent {
  const _EditQuestion(
      {required this.id, required this.title, required this.description});

  final int id;
  final String title;
  final String description;

  /// Create a copy of QuestionEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$EditQuestionCopyWith<_EditQuestion> get copyWith =>
      __$EditQuestionCopyWithImpl<_EditQuestion>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _EditQuestion &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, title, description);

  @override
  String toString() {
    return 'QuestionEvent.editQuestion(id: $id, title: $title, description: $description)';
  }
}

/// @nodoc
abstract mixin class _$EditQuestionCopyWith<$Res>
    implements $QuestionEventCopyWith<$Res> {
  factory _$EditQuestionCopyWith(
          _EditQuestion value, $Res Function(_EditQuestion) _then) =
      __$EditQuestionCopyWithImpl;
  @useResult
  $Res call({int id, String title, String description});
}

/// @nodoc
class __$EditQuestionCopyWithImpl<$Res>
    implements _$EditQuestionCopyWith<$Res> {
  __$EditQuestionCopyWithImpl(this._self, this._then);

  final _EditQuestion _self;
  final $Res Function(_EditQuestion) _then;

  /// Create a copy of QuestionEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
  }) {
    return _then(_EditQuestion(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _DeleteQuestion implements QuestionEvent {
  const _DeleteQuestion({required this.id});

  final int id;

  /// Create a copy of QuestionEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$DeleteQuestionCopyWith<_DeleteQuestion> get copyWith =>
      __$DeleteQuestionCopyWithImpl<_DeleteQuestion>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _DeleteQuestion &&
            (identical(other.id, id) || other.id == id));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id);

  @override
  String toString() {
    return 'QuestionEvent.deleteQuestion(id: $id)';
  }
}

/// @nodoc
abstract mixin class _$DeleteQuestionCopyWith<$Res>
    implements $QuestionEventCopyWith<$Res> {
  factory _$DeleteQuestionCopyWith(
          _DeleteQuestion value, $Res Function(_DeleteQuestion) _then) =
      __$DeleteQuestionCopyWithImpl;
  @useResult
  $Res call({int id});
}

/// @nodoc
class __$DeleteQuestionCopyWithImpl<$Res>
    implements _$DeleteQuestionCopyWith<$Res> {
  __$DeleteQuestionCopyWithImpl(this._self, this._then);

  final _DeleteQuestion _self;
  final $Res Function(_DeleteQuestion) _then;

  /// Create a copy of QuestionEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
  }) {
    return _then(_DeleteQuestion(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

// dart format on
