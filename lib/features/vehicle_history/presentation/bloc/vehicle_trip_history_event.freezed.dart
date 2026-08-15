// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vehicle_trip_history_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VehicleTripHistoryEvent {
  String get vehicleId;

  /// Create a copy of VehicleTripHistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VehicleTripHistoryEventCopyWith<VehicleTripHistoryEvent> get copyWith =>
      _$VehicleTripHistoryEventCopyWithImpl<VehicleTripHistoryEvent>(
          this as VehicleTripHistoryEvent, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VehicleTripHistoryEvent &&
            (identical(other.vehicleId, vehicleId) ||
                other.vehicleId == vehicleId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, vehicleId);

  @override
  String toString() {
    return 'VehicleTripHistoryEvent(vehicleId: $vehicleId)';
  }
}

/// @nodoc
abstract mixin class $VehicleTripHistoryEventCopyWith<$Res> {
  factory $VehicleTripHistoryEventCopyWith(VehicleTripHistoryEvent value,
          $Res Function(VehicleTripHistoryEvent) _then) =
      _$VehicleTripHistoryEventCopyWithImpl;
  @useResult
  $Res call({String vehicleId});
}

/// @nodoc
class _$VehicleTripHistoryEventCopyWithImpl<$Res>
    implements $VehicleTripHistoryEventCopyWith<$Res> {
  _$VehicleTripHistoryEventCopyWithImpl(this._self, this._then);

  final VehicleTripHistoryEvent _self;
  final $Res Function(VehicleTripHistoryEvent) _then;

  /// Create a copy of VehicleTripHistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? vehicleId = null,
  }) {
    return _then(_self.copyWith(
      vehicleId: null == vehicleId
          ? _self.vehicleId
          : vehicleId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [VehicleTripHistoryEvent].
extension VehicleTripHistoryEventPatterns on VehicleTripHistoryEvent {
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
    TResult Function(_Fetch value)? fetch,
    TResult Function(_Search value)? search,
    TResult Function(_FilterDate value)? filterDate,
    TResult Function(_ClearFilters value)? clearFilters,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Fetch() when fetch != null:
        return fetch(_that);
      case _Search() when search != null:
        return search(_that);
      case _FilterDate() when filterDate != null:
        return filterDate(_that);
      case _ClearFilters() when clearFilters != null:
        return clearFilters(_that);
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
    required TResult Function(_Fetch value) fetch,
    required TResult Function(_Search value) search,
    required TResult Function(_FilterDate value) filterDate,
    required TResult Function(_ClearFilters value) clearFilters,
  }) {
    final _that = this;
    switch (_that) {
      case _Fetch():
        return fetch(_that);
      case _Search():
        return search(_that);
      case _FilterDate():
        return filterDate(_that);
      case _ClearFilters():
        return clearFilters(_that);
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
    TResult? Function(_Fetch value)? fetch,
    TResult? Function(_Search value)? search,
    TResult? Function(_FilterDate value)? filterDate,
    TResult? Function(_ClearFilters value)? clearFilters,
  }) {
    final _that = this;
    switch (_that) {
      case _Fetch() when fetch != null:
        return fetch(_that);
      case _Search() when search != null:
        return search(_that);
      case _FilterDate() when filterDate != null:
        return filterDate(_that);
      case _ClearFilters() when clearFilters != null:
        return clearFilters(_that);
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
    TResult Function(String vehicleId, int page)? fetch,
    TResult Function(String vehicleId, String query)? search,
    TResult Function(String vehicleId, DateTime? startDate, DateTime? endDate)?
        filterDate,
    TResult Function(String vehicleId)? clearFilters,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Fetch() when fetch != null:
        return fetch(_that.vehicleId, _that.page);
      case _Search() when search != null:
        return search(_that.vehicleId, _that.query);
      case _FilterDate() when filterDate != null:
        return filterDate(_that.vehicleId, _that.startDate, _that.endDate);
      case _ClearFilters() when clearFilters != null:
        return clearFilters(_that.vehicleId);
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
    required TResult Function(String vehicleId, int page) fetch,
    required TResult Function(String vehicleId, String query) search,
    required TResult Function(
            String vehicleId, DateTime? startDate, DateTime? endDate)
        filterDate,
    required TResult Function(String vehicleId) clearFilters,
  }) {
    final _that = this;
    switch (_that) {
      case _Fetch():
        return fetch(_that.vehicleId, _that.page);
      case _Search():
        return search(_that.vehicleId, _that.query);
      case _FilterDate():
        return filterDate(_that.vehicleId, _that.startDate, _that.endDate);
      case _ClearFilters():
        return clearFilters(_that.vehicleId);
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
    TResult? Function(String vehicleId, int page)? fetch,
    TResult? Function(String vehicleId, String query)? search,
    TResult? Function(String vehicleId, DateTime? startDate, DateTime? endDate)?
        filterDate,
    TResult? Function(String vehicleId)? clearFilters,
  }) {
    final _that = this;
    switch (_that) {
      case _Fetch() when fetch != null:
        return fetch(_that.vehicleId, _that.page);
      case _Search() when search != null:
        return search(_that.vehicleId, _that.query);
      case _FilterDate() when filterDate != null:
        return filterDate(_that.vehicleId, _that.startDate, _that.endDate);
      case _ClearFilters() when clearFilters != null:
        return clearFilters(_that.vehicleId);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _Fetch implements VehicleTripHistoryEvent {
  const _Fetch({required this.vehicleId, this.page = 1});

  @override
  final String vehicleId;
  @JsonKey()
  final int page;

  /// Create a copy of VehicleTripHistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$FetchCopyWith<_Fetch> get copyWith =>
      __$FetchCopyWithImpl<_Fetch>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Fetch &&
            (identical(other.vehicleId, vehicleId) ||
                other.vehicleId == vehicleId) &&
            (identical(other.page, page) || other.page == page));
  }

  @override
  int get hashCode => Object.hash(runtimeType, vehicleId, page);

  @override
  String toString() {
    return 'VehicleTripHistoryEvent.fetch(vehicleId: $vehicleId, page: $page)';
  }
}

/// @nodoc
abstract mixin class _$FetchCopyWith<$Res>
    implements $VehicleTripHistoryEventCopyWith<$Res> {
  factory _$FetchCopyWith(_Fetch value, $Res Function(_Fetch) _then) =
      __$FetchCopyWithImpl;
  @override
  @useResult
  $Res call({String vehicleId, int page});
}

/// @nodoc
class __$FetchCopyWithImpl<$Res> implements _$FetchCopyWith<$Res> {
  __$FetchCopyWithImpl(this._self, this._then);

  final _Fetch _self;
  final $Res Function(_Fetch) _then;

  /// Create a copy of VehicleTripHistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? vehicleId = null,
    Object? page = null,
  }) {
    return _then(_Fetch(
      vehicleId: null == vehicleId
          ? _self.vehicleId
          : vehicleId // ignore: cast_nullable_to_non_nullable
              as String,
      page: null == page
          ? _self.page
          : page // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _Search implements VehicleTripHistoryEvent {
  const _Search({required this.vehicleId, required this.query});

  @override
  final String vehicleId;
  final String query;

  /// Create a copy of VehicleTripHistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SearchCopyWith<_Search> get copyWith =>
      __$SearchCopyWithImpl<_Search>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Search &&
            (identical(other.vehicleId, vehicleId) ||
                other.vehicleId == vehicleId) &&
            (identical(other.query, query) || other.query == query));
  }

  @override
  int get hashCode => Object.hash(runtimeType, vehicleId, query);

  @override
  String toString() {
    return 'VehicleTripHistoryEvent.search(vehicleId: $vehicleId, query: $query)';
  }
}

/// @nodoc
abstract mixin class _$SearchCopyWith<$Res>
    implements $VehicleTripHistoryEventCopyWith<$Res> {
  factory _$SearchCopyWith(_Search value, $Res Function(_Search) _then) =
      __$SearchCopyWithImpl;
  @override
  @useResult
  $Res call({String vehicleId, String query});
}

/// @nodoc
class __$SearchCopyWithImpl<$Res> implements _$SearchCopyWith<$Res> {
  __$SearchCopyWithImpl(this._self, this._then);

  final _Search _self;
  final $Res Function(_Search) _then;

  /// Create a copy of VehicleTripHistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? vehicleId = null,
    Object? query = null,
  }) {
    return _then(_Search(
      vehicleId: null == vehicleId
          ? _self.vehicleId
          : vehicleId // ignore: cast_nullable_to_non_nullable
              as String,
      query: null == query
          ? _self.query
          : query // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _FilterDate implements VehicleTripHistoryEvent {
  const _FilterDate({required this.vehicleId, this.startDate, this.endDate});

  @override
  final String vehicleId;
  final DateTime? startDate;
  final DateTime? endDate;

  /// Create a copy of VehicleTripHistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$FilterDateCopyWith<_FilterDate> get copyWith =>
      __$FilterDateCopyWithImpl<_FilterDate>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _FilterDate &&
            (identical(other.vehicleId, vehicleId) ||
                other.vehicleId == vehicleId) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate));
  }

  @override
  int get hashCode => Object.hash(runtimeType, vehicleId, startDate, endDate);

  @override
  String toString() {
    return 'VehicleTripHistoryEvent.filterDate(vehicleId: $vehicleId, startDate: $startDate, endDate: $endDate)';
  }
}

/// @nodoc
abstract mixin class _$FilterDateCopyWith<$Res>
    implements $VehicleTripHistoryEventCopyWith<$Res> {
  factory _$FilterDateCopyWith(
          _FilterDate value, $Res Function(_FilterDate) _then) =
      __$FilterDateCopyWithImpl;
  @override
  @useResult
  $Res call({String vehicleId, DateTime? startDate, DateTime? endDate});
}

/// @nodoc
class __$FilterDateCopyWithImpl<$Res> implements _$FilterDateCopyWith<$Res> {
  __$FilterDateCopyWithImpl(this._self, this._then);

  final _FilterDate _self;
  final $Res Function(_FilterDate) _then;

  /// Create a copy of VehicleTripHistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? vehicleId = null,
    Object? startDate = freezed,
    Object? endDate = freezed,
  }) {
    return _then(_FilterDate(
      vehicleId: null == vehicleId
          ? _self.vehicleId
          : vehicleId // ignore: cast_nullable_to_non_nullable
              as String,
      startDate: freezed == startDate
          ? _self.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      endDate: freezed == endDate
          ? _self.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc

class _ClearFilters implements VehicleTripHistoryEvent {
  const _ClearFilters({required this.vehicleId});

  @override
  final String vehicleId;

  /// Create a copy of VehicleTripHistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ClearFiltersCopyWith<_ClearFilters> get copyWith =>
      __$ClearFiltersCopyWithImpl<_ClearFilters>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ClearFilters &&
            (identical(other.vehicleId, vehicleId) ||
                other.vehicleId == vehicleId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, vehicleId);

  @override
  String toString() {
    return 'VehicleTripHistoryEvent.clearFilters(vehicleId: $vehicleId)';
  }
}

/// @nodoc
abstract mixin class _$ClearFiltersCopyWith<$Res>
    implements $VehicleTripHistoryEventCopyWith<$Res> {
  factory _$ClearFiltersCopyWith(
          _ClearFilters value, $Res Function(_ClearFilters) _then) =
      __$ClearFiltersCopyWithImpl;
  @override
  @useResult
  $Res call({String vehicleId});
}

/// @nodoc
class __$ClearFiltersCopyWithImpl<$Res>
    implements _$ClearFiltersCopyWith<$Res> {
  __$ClearFiltersCopyWithImpl(this._self, this._then);

  final _ClearFilters _self;
  final $Res Function(_ClearFilters) _then;

  /// Create a copy of VehicleTripHistoryEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? vehicleId = null,
  }) {
    return _then(_ClearFilters(
      vehicleId: null == vehicleId
          ? _self.vehicleId
          : vehicleId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

// dart format on
