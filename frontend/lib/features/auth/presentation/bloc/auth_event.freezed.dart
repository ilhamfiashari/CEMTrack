// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AuthEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is AuthEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'AuthEvent()';
  }
}

/// @nodoc
class $AuthEventCopyWith<$Res> {
  $AuthEventCopyWith(AuthEvent _, $Res Function(AuthEvent) __);
}

/// Adds pattern-matching-related methods to [AuthEvent].
extension AuthEventPatterns on AuthEvent {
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
    TResult Function(_Login value)? login,
    TResult Function(_Register value)? register,
    TResult Function(_RequestOtp value)? requestOtp,
    TResult Function(_ResendVerification value)? resendVerification,
    TResult Function(_SubmitOtp value)? submitOtp,
    TResult Function(_ChangePassword value)? changePassword,
    TResult Function(_Logout value)? logout,
    TResult Function(_UpdatePassword value)? updatePassword,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Login() when login != null:
        return login(_that);
      case _Register() when register != null:
        return register(_that);
      case _RequestOtp() when requestOtp != null:
        return requestOtp(_that);
      case _ResendVerification() when resendVerification != null:
        return resendVerification(_that);
      case _SubmitOtp() when submitOtp != null:
        return submitOtp(_that);
      case _ChangePassword() when changePassword != null:
        return changePassword(_that);
      case _Logout() when logout != null:
        return logout(_that);
      case _UpdatePassword() when updatePassword != null:
        return updatePassword(_that);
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
    required TResult Function(_Login value) login,
    required TResult Function(_Register value) register,
    required TResult Function(_RequestOtp value) requestOtp,
    required TResult Function(_ResendVerification value) resendVerification,
    required TResult Function(_SubmitOtp value) submitOtp,
    required TResult Function(_ChangePassword value) changePassword,
    required TResult Function(_Logout value) logout,
    required TResult Function(_UpdatePassword value) updatePassword,
  }) {
    final _that = this;
    switch (_that) {
      case _Login():
        return login(_that);
      case _Register():
        return register(_that);
      case _RequestOtp():
        return requestOtp(_that);
      case _ResendVerification():
        return resendVerification(_that);
      case _SubmitOtp():
        return submitOtp(_that);
      case _ChangePassword():
        return changePassword(_that);
      case _Logout():
        return logout(_that);
      case _UpdatePassword():
        return updatePassword(_that);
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
    TResult? Function(_Login value)? login,
    TResult? Function(_Register value)? register,
    TResult? Function(_RequestOtp value)? requestOtp,
    TResult? Function(_ResendVerification value)? resendVerification,
    TResult? Function(_SubmitOtp value)? submitOtp,
    TResult? Function(_ChangePassword value)? changePassword,
    TResult? Function(_Logout value)? logout,
    TResult? Function(_UpdatePassword value)? updatePassword,
  }) {
    final _that = this;
    switch (_that) {
      case _Login() when login != null:
        return login(_that);
      case _Register() when register != null:
        return register(_that);
      case _RequestOtp() when requestOtp != null:
        return requestOtp(_that);
      case _ResendVerification() when resendVerification != null:
        return resendVerification(_that);
      case _SubmitOtp() when submitOtp != null:
        return submitOtp(_that);
      case _ChangePassword() when changePassword != null:
        return changePassword(_that);
      case _Logout() when logout != null:
        return logout(_that);
      case _UpdatePassword() when updatePassword != null:
        return updatePassword(_that);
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
    TResult Function(
            String email,
            String? password,
            String authType,
            String? provider,
            String? providerId,
            String? name,
            String? userName)?
        login,
    TResult Function(
            String name, String userName, String email, String password)?
        register,
    TResult Function(String email)? requestOtp,
    TResult Function(String email)? resendVerification,
    TResult Function(String email, String otp)? submitOtp,
    TResult Function(String email, String newPassword, String confirmPassword)?
        changePassword,
    TResult Function()? logout,
    TResult Function(
            String currentPassword, String newPassword, String confirmPassword)?
        updatePassword,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Login() when login != null:
        return login(_that.email, _that.password, _that.authType,
            _that.provider, _that.providerId, _that.name, _that.userName);
      case _Register() when register != null:
        return register(
            _that.name, _that.userName, _that.email, _that.password);
      case _RequestOtp() when requestOtp != null:
        return requestOtp(_that.email);
      case _ResendVerification() when resendVerification != null:
        return resendVerification(_that.email);
      case _SubmitOtp() when submitOtp != null:
        return submitOtp(_that.email, _that.otp);
      case _ChangePassword() when changePassword != null:
        return changePassword(
            _that.email, _that.newPassword, _that.confirmPassword);
      case _Logout() when logout != null:
        return logout();
      case _UpdatePassword() when updatePassword != null:
        return updatePassword(
            _that.currentPassword, _that.newPassword, _that.confirmPassword);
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
    required TResult Function(
            String email,
            String? password,
            String authType,
            String? provider,
            String? providerId,
            String? name,
            String? userName)
        login,
    required TResult Function(
            String name, String userName, String email, String password)
        register,
    required TResult Function(String email) requestOtp,
    required TResult Function(String email) resendVerification,
    required TResult Function(String email, String otp) submitOtp,
    required TResult Function(
            String email, String newPassword, String confirmPassword)
        changePassword,
    required TResult Function() logout,
    required TResult Function(
            String currentPassword, String newPassword, String confirmPassword)
        updatePassword,
  }) {
    final _that = this;
    switch (_that) {
      case _Login():
        return login(_that.email, _that.password, _that.authType,
            _that.provider, _that.providerId, _that.name, _that.userName);
      case _Register():
        return register(
            _that.name, _that.userName, _that.email, _that.password);
      case _RequestOtp():
        return requestOtp(_that.email);
      case _ResendVerification():
        return resendVerification(_that.email);
      case _SubmitOtp():
        return submitOtp(_that.email, _that.otp);
      case _ChangePassword():
        return changePassword(
            _that.email, _that.newPassword, _that.confirmPassword);
      case _Logout():
        return logout();
      case _UpdatePassword():
        return updatePassword(
            _that.currentPassword, _that.newPassword, _that.confirmPassword);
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
    TResult? Function(
            String email,
            String? password,
            String authType,
            String? provider,
            String? providerId,
            String? name,
            String? userName)?
        login,
    TResult? Function(
            String name, String userName, String email, String password)?
        register,
    TResult? Function(String email)? requestOtp,
    TResult? Function(String email)? resendVerification,
    TResult? Function(String email, String otp)? submitOtp,
    TResult? Function(String email, String newPassword, String confirmPassword)?
        changePassword,
    TResult? Function()? logout,
    TResult? Function(
            String currentPassword, String newPassword, String confirmPassword)?
        updatePassword,
  }) {
    final _that = this;
    switch (_that) {
      case _Login() when login != null:
        return login(_that.email, _that.password, _that.authType,
            _that.provider, _that.providerId, _that.name, _that.userName);
      case _Register() when register != null:
        return register(
            _that.name, _that.userName, _that.email, _that.password);
      case _RequestOtp() when requestOtp != null:
        return requestOtp(_that.email);
      case _ResendVerification() when resendVerification != null:
        return resendVerification(_that.email);
      case _SubmitOtp() when submitOtp != null:
        return submitOtp(_that.email, _that.otp);
      case _ChangePassword() when changePassword != null:
        return changePassword(
            _that.email, _that.newPassword, _that.confirmPassword);
      case _Logout() when logout != null:
        return logout();
      case _UpdatePassword() when updatePassword != null:
        return updatePassword(
            _that.currentPassword, _that.newPassword, _that.confirmPassword);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _Login implements AuthEvent {
  const _Login(
      {required this.email,
      this.password,
      required this.authType,
      this.provider,
      this.providerId,
      this.name,
      this.userName});

  final String email;
  final String? password;
  final String authType;
  final String? provider;
  final String? providerId;
  final String? name;
  final String? userName;

  /// Create a copy of AuthEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$LoginCopyWith<_Login> get copyWith =>
      __$LoginCopyWithImpl<_Login>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Login &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.password, password) ||
                other.password == password) &&
            (identical(other.authType, authType) ||
                other.authType == authType) &&
            (identical(other.provider, provider) ||
                other.provider == provider) &&
            (identical(other.providerId, providerId) ||
                other.providerId == providerId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.userName, userName) ||
                other.userName == userName));
  }

  @override
  int get hashCode => Object.hash(runtimeType, email, password, authType,
      provider, providerId, name, userName);

  @override
  String toString() {
    return 'AuthEvent.login(email: $email, password: $password, authType: $authType, provider: $provider, providerId: $providerId, name: $name, userName: $userName)';
  }
}

/// @nodoc
abstract mixin class _$LoginCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory _$LoginCopyWith(_Login value, $Res Function(_Login) _then) =
      __$LoginCopyWithImpl;
  @useResult
  $Res call(
      {String email,
      String? password,
      String authType,
      String? provider,
      String? providerId,
      String? name,
      String? userName});
}

/// @nodoc
class __$LoginCopyWithImpl<$Res> implements _$LoginCopyWith<$Res> {
  __$LoginCopyWithImpl(this._self, this._then);

  final _Login _self;
  final $Res Function(_Login) _then;

  /// Create a copy of AuthEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? email = null,
    Object? password = freezed,
    Object? authType = null,
    Object? provider = freezed,
    Object? providerId = freezed,
    Object? name = freezed,
    Object? userName = freezed,
  }) {
    return _then(_Login(
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      password: freezed == password
          ? _self.password
          : password // ignore: cast_nullable_to_non_nullable
              as String?,
      authType: null == authType
          ? _self.authType
          : authType // ignore: cast_nullable_to_non_nullable
              as String,
      provider: freezed == provider
          ? _self.provider
          : provider // ignore: cast_nullable_to_non_nullable
              as String?,
      providerId: freezed == providerId
          ? _self.providerId
          : providerId // ignore: cast_nullable_to_non_nullable
              as String?,
      name: freezed == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      userName: freezed == userName
          ? _self.userName
          : userName // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _Register implements AuthEvent {
  const _Register(
      {required this.name,
      required this.userName,
      required this.email,
      required this.password});

  final String name;
  final String userName;
  final String email;
  final String password;

  /// Create a copy of AuthEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RegisterCopyWith<_Register> get copyWith =>
      __$RegisterCopyWithImpl<_Register>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Register &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.userName, userName) ||
                other.userName == userName) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.password, password) ||
                other.password == password));
  }

  @override
  int get hashCode => Object.hash(runtimeType, name, userName, email, password);

  @override
  String toString() {
    return 'AuthEvent.register(name: $name, userName: $userName, email: $email, password: $password)';
  }
}

/// @nodoc
abstract mixin class _$RegisterCopyWith<$Res>
    implements $AuthEventCopyWith<$Res> {
  factory _$RegisterCopyWith(_Register value, $Res Function(_Register) _then) =
      __$RegisterCopyWithImpl;
  @useResult
  $Res call({String name, String userName, String email, String password});
}

/// @nodoc
class __$RegisterCopyWithImpl<$Res> implements _$RegisterCopyWith<$Res> {
  __$RegisterCopyWithImpl(this._self, this._then);

  final _Register _self;
  final $Res Function(_Register) _then;

  /// Create a copy of AuthEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? name = null,
    Object? userName = null,
    Object? email = null,
    Object? password = null,
  }) {
    return _then(_Register(
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      userName: null == userName
          ? _self.userName
          : userName // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      password: null == password
          ? _self.password
          : password // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _RequestOtp implements AuthEvent {
  const _RequestOtp({required this.email});

  final String email;

  /// Create a copy of AuthEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RequestOtpCopyWith<_RequestOtp> get copyWith =>
      __$RequestOtpCopyWithImpl<_RequestOtp>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _RequestOtp &&
            (identical(other.email, email) || other.email == email));
  }

  @override
  int get hashCode => Object.hash(runtimeType, email);

  @override
  String toString() {
    return 'AuthEvent.requestOtp(email: $email)';
  }
}

/// @nodoc
abstract mixin class _$RequestOtpCopyWith<$Res>
    implements $AuthEventCopyWith<$Res> {
  factory _$RequestOtpCopyWith(
          _RequestOtp value, $Res Function(_RequestOtp) _then) =
      __$RequestOtpCopyWithImpl;
  @useResult
  $Res call({String email});
}

/// @nodoc
class __$RequestOtpCopyWithImpl<$Res> implements _$RequestOtpCopyWith<$Res> {
  __$RequestOtpCopyWithImpl(this._self, this._then);

  final _RequestOtp _self;
  final $Res Function(_RequestOtp) _then;

  /// Create a copy of AuthEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? email = null,
  }) {
    return _then(_RequestOtp(
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _ResendVerification implements AuthEvent {
  const _ResendVerification({required this.email});

  final String email;

  /// Create a copy of AuthEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ResendVerificationCopyWith<_ResendVerification> get copyWith =>
      __$ResendVerificationCopyWithImpl<_ResendVerification>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ResendVerification &&
            (identical(other.email, email) || other.email == email));
  }

  @override
  int get hashCode => Object.hash(runtimeType, email);

  @override
  String toString() {
    return 'AuthEvent.resendVerification(email: $email)';
  }
}

/// @nodoc
abstract mixin class _$ResendVerificationCopyWith<$Res>
    implements $AuthEventCopyWith<$Res> {
  factory _$ResendVerificationCopyWith(
          _ResendVerification value, $Res Function(_ResendVerification) _then) =
      __$ResendVerificationCopyWithImpl;
  @useResult
  $Res call({String email});
}

/// @nodoc
class __$ResendVerificationCopyWithImpl<$Res>
    implements _$ResendVerificationCopyWith<$Res> {
  __$ResendVerificationCopyWithImpl(this._self, this._then);

  final _ResendVerification _self;
  final $Res Function(_ResendVerification) _then;

  /// Create a copy of AuthEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? email = null,
  }) {
    return _then(_ResendVerification(
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _SubmitOtp implements AuthEvent {
  const _SubmitOtp({required this.email, required this.otp});

  final String email;
  final String otp;

  /// Create a copy of AuthEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SubmitOtpCopyWith<_SubmitOtp> get copyWith =>
      __$SubmitOtpCopyWithImpl<_SubmitOtp>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SubmitOtp &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.otp, otp) || other.otp == otp));
  }

  @override
  int get hashCode => Object.hash(runtimeType, email, otp);

  @override
  String toString() {
    return 'AuthEvent.submitOtp(email: $email, otp: $otp)';
  }
}

/// @nodoc
abstract mixin class _$SubmitOtpCopyWith<$Res>
    implements $AuthEventCopyWith<$Res> {
  factory _$SubmitOtpCopyWith(
          _SubmitOtp value, $Res Function(_SubmitOtp) _then) =
      __$SubmitOtpCopyWithImpl;
  @useResult
  $Res call({String email, String otp});
}

/// @nodoc
class __$SubmitOtpCopyWithImpl<$Res> implements _$SubmitOtpCopyWith<$Res> {
  __$SubmitOtpCopyWithImpl(this._self, this._then);

  final _SubmitOtp _self;
  final $Res Function(_SubmitOtp) _then;

  /// Create a copy of AuthEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? email = null,
    Object? otp = null,
  }) {
    return _then(_SubmitOtp(
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      otp: null == otp
          ? _self.otp
          : otp // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _ChangePassword implements AuthEvent {
  const _ChangePassword(
      {required this.email,
      required this.newPassword,
      required this.confirmPassword});

  final String email;
  final String newPassword;
  final String confirmPassword;

  /// Create a copy of AuthEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ChangePasswordCopyWith<_ChangePassword> get copyWith =>
      __$ChangePasswordCopyWithImpl<_ChangePassword>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ChangePassword &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.newPassword, newPassword) ||
                other.newPassword == newPassword) &&
            (identical(other.confirmPassword, confirmPassword) ||
                other.confirmPassword == confirmPassword));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, email, newPassword, confirmPassword);

  @override
  String toString() {
    return 'AuthEvent.changePassword(email: $email, newPassword: $newPassword, confirmPassword: $confirmPassword)';
  }
}

/// @nodoc
abstract mixin class _$ChangePasswordCopyWith<$Res>
    implements $AuthEventCopyWith<$Res> {
  factory _$ChangePasswordCopyWith(
          _ChangePassword value, $Res Function(_ChangePassword) _then) =
      __$ChangePasswordCopyWithImpl;
  @useResult
  $Res call({String email, String newPassword, String confirmPassword});
}

/// @nodoc
class __$ChangePasswordCopyWithImpl<$Res>
    implements _$ChangePasswordCopyWith<$Res> {
  __$ChangePasswordCopyWithImpl(this._self, this._then);

  final _ChangePassword _self;
  final $Res Function(_ChangePassword) _then;

  /// Create a copy of AuthEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? email = null,
    Object? newPassword = null,
    Object? confirmPassword = null,
  }) {
    return _then(_ChangePassword(
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      newPassword: null == newPassword
          ? _self.newPassword
          : newPassword // ignore: cast_nullable_to_non_nullable
              as String,
      confirmPassword: null == confirmPassword
          ? _self.confirmPassword
          : confirmPassword // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _Logout implements AuthEvent {
  const _Logout();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _Logout);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'AuthEvent.logout()';
  }
}

/// @nodoc

class _UpdatePassword implements AuthEvent {
  const _UpdatePassword(
      {required this.currentPassword,
      required this.newPassword,
      required this.confirmPassword});

  final String currentPassword;
  final String newPassword;
  final String confirmPassword;

  /// Create a copy of AuthEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UpdatePasswordCopyWith<_UpdatePassword> get copyWith =>
      __$UpdatePasswordCopyWithImpl<_UpdatePassword>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UpdatePassword &&
            (identical(other.currentPassword, currentPassword) ||
                other.currentPassword == currentPassword) &&
            (identical(other.newPassword, newPassword) ||
                other.newPassword == newPassword) &&
            (identical(other.confirmPassword, confirmPassword) ||
                other.confirmPassword == confirmPassword));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, currentPassword, newPassword, confirmPassword);

  @override
  String toString() {
    return 'AuthEvent.updatePassword(currentPassword: $currentPassword, newPassword: $newPassword, confirmPassword: $confirmPassword)';
  }
}

/// @nodoc
abstract mixin class _$UpdatePasswordCopyWith<$Res>
    implements $AuthEventCopyWith<$Res> {
  factory _$UpdatePasswordCopyWith(
          _UpdatePassword value, $Res Function(_UpdatePassword) _then) =
      __$UpdatePasswordCopyWithImpl;
  @useResult
  $Res call(
      {String currentPassword, String newPassword, String confirmPassword});
}

/// @nodoc
class __$UpdatePasswordCopyWithImpl<$Res>
    implements _$UpdatePasswordCopyWith<$Res> {
  __$UpdatePasswordCopyWithImpl(this._self, this._then);

  final _UpdatePassword _self;
  final $Res Function(_UpdatePassword) _then;

  /// Create a copy of AuthEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? currentPassword = null,
    Object? newPassword = null,
    Object? confirmPassword = null,
  }) {
    return _then(_UpdatePassword(
      currentPassword: null == currentPassword
          ? _self.currentPassword
          : currentPassword // ignore: cast_nullable_to_non_nullable
              as String,
      newPassword: null == newPassword
          ? _self.newPassword
          : newPassword // ignore: cast_nullable_to_non_nullable
              as String,
      confirmPassword: null == confirmPassword
          ? _self.confirmPassword
          : confirmPassword // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

// dart format on
