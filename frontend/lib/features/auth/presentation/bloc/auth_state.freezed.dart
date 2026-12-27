// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthState {

 bool get isLoading; bool get requestOtpSuccess; OtpRequestResult? get otpRequest; DateTime? get otpRequestCooldownUntil; bool get otpVerifiedSuccess; String? get passwordResetToken; bool get changePasswordSuccess; bool get passwordUpdateSuccess; String? get errorMessage; UserEntity? get user; bool get logoutSuccess; String? get registerSuccessMessage; String? get resendVerificationMessage;
/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthStateCopyWith<AuthState> get copyWith => _$AuthStateCopyWithImpl<AuthState>(this as AuthState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuthState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthState&&(identical(other.isLoading, _this.isLoading) || other.isLoading == _this.isLoading)&&(identical(other.requestOtpSuccess, _this.requestOtpSuccess) || other.requestOtpSuccess == _this.requestOtpSuccess)&&(identical(other.otpRequest, _this.otpRequest) || other.otpRequest == _this.otpRequest)&&(identical(other.otpRequestCooldownUntil, _this.otpRequestCooldownUntil) || other.otpRequestCooldownUntil == _this.otpRequestCooldownUntil)&&(identical(other.otpVerifiedSuccess, _this.otpVerifiedSuccess) || other.otpVerifiedSuccess == _this.otpVerifiedSuccess)&&(identical(other.passwordResetToken, _this.passwordResetToken) || other.passwordResetToken == _this.passwordResetToken)&&(identical(other.changePasswordSuccess, _this.changePasswordSuccess) || other.changePasswordSuccess == _this.changePasswordSuccess)&&(identical(other.passwordUpdateSuccess, _this.passwordUpdateSuccess) || other.passwordUpdateSuccess == _this.passwordUpdateSuccess)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage)&&(identical(other.user, _this.user) || other.user == _this.user)&&(identical(other.logoutSuccess, _this.logoutSuccess) || other.logoutSuccess == _this.logoutSuccess)&&(identical(other.registerSuccessMessage, _this.registerSuccessMessage) || other.registerSuccessMessage == _this.registerSuccessMessage)&&(identical(other.resendVerificationMessage, _this.resendVerificationMessage) || other.resendVerificationMessage == _this.resendVerificationMessage));
}


@override
int get hashCode {
  final _this = this as AuthState;
  return Object.hash(runtimeType,_this.isLoading,_this.requestOtpSuccess,_this.otpRequest,_this.otpRequestCooldownUntil,_this.otpVerifiedSuccess,_this.passwordResetToken,_this.changePasswordSuccess,_this.passwordUpdateSuccess,_this.errorMessage,_this.user,_this.logoutSuccess,_this.registerSuccessMessage,_this.resendVerificationMessage);
}

@override
String toString() {
  final _this = this as AuthState;
  return 'AuthState(isLoading: ${_this.isLoading}, requestOtpSuccess: ${_this.requestOtpSuccess}, otpRequest: ${_this.otpRequest}, otpRequestCooldownUntil: ${_this.otpRequestCooldownUntil}, otpVerifiedSuccess: ${_this.otpVerifiedSuccess}, passwordResetToken: ${_this.passwordResetToken}, changePasswordSuccess: ${_this.changePasswordSuccess}, passwordUpdateSuccess: ${_this.passwordUpdateSuccess}, errorMessage: ${_this.errorMessage}, user: ${_this.user}, logoutSuccess: ${_this.logoutSuccess}, registerSuccessMessage: ${_this.registerSuccessMessage}, resendVerificationMessage: ${_this.resendVerificationMessage})';
}


}

/// @nodoc
abstract mixin class $AuthStateCopyWith<$Res>  {
  factory $AuthStateCopyWith(AuthState value, $Res Function(AuthState) _then) = _$AuthStateCopyWithImpl;
@useResult
$Res call({
 bool isLoading, bool requestOtpSuccess, OtpRequestResult? otpRequest, DateTime? otpRequestCooldownUntil, bool otpVerifiedSuccess, String? passwordResetToken, bool changePasswordSuccess, bool passwordUpdateSuccess, String? errorMessage, UserEntity? user, bool logoutSuccess, String? registerSuccessMessage, String? resendVerificationMessage
});




}
/// @nodoc
class _$AuthStateCopyWithImpl<$Res>
    implements $AuthStateCopyWith<$Res> {
  _$AuthStateCopyWithImpl(this._self, this._then);

  final AuthState _self;
  final $Res Function(AuthState) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isLoading = null,Object? requestOtpSuccess = null,Object? otpRequest = freezed,Object? otpRequestCooldownUntil = freezed,Object? otpVerifiedSuccess = null,Object? passwordResetToken = freezed,Object? changePasswordSuccess = null,Object? passwordUpdateSuccess = null,Object? errorMessage = freezed,Object? user = freezed,Object? logoutSuccess = null,Object? registerSuccessMessage = freezed,Object? resendVerificationMessage = freezed,}) {
  return _then(AuthState(
isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,requestOtpSuccess: null == requestOtpSuccess ? _self.requestOtpSuccess : requestOtpSuccess // ignore: cast_nullable_to_non_nullable
as bool,otpRequest: freezed == otpRequest ? _self.otpRequest : otpRequest // ignore: cast_nullable_to_non_nullable
as OtpRequestResult?,otpRequestCooldownUntil: freezed == otpRequestCooldownUntil ? _self.otpRequestCooldownUntil : otpRequestCooldownUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,otpVerifiedSuccess: null == otpVerifiedSuccess ? _self.otpVerifiedSuccess : otpVerifiedSuccess // ignore: cast_nullable_to_non_nullable
as bool,passwordResetToken: freezed == passwordResetToken ? _self.passwordResetToken : passwordResetToken // ignore: cast_nullable_to_non_nullable
as String?,changePasswordSuccess: null == changePasswordSuccess ? _self.changePasswordSuccess : changePasswordSuccess // ignore: cast_nullable_to_non_nullable
as bool,passwordUpdateSuccess: null == passwordUpdateSuccess ? _self.passwordUpdateSuccess : passwordUpdateSuccess // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity?,logoutSuccess: null == logoutSuccess ? _self.logoutSuccess : logoutSuccess // ignore: cast_nullable_to_non_nullable
as bool,registerSuccessMessage: freezed == registerSuccessMessage ? _self.registerSuccessMessage : registerSuccessMessage // ignore: cast_nullable_to_non_nullable
as String?,resendVerificationMessage: freezed == resendVerificationMessage ? _self.resendVerificationMessage : resendVerificationMessage // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthState value)  $default,){
final _that = this;
switch (_that) {
case _AuthState():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthState value)?  $default,){
final _that = this;
switch (_that) {
case _AuthState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isLoading,  bool requestOtpSuccess,  OtpRequestResult? otpRequest,  DateTime? otpRequestCooldownUntil,  bool otpVerifiedSuccess,  String? passwordResetToken,  bool changePasswordSuccess,  bool passwordUpdateSuccess,  String? errorMessage,  UserEntity? user,  bool logoutSuccess,  String? registerSuccessMessage,  String? resendVerificationMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthState() when $default != null:
return $default(_that.isLoading,_that.requestOtpSuccess,_that.otpRequest,_that.otpRequestCooldownUntil,_that.otpVerifiedSuccess,_that.passwordResetToken,_that.changePasswordSuccess,_that.passwordUpdateSuccess,_that.errorMessage,_that.user,_that.logoutSuccess,_that.registerSuccessMessage,_that.resendVerificationMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isLoading,  bool requestOtpSuccess,  OtpRequestResult? otpRequest,  DateTime? otpRequestCooldownUntil,  bool otpVerifiedSuccess,  String? passwordResetToken,  bool changePasswordSuccess,  bool passwordUpdateSuccess,  String? errorMessage,  UserEntity? user,  bool logoutSuccess,  String? registerSuccessMessage,  String? resendVerificationMessage)  $default,) {final _that = this;
switch (_that) {
case _AuthState():
return $default(_that.isLoading,_that.requestOtpSuccess,_that.otpRequest,_that.otpRequestCooldownUntil,_that.otpVerifiedSuccess,_that.passwordResetToken,_that.changePasswordSuccess,_that.passwordUpdateSuccess,_that.errorMessage,_that.user,_that.logoutSuccess,_that.registerSuccessMessage,_that.resendVerificationMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isLoading,  bool requestOtpSuccess,  OtpRequestResult? otpRequest,  DateTime? otpRequestCooldownUntil,  bool otpVerifiedSuccess,  String? passwordResetToken,  bool changePasswordSuccess,  bool passwordUpdateSuccess,  String? errorMessage,  UserEntity? user,  bool logoutSuccess,  String? registerSuccessMessage,  String? resendVerificationMessage)?  $default,) {final _that = this;
switch (_that) {
case _AuthState() when $default != null:
return $default(_that.isLoading,_that.requestOtpSuccess,_that.otpRequest,_that.otpRequestCooldownUntil,_that.otpVerifiedSuccess,_that.passwordResetToken,_that.changePasswordSuccess,_that.passwordUpdateSuccess,_that.errorMessage,_that.user,_that.logoutSuccess,_that.registerSuccessMessage,_that.resendVerificationMessage);case _:
  return null;

}
}

}

/// @nodoc


class _AuthState implements AuthState {
  const _AuthState({this.isLoading = false, this.requestOtpSuccess = false, this.otpRequest, this.otpRequestCooldownUntil, this.otpVerifiedSuccess = false, this.passwordResetToken, this.changePasswordSuccess = false, this.passwordUpdateSuccess = false, this.errorMessage, this.user, this.logoutSuccess = false, this.registerSuccessMessage, this.resendVerificationMessage});
  

@override@JsonKey() final  bool isLoading;
@override@JsonKey() final  bool requestOtpSuccess;
@override final  OtpRequestResult? otpRequest;
@override final  DateTime? otpRequestCooldownUntil;
@override@JsonKey() final  bool otpVerifiedSuccess;
@override final  String? passwordResetToken;
@override@JsonKey() final  bool changePasswordSuccess;
@override@JsonKey() final  bool passwordUpdateSuccess;
@override final  String? errorMessage;
@override final  UserEntity? user;
@override@JsonKey() final  bool logoutSuccess;
@override final  String? registerSuccessMessage;
@override final  String? resendVerificationMessage;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthStateCopyWith<_AuthState> get copyWith => __$AuthStateCopyWithImpl<_AuthState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthState&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.requestOtpSuccess, requestOtpSuccess) || other.requestOtpSuccess == requestOtpSuccess)&&(identical(other.otpRequest, otpRequest) || other.otpRequest == otpRequest)&&(identical(other.otpRequestCooldownUntil, otpRequestCooldownUntil) || other.otpRequestCooldownUntil == otpRequestCooldownUntil)&&(identical(other.otpVerifiedSuccess, otpVerifiedSuccess) || other.otpVerifiedSuccess == otpVerifiedSuccess)&&(identical(other.passwordResetToken, passwordResetToken) || other.passwordResetToken == passwordResetToken)&&(identical(other.changePasswordSuccess, changePasswordSuccess) || other.changePasswordSuccess == changePasswordSuccess)&&(identical(other.passwordUpdateSuccess, passwordUpdateSuccess) || other.passwordUpdateSuccess == passwordUpdateSuccess)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.user, user) || other.user == user)&&(identical(other.logoutSuccess, logoutSuccess) || other.logoutSuccess == logoutSuccess)&&(identical(other.registerSuccessMessage, registerSuccessMessage) || other.registerSuccessMessage == registerSuccessMessage)&&(identical(other.resendVerificationMessage, resendVerificationMessage) || other.resendVerificationMessage == resendVerificationMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isLoading,requestOtpSuccess,otpRequest,otpRequestCooldownUntil,otpVerifiedSuccess,passwordResetToken,changePasswordSuccess,passwordUpdateSuccess,errorMessage,user,logoutSuccess,registerSuccessMessage,resendVerificationMessage);
}

@override
String toString() {
    return 'AuthState(isLoading: $isLoading, requestOtpSuccess: $requestOtpSuccess, otpRequest: $otpRequest, otpRequestCooldownUntil: $otpRequestCooldownUntil, otpVerifiedSuccess: $otpVerifiedSuccess, passwordResetToken: $passwordResetToken, changePasswordSuccess: $changePasswordSuccess, passwordUpdateSuccess: $passwordUpdateSuccess, errorMessage: $errorMessage, user: $user, logoutSuccess: $logoutSuccess, registerSuccessMessage: $registerSuccessMessage, resendVerificationMessage: $resendVerificationMessage)';
}


}

/// @nodoc
abstract mixin class _$AuthStateCopyWith<$Res> implements $AuthStateCopyWith<$Res> {
  factory _$AuthStateCopyWith(_AuthState value, $Res Function(_AuthState) _then) = __$AuthStateCopyWithImpl;
@override @useResult
$Res call({
 bool isLoading, bool requestOtpSuccess, OtpRequestResult? otpRequest, DateTime? otpRequestCooldownUntil, bool otpVerifiedSuccess, String? passwordResetToken, bool changePasswordSuccess, bool passwordUpdateSuccess, String? errorMessage, UserEntity? user, bool logoutSuccess, String? registerSuccessMessage, String? resendVerificationMessage
});




}
/// @nodoc
class __$AuthStateCopyWithImpl<$Res>
    implements _$AuthStateCopyWith<$Res> {
  __$AuthStateCopyWithImpl(this._self, this._then);

  final _AuthState _self;
  final $Res Function(_AuthState) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isLoading = null,Object? requestOtpSuccess = null,Object? otpRequest = freezed,Object? otpRequestCooldownUntil = freezed,Object? otpVerifiedSuccess = null,Object? passwordResetToken = freezed,Object? changePasswordSuccess = null,Object? passwordUpdateSuccess = null,Object? errorMessage = freezed,Object? user = freezed,Object? logoutSuccess = null,Object? registerSuccessMessage = freezed,Object? resendVerificationMessage = freezed,}) {
  return _then(_AuthState(
isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,requestOtpSuccess: null == requestOtpSuccess ? _self.requestOtpSuccess : requestOtpSuccess // ignore: cast_nullable_to_non_nullable
as bool,otpRequest: freezed == otpRequest ? _self.otpRequest : otpRequest // ignore: cast_nullable_to_non_nullable
as OtpRequestResult?,otpRequestCooldownUntil: freezed == otpRequestCooldownUntil ? _self.otpRequestCooldownUntil : otpRequestCooldownUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,otpVerifiedSuccess: null == otpVerifiedSuccess ? _self.otpVerifiedSuccess : otpVerifiedSuccess // ignore: cast_nullable_to_non_nullable
as bool,passwordResetToken: freezed == passwordResetToken ? _self.passwordResetToken : passwordResetToken // ignore: cast_nullable_to_non_nullable
as String?,changePasswordSuccess: null == changePasswordSuccess ? _self.changePasswordSuccess : changePasswordSuccess // ignore: cast_nullable_to_non_nullable
as bool,passwordUpdateSuccess: null == passwordUpdateSuccess ? _self.passwordUpdateSuccess : passwordUpdateSuccess // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity?,logoutSuccess: null == logoutSuccess ? _self.logoutSuccess : logoutSuccess // ignore: cast_nullable_to_non_nullable
as bool,registerSuccessMessage: freezed == registerSuccessMessage ? _self.registerSuccessMessage : registerSuccessMessage // ignore: cast_nullable_to_non_nullable
as String?,resendVerificationMessage: freezed == resendVerificationMessage ? _self.resendVerificationMessage : resendVerificationMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
