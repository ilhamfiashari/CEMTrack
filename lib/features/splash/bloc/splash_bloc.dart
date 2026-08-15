import 'package:smart_emission_tracker/features/splash/bloc/splash_event.dart';
import 'package:smart_emission_tracker/features/splash/bloc/splash_state.dart';
import 'package:smart_emission_tracker/imports.dart';

//NOTES: BLoC untuk state management
class SplashBloc extends Bloc<SplashEvent, SplashState> {
  SplashBloc() : super(const SplashState.initial()) {
    on<SplashEvent>(
      (event, emit) async {
        //Mengambil semua event yang tersedia untuk diberikan action ketika dipanggil
        await event.map(
          checkIsLogin: (value) async {
            //Delay 3 detik untuk splash
            await Future.delayed(const Duration(seconds: 3));

            //Ambil data yang tersimpan di local storage
            final isInit = await CommonUtils.readFromSecureStorage(
                key: CommonConstants.isInit);

            if (isInit.isEmpty) {
              emit(const SplashState.firstOpenApp());
              return;
            }

            //Ambil token yang tersimpan di local storage
            final token = await CommonUtils.readFromSecureStorage(
                key: CommonConstants.token);

            if (token.isEmpty) {
              //Jka belum ada token tersimpan kirim state belum login
              emit(const SplashState.notLoggedIn());
            } else {
              final role = await CommonUtils.readFromSecureStorage(
                  key: CommonConstants.role);
              emit(SplashState.loggedIn(role: role));
            }
          },
        );
      },
    );
  }
}
