// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_admin_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HomeAdminEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is HomeAdminEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'HomeAdminEvent()';
  }
}

/// @nodoc
class $HomeAdminEventCopyWith<$Res> {
  $HomeAdminEventCopyWith(HomeAdminEvent _, $Res Function(HomeAdminEvent) __);
}

/// Adds pattern-matching-related methods to [HomeAdminEvent].
extension HomeAdminEventPatterns on HomeAdminEvent {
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
    TResult Function(GetDashboardData value)? getDashboardData,
    TResult Function(GetUsers value)? getUsers,
    TResult Function(SearchUsers value)? searchUsers,
    TResult Function(ChangePeriod value)? changePeriod,
    TResult Function(ChangeStatus value)? changeStatus,
    TResult Function(DeleteUser value)? deleteUser,
    TResult Function(ChangeUserRole value)? changeUserRole,
    TResult Function(GetVehicle value)? getVehicles,
    TResult Function(ChangeStatusVehicle value)? changeStatusVehicle,
    TResult Function(DeleteVehicle value)? deleteVehicle,
    TResult Function(FetchAiReport value)? fetchAiReport,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case GetDashboardData() when getDashboardData != null:
        return getDashboardData(_that);
      case GetUsers() when getUsers != null:
        return getUsers(_that);
      case SearchUsers() when searchUsers != null:
        return searchUsers(_that);
      case ChangePeriod() when changePeriod != null:
        return changePeriod(_that);
      case ChangeStatus() when changeStatus != null:
        return changeStatus(_that);
      case DeleteUser() when deleteUser != null:
        return deleteUser(_that);
      case ChangeUserRole() when changeUserRole != null:
        return changeUserRole(_that);
      case GetVehicle() when getVehicles != null:
        return getVehicles(_that);
      case ChangeStatusVehicle() when changeStatusVehicle != null:
        return changeStatusVehicle(_that);
      case DeleteVehicle() when deleteVehicle != null:
        return deleteVehicle(_that);
      case FetchAiReport() when fetchAiReport != null:
        return fetchAiReport(_that);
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
    required TResult Function(GetDashboardData value) getDashboardData,
    required TResult Function(GetUsers value) getUsers,
    required TResult Function(SearchUsers value) searchUsers,
    required TResult Function(ChangePeriod value) changePeriod,
    required TResult Function(ChangeStatus value) changeStatus,
    required TResult Function(DeleteUser value) deleteUser,
    required TResult Function(ChangeUserRole value) changeUserRole,
    required TResult Function(GetVehicle value) getVehicles,
    required TResult Function(ChangeStatusVehicle value) changeStatusVehicle,
    required TResult Function(DeleteVehicle value) deleteVehicle,
    required TResult Function(FetchAiReport value) fetchAiReport,
  }) {
    final _that = this;
    switch (_that) {
      case GetDashboardData():
        return getDashboardData(_that);
      case GetUsers():
        return getUsers(_that);
      case SearchUsers():
        return searchUsers(_that);
      case ChangePeriod():
        return changePeriod(_that);
      case ChangeStatus():
        return changeStatus(_that);
      case DeleteUser():
        return deleteUser(_that);
      case ChangeUserRole():
        return changeUserRole(_that);
      case GetVehicle():
        return getVehicles(_that);
      case ChangeStatusVehicle():
        return changeStatusVehicle(_that);
      case DeleteVehicle():
        return deleteVehicle(_that);
      case FetchAiReport():
        return fetchAiReport(_that);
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
    TResult? Function(GetDashboardData value)? getDashboardData,
    TResult? Function(GetUsers value)? getUsers,
    TResult? Function(SearchUsers value)? searchUsers,
    TResult? Function(ChangePeriod value)? changePeriod,
    TResult? Function(ChangeStatus value)? changeStatus,
    TResult? Function(DeleteUser value)? deleteUser,
    TResult? Function(ChangeUserRole value)? changeUserRole,
    TResult? Function(GetVehicle value)? getVehicles,
    TResult? Function(ChangeStatusVehicle value)? changeStatusVehicle,
    TResult? Function(DeleteVehicle value)? deleteVehicle,
    TResult? Function(FetchAiReport value)? fetchAiReport,
  }) {
    final _that = this;
    switch (_that) {
      case GetDashboardData() when getDashboardData != null:
        return getDashboardData(_that);
      case GetUsers() when getUsers != null:
        return getUsers(_that);
      case SearchUsers() when searchUsers != null:
        return searchUsers(_that);
      case ChangePeriod() when changePeriod != null:
        return changePeriod(_that);
      case ChangeStatus() when changeStatus != null:
        return changeStatus(_that);
      case DeleteUser() when deleteUser != null:
        return deleteUser(_that);
      case ChangeUserRole() when changeUserRole != null:
        return changeUserRole(_that);
      case GetVehicle() when getVehicles != null:
        return getVehicles(_that);
      case ChangeStatusVehicle() when changeStatusVehicle != null:
        return changeStatusVehicle(_that);
      case DeleteVehicle() when deleteVehicle != null:
        return deleteVehicle(_that);
      case FetchAiReport() when fetchAiReport != null:
        return fetchAiReport(_that);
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
    TResult Function(int? vehicleId)? getDashboardData,
    TResult Function(String? period, int? vehicleId, int? page)? getUsers,
    TResult Function(String query, String? period, int? vehicleId)? searchUsers,
    TResult Function(String period)? changePeriod,
    TResult Function(int id, bool isActive)? changeStatus,
    TResult Function(int id)? deleteUser,
    TResult Function(int id, String role)? changeUserRole,
    TResult Function(String? name, String? status)? getVehicles,
    TResult Function(int id, bool isActive)? changeStatusVehicle,
    TResult Function(int id)? deleteVehicle,
    TResult Function(String modelType)? fetchAiReport,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case GetDashboardData() when getDashboardData != null:
        return getDashboardData(_that.vehicleId);
      case GetUsers() when getUsers != null:
        return getUsers(_that.period, _that.vehicleId, _that.page);
      case SearchUsers() when searchUsers != null:
        return searchUsers(_that.query, _that.period, _that.vehicleId);
      case ChangePeriod() when changePeriod != null:
        return changePeriod(_that.period);
      case ChangeStatus() when changeStatus != null:
        return changeStatus(_that.id, _that.isActive);
      case DeleteUser() when deleteUser != null:
        return deleteUser(_that.id);
      case ChangeUserRole() when changeUserRole != null:
        return changeUserRole(_that.id, _that.role);
      case GetVehicle() when getVehicles != null:
        return getVehicles(_that.name, _that.status);
      case ChangeStatusVehicle() when changeStatusVehicle != null:
        return changeStatusVehicle(_that.id, _that.isActive);
      case DeleteVehicle() when deleteVehicle != null:
        return deleteVehicle(_that.id);
      case FetchAiReport() when fetchAiReport != null:
        return fetchAiReport(_that.modelType);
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
    required TResult Function(int? vehicleId) getDashboardData,
    required TResult Function(String? period, int? vehicleId, int? page)
        getUsers,
    required TResult Function(String query, String? period, int? vehicleId)
        searchUsers,
    required TResult Function(String period) changePeriod,
    required TResult Function(int id, bool isActive) changeStatus,
    required TResult Function(int id) deleteUser,
    required TResult Function(int id, String role) changeUserRole,
    required TResult Function(String? name, String? status) getVehicles,
    required TResult Function(int id, bool isActive) changeStatusVehicle,
    required TResult Function(int id) deleteVehicle,
    required TResult Function(String modelType) fetchAiReport,
  }) {
    final _that = this;
    switch (_that) {
      case GetDashboardData():
        return getDashboardData(_that.vehicleId);
      case GetUsers():
        return getUsers(_that.period, _that.vehicleId, _that.page);
      case SearchUsers():
        return searchUsers(_that.query, _that.period, _that.vehicleId);
      case ChangePeriod():
        return changePeriod(_that.period);
      case ChangeStatus():
        return changeStatus(_that.id, _that.isActive);
      case DeleteUser():
        return deleteUser(_that.id);
      case ChangeUserRole():
        return changeUserRole(_that.id, _that.role);
      case GetVehicle():
        return getVehicles(_that.name, _that.status);
      case ChangeStatusVehicle():
        return changeStatusVehicle(_that.id, _that.isActive);
      case DeleteVehicle():
        return deleteVehicle(_that.id);
      case FetchAiReport():
        return fetchAiReport(_that.modelType);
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
    TResult? Function(int? vehicleId)? getDashboardData,
    TResult? Function(String? period, int? vehicleId, int? page)? getUsers,
    TResult? Function(String query, String? period, int? vehicleId)?
        searchUsers,
    TResult? Function(String period)? changePeriod,
    TResult? Function(int id, bool isActive)? changeStatus,
    TResult? Function(int id)? deleteUser,
    TResult? Function(int id, String role)? changeUserRole,
    TResult? Function(String? name, String? status)? getVehicles,
    TResult? Function(int id, bool isActive)? changeStatusVehicle,
    TResult? Function(int id)? deleteVehicle,
    TResult? Function(String modelType)? fetchAiReport,
  }) {
    final _that = this;
    switch (_that) {
      case GetDashboardData() when getDashboardData != null:
        return getDashboardData(_that.vehicleId);
      case GetUsers() when getUsers != null:
        return getUsers(_that.period, _that.vehicleId, _that.page);
      case SearchUsers() when searchUsers != null:
        return searchUsers(_that.query, _that.period, _that.vehicleId);
      case ChangePeriod() when changePeriod != null:
        return changePeriod(_that.period);
      case ChangeStatus() when changeStatus != null:
        return changeStatus(_that.id, _that.isActive);
      case DeleteUser() when deleteUser != null:
        return deleteUser(_that.id);
      case ChangeUserRole() when changeUserRole != null:
        return changeUserRole(_that.id, _that.role);
      case GetVehicle() when getVehicles != null:
        return getVehicles(_that.name, _that.status);
      case ChangeStatusVehicle() when changeStatusVehicle != null:
        return changeStatusVehicle(_that.id, _that.isActive);
      case DeleteVehicle() when deleteVehicle != null:
        return deleteVehicle(_that.id);
      case FetchAiReport() when fetchAiReport != null:
        return fetchAiReport(_that.modelType);
      case _:
        return null;
    }
  }
}

/// @nodoc

class GetDashboardData implements HomeAdminEvent {
  const GetDashboardData({this.vehicleId});

  final int? vehicleId;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GetDashboardDataCopyWith<GetDashboardData> get copyWith =>
      _$GetDashboardDataCopyWithImpl<GetDashboardData>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GetDashboardData &&
            (identical(other.vehicleId, vehicleId) ||
                other.vehicleId == vehicleId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, vehicleId);

  @override
  String toString() {
    return 'HomeAdminEvent.getDashboardData(vehicleId: $vehicleId)';
  }
}

/// @nodoc
abstract mixin class $GetDashboardDataCopyWith<$Res>
    implements $HomeAdminEventCopyWith<$Res> {
  factory $GetDashboardDataCopyWith(
          GetDashboardData value, $Res Function(GetDashboardData) _then) =
      _$GetDashboardDataCopyWithImpl;
  @useResult
  $Res call({int? vehicleId});
}

/// @nodoc
class _$GetDashboardDataCopyWithImpl<$Res>
    implements $GetDashboardDataCopyWith<$Res> {
  _$GetDashboardDataCopyWithImpl(this._self, this._then);

  final GetDashboardData _self;
  final $Res Function(GetDashboardData) _then;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? vehicleId = freezed,
  }) {
    return _then(GetDashboardData(
      vehicleId: freezed == vehicleId
          ? _self.vehicleId
          : vehicleId // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc

class GetUsers implements HomeAdminEvent {
  const GetUsers({this.period, this.vehicleId, this.page});

  final String? period;
  final int? vehicleId;
  final int? page;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GetUsersCopyWith<GetUsers> get copyWith =>
      _$GetUsersCopyWithImpl<GetUsers>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GetUsers &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.vehicleId, vehicleId) ||
                other.vehicleId == vehicleId) &&
            (identical(other.page, page) || other.page == page));
  }

  @override
  int get hashCode => Object.hash(runtimeType, period, vehicleId, page);

  @override
  String toString() {
    return 'HomeAdminEvent.getUsers(period: $period, vehicleId: $vehicleId, page: $page)';
  }
}

/// @nodoc
abstract mixin class $GetUsersCopyWith<$Res>
    implements $HomeAdminEventCopyWith<$Res> {
  factory $GetUsersCopyWith(GetUsers value, $Res Function(GetUsers) _then) =
      _$GetUsersCopyWithImpl;
  @useResult
  $Res call({String? period, int? vehicleId, int? page});
}

/// @nodoc
class _$GetUsersCopyWithImpl<$Res> implements $GetUsersCopyWith<$Res> {
  _$GetUsersCopyWithImpl(this._self, this._then);

  final GetUsers _self;
  final $Res Function(GetUsers) _then;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? period = freezed,
    Object? vehicleId = freezed,
    Object? page = freezed,
  }) {
    return _then(GetUsers(
      period: freezed == period
          ? _self.period
          : period // ignore: cast_nullable_to_non_nullable
              as String?,
      vehicleId: freezed == vehicleId
          ? _self.vehicleId
          : vehicleId // ignore: cast_nullable_to_non_nullable
              as int?,
      page: freezed == page
          ? _self.page
          : page // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc

class SearchUsers implements HomeAdminEvent {
  const SearchUsers({required this.query, this.period, this.vehicleId});

  final String query;
  final String? period;
  final int? vehicleId;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SearchUsersCopyWith<SearchUsers> get copyWith =>
      _$SearchUsersCopyWithImpl<SearchUsers>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SearchUsers &&
            (identical(other.query, query) || other.query == query) &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.vehicleId, vehicleId) ||
                other.vehicleId == vehicleId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, query, period, vehicleId);

  @override
  String toString() {
    return 'HomeAdminEvent.searchUsers(query: $query, period: $period, vehicleId: $vehicleId)';
  }
}

/// @nodoc
abstract mixin class $SearchUsersCopyWith<$Res>
    implements $HomeAdminEventCopyWith<$Res> {
  factory $SearchUsersCopyWith(
          SearchUsers value, $Res Function(SearchUsers) _then) =
      _$SearchUsersCopyWithImpl;
  @useResult
  $Res call({String query, String? period, int? vehicleId});
}

/// @nodoc
class _$SearchUsersCopyWithImpl<$Res> implements $SearchUsersCopyWith<$Res> {
  _$SearchUsersCopyWithImpl(this._self, this._then);

  final SearchUsers _self;
  final $Res Function(SearchUsers) _then;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? query = null,
    Object? period = freezed,
    Object? vehicleId = freezed,
  }) {
    return _then(SearchUsers(
      query: null == query
          ? _self.query
          : query // ignore: cast_nullable_to_non_nullable
              as String,
      period: freezed == period
          ? _self.period
          : period // ignore: cast_nullable_to_non_nullable
              as String?,
      vehicleId: freezed == vehicleId
          ? _self.vehicleId
          : vehicleId // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc

class ChangePeriod implements HomeAdminEvent {
  const ChangePeriod({required this.period});

  final String period;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChangePeriodCopyWith<ChangePeriod> get copyWith =>
      _$ChangePeriodCopyWithImpl<ChangePeriod>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ChangePeriod &&
            (identical(other.period, period) || other.period == period));
  }

  @override
  int get hashCode => Object.hash(runtimeType, period);

  @override
  String toString() {
    return 'HomeAdminEvent.changePeriod(period: $period)';
  }
}

/// @nodoc
abstract mixin class $ChangePeriodCopyWith<$Res>
    implements $HomeAdminEventCopyWith<$Res> {
  factory $ChangePeriodCopyWith(
          ChangePeriod value, $Res Function(ChangePeriod) _then) =
      _$ChangePeriodCopyWithImpl;
  @useResult
  $Res call({String period});
}

/// @nodoc
class _$ChangePeriodCopyWithImpl<$Res> implements $ChangePeriodCopyWith<$Res> {
  _$ChangePeriodCopyWithImpl(this._self, this._then);

  final ChangePeriod _self;
  final $Res Function(ChangePeriod) _then;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? period = null,
  }) {
    return _then(ChangePeriod(
      period: null == period
          ? _self.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class ChangeStatus implements HomeAdminEvent {
  const ChangeStatus({required this.id, required this.isActive});

  final int id;
  final bool isActive;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChangeStatusCopyWith<ChangeStatus> get copyWith =>
      _$ChangeStatusCopyWithImpl<ChangeStatus>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ChangeStatus &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, isActive);

  @override
  String toString() {
    return 'HomeAdminEvent.changeStatus(id: $id, isActive: $isActive)';
  }
}

/// @nodoc
abstract mixin class $ChangeStatusCopyWith<$Res>
    implements $HomeAdminEventCopyWith<$Res> {
  factory $ChangeStatusCopyWith(
          ChangeStatus value, $Res Function(ChangeStatus) _then) =
      _$ChangeStatusCopyWithImpl;
  @useResult
  $Res call({int id, bool isActive});
}

/// @nodoc
class _$ChangeStatusCopyWithImpl<$Res> implements $ChangeStatusCopyWith<$Res> {
  _$ChangeStatusCopyWithImpl(this._self, this._then);

  final ChangeStatus _self;
  final $Res Function(ChangeStatus) _then;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? isActive = null,
  }) {
    return _then(ChangeStatus(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      isActive: null == isActive
          ? _self.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class DeleteUser implements HomeAdminEvent {
  const DeleteUser({required this.id});

  final int id;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $DeleteUserCopyWith<DeleteUser> get copyWith =>
      _$DeleteUserCopyWithImpl<DeleteUser>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DeleteUser &&
            (identical(other.id, id) || other.id == id));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id);

  @override
  String toString() {
    return 'HomeAdminEvent.deleteUser(id: $id)';
  }
}

/// @nodoc
abstract mixin class $DeleteUserCopyWith<$Res>
    implements $HomeAdminEventCopyWith<$Res> {
  factory $DeleteUserCopyWith(
          DeleteUser value, $Res Function(DeleteUser) _then) =
      _$DeleteUserCopyWithImpl;
  @useResult
  $Res call({int id});
}

/// @nodoc
class _$DeleteUserCopyWithImpl<$Res> implements $DeleteUserCopyWith<$Res> {
  _$DeleteUserCopyWithImpl(this._self, this._then);

  final DeleteUser _self;
  final $Res Function(DeleteUser) _then;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
  }) {
    return _then(DeleteUser(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class ChangeUserRole implements HomeAdminEvent {
  const ChangeUserRole({required this.id, required this.role});

  final int id;
  final String role;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChangeUserRoleCopyWith<ChangeUserRole> get copyWith =>
      _$ChangeUserRoleCopyWithImpl<ChangeUserRole>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ChangeUserRole &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.role, role) || other.role == role));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, role);

  @override
  String toString() {
    return 'HomeAdminEvent.changeUserRole(id: $id, role: $role)';
  }
}

/// @nodoc
abstract mixin class $ChangeUserRoleCopyWith<$Res>
    implements $HomeAdminEventCopyWith<$Res> {
  factory $ChangeUserRoleCopyWith(
          ChangeUserRole value, $Res Function(ChangeUserRole) _then) =
      _$ChangeUserRoleCopyWithImpl;
  @useResult
  $Res call({int id, String role});
}

/// @nodoc
class _$ChangeUserRoleCopyWithImpl<$Res>
    implements $ChangeUserRoleCopyWith<$Res> {
  _$ChangeUserRoleCopyWithImpl(this._self, this._then);

  final ChangeUserRole _self;
  final $Res Function(ChangeUserRole) _then;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? role = null,
  }) {
    return _then(ChangeUserRole(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      role: null == role
          ? _self.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class GetVehicle implements HomeAdminEvent {
  const GetVehicle({this.name, this.status});

  final String? name;
  final String? status;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GetVehicleCopyWith<GetVehicle> get copyWith =>
      _$GetVehicleCopyWithImpl<GetVehicle>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GetVehicle &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.status, status) || other.status == status));
  }

  @override
  int get hashCode => Object.hash(runtimeType, name, status);

  @override
  String toString() {
    return 'HomeAdminEvent.getVehicles(name: $name, status: $status)';
  }
}

/// @nodoc
abstract mixin class $GetVehicleCopyWith<$Res>
    implements $HomeAdminEventCopyWith<$Res> {
  factory $GetVehicleCopyWith(
          GetVehicle value, $Res Function(GetVehicle) _then) =
      _$GetVehicleCopyWithImpl;
  @useResult
  $Res call({String? name, String? status});
}

/// @nodoc
class _$GetVehicleCopyWithImpl<$Res> implements $GetVehicleCopyWith<$Res> {
  _$GetVehicleCopyWithImpl(this._self, this._then);

  final GetVehicle _self;
  final $Res Function(GetVehicle) _then;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? name = freezed,
    Object? status = freezed,
  }) {
    return _then(GetVehicle(
      name: freezed == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      status: freezed == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class ChangeStatusVehicle implements HomeAdminEvent {
  const ChangeStatusVehicle({required this.id, required this.isActive});

  final int id;
  final bool isActive;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChangeStatusVehicleCopyWith<ChangeStatusVehicle> get copyWith =>
      _$ChangeStatusVehicleCopyWithImpl<ChangeStatusVehicle>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ChangeStatusVehicle &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, isActive);

  @override
  String toString() {
    return 'HomeAdminEvent.changeStatusVehicle(id: $id, isActive: $isActive)';
  }
}

/// @nodoc
abstract mixin class $ChangeStatusVehicleCopyWith<$Res>
    implements $HomeAdminEventCopyWith<$Res> {
  factory $ChangeStatusVehicleCopyWith(
          ChangeStatusVehicle value, $Res Function(ChangeStatusVehicle) _then) =
      _$ChangeStatusVehicleCopyWithImpl;
  @useResult
  $Res call({int id, bool isActive});
}

/// @nodoc
class _$ChangeStatusVehicleCopyWithImpl<$Res>
    implements $ChangeStatusVehicleCopyWith<$Res> {
  _$ChangeStatusVehicleCopyWithImpl(this._self, this._then);

  final ChangeStatusVehicle _self;
  final $Res Function(ChangeStatusVehicle) _then;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? isActive = null,
  }) {
    return _then(ChangeStatusVehicle(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      isActive: null == isActive
          ? _self.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class DeleteVehicle implements HomeAdminEvent {
  const DeleteVehicle({required this.id});

  final int id;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $DeleteVehicleCopyWith<DeleteVehicle> get copyWith =>
      _$DeleteVehicleCopyWithImpl<DeleteVehicle>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DeleteVehicle &&
            (identical(other.id, id) || other.id == id));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id);

  @override
  String toString() {
    return 'HomeAdminEvent.deleteVehicle(id: $id)';
  }
}

/// @nodoc
abstract mixin class $DeleteVehicleCopyWith<$Res>
    implements $HomeAdminEventCopyWith<$Res> {
  factory $DeleteVehicleCopyWith(
          DeleteVehicle value, $Res Function(DeleteVehicle) _then) =
      _$DeleteVehicleCopyWithImpl;
  @useResult
  $Res call({int id});
}

/// @nodoc
class _$DeleteVehicleCopyWithImpl<$Res>
    implements $DeleteVehicleCopyWith<$Res> {
  _$DeleteVehicleCopyWithImpl(this._self, this._then);

  final DeleteVehicle _self;
  final $Res Function(DeleteVehicle) _then;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
  }) {
    return _then(DeleteVehicle(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class FetchAiReport implements HomeAdminEvent {
  const FetchAiReport({this.modelType = 'LSTM'});

  @JsonKey()
  final String modelType;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FetchAiReportCopyWith<FetchAiReport> get copyWith =>
      _$FetchAiReportCopyWithImpl<FetchAiReport>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FetchAiReport &&
            (identical(other.modelType, modelType) ||
                other.modelType == modelType));
  }

  @override
  int get hashCode => Object.hash(runtimeType, modelType);

  @override
  String toString() {
    return 'HomeAdminEvent.fetchAiReport(modelType: $modelType)';
  }
}

/// @nodoc
abstract mixin class $FetchAiReportCopyWith<$Res>
    implements $HomeAdminEventCopyWith<$Res> {
  factory $FetchAiReportCopyWith(
          FetchAiReport value, $Res Function(FetchAiReport) _then) =
      _$FetchAiReportCopyWithImpl;
  @useResult
  $Res call({String modelType});
}

/// @nodoc
class _$FetchAiReportCopyWithImpl<$Res>
    implements $FetchAiReportCopyWith<$Res> {
  _$FetchAiReportCopyWithImpl(this._self, this._then);

  final FetchAiReport _self;
  final $Res Function(FetchAiReport) _then;

  /// Create a copy of HomeAdminEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? modelType = null,
  }) {
    return _then(FetchAiReport(
      modelType: null == modelType
          ? _self.modelType
          : modelType // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

// dart format on
