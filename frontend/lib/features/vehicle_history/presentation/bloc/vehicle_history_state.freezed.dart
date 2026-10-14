// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vehicle_history_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VehicleHistoryState {
  bool get isLoading;
  bool get isLoadingFilter;
  String get selectedPeriod;
  String? get startDate;
  String? get endDate;
  VehicleHistorySummaryEntity get summaryData;
  String? get errorMessage;

  /// Create a copy of VehicleHistoryState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VehicleHistoryStateCopyWith<VehicleHistoryState> get copyWith =>
      _$VehicleHistoryStateCopyWithImpl<VehicleHistoryState>(
          this as VehicleHistoryState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VehicleHistoryState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isLoadingFilter, isLoadingFilter) ||
                other.isLoadingFilter == isLoadingFilter) &&
            (identical(other.selectedPeriod, selectedPeriod) ||
                other.selectedPeriod == selectedPeriod) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.summaryData, summaryData) ||
                other.summaryData == summaryData) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode => Object.hash(runtimeType, isLoading, isLoadingFilter,
      selectedPeriod, startDate, endDate, summaryData, errorMessage);

  @override
  String toString() {
    return 'VehicleHistoryState(isLoading: $isLoading, isLoadingFilter: $isLoadingFilter, selectedPeriod: $selectedPeriod, startDate: $startDate, endDate: $endDate, summaryData: $summaryData, errorMessage: $errorMessage)';
  }
}

/// @nodoc
abstract mixin class $VehicleHistoryStateCopyWith<$Res> {
  factory $VehicleHistoryStateCopyWith(
          VehicleHistoryState value, $Res Function(VehicleHistoryState) _then) =
      _$VehicleHistoryStateCopyWithImpl;
  @useResult
  $Res call(
      {bool isLoading,
      bool isLoadingFilter,
      String selectedPeriod,
      String? startDate,
      String? endDate,
      VehicleHistorySummaryEntity summaryData,
      String? errorMessage});

  $VehicleHistorySummaryEntityCopyWith<$Res> get summaryData;
}

/// @nodoc
class _$VehicleHistoryStateCopyWithImpl<$Res>
    implements $VehicleHistoryStateCopyWith<$Res> {
  _$VehicleHistoryStateCopyWithImpl(this._self, this._then);

  final VehicleHistoryState _self;
  final $Res Function(VehicleHistoryState) _then;

  /// Create a copy of VehicleHistoryState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isLoadingFilter = null,
    Object? selectedPeriod = null,
    Object? startDate = freezed,
    Object? endDate = freezed,
    Object? summaryData = null,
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
      selectedPeriod: null == selectedPeriod
          ? _self.selectedPeriod
          : selectedPeriod // ignore: cast_nullable_to_non_nullable
              as String,
      startDate: freezed == startDate
          ? _self.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as String?,
      endDate: freezed == endDate
          ? _self.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as String?,
      summaryData: null == summaryData
          ? _self.summaryData
          : summaryData // ignore: cast_nullable_to_non_nullable
              as VehicleHistorySummaryEntity,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of VehicleHistoryState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VehicleHistorySummaryEntityCopyWith<$Res> get summaryData {
    return $VehicleHistorySummaryEntityCopyWith<$Res>(_self.summaryData,
        (value) {
      return _then(_self.copyWith(summaryData: value));
    });
  }
}

/// Adds pattern-matching-related methods to [VehicleHistoryState].
extension VehicleHistoryStatePatterns on VehicleHistoryState {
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
    TResult Function(_VehicleHistoryState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleHistoryState() when $default != null:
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
    TResult Function(_VehicleHistoryState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleHistoryState():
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
    TResult? Function(_VehicleHistoryState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleHistoryState() when $default != null:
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
            String selectedPeriod,
            String? startDate,
            String? endDate,
            VehicleHistorySummaryEntity summaryData,
            String? errorMessage)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _VehicleHistoryState() when $default != null:
        return $default(
            _that.isLoading,
            _that.isLoadingFilter,
            _that.selectedPeriod,
            _that.startDate,
            _that.endDate,
            _that.summaryData,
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
            String selectedPeriod,
            String? startDate,
            String? endDate,
            VehicleHistorySummaryEntity summaryData,
            String? errorMessage)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleHistoryState():
        return $default(
            _that.isLoading,
            _that.isLoadingFilter,
            _that.selectedPeriod,
            _that.startDate,
            _that.endDate,
            _that.summaryData,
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
            String selectedPeriod,
            String? startDate,
            String? endDate,
            VehicleHistorySummaryEntity summaryData,
            String? errorMessage)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _VehicleHistoryState() when $default != null:
        return $default(
            _that.isLoading,
            _that.isLoadingFilter,
            _that.selectedPeriod,
            _that.startDate,
            _that.endDate,
            _that.summaryData,
            _that.errorMessage);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _VehicleHistoryState implements VehicleHistoryState {
  const _VehicleHistoryState(
      {this.isLoading = false,
      this.isLoadingFilter = false,
      this.selectedPeriod = 'weekly',
      this.startDate = null,
      this.endDate = null,
      required this.summaryData,
      this.errorMessage});

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isLoadingFilter;
  @override
  @JsonKey()
  final String selectedPeriod;
  @override
  @JsonKey()
  final String? startDate;
  @override
  @JsonKey()
  final String? endDate;
  @override
  final VehicleHistorySummaryEntity summaryData;
  @override
  final String? errorMessage;

  /// Create a copy of VehicleHistoryState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$VehicleHistoryStateCopyWith<_VehicleHistoryState> get copyWith =>
      __$VehicleHistoryStateCopyWithImpl<_VehicleHistoryState>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VehicleHistoryState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isLoadingFilter, isLoadingFilter) ||
                other.isLoadingFilter == isLoadingFilter) &&
            (identical(other.selectedPeriod, selectedPeriod) ||
                other.selectedPeriod == selectedPeriod) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.summaryData, summaryData) ||
                other.summaryData == summaryData) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode => Object.hash(runtimeType, isLoading, isLoadingFilter,
      selectedPeriod, startDate, endDate, summaryData, errorMessage);

  @override
  String toString() {
    return 'VehicleHistoryState(isLoading: $isLoading, isLoadingFilter: $isLoadingFilter, selectedPeriod: $selectedPeriod, startDate: $startDate, endDate: $endDate, summaryData: $summaryData, errorMessage: $errorMessage)';
  }
}

/// @nodoc
abstract mixin class _$VehicleHistoryStateCopyWith<$Res>
    implements $VehicleHistoryStateCopyWith<$Res> {
  factory _$VehicleHistoryStateCopyWith(_VehicleHistoryState value,
          $Res Function(_VehicleHistoryState) _then) =
      __$VehicleHistoryStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool isLoadingFilter,
      String selectedPeriod,
      String? startDate,
      String? endDate,
      VehicleHistorySummaryEntity summaryData,
      String? errorMessage});

  @override
  $VehicleHistorySummaryEntityCopyWith<$Res> get summaryData;
}

/// @nodoc
class __$VehicleHistoryStateCopyWithImpl<$Res>
    implements _$VehicleHistoryStateCopyWith<$Res> {
  __$VehicleHistoryStateCopyWithImpl(this._self, this._then);

  final _VehicleHistoryState _self;
  final $Res Function(_VehicleHistoryState) _then;

  /// Create a copy of VehicleHistoryState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? isLoading = null,
    Object? isLoadingFilter = null,
    Object? selectedPeriod = null,
    Object? startDate = freezed,
    Object? endDate = freezed,
    Object? summaryData = null,
    Object? errorMessage = freezed,
  }) {
    return _then(_VehicleHistoryState(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingFilter: null == isLoadingFilter
          ? _self.isLoadingFilter
          : isLoadingFilter // ignore: cast_nullable_to_non_nullable
              as bool,
      selectedPeriod: null == selectedPeriod
          ? _self.selectedPeriod
          : selectedPeriod // ignore: cast_nullable_to_non_nullable
              as String,
      startDate: freezed == startDate
          ? _self.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as String?,
      endDate: freezed == endDate
          ? _self.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as String?,
      summaryData: null == summaryData
          ? _self.summaryData
          : summaryData // ignore: cast_nullable_to_non_nullable
              as VehicleHistorySummaryEntity,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of VehicleHistoryState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VehicleHistorySummaryEntityCopyWith<$Res> get summaryData {
    return $VehicleHistorySummaryEntityCopyWith<$Res>(_self.summaryData,
        (value) {
      return _then(_self.copyWith(summaryData: value));
    });
  }
}

// dart format on
