import 'package:smart_emission_tracker/features/add_vehicle/presentation/add_vehicle_screen.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_bloc.dart';
import 'package:smart_emission_tracker/features/admin/about/presentation/bloc/about_bloc.dart';
import 'package:smart_emission_tracker/features/admin/emission_insight/presentation/emission_insight_screen.dart';
import 'package:smart_emission_tracker/features/admin/eco_tips/presentation/eco_tips_screen.dart';
import 'package:smart_emission_tracker/features/admin/privacy_policy/presentation/privacy_policy_screen.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/home_admin_screen.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/admin_notifications_screen.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_bloc.dart';
import 'package:smart_emission_tracker/features/admin/question/presentation/bloc/question_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/forgot_password/forgot_password_screen.dart';
import 'package:smart_emission_tracker/features/auth/presentation/input_otp/input_otp_screen.dart';
import 'package:smart_emission_tracker/features/auth/presentation/input_otp/input_otp_route_args.dart';
import 'package:smart_emission_tracker/features/auth/presentation/login/login_screen.dart';
import 'package:smart_emission_tracker/features/choose_vehicle/choose_vehicle_screen.dart';
import 'package:smart_emission_tracker/features/faq/presentation/faq_screen.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:smart_emission_tracker/features/input_vehicle_data/input_vehicle_data_screen.dart';
import 'package:smart_emission_tracker/features/splash/bloc/splash_bloc.dart';
import 'package:smart_emission_tracker/features/splash/splash_screen.dart';
import 'package:smart_emission_tracker/features/weekly_report/presentation/bloc/weekly_bloc.dart';
import 'package:smart_emission_tracker/shared/data/model/question_model.dart';

import 'features/admin/about/presentation/about_screen.dart';
import 'features/admin/question/presentation/add/add_question_screen.dart';
import 'features/admin/question/questions_screen.dart';
import 'features/auth/presentation/change_password/change_password_screen.dart';
import 'features/auth/presentation/update_password/update_password_screen.dart';
import 'features/auth/presentation/register/register_screen.dart';
import 'features/faq/presentation/bloc/question_bloc.dart';
import 'features/home/home_screen.dart';
import 'features/landing/landing_screen.dart';
import 'core/security/google_redirect.dart';
import 'core/maintenance/maintenance_controller.dart';
import 'features/maintenance/presentation/maintenance_screen.dart';
import 'features/not_found/not_found_screen.dart';
import 'features/auth/presentation/widgets/auth_stage.dart';
import 'features/weekly_report/presentation/weekly_report_screen.dart';
import 'imports.dart';

/// Kunci navigasi yang digunakan oleh router utama.
///
/// Memungkinkan aksi navigasi dari kode non-widget, misalnya dari handler
/// respons jaringan atau helper global.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

/// Membungkus widget layar dengan subscription reaktif ke [ThemeCubit].
///
/// Halaman yang sudah ter-push lewat GoRouter hidup di dalam Navigator milik
/// Router - ini jadi semacam batas rebuild tersendiri: perubahan ThemeCubit
/// di root (lihat BlocBuilder<ThemeCubit, ThemeMode> di main.dart) TIDAK
/// otomatis menembus batas itu untuk memicu build() ulang pada halaman yang
/// sudah aktif, walaupun properti seperti Scaffold.backgroundColor tetap
/// ikut berubah (karena itu baca Theme.of(context), sebuah dependency
/// InheritedWidget terpisah yang memang menembus batas Navigator). Akibatnya
/// banyak Text/Container di halaman yang sudah terbuka yang memakai
/// ThemeCubit.isDarkActive (getter statis, bukan reactive) tetap
/// menampilkan warna tema LAMA sampai ada rebuild lokal lain (mis. ganti
/// tab) atau reload manual browser.
///
/// Dengan membungkus widget layar di sini, setiap layar punya listener
/// ThemeCubit sendiri yang menembus batas Navigator tadi (BlocBuilder pakai
/// mekanisme InheritedWidget yang sama seperti Theme.of(context)), sehingga
/// begitu ThemeCubit berubah, build() layar ini (dan seluruh subtree di
/// bawahnya) langsung dipanggil ulang - tanpa perlu ganti tab atau reload.
Widget _themed(Widget Function() builder) {
  return BlocBuilder<ThemeCubit, ThemeMode>(
    builder: (context, _) => builder(),
  );
}

/// Rute bernama yang digunakan di seluruh aplikasi.
///
/// Menyatukan path rute membantu menjaga konsistensi navigasi dan mempermudah pembaruan.
class Routes {
  static const splash = '/';
  static const landing = '/landing';
  static const login = '/login';
  static const forgotPassword = '/forgot-password';
  static const changePassword = '/change-password';
  static const updatePassword = '/update-password';
  static const inputOtp = '/input-otp';
  static const register = '/register';
  static const home = '/home';
  static const weeklyReport = '/weekly-report';
  static const chooseVehicle = '/choose-vehicle';
  static const inputVehicleData = '/input-vehicle-data';
  static const addVehicle = '/add-vehicle';
  static const userQuestions = '/user-question';
  static const maintenance = '/maintenance';

  static const adminHome = '/admin/home';
  static const adminNotifications = '/admin/notifications';
  static const about = '/admin/about';
  static const questions = '/admin/questions';
  static const addQuestions = '/admin/questions/add';
  static const editQuestions = '/admin/questions/edit';
  static const emissionInsight = '/admin/emission-insight';
  static const ecoTips = '/admin/eco-tips';
  static const privacyPolicy = '/admin/privacy-policy';
}

/// Rute yang boleh dibuka TANPA login (layar splash, onboarding, dan
/// seluruh alur autentikasi). Semua path selain ini wajib login.
///
/// Sengaja daftar-izin (allowlist), bukan daftar-blokir: rute baru yang
/// nanti ditambahkan otomatis ikut terjaga, bukan otomatis terbuka.
const _publicRoutes = <String>{
  Routes.splash,
  Routes.landing,
  Routes.login,
  Routes.register,
  Routes.forgotPassword,
  Routes.inputOtp,
  Routes.changePassword,
};

/// Halaman alur autentikasi yang TIDAK boleh lagi dibuka kalau pengguna
/// sudah login (mencegah layar login sempat tampil di atas sesi aktif).
/// [Routes.splash] tidak masuk sini - layar itu memang pintu masuk yang
/// mengarahkan ulang berdasarkan role.
const _maintenanceOpenRoutes = <String>{
  Routes.maintenance,
  Routes.login,
  Routes.forgotPassword,
  Routes.inputOtp,
  Routes.changePassword,
};

const _authOnlyRoutes = <String>{
  Routes.landing,
  Routes.login,
  Routes.register,
  Routes.forgotPassword,
  Routes.inputOtp,
  Routes.changePassword,
};

/// Keputusan penjaga rute dalam bentuk fungsi MURNI (tanpa GetIt/BuildContext)
/// supaya aturannya bisa diuji langsung - lihat test/core/route_guard_test.dart.
///
/// Mengembalikan path tujuan pengalihan, atau null kalau [path] memang boleh
/// dibuka oleh pengunjung dengan status tersebut.
///
/// Ini BUKAN pengganti otorisasi server: backend tetap menolak sendiri lewat
/// `auth:sanctum` + middleware `admin`/`superadmin`. Fungsinya mencegah
/// antarmuka yang tidak berhak ikut ter-render, dan memastikan pengguna
/// langsung dilempar ke tempat yang benar.
@visibleForTesting
String? guardRedirect({
  required bool isLoggedIn,
  required bool isAdmin,
  required String path,
  bool hasGoogleRedirectCode = false,
  bool maintenanceActive = false,
}) {
  final isAdminArea = path == Routes.adminHome || path.startsWith('/admin/');

  // Mode maintenance: hanya admin yang melewati. Pengguna biasa yang sudah
  // login hanya boleh melihat layar maintenance; pengunjung boleh ke layar
  // itu dan ke pintu login (admin harus bisa masuk) serta pemulihan password.
  // Server tetap yang menegakkan (503) - ini cuma mencegah UI yang percuma.
  if (maintenanceActive && !isAdmin) {
    if (hasGoogleRedirectCode &&
        (path == Routes.splash || path == Routes.landing)) {
      return Routes.login;
    }
    if (isLoggedIn) return path == Routes.maintenance ? null : Routes.maintenance;
    return _maintenanceOpenRoutes.contains(path) ? null : Routes.maintenance;
  }

  // Layar maintenance tidak berarti apa-apa kalau maintenance sudah selesai
  // (atau pemiliknya admin): lempar ke tempat semula. Inilah yang membuat
  // halaman kembali normal OTOMATIS begitu status berubah.
  if (path == Routes.maintenance) {
    if (!isLoggedIn) return Routes.login;
    return isAdmin ? Routes.adminHome : Routes.home;
  }

  if (!isLoggedIn) {
    // Google mengembalikan browser ke '/login?google_redirect_code=...'.
    // Kode itu hanya ditukar menjadi sesi oleh LoginScreen dan kedaluwarsa
    // dalam dua menit, jadi jangan sampai splash/onboarding (yang memutuskan
    // lewat penyimpanan browser yang bisa saja kosong) menyimpangkannya.
    if (hasGoogleRedirectCode &&
        (path == Routes.splash || path == Routes.landing)) {
      return Routes.login;
    }

    // Belum login: hanya alur autentikasi yang boleh dibuka. Path lain -
    // termasuk deep link '/admin/home' atau '/home' yang diketik langsung -
    // dipotong ke login sebelum layarnya dibangun.
    return _publicRoutes.contains(path) ? null : Routes.login;
  }

  // Sudah login: kembalikan ke beranda sesuai role kalau mencoba membuka
  // layar login/registrasi lagi.
  final home = isAdmin ? Routes.adminHome : Routes.home;
  if (_authOnlyRoutes.contains(path)) return home;

  // Batas hak akses antar-role. Pengguna biasa yang mengetik '/admin/...'
  // tidak pernah melihat kerangka halaman admin, dan sebaliknya - inilah
  // yang sebelumnya bocor saat berpindah akun admin <-> user.
  if (isAdminArea && !isAdmin) return Routes.home;
  if (!isAdminArea && !_publicRoutes.contains(path) && isAdmin) {
    return Routes.adminHome;
  }

  return null;
}

/// Penjaga rute sisi klien.
///
/// Dijalankan GoRouter SEBELUM builder rute dipanggil, jadi halaman yang
/// tidak berhak tidak pernah sempat ter-render sama sekali - beda dengan
/// perilaku sebelumnya yang membiarkan halaman tampil dulu lalu baru gagal
/// saat request API balas 401/403 (halaman "kebuka sekilas").
String? _guard(BuildContext context, GoRouterState state) {
  final session = sl<AuthSession>();

  return guardRedirect(
    isLoggedIn: session.isLoggedIn,
    isAdmin: session.isAdmin,
    path: state.uri.path,
    hasGoogleRedirectCode: pendingGoogleRedirectCode() != null,
    maintenanceActive: sl.isRegistered<MaintenanceController>() &&
        sl<MaintenanceController>().isActive,
  );
}

/// Konfigurasi router untuk seluruh aplikasi.
///
/// Memetakan path rute ke widget layar dan memasang BLoC yang diperlukan.
final GoRouter routes = GoRouter(
    navigatorKey: rootNavigatorKey,
    errorBuilder: (context, state) => const NotFoundScreen(),
    // Dievaluasi ulang setiap kali status login berubah (login/logout/sesi
    // ditolak server), supaya halaman yang sedang terbuka ikut ditendang
    // saat itu juga - bukan menunggu navigasi berikutnya.
    refreshListenable: Listenable.merge([
      sl<AuthSession>(),
      if (sl.isRegistered<MaintenanceController>()) sl<MaintenanceController>(),
    ]),
    redirect: _guard,
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) {
          return BlocProvider(
            create: (context) => sl<SplashBloc>(),
            child: _themed(() => const SplashScreen()),
          );
        },
      ),
      GoRoute(
        path: Routes.maintenance,
        builder: (context, state) {
          return _themed(() => const MaintenanceScreen());
        },
      ),
      // Halaman sebelum masuk berbagi satu panggung: pemandangan, kepala
      // halaman dan kartunya tetap di tempat, hanya isi kartu yang berganti.
      ShellRoute(
        pageBuilder: (context, state, child) => CustomTransitionPage<void>(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 420),
          transitionsBuilder: (context, animation, _, child) => FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          ),
          child: _themed(() => AuthStage(child: child)),
        ),
        routes: [
          GoRoute(
            path: Routes.landing,
            pageBuilder: (context, state) {
              return authStagePage(
                key: state.pageKey,
                child: _themed(() => const LandingScreen()),
              );
            },
          ),
          GoRoute(
            path: Routes.login,
            pageBuilder: (context, state) {
              return authStagePage(
                key: state.pageKey,
                child: BlocProvider(
                  create: (context) => sl<AuthBloc>(),
                  child: _themed(() => const LoginScreen()),
                ),
              );
            },
          ),
          GoRoute(
            path: Routes.forgotPassword,
            pageBuilder: (context, state) {
              return authStagePage(
                key: state.pageKey,
                child: BlocProvider(
                  create: (context) => sl<AuthBloc>(),
                  child: _themed(() => const ForgotPasswordScreen()),
                ),
              );
            },
          ),
          GoRoute(
            path: Routes.inputOtp,
            // Dibuka langsung lewat URL atau setelah refresh, datanya tidak
            // ada: kembali ke awal alur, bukan layar galat.
            redirect: (context, state) => state.extra is InputOtpRouteArgs
                ? null
                : Routes.forgotPassword,
            pageBuilder: (context, state) {
              final args = state.extra as InputOtpRouteArgs;

              return authStagePage(
                key: state.pageKey,
                child: BlocProvider(
                  create: (context) => sl<AuthBloc>(),
                  child: _themed(() => InputOtpScreen(
                        email: args.email,
                        otpRequest: args.otpRequest,
                      )),
                ),
              );
            },
          ),
          GoRoute(
            path: Routes.changePassword,
            redirect: (context, state) => state.extra is ChangePasswordRouteArgs
                ? null
                : Routes.forgotPassword,
            pageBuilder: (context, state) {
              final args = state.extra as ChangePasswordRouteArgs;

              return authStagePage(
                key: state.pageKey,
                child: BlocProvider(
                  create: (context) => sl<AuthBloc>(),
                  child: _themed(() => ChangePasswordScreen(
                        email: args.email,
                        resetToken: args.resetToken,
                      )),
                ),
              );
            },
          ),
          GoRoute(
            path: Routes.register,
            pageBuilder: (context, state) {
              return authStagePage(
                key: state.pageKey,
                child: BlocProvider(
                  create: (context) => sl<AuthBloc>(),
                  child: _themed(() => const RegisterScreen()),
                ),
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: Routes.updatePassword,
        builder: (context, state) {
          return BlocProvider(
            create: (context) => sl<AuthBloc>(),
            child: _themed(() => const UpdatePasswordScreen()),
          );
        },
      ),
      GoRoute(
        path: Routes.home,
        builder: (context, state) {
          // Tautan langsung untuk setiap menu Home, berguna di web saat
          // halaman dibuka ulang atau dibagikan tanpa membawa `extra`.
          final tab = state.uri.queryParameters['tab'];
          final tabIndex = switch (tab) {
            'dashboard' => 0,
            'pengukuran' => 1,
            'riwayat' => 2,
            'statistik' => 3,
            'kendaraan' => 4,
            'profil' => 5,
            'pengaturan' => 6,
            _ => state.extra as int? ?? 0,
          };
          final visit =
              routes.routerDelegate.currentConfiguration.matches.firstOrNull;
          return BlocProvider(
            create: (context) => sl<AuthBloc>(),
            child: _themed(
              () => HomeScreen(initialIndex: tabIndex, visit: visit),
            ),
          );
        },
      ),
      GoRoute(
        path: Routes.weeklyReport,
        builder: (context, state) {
          return BlocProvider(
            create: (context) => sl<WeeklyBloc>(),
            child: _themed(() => const WeeklyReportScreen()),
          );
        },
      ),
      GoRoute(
        path: Routes.chooseVehicle,
        builder: (context, state) {
          return _themed(() => const ChooseVehicleScreen());
        },
      ),
      GoRoute(
        path: Routes.inputVehicleData,
        builder: (context, state) {
          final extra = state.extra as Map;

          return BlocProvider.value(
            value: extra['bloc'] as DashboardBloc,
            child: _themed(() => InputVehicleDataScreen(
                  selectedVehicle: extra['selectedVehicle']?.toString() ?? '',
                  selectedVehicleId: extra['selectedVehicleId'] as int? ?? 0,
                )),
          );
        },
      ),
      GoRoute(
        path: Routes.addVehicle,
        builder: (context, state) {
          return BlocProvider(
            create: (context) => sl<AddVehicleBloc>(),
            child: _themed(() => AddVehicleScreen(
                  vehicleId: state.extra as int?,
                )),
          );
        },
      ),
      GoRoute(
        path: Routes.userQuestions,
        builder: (context, state) {
          return BlocProvider<FaqBloc>(
            create: (context) => sl(),
            child: _themed(() => const FaqScreen()),
          );
        },
      ),
      GoRoute(
        path: Routes.adminHome,
        builder: (context, state) {
          return MultiBlocProvider(
            providers: [
              BlocProvider<HomeAdminBloc>(
                create: (context) => sl(),
              ),
              BlocProvider<AuthBloc>(
                create: (context) => sl(),
              ),
              BlocProvider<AdminProfileBloc>(
                create: (context) => sl(),
              ),
            ],
            child: _themed(
                () => HomeAdminScreen(initialIndex: state.extra as int? ?? 0)),
          );
        },
      ),
      GoRoute(
        path: Routes.adminNotifications,
        builder: (context, state) {
          return BlocProvider<HomeAdminBloc>(
            create: (context) => sl<HomeAdminBloc>()
              ..add(const HomeAdminEvent.getDashboardData()),
            child: _themed(() => const AdminNotificationsScreen()),
          );
        },
      ),
      GoRoute(
        path: Routes.about,
        builder: (context, state) {
          return BlocProvider<AboutBloc>(
            create: (context) => sl(),
            child: _themed(() => const AboutScreen()),
          );
        },
      ),
      GoRoute(
        path: Routes.questions,
        builder: (context, state) {
          return BlocProvider<QuestionBloc>(
            create: (context) => sl(),
            child: _themed(() => const QuestionScreen()),
          );
        },
      ),
      GoRoute(
        path: Routes.addQuestions,
        builder: (context, state) {
          return BlocProvider<QuestionBloc>(
            create: (context) => sl(),
            child: _themed(() => const AddQuestionScreen()),
          );
        },
      ),
      GoRoute(
        path: Routes.editQuestions,
        builder: (context, state) {
          return BlocProvider<QuestionBloc>(
            create: (context) => sl(),
            child: _themed(() =>
                AddQuestionScreen(question: state.extra as QuestionData?)),
          );
        },
      ),
      GoRoute(
        path: Routes.emissionInsight,
        builder: (context, state) {
          return _themed(() => const EmissionInsightScreen());
        },
      ),
      GoRoute(
        path: Routes.ecoTips,
        builder: (context, state) {
          return _themed(() => const EcoTipsScreen());
        },
      ),
      GoRoute(
        path: Routes.privacyPolicy,
        builder: (context, state) {
          return _themed(() => const PrivacyPolicyScreen());
        },
      ),
    ]);
