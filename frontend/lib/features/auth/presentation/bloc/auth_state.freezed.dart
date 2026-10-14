// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AuthState {
  bool get isLoading;
  bool get requestOtpSuccess;
  OtpRequestResult? get otpRequest;
  DateTime?
      get otpRequestCooldownUntil; // Diisi setelah submitOtp() berhasil (kode OTP terverifikasi) - DIPISAH
// dari requestOtpSuccess supaya tombol "Kirim ulang OTP" di layar
// verifikasi (yang memanggil ULANG event requestOtp) tidak salah
// ditangkap sebagai "OTP sudah diverifikasi" lalu memaksa pindah ke
// layar password baru sebelum pengguna benar-benar submit OTP.
  bool get otpVerifiedSuccess;
  bool get changePasswordSuccess;
  bool get passwordUpdateSuccess;
  String? get errorMessage;
  UserEntity? get user;
  bool
      get logoutSuccess; // Diisi setelah registrasi berhasil (bukan lagi auto-login) - berisi
// pesan dari server yang memberi tahu pengguna untuk cek email.
  String?
      get registerSuccessMessage; // Diisi setelah kirim ulang email verifikasi berhasil.
  String? get resendVerificationMessage;

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AuthStateCopyWith<AuthState> get copyWith =>
      _$AuthStateCopyWithImpl<AuthState>(this as AuthState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AuthState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.requestOtpSuccess, requestOtpSuccess) ||
                other.requestOtpSuccess == requestOtpSuccess) &&
            (identical(other.otpRequest, otpRequest) ||
                other.otpRequest == otpRequest) &&
            (identical(
                    other.otpRequestCooldownUntil, otpRequestCooldownUntil) ||
                other.otpRequestCooldownUntil == otpRequestCooldownUntil) &&
            (identical(other.otpVerifiedSuccess, otpVerifiedSuccess) ||
                other.otpVerifiedSuccess == otpVerifiedSuccess) &&
            (identical(other.changePasswordSuccess, changePasswordSuccess) ||
                other.changePasswordSuccess == changePasswordSuccess) &&
            (identical(other.passwordUpdateSuccess, passwordUpdateSuccess) ||
                other.passwordUpdateSuccess == passwordUpdateSuccess) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.user, user) || other.user == user) &&
            (identical(other.logoutSuccess, logoutSuccess) ||
                other.logoutSuccess == logoutSuccess) &&
            (identical(other.registerSuccessMessage, registerSuccessMessage) ||
                other.registerSuccessMessage == registerSuccessMessage) &&
            (identical(other.resendVerificationMessage,
                    resendVerificationMessage) ||
                other.resendVerificationMessage == resendVerificationMessage));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      isLoading,
      requestOtpSuccess,
      otpRequest,
      otpRequestCooldownUntil,
      otpVerifiedSuccess,
      changePasswordSuccess,
      passwordUpdateSuccess,
      errorMessage,
      user,
      logoutSuccess,
      registerSuccessMessage,
      resendVerificationMessage);

  @override
  String toString() {
    return 'AuthState(isLoading: $isLoading, requestOtpSuccess: $requestOtpSuccess, otpRequest: $otpRequest, otpRequestCooldownUntil: $otpRequestCooldownUntil, otpVerifiedSuccess: $otpVerifiedSuccess, changePasswordSuccess: $changePasswordSuccess, passwordUpdateSuccess: $passwordUpdateSuccess, errorMessage: $errorMessage, user: $user, logoutSuccess: $logoutSuccess, registerSuccessMessage: $registerSuccessMessage, resendVerificationMessage: $resendVerificationMessage)';
  }
}

/// @nodoc
abstract mixin class $AuthStateCopyWith<$Res> {
  factory $AuthStateCopyWith(AuthState value, $Res Function(AuthState) _then) =
      _$AuthStateCopyWithImpl;
  @useResult
  $Res call(
      {bool isLoading,
      bool requestOtpSuccess,
      OtpRequestResult? otpRequest,
      DateTime? otpRequestCooldownUntil,
      bool otpVerifiedSuccess,
      bool changePasswordSuccess,
      bool passwordUpdateSuccess,
      String? errorMessage,
      UserEntity? user,
      bool logoutSuccess,
      String? registerSuccessMessage,
      String? resendVerificationMessage});
}

/// @nodoc
class _$AuthStateCopyWithImpl<$Res> implements $AuthStateCopyWith<$Res> {
  _$AuthStateCopyWithImpl(this._self, this._then);

  final AuthState _self;
  final $Res Function(AuthState) _then;

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? requestOtpSuccess = null,
    Object? otpRequest = freezed,
    Object? otpRequestCooldownUntil = freezed,
    Object? otpVerifiedSuccess = null,
    Object? changePasswordSuccess = null,
    Object? passwordUpdateSuccess = null,
    Object? errorMessage = freezed,
    Object? user = freezed,
    Object? logoutSuccess = null,
    Object? registerSuccessMessage = freezed,
    Object? resendVerificationMessage = freezed,
  }) {
    return _then(_self.copyWith(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      requestOtpSuccess: null == requestOtpSuccess
          ? _self.requestOtpSuccess
          : requestOtpSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      otpRequest: freezed == otpRequest
          ? _self.otpRequest
          : otpRequest // ignore: cast_nullable_to_non_nullable
              as OtpRequestResult?,
      otpRequestCooldownUntil: freezed == otpRequestCooldownUntil
          ? _self.otpRequestCooldownUntil
          : otpRequestCooldownUntil // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      otpVerifiedSuccess: null == otpVerifiedSuccess
          ? _self.otpVerifiedSuccess
          : otpVerifiedSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      changePasswordSuccess: null == changePasswordSuccess
          ? _self.changePasswordSuccess
          : changePasswordSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      passwordUpdateSuccess: null == passwordUpdateSuccess
          ? _self.passwordUpdateSuccess
          : passwordUpdateSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      user: freezed == user
          ? _self.user
          : user // ignore: cast_nullable_to_non_nullable
              as UserEntity?,
      logoutSuccess: null == logoutSuccess
          ? _self.logoutSuccess
          : logoutSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      registerSuccessMessage: freezed == registerSuccessMessage
          ? _self.registerSuccessMessage
          : registerSuccessMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      resendVerificationMessage: freezed == resendVerificationMessage
          ? _self.resendVerificationMessage
          : resendVerificationMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [AuthState].
extension AuthStatePatterns on AuthState {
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
    TResult Function(_AuthState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AuthState() when $default != null:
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
    TResult Function(_AuthState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AuthState():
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
    TResult? Function(_AuthState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AuthState() when $default != null:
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
            bool requestOtpSuccess,
            OtpRequestResult? otpRequest,
            DateTime? otpRequestCooldownUntil,
            bool otpVerifiedSuccess,
            bool changePasswordSuccess,
            bool passwordUpdateSuccess,
            String? errorMessage,
            UserEntity? user,
            bool logoutSuccess,
            String? registerSuccessMessage,
            String? resendVerificationMessage)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AuthState() when $default != null:
        return $default(
            _that.isLoading,
            _that.requestOtpSuccess,
            _that.otpRequest,
            _that.otpRequestCooldownUntil,
            _that.otpVerifiedSuccess,
            _that.changePasswordSuccess,
            _that.passwordUpdateSuccess,
            _that.errorMessage,
            _that.user,
            _that.logoutSuccess,
            _that.registerSuccessMessage,
            _that.resendVerificationMessage);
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
            bool requestOtpSuccess,
            OtpRequestResult? otpRequest,
            DateTime? otpRequestCooldownUntil,
            bool otpVerifiedSuccess,
            bool changePasswordSuccess,
            bool passwordUpdateSuccess,
            String? errorMessage,
            UserEntity? user,
            bool logoutSuccess,
            String? registerSuccessMessage,
            String? resendVerificationMessage)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AuthState():
        return $default(
            _that.isLoading,
            _that.requestOtpSuccess,
            _that.otpRequest,
            _that.otpRequestCooldownUntil,
            _that.otpVerifiedSuccess,
            _that.changePasswordSuccess,
            _that.passwordUpdateSuccess,
            _that.errorMessage,
            _that.user,
            _that.logoutSuccess,
            _that.registerSuccessMessage,
            _that.resendVerificationMessage);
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
            bool requestOtpSuccess,
            OtpRequestResult? otpRequest,
            DateTime? otpRequestCooldownUntil,
            bool otpVerifiedSuccess,
            bool changePasswordSuccess,
            bool passwordUpdateSuccess,
            String? errorMessage,
            UserEntity? user,
            bool logoutSuccess,
            String? registerSuccessMessage,
            String? resendVerificationMessage)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AuthState() when $default != null:
        return $default(
            _that.isLoading,
            _that.requestOtpSuccess,
            _that.otpRequest,
            _that.otpRequestCooldownUntil,
            _that.otpVerifiedSuccess,
            _that.changePasswordSuccess,
            _that.passwordUpdateSuccess,
            _that.errorMessage,
            _that.user,
            _that.logoutSuccess,
            _that.registerSuccessMessage,
            _that.resendVerificationMessage);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _AuthState implements AuthState {
  const _AuthState(
      {this.isLoading = false,
      this.requestOtpSuccess = false,
      this.otpRequest,
      this.otpRequestCooldownUntil,
      this.otpVerifiedSuccess = false,
      this.changePasswordSuccess = false,
      this.passwordUpdateSuccess = false,
      this.errorMessage,
      this.user,
      this.logoutSuccess = false,
      this.registerSuccessMessage,
      this.resendVerificationMessage});

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool requestOtpSuccess;
  @override
  final OtpRequestResult? otpRequest;
  @override
  final DateTime? otpRequestCooldownUntil;
// Diisi setelah submitOtp() berhasil (kode OTP terverifikasi) - DIPISAH
// dari requestOtpSuccess supaya tombol "Kirim ulang OTP" di layar
// verifikasi (yang memanggil ULANG event requestOtp) tidak salah
// ditangkap sebagai "OTP sudah diverifikasi" lalu memaksa pindah ke
// layar password baru sebelum pengguna benar-benar submit OTP.
  @override
  @JsonKey()
  final bool otpVerifiedSuccess;
  @override
  @JsonKey()
  final bool changePasswordSuccess;
  @override
  @JsonKey()
  final bool passwordUpdateSuccess;
  @override
  final String? errorMessage;
  @override
  final UserEntity? user;
  @override
  @JsonKey()
  final bool logoutSuccess;
// Diisi setelah registrasi berhasil (bukan lagi auto-login) - berisi
// pesan dari server yang memberi tahu pengguna untuk cek email.
  @override
  final String? registerSuccessMessage;
// Diisi setelah kirim ulang email verifikasi berhasil.
  @override
  final String? resendVerificationMessage;

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AuthStateCopyWith<_AuthState> get copyWith =>
      __$AuthStateCopyWithImpl<_AuthState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AuthState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.requestOtpSuccess, requestOtpSuccess) ||
                other.requestOtpSuccess == requestOtpSuccess) &&
            (identical(other.otpRequest, otpRequest) ||
                other.otpRequest == otpRequest) &&
            (identical(
                    other.otpRequestCooldownUntil, otpRequestCooldownUntil) ||
                other.otpRequestCooldownUntil == otpRequestCooldownUntil) &&
            (identical(other.otpVerifiedSuccess, otpVerifiedSuccess) ||
                other.otpVerifiedSuccess == otpVerifiedSuccess) &&
            (identical(other.changePasswordSuccess, changePasswordSuccess) ||
                other.changePasswordSuccess == changePasswordSuccess) &&
            (identical(other.passwordUpdateSuccess, passwordUpdateSuccess) ||
                other.passwordUpdateSuccess == passwordUpdateSuccess) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.user, user) || other.user == user) &&
            (identical(other.logoutSuccess, logoutSuccess) ||
                other.logoutSuccess == logoutSuccess) &&
            (identical(other.registerSuccessMessage, registerSuccessMessage) ||
                other.registerSuccessMessage == registerSuccessMessage) &&
            (identical(other.resendVerificationMessage,
                    resendVerificationMessage) ||
                other.resendVerificationMessage == resendVerificationMessage));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      isLoading,
      requestOtpSuccess,
      otpRequest,
      otpRequestCooldownUntil,
      otpVerifiedSuccess,
      changePasswordSuccess,
      passwordUpdateSuccess,
      errorMessage,
      user,
      logoutSuccess,
      registerSuccessMessage,
      resendVerificationMessage);

  @override
  String toString() {
    return 'AuthState(isLoading: $isLoading, requestOtpSuccess: $requestOtpSuccess, otpRequest: $otpRequest, otpRequestCooldownUntil: $otpRequestCooldownUntil, otpVerifiedSuccess: $otpVerifiedSuccess, changePasswordSuccess: $changePasswordSuccess, passwordUpdateSuccess: $passwordUpdateSuccess, errorMessage: $errorMessage, user: $user, logoutSuccess: $logoutSuccess, registerSuccessMessage: $registerSuccessMessage, resendVerificationMessage: $resendVerificationMessage)';
  }
}

/// @nodoc
abstract mixin class _$AuthStateCopyWith<$Res>
    implements $AuthStateCopyWith<$Res> {
  factory _$AuthStateCopyWith(
          _AuthState value, $Res Function(_AuthState) _then) =
      __$AuthStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool requestOtpSuccess,
      OtpRequestResult? otpRequest,
      DateTime? otpRequestCooldownUntil,
      bool otpVerifiedSuccess,
      bool changePasswordSuccess,
      bool passwordUpdateSuccess,
      String? errorMessage,
      UserEntity? user,
      bool logoutSuccess,
      String? registerSuccessMessage,
      String? resendVerificationMessage});
}

/// @nodoc
class __$AuthStateCopyWithImpl<$Res> implements _$AuthStateCopyWith<$Res> {
  __$AuthStateCopyWithImpl(this._self, this._then);

  final _AuthState _self;
  final $Res Function(_AuthState) _then;

  /// Create a copy of AuthState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? isLoading = null,
    Object? requestOtpSuccess = null,
    Object? otpRequest = freezed,
    Object? otpRequestCooldownUntil = freezed,
    Object? otpVerifiedSuccess = null,
    Object? changePasswordSuccess = null,
    Object? passwordUpdateSuccess = null,
    Object? errorMessage = freezed,
    Object? user = freezed,
    Object? logoutSuccess = null,
    Object? registerSuccessMessage = freezed,
    Object? resendVerificationMessage = freezed,
  }) {
    return _then(_AuthState(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      requestOtpSuccess: null == requestOtpSuccess
          ? _self.requestOtpSuccess
          : requestOtpSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      otpRequest: freezed == otpRequest
          ? _self.otpRequest
          : otpRequest // ignore: cast_nullable_to_non_nullable
              as OtpRequestResult?,
      otpRequestCooldownUntil: freezed == otpRequestCooldownUntil
          ? _self.otpRequestCooldownUntil
          : otpRequestCooldownUntil // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      otpVerifiedSuccess: null == otpVerifiedSuccess
          ? _self.otpVerifiedSuccess
          : otpVerifiedSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      changePasswordSuccess: null == changePasswordSuccess
          ? _self.changePasswordSuccess
          : changePasswordSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      passwordUpdateSuccess: null == passwordUpdateSuccess
          ? _self.passwordUpdateSuccess
          : passwordUpdateSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      user: freezed == user
          ? _self.user
          : user // ignore: cast_nullable_to_non_nullable
              as UserEntity?,
      logoutSuccess: null == logoutSuccess
          ? _self.logoutSuccess
          : logoutSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      registerSuccessMessage: freezed == registerSuccessMessage
          ? _self.registerSuccessMessage
          : registerSuccessMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      resendVerificationMessage: freezed == resendVerificationMessage
          ? _self.resendVerificationMessage
          : resendVerificationMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
