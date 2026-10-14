// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'login_log_response_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LoginLogModel {
  int get id;
  @JsonKey(name: 'ip_address')
  String? get ipAddress;
  String? get location;
  @JsonKey(name: 'user_agent')
  String? get userAgent;
  @JsonKey(name: 'logged_in_at_label')
  String get loggedInAtLabel;

  /// Create a copy of LoginLogModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $LoginLogModelCopyWith<LoginLogModel> get copyWith =>
      _$LoginLogModelCopyWithImpl<LoginLogModel>(
          this as LoginLogModel, _$identity);

  /// Serializes this LoginLogModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LoginLogModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.ipAddress, ipAddress) ||
                other.ipAddress == ipAddress) &&
            (identical(other.location, location) ||
                other.location == location) &&
            (identical(other.userAgent, userAgent) ||
                other.userAgent == userAgent) &&
            (identical(other.loggedInAtLabel, loggedInAtLabel) ||
                other.loggedInAtLabel == loggedInAtLabel));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, id, ipAddress, location, userAgent, loggedInAtLabel);

  @override
  String toString() {
    return 'LoginLogModel(id: $id, ipAddress: $ipAddress, location: $location, userAgent: $userAgent, loggedInAtLabel: $loggedInAtLabel)';
  }
}

/// @nodoc
abstract mixin class $LoginLogModelCopyWith<$Res> {
  factory $LoginLogModelCopyWith(
          LoginLogModel value, $Res Function(LoginLogModel) _then) =
      _$LoginLogModelCopyWithImpl;
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'ip_address') String? ipAddress,
      String? location,
      @JsonKey(name: 'user_agent') String? userAgent,
      @JsonKey(name: 'logged_in_at_label') String loggedInAtLabel});
}

/// @nodoc
class _$LoginLogModelCopyWithImpl<$Res>
    implements $LoginLogModelCopyWith<$Res> {
  _$LoginLogModelCopyWithImpl(this._self, this._then);

  final LoginLogModel _self;
  final $Res Function(LoginLogModel) _then;

  /// Create a copy of LoginLogModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? ipAddress = freezed,
    Object? location = freezed,
    Object? userAgent = freezed,
    Object? loggedInAtLabel = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      ipAddress: freezed == ipAddress
          ? _self.ipAddress
          : ipAddress // ignore: cast_nullable_to_non_nullable
              as String?,
      location: freezed == location
          ? _self.location
          : location // ignore: cast_nullable_to_non_nullable
              as String?,
      userAgent: freezed == userAgent
          ? _self.userAgent
          : userAgent // ignore: cast_nullable_to_non_nullable
              as String?,
      loggedInAtLabel: null == loggedInAtLabel
          ? _self.loggedInAtLabel
          : loggedInAtLabel // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [LoginLogModel].
extension LoginLogModelPatterns on LoginLogModel {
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
    TResult Function(_LoginLogModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _LoginLogModel() when $default != null:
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
    TResult Function(_LoginLogModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LoginLogModel():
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
    TResult? Function(_LoginLogModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LoginLogModel() when $default != null:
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
            int id,
            @JsonKey(name: 'ip_address') String? ipAddress,
            String? location,
            @JsonKey(name: 'user_agent') String? userAgent,
            @JsonKey(name: 'logged_in_at_label') String loggedInAtLabel)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _LoginLogModel() when $default != null:
        return $default(_that.id, _that.ipAddress, _that.location,
            _that.userAgent, _that.loggedInAtLabel);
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
            int id,
            @JsonKey(name: 'ip_address') String? ipAddress,
            String? location,
            @JsonKey(name: 'user_agent') String? userAgent,
            @JsonKey(name: 'logged_in_at_label') String loggedInAtLabel)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LoginLogModel():
        return $default(_that.id, _that.ipAddress, _that.location,
            _that.userAgent, _that.loggedInAtLabel);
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
            int id,
            @JsonKey(name: 'ip_address') String? ipAddress,
            String? location,
            @JsonKey(name: 'user_agent') String? userAgent,
            @JsonKey(name: 'logged_in_at_label') String loggedInAtLabel)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LoginLogModel() when $default != null:
        return $default(_that.id, _that.ipAddress, _that.location,
            _that.userAgent, _that.loggedInAtLabel);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _LoginLogModel extends LoginLogModel {
  const _LoginLogModel(
      {required this.id,
      @JsonKey(name: 'ip_address') this.ipAddress,
      this.location,
      @JsonKey(name: 'user_agent') this.userAgent,
      @JsonKey(name: 'logged_in_at_label') required this.loggedInAtLabel})
      : super._();
  factory _LoginLogModel.fromJson(Map<String, dynamic> json) =>
      _$LoginLogModelFromJson(json);

  @override
  final int id;
  @override
  @JsonKey(name: 'ip_address')
  final String? ipAddress;
  @override
  final String? location;
  @override
  @JsonKey(name: 'user_agent')
  final String? userAgent;
  @override
  @JsonKey(name: 'logged_in_at_label')
  final String loggedInAtLabel;

  /// Create a copy of LoginLogModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$LoginLogModelCopyWith<_LoginLogModel> get copyWith =>
      __$LoginLogModelCopyWithImpl<_LoginLogModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$LoginLogModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _LoginLogModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.ipAddress, ipAddress) ||
                other.ipAddress == ipAddress) &&
            (identical(other.location, location) ||
                other.location == location) &&
            (identical(other.userAgent, userAgent) ||
                other.userAgent == userAgent) &&
            (identical(other.loggedInAtLabel, loggedInAtLabel) ||
                other.loggedInAtLabel == loggedInAtLabel));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, id, ipAddress, location, userAgent, loggedInAtLabel);

  @override
  String toString() {
    return 'LoginLogModel(id: $id, ipAddress: $ipAddress, location: $location, userAgent: $userAgent, loggedInAtLabel: $loggedInAtLabel)';
  }
}

/// @nodoc
abstract mixin class _$LoginLogModelCopyWith<$Res>
    implements $LoginLogModelCopyWith<$Res> {
  factory _$LoginLogModelCopyWith(
          _LoginLogModel value, $Res Function(_LoginLogModel) _then) =
      __$LoginLogModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {int id,
      @JsonKey(name: 'ip_address') String? ipAddress,
      String? location,
      @JsonKey(name: 'user_agent') String? userAgent,
      @JsonKey(name: 'logged_in_at_label') String loggedInAtLabel});
}

/// @nodoc
class __$LoginLogModelCopyWithImpl<$Res>
    implements _$LoginLogModelCopyWith<$Res> {
  __$LoginLogModelCopyWithImpl(this._self, this._then);

  final _LoginLogModel _self;
  final $Res Function(_LoginLogModel) _then;

  /// Create a copy of LoginLogModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? ipAddress = freezed,
    Object? location = freezed,
    Object? userAgent = freezed,
    Object? loggedInAtLabel = null,
  }) {
    return _then(_LoginLogModel(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      ipAddress: freezed == ipAddress
          ? _self.ipAddress
          : ipAddress // ignore: cast_nullable_to_non_nullable
              as String?,
      location: freezed == location
          ? _self.location
          : location // ignore: cast_nullable_to_non_nullable
              as String?,
      userAgent: freezed == userAgent
          ? _self.userAgent
          : userAgent // ignore: cast_nullable_to_non_nullable
              as String?,
      loggedInAtLabel: null == loggedInAtLabel
          ? _self.loggedInAtLabel
          : loggedInAtLabel // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
mixin _$LoginLogUserModel {
  int get id;
  String get name;
  String get email;

  /// Create a copy of LoginLogUserModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $LoginLogUserModelCopyWith<LoginLogUserModel> get copyWith =>
      _$LoginLogUserModelCopyWithImpl<LoginLogUserModel>(
          this as LoginLogUserModel, _$identity);

  /// Serializes this LoginLogUserModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LoginLogUserModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.email, email) || other.email == email));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, name, email);

  @override
  String toString() {
    return 'LoginLogUserModel(id: $id, name: $name, email: $email)';
  }
}

/// @nodoc
abstract mixin class $LoginLogUserModelCopyWith<$Res> {
  factory $LoginLogUserModelCopyWith(
          LoginLogUserModel value, $Res Function(LoginLogUserModel) _then) =
      _$LoginLogUserModelCopyWithImpl;
  @useResult
  $Res call({int id, String name, String email});
}

/// @nodoc
class _$LoginLogUserModelCopyWithImpl<$Res>
    implements $LoginLogUserModelCopyWith<$Res> {
  _$LoginLogUserModelCopyWithImpl(this._self, this._then);

  final LoginLogUserModel _self;
  final $Res Function(LoginLogUserModel) _then;

  /// Create a copy of LoginLogUserModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? email = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [LoginLogUserModel].
extension LoginLogUserModelPatterns on LoginLogUserModel {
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
    TResult Function(_LoginLogUserModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _LoginLogUserModel() when $default != null:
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
    TResult Function(_LoginLogUserModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LoginLogUserModel():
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
    TResult? Function(_LoginLogUserModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LoginLogUserModel() when $default != null:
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
    TResult Function(int id, String name, String email)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _LoginLogUserModel() when $default != null:
        return $default(_that.id, _that.name, _that.email);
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
    TResult Function(int id, String name, String email) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LoginLogUserModel():
        return $default(_that.id, _that.name, _that.email);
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
    TResult? Function(int id, String name, String email)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LoginLogUserModel() when $default != null:
        return $default(_that.id, _that.name, _that.email);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _LoginLogUserModel implements LoginLogUserModel {
  const _LoginLogUserModel(
      {required this.id, required this.name, required this.email});
  factory _LoginLogUserModel.fromJson(Map<String, dynamic> json) =>
      _$LoginLogUserModelFromJson(json);

  @override
  final int id;
  @override
  final String name;
  @override
  final String email;

  /// Create a copy of LoginLogUserModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$LoginLogUserModelCopyWith<_LoginLogUserModel> get copyWith =>
      __$LoginLogUserModelCopyWithImpl<_LoginLogUserModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$LoginLogUserModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _LoginLogUserModel &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.email, email) || other.email == email));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, name, email);

  @override
  String toString() {
    return 'LoginLogUserModel(id: $id, name: $name, email: $email)';
  }
}

/// @nodoc
abstract mixin class _$LoginLogUserModelCopyWith<$Res>
    implements $LoginLogUserModelCopyWith<$Res> {
  factory _$LoginLogUserModelCopyWith(
          _LoginLogUserModel value, $Res Function(_LoginLogUserModel) _then) =
      __$LoginLogUserModelCopyWithImpl;
  @override
  @useResult
  $Res call({int id, String name, String email});
}

/// @nodoc
class __$LoginLogUserModelCopyWithImpl<$Res>
    implements _$LoginLogUserModelCopyWith<$Res> {
  __$LoginLogUserModelCopyWithImpl(this._self, this._then);

  final _LoginLogUserModel _self;
  final $Res Function(_LoginLogUserModel) _then;

  /// Create a copy of LoginLogUserModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? email = null,
  }) {
    return _then(_LoginLogUserModel(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
mixin _$LoginLogPaginationModel {
  @JsonKey(name: 'current_page')
  int get currentPage;
  @JsonKey(name: 'per_page')
  int get perPage;
  int get total;
  @JsonKey(name: 'last_page')
  int get lastPage;

  /// Create a copy of LoginLogPaginationModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $LoginLogPaginationModelCopyWith<LoginLogPaginationModel> get copyWith =>
      _$LoginLogPaginationModelCopyWithImpl<LoginLogPaginationModel>(
          this as LoginLogPaginationModel, _$identity);

  /// Serializes this LoginLogPaginationModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LoginLogPaginationModel &&
            (identical(other.currentPage, currentPage) ||
                other.currentPage == currentPage) &&
            (identical(other.perPage, perPage) || other.perPage == perPage) &&
            (identical(other.total, total) || other.total == total) &&
            (identical(other.lastPage, lastPage) ||
                other.lastPage == lastPage));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, currentPage, perPage, total, lastPage);

  @override
  String toString() {
    return 'LoginLogPaginationModel(currentPage: $currentPage, perPage: $perPage, total: $total, lastPage: $lastPage)';
  }
}

/// @nodoc
abstract mixin class $LoginLogPaginationModelCopyWith<$Res> {
  factory $LoginLogPaginationModelCopyWith(LoginLogPaginationModel value,
          $Res Function(LoginLogPaginationModel) _then) =
      _$LoginLogPaginationModelCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(name: 'current_page') int currentPage,
      @JsonKey(name: 'per_page') int perPage,
      int total,
      @JsonKey(name: 'last_page') int lastPage});
}

/// @nodoc
class _$LoginLogPaginationModelCopyWithImpl<$Res>
    implements $LoginLogPaginationModelCopyWith<$Res> {
  _$LoginLogPaginationModelCopyWithImpl(this._self, this._then);

  final LoginLogPaginationModel _self;
  final $Res Function(LoginLogPaginationModel) _then;

  /// Create a copy of LoginLogPaginationModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? currentPage = null,
    Object? perPage = null,
    Object? total = null,
    Object? lastPage = null,
  }) {
    return _then(_self.copyWith(
      currentPage: null == currentPage
          ? _self.currentPage
          : currentPage // ignore: cast_nullable_to_non_nullable
              as int,
      perPage: null == perPage
          ? _self.perPage
          : perPage // ignore: cast_nullable_to_non_nullable
              as int,
      total: null == total
          ? _self.total
          : total // ignore: cast_nullable_to_non_nullable
              as int,
      lastPage: null == lastPage
          ? _self.lastPage
          : lastPage // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [LoginLogPaginationModel].
extension LoginLogPaginationModelPatterns on LoginLogPaginationModel {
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
    TResult Function(_LoginLogPaginationModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _LoginLogPaginationModel() when $default != null:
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
    TResult Function(_LoginLogPaginationModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LoginLogPaginationModel():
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
    TResult? Function(_LoginLogPaginationModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LoginLogPaginationModel() when $default != null:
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
            @JsonKey(name: 'current_page') int currentPage,
            @JsonKey(name: 'per_page') int perPage,
            int total,
            @JsonKey(name: 'last_page') int lastPage)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _LoginLogPaginationModel() when $default != null:
        return $default(
            _that.currentPage, _that.perPage, _that.total, _that.lastPage);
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
            @JsonKey(name: 'current_page') int currentPage,
            @JsonKey(name: 'per_page') int perPage,
            int total,
            @JsonKey(name: 'last_page') int lastPage)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LoginLogPaginationModel():
        return $default(
            _that.currentPage, _that.perPage, _that.total, _that.lastPage);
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
            @JsonKey(name: 'current_page') int currentPage,
            @JsonKey(name: 'per_page') int perPage,
            int total,
            @JsonKey(name: 'last_page') int lastPage)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LoginLogPaginationModel() when $default != null:
        return $default(
            _that.currentPage, _that.perPage, _that.total, _that.lastPage);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _LoginLogPaginationModel implements LoginLogPaginationModel {
  const _LoginLogPaginationModel(
      {@JsonKey(name: 'current_page') required this.currentPage,
      @JsonKey(name: 'per_page') required this.perPage,
      required this.total,
      @JsonKey(name: 'last_page') required this.lastPage});
  factory _LoginLogPaginationModel.fromJson(Map<String, dynamic> json) =>
      _$LoginLogPaginationModelFromJson(json);

  @override
  @JsonKey(name: 'current_page')
  final int currentPage;
  @override
  @JsonKey(name: 'per_page')
  final int perPage;
  @override
  final int total;
  @override
  @JsonKey(name: 'last_page')
  final int lastPage;

  /// Create a copy of LoginLogPaginationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$LoginLogPaginationModelCopyWith<_LoginLogPaginationModel> get copyWith =>
      __$LoginLogPaginationModelCopyWithImpl<_LoginLogPaginationModel>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$LoginLogPaginationModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _LoginLogPaginationModel &&
            (identical(other.currentPage, currentPage) ||
                other.currentPage == currentPage) &&
            (identical(other.perPage, perPage) || other.perPage == perPage) &&
            (identical(other.total, total) || other.total == total) &&
            (identical(other.lastPage, lastPage) ||
                other.lastPage == lastPage));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, currentPage, perPage, total, lastPage);

  @override
  String toString() {
    return 'LoginLogPaginationModel(currentPage: $currentPage, perPage: $perPage, total: $total, lastPage: $lastPage)';
  }
}

/// @nodoc
abstract mixin class _$LoginLogPaginationModelCopyWith<$Res>
    implements $LoginLogPaginationModelCopyWith<$Res> {
  factory _$LoginLogPaginationModelCopyWith(_LoginLogPaginationModel value,
          $Res Function(_LoginLogPaginationModel) _then) =
      __$LoginLogPaginationModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'current_page') int currentPage,
      @JsonKey(name: 'per_page') int perPage,
      int total,
      @JsonKey(name: 'last_page') int lastPage});
}

/// @nodoc
class __$LoginLogPaginationModelCopyWithImpl<$Res>
    implements _$LoginLogPaginationModelCopyWith<$Res> {
  __$LoginLogPaginationModelCopyWithImpl(this._self, this._then);

  final _LoginLogPaginationModel _self;
  final $Res Function(_LoginLogPaginationModel) _then;

  /// Create a copy of LoginLogPaginationModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? currentPage = null,
    Object? perPage = null,
    Object? total = null,
    Object? lastPage = null,
  }) {
    return _then(_LoginLogPaginationModel(
      currentPage: null == currentPage
          ? _self.currentPage
          : currentPage // ignore: cast_nullable_to_non_nullable
              as int,
      perPage: null == perPage
          ? _self.perPage
          : perPage // ignore: cast_nullable_to_non_nullable
              as int,
      total: null == total
          ? _self.total
          : total // ignore: cast_nullable_to_non_nullable
              as int,
      lastPage: null == lastPage
          ? _self.lastPage
          : lastPage // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
mixin _$LoginLogPageModel {
  LoginLogUserModel get user;
  List<LoginLogModel> get data;
  LoginLogPaginationModel get pagination;

  /// Create a copy of LoginLogPageModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $LoginLogPageModelCopyWith<LoginLogPageModel> get copyWith =>
      _$LoginLogPageModelCopyWithImpl<LoginLogPageModel>(
          this as LoginLogPageModel, _$identity);

  /// Serializes this LoginLogPageModel to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LoginLogPageModel &&
            (identical(other.user, user) || other.user == user) &&
            const DeepCollectionEquality().equals(other.data, data) &&
            (identical(other.pagination, pagination) ||
                other.pagination == pagination));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, user, const DeepCollectionEquality().hash(data), pagination);

  @override
  String toString() {
    return 'LoginLogPageModel(user: $user, data: $data, pagination: $pagination)';
  }
}

/// @nodoc
abstract mixin class $LoginLogPageModelCopyWith<$Res> {
  factory $LoginLogPageModelCopyWith(
          LoginLogPageModel value, $Res Function(LoginLogPageModel) _then) =
      _$LoginLogPageModelCopyWithImpl;
  @useResult
  $Res call(
      {LoginLogUserModel user,
      List<LoginLogModel> data,
      LoginLogPaginationModel pagination});

  $LoginLogUserModelCopyWith<$Res> get user;
  $LoginLogPaginationModelCopyWith<$Res> get pagination;
}

/// @nodoc
class _$LoginLogPageModelCopyWithImpl<$Res>
    implements $LoginLogPageModelCopyWith<$Res> {
  _$LoginLogPageModelCopyWithImpl(this._self, this._then);

  final LoginLogPageModel _self;
  final $Res Function(LoginLogPageModel) _then;

  /// Create a copy of LoginLogPageModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? user = null,
    Object? data = null,
    Object? pagination = null,
  }) {
    return _then(_self.copyWith(
      user: null == user
          ? _self.user
          : user // ignore: cast_nullable_to_non_nullable
              as LoginLogUserModel,
      data: null == data
          ? _self.data
          : data // ignore: cast_nullable_to_non_nullable
              as List<LoginLogModel>,
      pagination: null == pagination
          ? _self.pagination
          : pagination // ignore: cast_nullable_to_non_nullable
              as LoginLogPaginationModel,
    ));
  }

  /// Create a copy of LoginLogPageModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LoginLogUserModelCopyWith<$Res> get user {
    return $LoginLogUserModelCopyWith<$Res>(_self.user, (value) {
      return _then(_self.copyWith(user: value));
    });
  }

  /// Create a copy of LoginLogPageModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LoginLogPaginationModelCopyWith<$Res> get pagination {
    return $LoginLogPaginationModelCopyWith<$Res>(_self.pagination, (value) {
      return _then(_self.copyWith(pagination: value));
    });
  }
}

/// Adds pattern-matching-related methods to [LoginLogPageModel].
extension LoginLogPageModelPatterns on LoginLogPageModel {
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
    TResult Function(_LoginLogPageModel value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _LoginLogPageModel() when $default != null:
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
    TResult Function(_LoginLogPageModel value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LoginLogPageModel():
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
    TResult? Function(_LoginLogPageModel value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LoginLogPageModel() when $default != null:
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
    TResult Function(LoginLogUserModel user, List<LoginLogModel> data,
            LoginLogPaginationModel pagination)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _LoginLogPageModel() when $default != null:
        return $default(_that.user, _that.data, _that.pagination);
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
    TResult Function(LoginLogUserModel user, List<LoginLogModel> data,
            LoginLogPaginationModel pagination)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LoginLogPageModel():
        return $default(_that.user, _that.data, _that.pagination);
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
    TResult? Function(LoginLogUserModel user, List<LoginLogModel> data,
            LoginLogPaginationModel pagination)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LoginLogPageModel() when $default != null:
        return $default(_that.user, _that.data, _that.pagination);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _LoginLogPageModel extends LoginLogPageModel {
  const _LoginLogPageModel(
      {required this.user,
      required final List<LoginLogModel> data,
      required this.pagination})
      : _data = data,
        super._();
  factory _LoginLogPageModel.fromJson(Map<String, dynamic> json) =>
      _$LoginLogPageModelFromJson(json);

  @override
  final LoginLogUserModel user;
  final List<LoginLogModel> _data;
  @override
  List<LoginLogModel> get data {
    if (_data is EqualUnmodifiableListView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_data);
  }

  @override
  final LoginLogPaginationModel pagination;

  /// Create a copy of LoginLogPageModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$LoginLogPageModelCopyWith<_LoginLogPageModel> get copyWith =>
      __$LoginLogPageModelCopyWithImpl<_LoginLogPageModel>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$LoginLogPageModelToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _LoginLogPageModel &&
            (identical(other.user, user) || other.user == user) &&
            const DeepCollectionEquality().equals(other._data, _data) &&
            (identical(other.pagination, pagination) ||
                other.pagination == pagination));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, user,
      const DeepCollectionEquality().hash(_data), pagination);

  @override
  String toString() {
    return 'LoginLogPageModel(user: $user, data: $data, pagination: $pagination)';
  }
}

/// @nodoc
abstract mixin class _$LoginLogPageModelCopyWith<$Res>
    implements $LoginLogPageModelCopyWith<$Res> {
  factory _$LoginLogPageModelCopyWith(
          _LoginLogPageModel value, $Res Function(_LoginLogPageModel) _then) =
      __$LoginLogPageModelCopyWithImpl;
  @override
  @useResult
  $Res call(
      {LoginLogUserModel user,
      List<LoginLogModel> data,
      LoginLogPaginationModel pagination});

  @override
  $LoginLogUserModelCopyWith<$Res> get user;
  @override
  $LoginLogPaginationModelCopyWith<$Res> get pagination;
}

/// @nodoc
class __$LoginLogPageModelCopyWithImpl<$Res>
    implements _$LoginLogPageModelCopyWith<$Res> {
  __$LoginLogPageModelCopyWithImpl(this._self, this._then);

  final _LoginLogPageModel _self;
  final $Res Function(_LoginLogPageModel) _then;

  /// Create a copy of LoginLogPageModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? user = null,
    Object? data = null,
    Object? pagination = null,
  }) {
    return _then(_LoginLogPageModel(
      user: null == user
          ? _self.user
          : user // ignore: cast_nullable_to_non_nullable
              as LoginLogUserModel,
      data: null == data
          ? _self._data
          : data // ignore: cast_nullable_to_non_nullable
              as List<LoginLogModel>,
      pagination: null == pagination
          ? _self.pagination
          : pagination // ignore: cast_nullable_to_non_nullable
              as LoginLogPaginationModel,
    ));
  }

  /// Create a copy of LoginLogPageModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LoginLogUserModelCopyWith<$Res> get user {
    return $LoginLogUserModelCopyWith<$Res>(_self.user, (value) {
      return _then(_self.copyWith(user: value));
    });
  }

  /// Create a copy of LoginLogPageModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LoginLogPaginationModelCopyWith<$Res> get pagination {
    return $LoginLogPaginationModelCopyWith<$Res>(_self.pagination, (value) {
      return _then(_self.copyWith(pagination: value));
    });
  }
}

// dart format on
