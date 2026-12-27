import 'dart:async';

import 'package:smart_emission_tracker/core/auth/google_auth_bootstrap.dart';
import 'package:smart_emission_tracker/core/maintenance/maintenance_controller.dart';
import 'package:smart_emission_tracker/core/startup/first_picture.dart';
import 'package:smart_emission_tracker/features/splash/bloc/splash_bloc.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import './core/widgets/copyright_overlay.dart';
import './imports.dart';

/// Titik masuk aplikasi.
///
/// Menyiapkan binding platform, format lokal, orientasi perangkat,
/// dan dependency injection sebelum menjalankan widget utama.
void main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  // FlutterForegroundTask menggunakan dart:isolate (ReceivePort.sendPort)
  // yang tidak didukung di web - lewati inisialisasi ini di platform web.
  if (!kIsWeb) {
    FlutterForegroundTask.initCommunicationPort();
  }

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // GetIt cuma mendaftarkan resep (registerLazySingleton/registerFactory),
  // tidak menjalankan apa pun - murah, jadi aman dipanggil paling awal.
  await init();

  final authSession = AuthSession();
  sl.registerSingleton<AuthSession>(authSession);

  final maintenance = MaintenanceController();
  sl.registerSingleton<MaintenanceController>(maintenance);

  // Hanya baca data lokal cepat sebelum runApp() dalam satu batch paralel
  // (tanpa menunggu jaringan HTTP, Firebase, atau GoogleSignIn) supaya layar
  // pertama & halaman Login muncul seketika.
  final hydrateFuture = authSession.hydrate();
  final initFlagFuture = SplashBloc.preloadInitFlag();
  final themeModeFuture = ThemeCubit.loadInitial();
  final localeFuture = LocaleCubit.loadInitial();
  final dateIdFuture = initializeDateFormatting('id_ID', null);
  final dateEnFuture = initializeDateFormatting('en_US', null);

  await Future.wait([
    hydrateFuture,
    initFlagFuture,
    themeModeFuture,
    localeFuture,
    dateIdFuture,
    dateEnFuture,
  ]);

  sl.registerSingleton<ThemeCubit>(ThemeCubit(await themeModeFuture));
  sl.registerSingleton<LocaleCubit>(LocaleCubit(await localeFuture));

  // Pratinjau lokal halaman maintenance tanpa backend yang mendukungnya:
  //   flutter run -d chrome --web-port=5001 --dart-define=PREVIEW_MAINTENANCE=true
  // Bawaannya false, jadi tidak berpengaruh di build produksi.
  if (const bool.fromEnvironment('PREVIEW_MAINTENANCE')) {
    final now = DateTime.now().toUtc();
    maintenance.reportBlocked({
      'maintenance': true,
      'maintenance_status': {
        'active': true,
        'starts_at': now.subtract(const Duration(minutes: 20)).toIso8601String(),
        'ends_at': now.add(const Duration(minutes: 40)).toIso8601String(),
        'message': 'Peningkatan kapasitas server database.',
        'server_time': now.toIso8601String(),
      },
    });
  }

  // Mulai pengecekan jaringan & SDK berat di latar belakang agar tidak
  // menahan frame pertama. GoRouter sudah berlangganan AuthSession dan
  // MaintenanceController (lihat routes.dart), sehingga bila server sedang
  // maintenance atau sesi tidak valid, rute langsung dialihkan otomatis.
  unawaited(
    maintenance
        .refresh()
        .timeout(const Duration(seconds: 3), onTimeout: () {})
        .catchError((Object _) {}),
  );
  if (authSession.isLoggedIn) {
    unawaited(
      authSession
          .verifyWithServer()
          .timeout(const Duration(seconds: 2), onTimeout: () {})
          .catchError((Object _) {}),
    );
  }
  GoogleAuthBootstrap.warmUp();

  // Di web, pengguna yang sudah masuk langsung ke dashboard tanpa danau.
  FirstPicture.holdFor(
    binding,
    FirstPicture.load(withLandscape: !kIsWeb || !authSession.isLoggedIn),
  );
  runApp(const MyApp());
}

/// Widget akar untuk aplikasi.
///
/// Menyediakan tema global, navigasi, dan dukungan lokal.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider<ThemeCubit>.value(
      value: sl<ThemeCubit>(),
      child: BlocProvider<LocaleCubit>.value(
        value: sl<LocaleCubit>(),
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return BlocBuilder<LocaleCubit, Locale>(
              builder: (context, locale) {
                // Nama hari dan bulan ikut bahasa aplikasi.
                Intl.defaultLocale = locale.languageCode == 'en'
                    ? 'en_US'
                    : 'id_ID';
                return MaterialApp.router(
                  title: 'CEMTrack',
                  theme: appTheme(isDark: false),
                  darkTheme: appTheme(isDark: true),
                  themeMode: themeMode,
                  routerConfig: routes,
                  // Label "© <tahun> CEMTrack" di pojok kiri bawah layar desktop
                  // (di HP hanya tampil di halaman login).
                  // Skala teks sistem dibatasi maks. 1,2x: pengaturan "ukuran
                  // font" besar di sebagian HP Android membuat judul header
                  // dan kartu terpotong/berantakan.
                  builder: (context, child) =>
                      MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.2,
                    child: CopyrightOverlay(
                      child: child ?? const SizedBox.shrink(),
                    ),
                  ),
                  debugShowCheckedModeBanner: false,
                  locale: locale,
                  localizationsDelegates: const [
                    AppLocalizations.delegate,
                    GlobalMaterialLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                  ],
                  supportedLocales: LocaleCubit.supported,
                );
              },
            );
          },
        ),
      ),
    );
  }
}
