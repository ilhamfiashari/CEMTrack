import 'package:smart_emission_tracker/features/splash/bloc/splash_event.dart';
import 'package:smart_emission_tracker/features/splash/bloc/splash_state.dart';
import 'package:smart_emission_tracker/imports.dart';

//NOTES: BLoC untuk state management
class SplashBloc extends Bloc<SplashEvent, SplashState> {
  /// Nilai in-memory dari [CommonConstants.isInit] yang dibaca paralel saat
  /// startup (main.dart) agar layar Splash tidak perlu membaca Keystore lagi.
  static String? _cachedInitFlag;

  static Future<void> preloadInitFlag() async {
    _cachedInitFlag = await CommonUtils.readFromSecureStorage(
      key: CommonConstants.isInit,
    );
  }

  static void markOnboardingCompleted() {
    _cachedInitFlag = 'true';
  }

  SplashBloc() : super(const SplashState.initial()) {
    on<SplashEvent>(
      (event, emit) async {
        //Mengambil semua event yang tersedia untuk diberikan action ketika dipanggil
        await event.map(
          checkIsLogin: (value) async {
            final isInit = _cachedInitFlag ??
                await CommonUtils.readFromSecureStorage(
                  key: CommonConstants.isInit,
                );
            _cachedInitFlag = isInit;

            if (isInit.isEmpty) {
              emit(const SplashState.firstOpenApp());
              return;
            }

            // Token & role sudah dibaca AuthSession.hydrate() sebelum
            // runApp() (lihat main.dart) - pakai nilai in-memory itu, bukan
            // baca ulang secure storage (lebih cepat & tidak redundan).
            final authSession = sl<AuthSession>();
            if (!authSession.isLoggedIn) {
              //Jka belum ada token tersimpan kirim state belum login
              emit(const SplashState.notLoggedIn());
            } else {
              emit(SplashState.loggedIn(role: authSession.role));
            }
          },
        );
      },
    );
  }
}
