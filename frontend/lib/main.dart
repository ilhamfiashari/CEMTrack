import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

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
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Di web, google_sign_in_web butuh `clientId` (bukan `serverClientId`,
  // yang memang tidak didukung di web) - nilainya sama dengan Web OAuth
  // Client ID (client_type 3) yang juga dipakai sebagai serverClientId
  // di Android/iOS.
  await GoogleSignIn.instance.initialize(
    clientId: kIsWeb ? CommonConstants.googleServerClientId : null,
    serverClientId: kIsWeb ? null : CommonConstants.googleServerClientId,
  );

  await initializeDateFormatting('id_ID', null);
  // 'en_US' juga diinisialisasi eksplisit (bukan cuma andalkan default
  // bawaan intl) supaya DateFormat locale-aware (mis. nama hari/bulan di
  // Detail Perjalanan Riwayat) tidak melempar LocaleDataException saat
  // LocaleCubit di-set ke Bahasa Inggris.
  await initializeDateFormatting('en_US', null);

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await init();

  // Resolve preferensi mode tampilan dari secure storage SEBELUM runApp(),
  // supaya build pertama seluruh widget tree (termasuk yang pakai
  // styleTextBlack()/styleTextGrey() yang tidak reaktif terhadap
  // Theme.of(context)) langsung dapat warna yang benar - lihat komentar di
  // ThemeCubit untuk kenapa ini penting.
  final initialThemeMode = await ThemeCubit.loadInitial();
  sl.registerSingleton<ThemeCubit>(ThemeCubit(initialThemeMode));

  // Sama seperti ThemeCubit di atas - resolve SEBELUM runApp() supaya build
  // pertama langsung memakai bahasa yang benar, bukan default lalu
  // rebuild.
  final initialLocale = await LocaleCubit.loadInitial();
  sl.registerSingleton<LocaleCubit>(LocaleCubit(initialLocale));

  // WAJIB sebelum runApp(): penjaga rute (lihat _guard di routes.dart)
  // membaca status login secara SINKRON, jadi statusnya harus sudah terisi
  // sebelum frame pertama. Kalau tidak, rute yang dibuka lewat deep link
  // akan sempat dianggap "belum login" (atau sebaliknya) pada frame awal.
  final authSession = AuthSession();
  await authSession.hydrate();
  sl.registerSingleton<AuthSession>(authSession);

  // Role dari perangkat cuma dugaan awal - konfirmasikan ke server supaya
  // role hasil sunting localStorage (di web) tidak bisa dipakai membuka
  // kerangka halaman admin. Diberi batas waktu singkat agar aplikasi tetap
  // cepat terbuka (dan tetap bisa dibuka saat offline); server tetap
  // menolak sendiri tiap request yang tidak berhak.
  await authSession
      .verifyWithServer()
      .timeout(const Duration(seconds: 5), onTimeout: () {});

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
