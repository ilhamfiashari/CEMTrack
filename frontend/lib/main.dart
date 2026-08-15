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

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await init();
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
    return MaterialApp.router(
      title: 'CEMTrack',
      theme: appTheme(isDark: false),
      routerConfig: routes,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: const [Locale('id', 'ID')],
    );
  }
}
