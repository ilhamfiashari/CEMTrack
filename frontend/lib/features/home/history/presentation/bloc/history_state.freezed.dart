// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'history_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HistoryState {
  bool get isLoading;
  bool get isLoadingFilter;
  bool get isDeleteSuccess;
  HistoryEntity? get history;
  HistoryRecapEntity? get recap;
  List<VehicleRecapEntity>? get vehicles;
  TrendRecapEntity? get trends;
  String? get errorMessage;

  /// Create a copy of HistoryState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $HistoryStateCopyWith<HistoryState> get copyWith =>
      _$HistoryStateCopyWithImpl<HistoryState>(
          this as HistoryState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is HistoryState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isLoadingFilter, isLoadingFilter) ||
                other.isLoadingFilter == isLoadingFilter) &&
            (identical(other.isDeleteSuccess, isDeleteSuccess) ||
                other.isDeleteSuccess == isDeleteSuccess) &&
            (identical(other.history, history) || other.history == history) &&
            (identical(other.recap, recap) || other.recap == recap) &&
            const DeepCollectionEquality().equals(other.vehicles, vehicles) &&
            (identical(other.trends, trends) || other.trends == trends) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      isLoading,
      isLoadingFilter,
      isDeleteSuccess,
      history,
      recap,
      const DeepCollectionEquality().hash(vehicles),
      trends,
      errorMessage);

  @override
  String toString() {
    return 'HistoryState(isLoading: $isLoading, isLoadingFilter: $isLoadingFilter, isDeleteSuccess: $isDeleteSuccess, history: $history, recap: $recap, vehicles: $vehicles, trends: $trends, errorMessage: $errorMessage)';
  }
}

/// @nodoc
abstract mixin class $HistoryStateCopyWith<$Res> {
  factory $HistoryStateCopyWith(
          HistoryState value, $Res Function(HistoryState) _then) =
      _$HistoryStateCopyWithImpl;
  @useResult
  $Res call(
      {bool isLoading,
      bool isLoadingFilter,
      bool isDeleteSuccess,
      HistoryEntity? history,
      HistoryRecapEntity? recap,
      List<VehicleRecapEntity>? vehicles,
      TrendRecapEntity? trends,
      String? errorMessage});
}

/// @nodoc
class _$HistoryStateCopyWithImpl<$Res> implements $HistoryStateCopyWith<$Res> {
  _$HistoryStateCopyWithImpl(this._self, this._then);

  final HistoryState _self;
  final $Res Function(HistoryState) _then;

  /// Create a copy of HistoryState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isLoadingFilter = null,
    Object? isDeleteSuccess = null,
    Object? history = freezed,
    Object? recap = freezed,
    Object? vehicles = freezed,
    Object? trends = freezed,
    Object? errorMessage = freezed,
  }) {
    return _then(_self.copyWith(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingFilter: null == isLoadingFilter
          ? _self.isLoadingFilter
          : isLoadingFilter // ignore: cast_nullable_to_non_nullable
              as bool,
      isDeleteSuccess: null == isDeleteSuccess
          ? _self.isDeleteSuccess
          : isDeleteSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      history: freezed == history
          ? _self.history
          : history // ignore: cast_nullable_to_non_nullable
              as HistoryEntity?,
      recap: freezed == recap
          ? _self.recap
          : recap // ignore: cast_nullable_to_non_nullable
              as HistoryRecapEntity?,
      vehicles: freezed == vehicles
          ? _self.vehicles
          : vehicles // ignore: cast_nullable_to_non_nullable
              as List<VehicleRecapEntity>?,
      trends: freezed == trends
          ? _self.trends
          : trends // ignore: cast_nullable_to_non_nullable
              as TrendRecapEntity?,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [HistoryState].
extension HistoryStatePatterns on HistoryState {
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
    TResult Function(_HistoryState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HistoryState() when $default != null:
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
    TResult Function(_HistoryState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryState():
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
    TResult? Function(_HistoryState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryState() when $default != null:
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
            bool isLoadingFilter,
            bool isDeleteSuccess,
            HistoryEntity? history,
            HistoryRecapEntity? recap,
            List<VehicleRecapEntity>? vehicles,
            TrendRecapEntity? trends,
            String? errorMessage)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HistoryState() when $default != null:
        return $default(
            _that.isLoading,
            _that.isLoadingFilter,
            _that.isDeleteSuccess,
            _that.history,
            _that.recap,
            _that.vehicles,
            _that.trends,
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
            bool isLoadingFilter,
            bool isDeleteSuccess,
            HistoryEntity? history,
            HistoryRecapEntity? recap,
            List<VehicleRecapEntity>? vehicles,
            TrendRecapEntity? trends,
            String? errorMessage)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryState():
        return $default(
            _that.isLoading,
            _that.isLoadingFilter,
            _that.isDeleteSuccess,
            _that.history,
            _that.recap,
            _that.vehicles,
            _that.trends,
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
            bool isLoadingFilter,
            bool isDeleteSuccess,
            HistoryEntity? history,
            HistoryRecapEntity? recap,
            List<VehicleRecapEntity>? vehicles,
            TrendRecapEntity? trends,
            String? errorMessage)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryState() when $default != null:
        return $default(
            _that.isLoading,
            _that.isLoadingFilter,
            _that.isDeleteSuccess,
            _that.history,
            _that.recap,
            _that.vehicles,
            _that.trends,
            _that.errorMessage);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _HistoryState implements HistoryState {
  const _HistoryState(
      {this.isLoading = false,
      this.isLoadingFilter = false,
      this.isDeleteSuccess = false,
      this.history,
      this.recap,
      final List<VehicleRecapEntity>? vehicles,
      this.trends,
      this.errorMessage})
      : _vehicles = vehicles;

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isLoadingFilter;
  @override
  @JsonKey()
  final bool isDeleteSuccess;
  @override
  final HistoryEntity? history;
  @override
  final HistoryRecapEntity? recap;
  final List<VehicleRecapEntity>? _vehicles;
  @override
  List<VehicleRecapEntity>? get vehicles {
    final value = _vehicles;
    if (value == null) return null;
    if (_vehicles is EqualUnmodifiableListView) return _vehicles;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  final TrendRecapEntity? trends;
  @override
  final String? errorMessage;

  /// Create a copy of HistoryState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$HistoryStateCopyWith<_HistoryState> get copyWith =>
      __$HistoryStateCopyWithImpl<_HistoryState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _HistoryState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isLoadingFilter, isLoadingFilter) ||
                other.isLoadingFilter == isLoadingFilter) &&
            (identical(other.isDeleteSuccess, isDeleteSuccess) ||
                other.isDeleteSuccess == isDeleteSuccess) &&
            (identical(other.history, history) || other.history == history) &&
            (identical(other.recap, recap) || other.recap == recap) &&
            const DeepCollectionEquality().equals(other._vehicles, _vehicles) &&
            (identical(other.trends, trends) || other.trends == trends) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      isLoading,
      isLoadingFilter,
      isDeleteSuccess,
      history,
      recap,
      const DeepCollectionEquality().hash(_vehicles),
      trends,
      errorMessage);

  @override
  String toString() {
    return 'HistoryState(isLoading: $isLoading, isLoadingFilter: $isLoadingFilter, isDeleteSuccess: $isDeleteSuccess, history: $history, recap: $recap, vehicles: $vehicles, trends: $trends, errorMessage: $errorMessage)';
  }
}

/// @nodoc
abstract mixin class _$HistoryStateCopyWith<$Res>
    implements $HistoryStateCopyWith<$Res> {
  factory _$HistoryStateCopyWith(
          _HistoryState value, $Res Function(_HistoryState) _then) =
      __$HistoryStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool isLoadingFilter,
      bool isDeleteSuccess,
      HistoryEntity? history,
      HistoryRecapEntity? recap,
      List<VehicleRecapEntity>? vehicles,
      TrendRecapEntity? trends,
      String? errorMessage});
}

/// @nodoc
class __$HistoryStateCopyWithImpl<$Res>
    implements _$HistoryStateCopyWith<$Res> {
  __$HistoryStateCopyWithImpl(this._self, this._then);

  final _HistoryState _self;
  final $Res Function(_HistoryState) _then;

  /// Create a copy of HistoryState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? isLoading = null,
    Object? isLoadingFilter = null,
    Object? isDeleteSuccess = null,
    Object? history = freezed,
    Object? recap = freezed,
    Object? vehicles = freezed,
    Object? trends = freezed,
    Object? errorMessage = freezed,
  }) {
    return _then(_HistoryState(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingFilter: null == isLoadingFilter
          ? _self.isLoadingFilter
          : isLoadingFilter // ignore: cast_nullable_to_non_nullable
              as bool,
      isDeleteSuccess: null == isDeleteSuccess
          ? _self.isDeleteSuccess
          : isDeleteSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      history: freezed == history
          ? _self.history
          : history // ignore: cast_nullable_to_non_nullable
              as HistoryEntity?,
      recap: freezed == recap
          ? _self.recap
          : recap // ignore: cast_nullable_to_non_nullable
              as HistoryRecapEntity?,
      vehicles: freezed == vehicles
          ? _self._vehicles
          : vehicles // ignore: cast_nullable_to_non_nullable
              as List<VehicleRecapEntity>?,
      trends: freezed == trends
          ? _self.trends
          : trends // ignore: cast_nullable_to_non_nullable
              as TrendRecapEntity?,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
