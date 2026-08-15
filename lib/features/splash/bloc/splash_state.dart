import 'package:smart_emission_tracker/imports.dart';
part 'splash_state.freezed.dart';

@freezed
class SplashState with _$SplashState {
  //State awal saat halaman dibuka
  const factory SplashState.initial() = _Initial;

  //State ketika sudah pernah login
  const factory SplashState.loggedIn({String? role}) = _LoggedIn;

  //State ketika belum login
  const factory SplashState.notLoggedIn() = _NotLoggedIn;

  //State ketika baru membuka app
  const factory SplashState.firstOpenApp() = _FirstOpenApp;
}
