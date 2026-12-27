import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_controller.dart';
import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/core/settings/notification_prefs_cubit.dart';
import 'package:smart_emission_tracker/core/settings/unit_prefs_cubit.dart';
import 'package:smart_emission_tracker/core/theme/theme_cubit.dart';
import 'package:smart_emission_tracker/shared/domain/entities/activity_log_entity.dart';
import 'package:smart_emission_tracker/shared/domain/repository/activity_log_repository.dart';
import 'package:smart_emission_tracker/shared/domain/usecases/report_activity_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_user_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_vehicle_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_dashboard_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/ai_report_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/login_log_entity.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/user_trip_entity.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/repositories/admin_repository.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/get_admin_users_usecase.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/entities/active_session_entity.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/entities/login_attempt_entity.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/entities/security_policy_entity.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/entities/security_stats_entity.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/repositories/security_repository.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/usecases/get_active_sessions_usecase.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/usecases/get_login_attempts_usecase.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/usecases/get_security_activity_usecase.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/usecases/get_security_policy_usecase.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/usecases/get_security_stats_usecase.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/usecases/revoke_session_usecase.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/usecases/update_security_policy_usecase.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/entities/eco_tip_entity.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/repositories/eco_tip_repository.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/usecases/get_eco_tips_usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/entities/notification_entity.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/repositories/notification_repository.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/usecases/get_notifications_usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/usecases/get_unread_notification_count_usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/presentation/notification_badge_controller.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/profile_refresh_controller.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/trip_history_entity.dart';
import 'package:smart_emission_tracker/features/home/history/domain/repositories/history_repository.dart';
import 'package:smart_emission_tracker/features/home/history/domain/usecases/get_trip_list_usecase.dart';
import 'package:smart_emission_tracker/features/home/statistics/domain/entities/vehicle_emission_summary_entity.dart';
import 'package:smart_emission_tracker/features/home/statistics/domain/usecases/get_vehicle_emission_summary_usecase.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_entity.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import 'package:smart_emission_tracker/features/home/data/models/about_app_model_response.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/entities/login_history_entity.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/usecases/get_about_usecase.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/usecases/get_my_login_history_usecase.dart';
import 'package:smart_emission_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_emission_tracker/shared/domain/repository/profile_repository.dart';
import 'package:smart_emission_tracker/shared/domain/usecase/update_profile_usecase.dart';
import 'package:smart_emission_tracker/injections.dart';

/// Banyak widget di aplikasi ini membaca warna lewat
/// `ThemeCubit.isDarkActive`, sebuah getter statis yang mengambil state
/// dari GetIt. Tanpa registrasi ini, widget test-nya langsung gagal saat
/// build. Panggil di setUp() tiap berkas pengujian widget.
TestThemeCubit registerThemeCubit({ThemeMode mode = ThemeMode.light}) {
  if (sl.isRegistered<ThemeCubit>()) {
    sl.unregister<ThemeCubit>();
  }
  final cubit = TestThemeCubit(mode);
  sl.registerSingleton<ThemeCubit>(cubit);
  return cubit;
}

/// ThemeCubit.changeTheme() menulis ke secure storage lebih dulu - plugin
/// yang tidak tersedia di widget test. Subclass ini membuka jalur emit
/// langsung supaya pengujian bisa mengganti tema tanpa menyentuh plugin.
class TestThemeCubit extends ThemeCubit {
  TestThemeCubit(super.initial);

  void setForTest(ThemeMode mode) => emit(mode);
}

void unregisterThemeCubit() {
  if (sl.isRegistered<ThemeCubit>()) {
    sl.unregister<ThemeCubit>();
  }
}

/// Sama seperti [registerThemeCubit]/[TestThemeCubit] tapi untuk
/// NotificationPrefsCubit.toggle() yang juga menulis ke secure storage
/// lebih dulu sebelum emit.
TestNotificationPrefsCubit registerNotificationPrefsCubit(
    {bool enabled = true}) {
  if (sl.isRegistered<NotificationPrefsCubit>()) {
    sl.unregister<NotificationPrefsCubit>();
  }
  final cubit = TestNotificationPrefsCubit(enabled);
  sl.registerSingleton<NotificationPrefsCubit>(cubit);
  // Layar Pengaturan (user & admin) juga membaca UnitPrefsCubit dari sl.
  // Constructor-nya tidak menyentuh secure storage (hanya load() yang
  // melakukannya), jadi instance polos aman dipakai di widget test.
  if (sl.isRegistered<UnitPrefsCubit>()) sl.unregister<UnitPrefsCubit>();
  sl.registerSingleton<UnitPrefsCubit>(UnitPrefsCubit());
  // Layar Pengaturan (user & admin) memanggil ReportActivityUseCase
  // fire-and-forget dari toggle notifikasi/ganti tema/bahasa/satuan/hapus
  // cache - tanpa stub ini, sl<ReportActivityUseCase>() melempar karena
  // belum terdaftar di widget test (yang tidak menjalankan init() asli).
  if (sl.isRegistered<ActivityLogRepository>()) {
    sl.unregister<ActivityLogRepository>();
  }
  sl.registerSingleton<ActivityLogRepository>(_StubActivityLogRepository());
  if (sl.isRegistered<ReportActivityUseCase>()) {
    sl.unregister<ReportActivityUseCase>();
  }
  sl.registerLazySingleton(() => ReportActivityUseCase(sl()));
  return cubit;
}

class _StubActivityLogRepository implements ActivityLogRepository {
  @override
  Future<Either<Failure, ActivityLogPageEntity>> getMyActivityLog({
    int? page,
    String? type,
    String? device,
    int? days,
    String? q,
  }) async =>
      Right(ActivityLogPageEntity.empty());

  @override
  Future<Either<Failure, void>> reportActivity({
    required String type,
    required String description,
    String status = 'success',
  }) async =>
      const Right(null);
}

class TestNotificationPrefsCubit extends NotificationPrefsCubit {
  TestNotificationPrefsCubit(bool initial) {
    emit(initial);
  }

  void setForTest(bool enabled) => emit(enabled);

  /// Override (bukan cuma tambahan seperti [setForTest]) supaya interaksi
  /// tap sungguhan di widget test (mis. tap Switch yang memanggil
  /// `cubit.toggle(value)`) tetap bekerja tanpa menyentuh secure storage.
  @override
  Future<void> toggle(bool enabled) async => emit(enabled);
}

void unregisterNotificationPrefsCubit() {
  if (sl.isRegistered<NotificationPrefsCubit>()) {
    sl.unregister<NotificationPrefsCubit>();
  }
  if (sl.isRegistered<UnitPrefsCubit>()) sl.unregister<UnitPrefsCubit>();
}

class _StubEcoTipRepository implements EcoTipRepository {
  @override
  Future<Either<Failure, List<EcoTipEntity>>> getTips() async =>
      const Right([]);
  @override
  Future<Either<Failure, List<EcoTipEntity>>> getAdminTips() async =>
      const Right([]);
  @override
  Future<Either<Failure, EcoTipEntity>> createTip({
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  }) async =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, EcoTipEntity>> updateTip({
    required int id,
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  }) async =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, void>> deleteTip(int id) async =>
      throw UnimplementedError();
}

class _StubHistoryRepository implements HistoryRepository {
  @override
  Future<Either<Failure, HistoryEntity>> getHistory({
    required String period,
    String? date,
  }) async =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, HistoryRecapEntity>> fetchRecap({
    required String period,
    required String vehicleId,
    String? startDate,
    String? endDate,
  }) async =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, bool>> deleteVehicle({required int vehicleId}) async =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, TripHistoryPageEntity>> getTripList({
    required int page,
    required int perPage,
    required String sort,
    String? vehicleId,
    String? startDate,
    String? endDate,
    String? query,
  }) async =>
      const Right(TripHistoryPageEntity.empty);
  @override
  Future<Either<Failure, VehicleEmissionSummaryEntity>>
      getVehicleEmissionSummary({
    String? vehicleId,
    String? startDate,
    String? endDate,
  }) async =>
          const Right(VehicleEmissionSummaryEntity.empty);
}

class _StubNotificationRepository implements NotificationRepository {
  @override
  Future<Either<Failure, List<NotificationEntity>>> getNotifications() async =>
      const Right([]);
  @override
  Future<Either<Failure, int>> getUnreadCount() async => const Right(0);
  @override
  Future<Either<Failure, Unit>> markAsRead(int id) async => const Right(unit);
  @override
  Future<Either<Failure, Unit>> markAllAsRead() async => const Right(unit);
}

class _StubProfileRepository implements ProfileRepository {
  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    required String name,
    XFile? photo,
    String? phone,
    String? dateOfBirth,
    String? gender,
    String? address,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, AboutAppData>> getAbout() async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, LoginHistoryPageEntity>> getMyLoginHistory({
    int? page,
  }) async =>
      Right(LoginHistoryPageEntity.empty());
}

/// Registrasi usecase profil (update/about/login activity) yang butuh
/// GetIt - dipakai widget test untuk DesktopProfileDashboard/ProfileWidget/
/// EditProfileWidget supaya tidak melempar "not registered".
void registerProfileUseCaseStubs() {
  if (sl.isRegistered<UpdateProfileUsecase>()) {
    sl.unregister<UpdateProfileUsecase>();
  }
  sl.registerFactory<UpdateProfileUsecase>(
    () => UpdateProfileUsecase(_StubProfileRepository()),
  );

  if (sl.isRegistered<GetAboutUsecase>()) {
    sl.unregister<GetAboutUsecase>();
  }
  sl.registerFactory<GetAboutUsecase>(
    () => GetAboutUsecase(repository: _StubProfileRepository()),
  );

  if (sl.isRegistered<GetMyLoginHistoryUseCase>()) {
    sl.unregister<GetMyLoginHistoryUseCase>();
  }
  sl.registerFactory<GetMyLoginHistoryUseCase>(
    () => GetMyLoginHistoryUseCase(_StubProfileRepository()),
  );
}

void unregisterProfileUseCaseStubs() {
  if (sl.isRegistered<UpdateProfileUsecase>()) {
    sl.unregister<UpdateProfileUsecase>();
  }
  if (sl.isRegistered<GetAboutUsecase>()) {
    sl.unregister<GetAboutUsecase>();
  }
  if (sl.isRegistered<GetMyLoginHistoryUseCase>()) {
    sl.unregister<GetMyLoginHistoryUseCase>();
  }
}

/// Beberapa widget header (carousel tips ramah lingkungan, lonceng
/// notifikasi) memanggil use case-nya sendiri lewat GetIt saat initState -
/// tanpa registrasi stub ini, widget test yang merender layar Beranda/
/// Riwayat/Pengukuran Emisi (tempat widget-widget itu dipasang) akan gagal
/// dengan "Object/factory ... is not registered".
void registerHeaderWidgetUseCaseStubs() {
  if (sl.isRegistered<GetEcoTipsUseCase>()) {
    sl.unregister<GetEcoTipsUseCase>();
  }
  sl.registerFactory<GetEcoTipsUseCase>(
    () => GetEcoTipsUseCase(_StubEcoTipRepository()),
  );

  if (sl.isRegistered<GetUnreadNotificationCountUseCase>()) {
    sl.unregister<GetUnreadNotificationCountUseCase>();
  }
  sl.registerFactory<GetUnreadNotificationCountUseCase>(
    () => GetUnreadNotificationCountUseCase(_StubNotificationRepository()),
  );

  if (sl.isRegistered<NotificationBadgeController>()) {
    sl.unregister<NotificationBadgeController>();
  }
  sl.registerLazySingleton<NotificationBadgeController>(
    () => NotificationBadgeController(),
  );

  // ProfileHeaderButton (bagian dari AppHeaderBar) mendengarkan sinyal
  // global ini sejak initState untuk menarik ulang avatar/nama kalau
  // profil diedit di tempat lain - perlu didaftarkan di sini juga supaya
  // widget test yang memakai AppHeaderBar tidak melempar "not registered".
  if (sl.isRegistered<ProfileRefreshController>()) {
    sl.unregister<ProfileRefreshController>();
  }
  sl.registerLazySingleton<ProfileRefreshController>(
    () => ProfileRefreshController(),
  );

  if (sl.isRegistered<GetNotificationsUseCase>()) {
    sl.unregister<GetNotificationsUseCase>();
  }
  sl.registerFactory<GetNotificationsUseCase>(
    () => GetNotificationsUseCase(_StubNotificationRepository()),
  );

  if (sl.isRegistered<GetTripListUseCase>()) {
    sl.unregister<GetTripListUseCase>();
  }
  sl.registerFactory<GetTripListUseCase>(
    () => GetTripListUseCase(_StubHistoryRepository()),
  );

  if (sl.isRegistered<GetVehicleEmissionSummaryUseCase>()) {
    sl.unregister<GetVehicleEmissionSummaryUseCase>();
  }
  sl.registerFactory<GetVehicleEmissionSummaryUseCase>(
    () => GetVehicleEmissionSummaryUseCase(_StubHistoryRepository()),
  );
}

void unregisterHeaderWidgetUseCaseStubs() {
  if (sl.isRegistered<GetEcoTipsUseCase>()) {
    sl.unregister<GetEcoTipsUseCase>();
  }
  if (sl.isRegistered<GetUnreadNotificationCountUseCase>()) {
    sl.unregister<GetUnreadNotificationCountUseCase>();
  }
  if (sl.isRegistered<GetNotificationsUseCase>()) {
    sl.unregister<GetNotificationsUseCase>();
  }
  if (sl.isRegistered<GetTripListUseCase>()) {
    sl.unregister<GetTripListUseCase>();
  }
  if (sl.isRegistered<GetVehicleEmissionSummaryUseCase>()) {
    sl.unregister<GetVehicleEmissionSummaryUseCase>();
  }
  if (sl.isRegistered<NotificationBadgeController>()) {
    sl.unregister<NotificationBadgeController>();
  }
  if (sl.isRegistered<ProfileRefreshController>()) {
    sl.unregister<ProfileRefreshController>();
  }
}

/// Sama seperti registrasi otomatis di [wrapForTest], dipakai berkas tes
/// yang membangun `MaterialApp` sendiri (bukan lewat wrapForTest) - panggil
/// sebelum `pumpWidget`, lalu tambahkan `localizationsDelegates:
/// AppLocalizations.localizationsDelegates` + `supportedLocales:
/// AppLocalizations.supportedLocales` pada MaterialApp-nya, dan bungkus
/// child dengan `BlocProvider<LocaleCubit>.value(value: sl<LocaleCubit>())`.
void ensureLocaleCubitRegistered() {
  if (!sl.isRegistered<LocaleCubit>()) {
    sl.registerSingleton<LocaleCubit>(LocaleCubit(const Locale('id')));
  }
}

/// Membungkus widget yang diuji dengan MaterialApp + batas lebar tertentu.
///
/// [width] sengaja bisa diatur karena hampir semua bug tampilan yang pernah
/// terjadi di aplikasi ini hanya muncul di layar sempit - teks yang aman di
/// tablet justru tumpang tindih di HP 360px.
Widget wrapForTest(
  Widget child, {
  double width = 360,
  double? height,
}) {
  // Banyak widget (Settings, header/nav, dst.) sekarang membaca teks lewat
  // AppLocalizations.of(context) dan/atau context.watch<LocaleCubit>() -
  // tanpa delegate/BlocProvider ini, widget test yang merendernya langsung
  // gagal ("Could not find AppLocalizations"/ProviderNotFoundError).
  // Registrasi LocaleCubit dibuat sekali dan tidak pernah di-unregister di
  // sini (beda dari registerThemeCubit) karena localenya tidak pernah
  // berubah di tengah rangkaian pengujian - aman dipakai bersama semua
  // berkas tes yang memanggil wrapForTest.
  if (!sl.isRegistered<LocaleCubit>()) {
    sl.registerSingleton<LocaleCubit>(LocaleCubit(const Locale('id')));
  }

  return BlocProvider<LocaleCubit>.value(
    value: sl<LocaleCubit>(),
    child: MaterialApp(
      // Tanpa ini, MaterialApp menebak locale dari lingkungan sistem/tes
      // (biasanya 'en' di CI) alih-alih ikut LocaleCubit - berbeda dari
      // main.dart sungguhan yang meneruskan `locale: locale` dari
      // BlocBuilder<LocaleCubit>. Tes-tes yang sudah ada semuanya menguji
      // teks Bahasa Indonesia, jadi dikunci ke 'id' di sini.
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            height: height,
            child: child,
          ),
        ),
      ),
    ),
  );
}

/// Memastikan tidak ada RenderFlex overflow (garis kuning-hitam "OVERFLOWED
/// BY ... PIXELS") saat widget dirender.
///
/// Di mode debug, overflow melempar FlutterError yang ditangkap
/// tester.takeException(). Jadi kalau nilainya null, artinya layout-nya
/// benar-benar muat.
void expectNoOverflow(WidgetTester tester, {String? reason}) {
  final exception = tester.takeException();
  expect(
    exception,
    isNull,
    reason: reason ??
        'Widget seharusnya muat tanpa overflow, tapi melempar: $exception',
  );
}

/// Halaman muat satu layar: tidak ada area gulir yang punya sisa isi.
void expectNothingToScroll(WidgetTester tester) {
  for (final state in tester.stateList<ScrollableState>(
    find.descendant(
      of: find.byType(SingleChildScrollView),
      matching: find.byType(Scrollable),
    ),
  )) {
    if (state.position.axis == Axis.vertical) {
      expect(state.position.maxScrollExtent, 0);
    }
  }
}

/// SecurityAccessScreen (tab "Keamanan & Akses" di shell admin) memanggil
/// beberapa use case langsung dari initState/tab default-nya - tanpa stub
/// ini, widget test yang merender HomeAdminScreen penuh (IndexedStack
/// membangun SEMUA tab sekaligus, termasuk tab ini) gagal dengan "Object/
/// factory ... is not registered", persis seperti
/// registerHeaderWidgetUseCaseStubs() di atas untuk alasan yang sama.
void registerSecurityUseCaseStubs() {
  if (sl.isRegistered<GetAdminUsersUseCase>()) {
    sl.unregister<GetAdminUsersUseCase>();
  }
  sl.registerFactory<GetAdminUsersUseCase>(
    () => GetAdminUsersUseCase(_StubAdminRepository()),
  );

  if (sl.isRegistered<GetSecurityStatsUseCase>()) {
    sl.unregister<GetSecurityStatsUseCase>();
  }
  sl.registerFactory<GetSecurityStatsUseCase>(
    () => GetSecurityStatsUseCase(_StubSecurityRepository()),
  );
  if (sl.isRegistered<GetSecurityActivityUseCase>()) {
    sl.unregister<GetSecurityActivityUseCase>();
  }
  sl.registerFactory<GetSecurityActivityUseCase>(
    () => GetSecurityActivityUseCase(_StubSecurityRepository()),
  );
  if (sl.isRegistered<GetActiveSessionsUseCase>()) {
    sl.unregister<GetActiveSessionsUseCase>();
  }
  sl.registerFactory<GetActiveSessionsUseCase>(
    () => GetActiveSessionsUseCase(_StubSecurityRepository()),
  );
  if (sl.isRegistered<RevokeSessionUseCase>()) {
    sl.unregister<RevokeSessionUseCase>();
  }
  sl.registerFactory<RevokeSessionUseCase>(
    () => RevokeSessionUseCase(_StubSecurityRepository()),
  );
  if (sl.isRegistered<GetLoginAttemptsUseCase>()) {
    sl.unregister<GetLoginAttemptsUseCase>();
  }
  sl.registerFactory<GetLoginAttemptsUseCase>(
    () => GetLoginAttemptsUseCase(_StubSecurityRepository()),
  );
  if (sl.isRegistered<GetSecurityPolicyUseCase>()) {
    sl.unregister<GetSecurityPolicyUseCase>();
  }
  sl.registerFactory<GetSecurityPolicyUseCase>(
    () => GetSecurityPolicyUseCase(_StubSecurityRepository()),
  );
  if (sl.isRegistered<UpdateSecurityPolicyUseCase>()) {
    sl.unregister<UpdateSecurityPolicyUseCase>();
  }
  sl.registerFactory<UpdateSecurityPolicyUseCase>(
    () => UpdateSecurityPolicyUseCase(_StubSecurityRepository()),
  );
}

void unregisterSecurityUseCaseStubs() {
  if (sl.isRegistered<GetAdminUsersUseCase>()) {
    sl.unregister<GetAdminUsersUseCase>();
  }
  if (sl.isRegistered<GetSecurityStatsUseCase>()) {
    sl.unregister<GetSecurityStatsUseCase>();
  }
  if (sl.isRegistered<GetSecurityActivityUseCase>()) {
    sl.unregister<GetSecurityActivityUseCase>();
  }
  if (sl.isRegistered<GetActiveSessionsUseCase>()) {
    sl.unregister<GetActiveSessionsUseCase>();
  }
  if (sl.isRegistered<RevokeSessionUseCase>()) {
    sl.unregister<RevokeSessionUseCase>();
  }
  if (sl.isRegistered<GetLoginAttemptsUseCase>()) {
    sl.unregister<GetLoginAttemptsUseCase>();
  }
  if (sl.isRegistered<GetSecurityPolicyUseCase>()) {
    sl.unregister<GetSecurityPolicyUseCase>();
  }
  if (sl.isRegistered<UpdateSecurityPolicyUseCase>()) {
    sl.unregister<UpdateSecurityPolicyUseCase>();
  }
}

class _StubAdminRepository implements AdminRepository {
  @override
  Future<Either<Failure, UserManagementResponse>> getUsers({
    String? period,
    int? vehicleId,
    int? page,
    int? perPage,
  }) async =>
      const Right(UserManagementResponse(
        summary: UserSummary(totalUser: 0, activeUser: 0, inactiveUser: 0),
        data: [],
      ));

  @override
  Future<Either<Failure, AdminDashboardResponse>> getDashboardData({
    String? period,
    int? vehicleId,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, UserManagementResponse>> searchUsers({
    required String query,
    String? period,
    int? vehicleId,
    CancelToken? cancelToken,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, bool>> updateStatus({
    required int id,
    required bool isActive,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, bool>> updateUserRole({
    required int id,
    required String role,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, bool>> deleteUser({required int id}) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, LoginLogPageEntity>> getUserLoginLogs({
    required int id,
    int? page,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, List<UserTripEntity>>> getUserTrips({
    required int id,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, List<UserTripEntity>>> getVehicleTrips({
    required int id,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, AdminVehicleResponseModel>> getVehicles({
    required String? name,
    required String? status,
    CancelToken? cancelToken,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, AdminVehicleResponseModel>> updateStatusVehicle({
    required int id,
    required bool isActive,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, AdminVehicleResponseModel>> deleteVehicle({
    required int id,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, AiReportModel>> getAiReport(
    String modelType, {
    String? period,
  }) async =>
      throw UnimplementedError();
}

class _StubSecurityRepository implements SecurityRepository {
  @override
  Future<Either<Failure, SecurityStatsEntity>> getStats() async =>
      Right(SecurityStatsEntity.empty());

  @override
  Future<Either<Failure, ActivityLogPageEntity>> getSecurityActivity({
    int? page,
  }) async =>
      Right(ActivityLogPageEntity.empty());

  @override
  Future<Either<Failure, ActiveSessionPageEntity>> getSessions({
    int? page,
    int? userId,
  }) async =>
      Right(ActiveSessionPageEntity.empty());

  @override
  Future<Either<Failure, void>> revokeSession(int loginLogId) async =>
      const Right(null);

  @override
  Future<Either<Failure, LoginAttemptPageEntity>> getLoginAttempts({
    int? page,
    bool? successful,
    int? days,
  }) async =>
      Right(LoginAttemptPageEntity.empty());

  @override
  Future<Either<Failure, SecurityPolicyEntity>> getPolicy() async =>
      Right(SecurityPolicyEntity.defaults());

  @override
  Future<Either<Failure, SecurityPolicyEntity>> updatePolicy(
    SecurityPolicyEntity policy,
  ) async =>
      Right(policy);
}

/// Runs [child] under the sky of a clear noon, without asking the server.
Widget withStillAtmosphere(Widget child) => AtmosphereScope(
  controller: AtmosphereController(
    automaticallyRefresh: false,
    now: () => DateTime(2026, 12, 21, 12),
  ),
  child: child,
);
