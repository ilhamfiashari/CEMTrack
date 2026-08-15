// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_admin_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HomeAdminState {
  bool get isLoading;
  bool get isLoadingUser;
  bool get isLoadingVehicle;
  bool get isLoadingAiReport;
  AdminDashboardResponse? get dashboardData;
  UserManagementResponse? get usersData;
  AdminVehicleResponseModel? get vehicleData;
  AiReportModel? get aiReportData;
  List<UserData>? get searchResults;
  String? get errorMessage; // UI Filters
  String get selectedPeriod;
  String get selectedModelType;
  int? get selectedVehicleId;

  /// Create a copy of HomeAdminState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $HomeAdminStateCopyWith<HomeAdminState> get copyWith =>
      _$HomeAdminStateCopyWithImpl<HomeAdminState>(
          this as HomeAdminState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is HomeAdminState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isLoadingUser, isLoadingUser) ||
                other.isLoadingUser == isLoadingUser) &&
            (identical(other.isLoadingVehicle, isLoadingVehicle) ||
                other.isLoadingVehicle == isLoadingVehicle) &&
            (identical(other.isLoadingAiReport, isLoadingAiReport) ||
                other.isLoadingAiReport == isLoadingAiReport) &&
            (identical(other.dashboardData, dashboardData) ||
                other.dashboardData == dashboardData) &&
            (identical(other.usersData, usersData) ||
                other.usersData == usersData) &&
            (identical(other.vehicleData, vehicleData) ||
                other.vehicleData == vehicleData) &&
            (identical(other.aiReportData, aiReportData) ||
                other.aiReportData == aiReportData) &&
            const DeepCollectionEquality()
                .equals(other.searchResults, searchResults) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.selectedPeriod, selectedPeriod) ||
                other.selectedPeriod == selectedPeriod) &&
            (identical(other.selectedModelType, selectedModelType) ||
                other.selectedModelType == selectedModelType) &&
            (identical(other.selectedVehicleId, selectedVehicleId) ||
                other.selectedVehicleId == selectedVehicleId));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      isLoading,
      isLoadingUser,
      isLoadingVehicle,
      isLoadingAiReport,
      dashboardData,
      usersData,
      vehicleData,
      aiReportData,
      const DeepCollectionEquality().hash(searchResults),
      errorMessage,
      selectedPeriod,
      selectedModelType,
      selectedVehicleId);

  @override
  String toString() {
    return 'HomeAdminState(isLoading: $isLoading, isLoadingUser: $isLoadingUser, isLoadingVehicle: $isLoadingVehicle, isLoadingAiReport: $isLoadingAiReport, dashboardData: $dashboardData, usersData: $usersData, vehicleData: $vehicleData, aiReportData: $aiReportData, searchResults: $searchResults, errorMessage: $errorMessage, selectedPeriod: $selectedPeriod, selectedModelType: $selectedModelType, selectedVehicleId: $selectedVehicleId)';
  }
}

/// @nodoc
abstract mixin class $HomeAdminStateCopyWith<$Res> {
  factory $HomeAdminStateCopyWith(
          HomeAdminState value, $Res Function(HomeAdminState) _then) =
      _$HomeAdminStateCopyWithImpl;
  @useResult
  $Res call(
      {bool isLoading,
      bool isLoadingUser,
      bool isLoadingVehicle,
      bool isLoadingAiReport,
      AdminDashboardResponse? dashboardData,
      UserManagementResponse? usersData,
      AdminVehicleResponseModel? vehicleData,
      AiReportModel? aiReportData,
      List<UserData>? searchResults,
      String? errorMessage,
      String selectedPeriod,
      String selectedModelType,
      int? selectedVehicleId});

  $AdminDashboardResponseCopyWith<$Res>? get dashboardData;
  $UserManagementResponseCopyWith<$Res>? get usersData;
  $AdminVehicleResponseModelCopyWith<$Res>? get vehicleData;
  $AiReportModelCopyWith<$Res>? get aiReportData;
}

/// @nodoc
class _$HomeAdminStateCopyWithImpl<$Res>
    implements $HomeAdminStateCopyWith<$Res> {
  _$HomeAdminStateCopyWithImpl(this._self, this._then);

  final HomeAdminState _self;
  final $Res Function(HomeAdminState) _then;

  /// Create a copy of HomeAdminState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isLoadingUser = null,
    Object? isLoadingVehicle = null,
    Object? isLoadingAiReport = null,
    Object? dashboardData = freezed,
    Object? usersData = freezed,
    Object? vehicleData = freezed,
    Object? aiReportData = freezed,
    Object? searchResults = freezed,
    Object? errorMessage = freezed,
    Object? selectedPeriod = null,
    Object? selectedModelType = null,
    Object? selectedVehicleId = freezed,
  }) {
    return _then(_self.copyWith(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingUser: null == isLoadingUser
          ? _self.isLoadingUser
          : isLoadingUser // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingVehicle: null == isLoadingVehicle
          ? _self.isLoadingVehicle
          : isLoadingVehicle // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingAiReport: null == isLoadingAiReport
          ? _self.isLoadingAiReport
          : isLoadingAiReport // ignore: cast_nullable_to_non_nullable
              as bool,
      dashboardData: freezed == dashboardData
          ? _self.dashboardData
          : dashboardData // ignore: cast_nullable_to_non_nullable
              as AdminDashboardResponse?,
      usersData: freezed == usersData
          ? _self.usersData
          : usersData // ignore: cast_nullable_to_non_nullable
              as UserManagementResponse?,
      vehicleData: freezed == vehicleData
          ? _self.vehicleData
          : vehicleData // ignore: cast_nullable_to_non_nullable
              as AdminVehicleResponseModel?,
      aiReportData: freezed == aiReportData
          ? _self.aiReportData
          : aiReportData // ignore: cast_nullable_to_non_nullable
              as AiReportModel?,
      searchResults: freezed == searchResults
          ? _self.searchResults
          : searchResults // ignore: cast_nullable_to_non_nullable
              as List<UserData>?,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedPeriod: null == selectedPeriod
          ? _self.selectedPeriod
          : selectedPeriod // ignore: cast_nullable_to_non_nullable
              as String,
      selectedModelType: null == selectedModelType
          ? _self.selectedModelType
          : selectedModelType // ignore: cast_nullable_to_non_nullable
              as String,
      selectedVehicleId: freezed == selectedVehicleId
          ? _self.selectedVehicleId
          : selectedVehicleId // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }

  /// Create a copy of HomeAdminState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AdminDashboardResponseCopyWith<$Res>? get dashboardData {
    if (_self.dashboardData == null) {
      return null;
    }

    return $AdminDashboardResponseCopyWith<$Res>(_self.dashboardData!, (value) {
      return _then(_self.copyWith(dashboardData: value));
    });
  }

  /// Create a copy of HomeAdminState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserManagementResponseCopyWith<$Res>? get usersData {
    if (_self.usersData == null) {
      return null;
    }

    return $UserManagementResponseCopyWith<$Res>(_self.usersData!, (value) {
      return _then(_self.copyWith(usersData: value));
    });
  }

  /// Create a copy of HomeAdminState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AdminVehicleResponseModelCopyWith<$Res>? get vehicleData {
    if (_self.vehicleData == null) {
      return null;
    }

    return $AdminVehicleResponseModelCopyWith<$Res>(_self.vehicleData!,
        (value) {
      return _then(_self.copyWith(vehicleData: value));
    });
  }

  /// Create a copy of HomeAdminState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AiReportModelCopyWith<$Res>? get aiReportData {
    if (_self.aiReportData == null) {
      return null;
    }

    return $AiReportModelCopyWith<$Res>(_self.aiReportData!, (value) {
      return _then(_self.copyWith(aiReportData: value));
    });
  }
}

/// Adds pattern-matching-related methods to [HomeAdminState].
extension HomeAdminStatePatterns on HomeAdminState {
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
    TResult Function(_HomeAdminState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HomeAdminState() when $default != null:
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
    TResult Function(_HomeAdminState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HomeAdminState():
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
    TResult? Function(_HomeAdminState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HomeAdminState() when $default != null:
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
            bool isLoadingUser,
            bool isLoadingVehicle,
            bool isLoadingAiReport,
            AdminDashboardResponse? dashboardData,
            UserManagementResponse? usersData,
            AdminVehicleResponseModel? vehicleData,
            AiReportModel? aiReportData,
            List<UserData>? searchResults,
            String? errorMessage,
            String selectedPeriod,
            String selectedModelType,
            int? selectedVehicleId)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HomeAdminState() when $default != null:
        return $default(
            _that.isLoading,
            _that.isLoadingUser,
            _that.isLoadingVehicle,
            _that.isLoadingAiReport,
            _that.dashboardData,
            _that.usersData,
            _that.vehicleData,
            _that.aiReportData,
            _that.searchResults,
            _that.errorMessage,
            _that.selectedPeriod,
            _that.selectedModelType,
            _that.selectedVehicleId);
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
            bool isLoadingUser,
            bool isLoadingVehicle,
            bool isLoadingAiReport,
            AdminDashboardResponse? dashboardData,
            UserManagementResponse? usersData,
            AdminVehicleResponseModel? vehicleData,
            AiReportModel? aiReportData,
            List<UserData>? searchResults,
            String? errorMessage,
            String selectedPeriod,
            String selectedModelType,
            int? selectedVehicleId)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HomeAdminState():
        return $default(
            _that.isLoading,
            _that.isLoadingUser,
            _that.isLoadingVehicle,
            _that.isLoadingAiReport,
            _that.dashboardData,
            _that.usersData,
            _that.vehicleData,
            _that.aiReportData,
            _that.searchResults,
            _that.errorMessage,
            _that.selectedPeriod,
            _that.selectedModelType,
            _that.selectedVehicleId);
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
            bool isLoadingUser,
            bool isLoadingVehicle,
            bool isLoadingAiReport,
            AdminDashboardResponse? dashboardData,
            UserManagementResponse? usersData,
            AdminVehicleResponseModel? vehicleData,
            AiReportModel? aiReportData,
            List<UserData>? searchResults,
            String? errorMessage,
            String selectedPeriod,
            String selectedModelType,
            int? selectedVehicleId)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HomeAdminState() when $default != null:
        return $default(
            _that.isLoading,
            _that.isLoadingUser,
            _that.isLoadingVehicle,
            _that.isLoadingAiReport,
            _that.dashboardData,
            _that.usersData,
            _that.vehicleData,
            _that.aiReportData,
            _that.searchResults,
            _that.errorMessage,
            _that.selectedPeriod,
            _that.selectedModelType,
            _that.selectedVehicleId);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _HomeAdminState extends HomeAdminState {
  const _HomeAdminState(
      {this.isLoading = false,
      this.isLoadingUser = false,
      this.isLoadingVehicle = false,
      this.isLoadingAiReport = false,
      this.dashboardData,
      this.usersData,
      this.vehicleData,
      this.aiReportData,
      final List<UserData>? searchResults,
      this.errorMessage,
      this.selectedPeriod = 'weekly',
      this.selectedModelType = 'LSTM',
      this.selectedVehicleId})
      : _searchResults = searchResults,
        super._();

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isLoadingUser;
  @override
  @JsonKey()
  final bool isLoadingVehicle;
  @override
  @JsonKey()
  final bool isLoadingAiReport;
  @override
  final AdminDashboardResponse? dashboardData;
  @override
  final UserManagementResponse? usersData;
  @override
  final AdminVehicleResponseModel? vehicleData;
  @override
  final AiReportModel? aiReportData;
  final List<UserData>? _searchResults;
  @override
  List<UserData>? get searchResults {
    final value = _searchResults;
    if (value == null) return null;
    if (_searchResults is EqualUnmodifiableListView) return _searchResults;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  final String? errorMessage;
// UI Filters
  @override
  @JsonKey()
  final String selectedPeriod;
  @override
  @JsonKey()
  final String selectedModelType;
  @override
  final int? selectedVehicleId;

  /// Create a copy of HomeAdminState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$HomeAdminStateCopyWith<_HomeAdminState> get copyWith =>
      __$HomeAdminStateCopyWithImpl<_HomeAdminState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _HomeAdminState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isLoadingUser, isLoadingUser) ||
                other.isLoadingUser == isLoadingUser) &&
            (identical(other.isLoadingVehicle, isLoadingVehicle) ||
                other.isLoadingVehicle == isLoadingVehicle) &&
            (identical(other.isLoadingAiReport, isLoadingAiReport) ||
                other.isLoadingAiReport == isLoadingAiReport) &&
            (identical(other.dashboardData, dashboardData) ||
                other.dashboardData == dashboardData) &&
            (identical(other.usersData, usersData) ||
                other.usersData == usersData) &&
            (identical(other.vehicleData, vehicleData) ||
                other.vehicleData == vehicleData) &&
            (identical(other.aiReportData, aiReportData) ||
                other.aiReportData == aiReportData) &&
            const DeepCollectionEquality()
                .equals(other._searchResults, _searchResults) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.selectedPeriod, selectedPeriod) ||
                other.selectedPeriod == selectedPeriod) &&
            (identical(other.selectedModelType, selectedModelType) ||
                other.selectedModelType == selectedModelType) &&
            (identical(other.selectedVehicleId, selectedVehicleId) ||
                other.selectedVehicleId == selectedVehicleId));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      isLoading,
      isLoadingUser,
      isLoadingVehicle,
      isLoadingAiReport,
      dashboardData,
      usersData,
      vehicleData,
      aiReportData,
      const DeepCollectionEquality().hash(_searchResults),
      errorMessage,
      selectedPeriod,
      selectedModelType,
      selectedVehicleId);

  @override
  String toString() {
    return 'HomeAdminState(isLoading: $isLoading, isLoadingUser: $isLoadingUser, isLoadingVehicle: $isLoadingVehicle, isLoadingAiReport: $isLoadingAiReport, dashboardData: $dashboardData, usersData: $usersData, vehicleData: $vehicleData, aiReportData: $aiReportData, searchResults: $searchResults, errorMessage: $errorMessage, selectedPeriod: $selectedPeriod, selectedModelType: $selectedModelType, selectedVehicleId: $selectedVehicleId)';
  }
}

/// @nodoc
abstract mixin class _$HomeAdminStateCopyWith<$Res>
    implements $HomeAdminStateCopyWith<$Res> {
  factory _$HomeAdminStateCopyWith(
          _HomeAdminState value, $Res Function(_HomeAdminState) _then) =
      __$HomeAdminStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool isLoadingUser,
      bool isLoadingVehicle,
      bool isLoadingAiReport,
      AdminDashboardResponse? dashboardData,
      UserManagementResponse? usersData,
      AdminVehicleResponseModel? vehicleData,
      AiReportModel? aiReportData,
      List<UserData>? searchResults,
      String? errorMessage,
      String selectedPeriod,
      String selectedModelType,
      int? selectedVehicleId});

  @override
  $AdminDashboardResponseCopyWith<$Res>? get dashboardData;
  @override
  $UserManagementResponseCopyWith<$Res>? get usersData;
  @override
  $AdminVehicleResponseModelCopyWith<$Res>? get vehicleData;
  @override
  $AiReportModelCopyWith<$Res>? get aiReportData;
}

/// @nodoc
class __$HomeAdminStateCopyWithImpl<$Res>
    implements _$HomeAdminStateCopyWith<$Res> {
  __$HomeAdminStateCopyWithImpl(this._self, this._then);

  final _HomeAdminState _self;
  final $Res Function(_HomeAdminState) _then;

  /// Create a copy of HomeAdminState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? isLoading = null,
    Object? isLoadingUser = null,
    Object? isLoadingVehicle = null,
    Object? isLoadingAiReport = null,
    Object? dashboardData = freezed,
    Object? usersData = freezed,
    Object? vehicleData = freezed,
    Object? aiReportData = freezed,
    Object? searchResults = freezed,
    Object? errorMessage = freezed,
    Object? selectedPeriod = null,
    Object? selectedModelType = null,
    Object? selectedVehicleId = freezed,
  }) {
    return _then(_HomeAdminState(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingUser: null == isLoadingUser
          ? _self.isLoadingUser
          : isLoadingUser // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingVehicle: null == isLoadingVehicle
          ? _self.isLoadingVehicle
          : isLoadingVehicle // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingAiReport: null == isLoadingAiReport
          ? _self.isLoadingAiReport
          : isLoadingAiReport // ignore: cast_nullable_to_non_nullable
              as bool,
      dashboardData: freezed == dashboardData
          ? _self.dashboardData
          : dashboardData // ignore: cast_nullable_to_non_nullable
              as AdminDashboardResponse?,
      usersData: freezed == usersData
          ? _self.usersData
          : usersData // ignore: cast_nullable_to_non_nullable
              as UserManagementResponse?,
      vehicleData: freezed == vehicleData
          ? _self.vehicleData
          : vehicleData // ignore: cast_nullable_to_non_nullable
              as AdminVehicleResponseModel?,
      aiReportData: freezed == aiReportData
          ? _self.aiReportData
          : aiReportData // ignore: cast_nullable_to_non_nullable
              as AiReportModel?,
      searchResults: freezed == searchResults
          ? _self._searchResults
          : searchResults // ignore: cast_nullable_to_non_nullable
              as List<UserData>?,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedPeriod: null == selectedPeriod
          ? _self.selectedPeriod
          : selectedPeriod // ignore: cast_nullable_to_non_nullable
              as String,
      selectedModelType: null == selectedModelType
          ? _self.selectedModelType
          : selectedModelType // ignore: cast_nullable_to_non_nullable
              as String,
      selectedVehicleId: freezed == selectedVehicleId
          ? _self.selectedVehicleId
          : selectedVehicleId // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }

  /// Create a copy of HomeAdminState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AdminDashboardResponseCopyWith<$Res>? get dashboardData {
    if (_self.dashboardData == null) {
      return null;
    }

    return $AdminDashboardResponseCopyWith<$Res>(_self.dashboardData!, (value) {
      return _then(_self.copyWith(dashboardData: value));
    });
  }

  /// Create a copy of HomeAdminState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserManagementResponseCopyWith<$Res>? get usersData {
    if (_self.usersData == null) {
      return null;
    }

    return $UserManagementResponseCopyWith<$Res>(_self.usersData!, (value) {
      return _then(_self.copyWith(usersData: value));
    });
  }

  /// Create a copy of HomeAdminState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AdminVehicleResponseModelCopyWith<$Res>? get vehicleData {
    if (_self.vehicleData == null) {
      return null;
    }

    return $AdminVehicleResponseModelCopyWith<$Res>(_self.vehicleData!,
        (value) {
      return _then(_self.copyWith(vehicleData: value));
    });
  }

  /// Create a copy of HomeAdminState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AiReportModelCopyWith<$Res>? get aiReportData {
    if (_self.aiReportData == null) {
      return null;
    }

    return $AiReportModelCopyWith<$Res>(_self.aiReportData!, (value) {
      return _then(_self.copyWith(aiReportData: value));
    });
  }
}

// dart format on
