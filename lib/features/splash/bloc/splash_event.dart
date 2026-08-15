import 'package:smart_emission_tracker/imports.dart';

part 'splash_event.freezed.dart';

//Freezed agar event bersifat immutable
@freezed
class SplashEvent with _$SplashEvent {
  //Event untuk mengecek apakah sudah login
  const factory SplashEvent.checkIsLogin() = _CheckIsLogin;
}
