import 'package:smart_emission_tracker/core/maintenance/maintenance_controller.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import './core/widgets/copyright_overlay.dart';
import './imports.dart';
import 'firebase_options.dart';

/// Titik masuk aplikasi.
///
/// Menyiapkan binding platform, format lokal, orientasi perangkat,
/// dan dependency injection sebelum menjalankan widget utama.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
  // tidak menjalankan apa pun - murah, jadi aman dipanggil paling awal
  // supaya sl<DioClient>() sudah siap dipakai authSession.verifyWithServer()
  // di bawah.
  await init();

  // AuthSession WAJIB di-hydrate duluan (dan TERPISAH dari Future.wait di
  // bawah) supaya authSession.verifyWithServer() - yang butuh token hasil
  // hydrate() - bisa langsung jalan BERBARENGAN dengan Firebase/GoogleSignIn,
  // bukan menunggu keduanya selesai dulu baru mulai. hydrate() sendiri cuma
  // satu pembacaan secure storage, jadi tambahan waktunya kecil.
  final authSession = AuthSession();
  await authSession.hydrate();
  sl.registerSingleton<AuthSession>(authSession);

  // Status maintenance dibaca SEBELUM runApp() supaya frame pertama pun sudah
  // dijaga (pengguna biasa tidak sempat melihat login/beranda saat server
  // sedang maintenance). Didaftarkan dulu agar 503 dari verifyWithServer()
  // di bawah juga tertangkap.
  final maintenance = MaintenanceController();
  sl.registerSingleton<MaintenanceController>(maintenance);
  final maintenanceFuture =
      maintenance.refresh().timeout(const Duration(seconds: 3), onTimeout: () {});

  // Role dari perangkat cuma dugaan awal - konfirmasikan ke server supaya
  // role hasil sunting localStorage (di web) tidak bisa dipakai membuka
  // kerangka halaman admin. Timeout dibuat singkat (bukan 5 detik seperti
  // sebelumnya) supaya jaringan lambat/offline tidak menahan splash lama;
  // server tetap menolak sendiri tiap request yang tidak berhak.
  final verifyFuture = authSession
      .verifyWithServer()
      .timeout(const Duration(seconds: 2), onTimeout: () {});

  // Langkah-langkah di bawah ini saling independen (tidak ada yang butuh
  // hasil yang lain) - dijalankan SEKALIGUS, bukan berurutan, supaya total
  // waktu tunggu = yang paling lambat di antaranya, bukan jumlah semuanya.
  // Ini penyebab utama splash yang lama sebelumnya.
  final firebaseFuture =
      Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Di web, google_sign_in_web butuh `clientId` (bukan `serverClientId`,
  // yang memang tidak didukung di web) - nilainya sama dengan Web OAuth
  // Client ID (client_type 3) yang juga dipakai sebagai serverClientId
  // di Android/iOS.
  final googleSignInFuture = GoogleSignIn.instance.initialize(
    clientId: kIsWeb ? CommonConstants.googleServerClientId : null,
    serverClientId: kIsWeb ? null : CommonConstants.googleServerClientId,
  );
  // 'en_US' juga diinisialisasi eksplisit (bukan cuma andalkan default
  // bawaan intl) supaya DateFormat locale-aware (mis. nama hari/bulan di
  // Detail Perjalanan Riwayat) tidak melempar LocaleDataException saat
  // LocaleCubit di-set ke Bahasa Inggris.
  final dateIdFuture = initializeDateFormatting('id_ID', null);
  final dateEnFuture = initializeDateFormatting('en_US', null);
  // Resolve preferensi mode tampilan & bahasa dari secure storage SEBELUM
  // runApp(), supaya build pertama seluruh widget tree (termasuk yang pakai
  // styleTextBlack()/styleTextGrey() yang tidak reaktif terhadap
  // Theme.of(context)) langsung dapat warna/bahasa yang benar - lihat
  // komentar di ThemeCubit/LocaleCubit untuk kenapa ini penting.
  final themeModeFuture = ThemeCubit.loadInitial();
  final localeFuture = LocaleCubit.loadInitial();

  await Future.wait([
    firebaseFuture,
    googleSignInFuture,
    dateIdFuture,
    dateEnFuture,
    themeModeFuture,
    localeFuture,
    verifyFuture,
    maintenanceFuture,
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
