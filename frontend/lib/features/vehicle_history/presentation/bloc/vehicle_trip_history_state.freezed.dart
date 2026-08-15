// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vehicle_trip_history_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VehicleTripHistoryState {
  bool get isLoading;
  String get search;
  DateTime? get startDate;
  DateTime? get endDate;
  VehicleTripHistoryPageEntity get page;
  String? get errorMessage;

  /// Create a copy of VehicleTripHistoryState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VehicleTripHistoryStateCopyWith<VehicleTripHistoryState> get copyWith =>
      _$VehicleTripHistoryStateCopyWithImpl<VehicleTripHistoryState>(
          this as VehicleTripHistoryState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VehicleTripHistoryState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.search, search) || other.search == search) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.page, page) || other.page == page) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, isLoading, search, startDate, endDate, page, errorMessage);

  @override
  String toString() {
    return 'VehicleTripHistoryState(isLoading: $isLoading, search: $search, startDate: $startDate, endDate: $endDate, page: $page, errorMessage: $errorMessage)';
  }
}

/// @nodoc
abstract mixin class $VehicleTripHistoryStateCopyWith<$Res> {
  factory $VehicleTripHistoryStateCopyWith(VehicleTripHistoryState value,
          $Res Function(VehicleTripHistoryState) _then) =
      _$VehicleTripHistoryStateCopyWithImpl;
  @useResult
  $Res call(
      {bool isLoading,
      String search,
      DateTime? startDate,
      DateTime? endDate,
      VehicleTripHistoryPageEntity page,
      String? errorMessage});
}

/// @nodoc
class _$VehicleTripHistoryStateCopyWithImpl<$Res>
    implements $VehicleTripHistoryStateCopyWith<$Res> {
  _$VehicleTripHistoryStateCopyWithImpl(this._self, this._then);

  final VehicleTripHistoryState _self;
  final $Res Function(VehicleTripHistoryState) _then;

  /// Create a copy of VehicleTripHistoryState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? search = null,
    Object? startDate = freezed,
    Object? endDate = freezed,
    Object? page = null,
    Object? errorMessage = freezed,
  }) {
    return _then(_self.copyWith(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      search: null == search
          ? _self.search
          : search // ignore: cast_nullable_to_non_nullable
              as String,
      startDate: freezed == startDate
          ? _self.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      endDate: freezed == endDate
          ? _self.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      page: null == page
          ? _self.page
          : page // ignore: cast_nullable_to_non_nullable
              as VehicleTripHistoryPageEntity,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [VehicleTripHistoryState].
extension VehicleTripHistoryStatePatterns on VehicleTripHistoryState {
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
    TResult Function(_VehicleTripHistoryState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleTripHistoryState() when $default != null:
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
    TResult Function(_VehicleTripHistoryState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleTripHistoryState():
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
    TResult? Function(_VehicleTripHistoryState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleTripHistoryState() when $default != null:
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
            String search,
            DateTime? startDate,
            DateTime? endDate,
            VehicleTripHistoryPageEntity page,
            String? errorMessage)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleTripHistoryState() when $default != null:
        return $default(_that.isLoading, _that.search, _that.startDate,
            _that.endDate, _that.page, _that.errorMessage);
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
            String search,
            DateTime? startDate,
            DateTime? endDate,
            VehicleTripHistoryPageEntity page,
            String? errorMessage)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleTripHistoryState():
        return $default(_that.isLoading, _that.search, _that.startDate,
            _that.endDate, _that.page, _that.errorMessage);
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
            String search,
            DateTime? startDate,
            DateTime? endDate,
            VehicleTripHistoryPageEntity page,
            String? errorMessage)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleTripHistoryState() when $default != null:
        return $default(_that.isLoading, _that.search, _that.startDate,
            _that.endDate, _that.page, _that.errorMessage);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _VehicleTripHistoryState implements VehicleTripHistoryState {
  const _VehicleTripHistoryState(
      {this.isLoading = false,
      this.search = '',
      this.startDate,
      this.endDate,
      required this.page,
      this.errorMessage});

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final String search;
  @override
  final DateTime? startDate;
  @override
  final DateTime? endDate;
  @override
  final VehicleTripHistoryPageEntity page;
  @override
  final String? errorMessage;

  /// Create a copy of VehicleTripHistoryState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$VehicleTripHistoryStateCopyWith<_VehicleTripHistoryState> get copyWith =>
      __$VehicleTripHistoryStateCopyWithImpl<_VehicleTripHistoryState>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VehicleTripHistoryState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.search, search) || other.search == search) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.page, page) || other.page == page) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, isLoading, search, startDate, endDate, page, errorMessage);

  @override
  String toString() {
    return 'VehicleTripHistoryState(isLoading: $isLoading, search: $search, startDate: $startDate, endDate: $endDate, page: $page, errorMessage: $errorMessage)';
  }
}

/// @nodoc
abstract mixin class _$VehicleTripHistoryStateCopyWith<$Res>
    implements $VehicleTripHistoryStateCopyWith<$Res> {
  factory _$VehicleTripHistoryStateCopyWith(_VehicleTripHistoryState value,
          $Res Function(_VehicleTripHistoryState) _then) =
      __$VehicleTripHistoryStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      String search,
      DateTime? startDate,
      DateTime? endDate,
      VehicleTripHistoryPageEntity page,
      String? errorMessage});
}

/// @nodoc
class __$VehicleTripHistoryStateCopyWithImpl<$Res>
    implements _$VehicleTripHistoryStateCopyWith<$Res> {
  __$VehicleTripHistoryStateCopyWithImpl(this._self, this._then);

  final _VehicleTripHistoryState _self;
  final $Res Function(_VehicleTripHistoryState) _then;

  /// Create a copy of VehicleTripHistoryState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? isLoading = null,
    Object? search = null,
    Object? startDate = freezed,
    Object? endDate = freezed,
    Object? page = null,
    Object? errorMessage = freezed,
  }) {
    return _then(_VehicleTripHistoryState(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      search: null == search
          ? _self.search
          : search // ignore: cast_nullable_to_non_nullable
              as String,
      startDate: freezed == startDate
          ? _self.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      endDate: freezed == endDate
          ? _self.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      page: null == page
          ? _self.page
          : page // ignore: cast_nullable_to_non_nullable
              as VehicleTripHistoryPageEntity,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
