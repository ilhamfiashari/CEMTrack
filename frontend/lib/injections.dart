import 'package:smart_emission_tracker/features/admin/about/data/datasources/about_remote_data_source.dart';
import 'package:smart_emission_tracker/core/settings/unit_prefs_cubit.dart';
import 'package:smart_emission_tracker/features/admin/about/data/repositories/about_repository_impl.dart';
import 'package:smart_emission_tracker/features/admin/about/domain/repositories/about_repository.dart';
import 'package:smart_emission_tracker/features/admin/about/presentation/bloc/about_bloc.dart';
import 'package:smart_emission_tracker/features/admin/edit_vehicle/presentation/bloc/edit_vehicle_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/data/datasources/admin_remote_data_source.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/data/repositories/admin_repository_impl.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/repositories/admin_repository.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/change_status_vehicles_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/delete_users_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/delete_vehicle_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/get_admin_dashboard_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/get_admin_users_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/get_admin_vehicless_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/get_ai_report_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/get_user_login_logs_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/get_user_trips_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/get_vehicle_trips_usecase.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/search_admin_users_usecase.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_bloc.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/vehicle_refresh_controller.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/user_login_logs_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_bloc.dart';
import 'package:smart_emission_tracker/features/admin/question/presentation/bloc/question_bloc.dart';
import 'package:smart_emission_tracker/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:smart_emission_tracker/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:smart_emission_tracker/features/auth/domain/repositories/auth_repository.dart';
import 'package:smart_emission_tracker/features/auth/domain/usecases/change_password_usecase.dart';
import 'package:smart_emission_tracker/features/auth/domain/usecases/update_password_usecase.dart';
import 'package:smart_emission_tracker/features/auth/domain/usecases/login_usecase.dart';
import 'package:smart_emission_tracker/features/auth/domain/usecases/logout_usecase.dart';
import 'package:smart_emission_tracker/features/auth/domain/usecases/register_usecase.dart';
import 'package:smart_emission_tracker/features/auth/domain/usecases/request_otp_usecase.dart';
import 'package:smart_emission_tracker/features/auth/domain/usecases/resend_verification_usecase.dart';
import 'package:smart_emission_tracker/features/auth/domain/usecases/submit_otp_usecase.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/bug_report/presentation/bug_report_cubit.dart';
import 'package:smart_emission_tracker/features/faq/presentation/bloc/question_bloc.dart';
import 'package:smart_emission_tracker/features/home/data/datasources/eco_tip_remote_datasource.dart';
import 'package:smart_emission_tracker/features/home/data/datasources/emission_insight_remote_datasource.dart';
import 'package:smart_emission_tracker/features/home/data/datasources/privacy_policy_remote_datasource.dart';
import 'package:smart_emission_tracker/features/home/data/datasources/history_remote_datasource.dart';
import 'package:smart_emission_tracker/features/home/data/datasources/notification_remote_datasource.dart';
import 'package:smart_emission_tracker/features/home/data/datasources/tracking_remote_datasource.dart';
import 'package:smart_emission_tracker/features/home/data/repositories/eco_tip_repository_impl.dart';
import 'package:smart_emission_tracker/features/home/data/repositories/emission_insight_repository_impl.dart';
import 'package:smart_emission_tracker/features/home/data/repositories/privacy_policy_repository_impl.dart';
import 'package:smart_emission_tracker/features/home/data/repositories/history_repository_impl.dart';
import 'package:smart_emission_tracker/features/home/data/repositories/notification_repository_impl.dart';
import 'package:smart_emission_tracker/features/home/data/repositories/tracking_repository_impl.dart';
import 'package:smart_emission_tracker/features/home/dashboard/domain/repositories/tracking_repository.dart';
import 'package:smart_emission_tracker/features/home/dashboard/domain/usecases/reverse_geocode_usecase.dart';
import 'package:smart_emission_tracker/features/home/dashboard/domain/usecases/session_heartbeat_usecase.dart';
import 'package:smart_emission_tracker/features/home/dashboard/domain/usecases/store_tracking_usecase.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:smart_emission_tracker/features/home/history/domain/repositories/history_repository.dart';
import 'package:smart_emission_tracker/features/home/history/domain/usecases/get_history_usecase.dart';
import 'package:smart_emission_tracker/features/home/history/domain/usecases/get_recap_usecase.dart';
import 'package:smart_emission_tracker/features/home/history/domain/usecases/get_trip_list_usecase.dart';
import 'package:smart_emission_tracker/features/home/statistics/domain/usecases/get_vehicle_emission_summary_usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/repositories/notification_repository.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/usecases/get_notifications_usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/usecases/get_unread_notification_count_usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/usecases/mark_notification_read_usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/usecases/mark_all_notifications_read_usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/presentation/notification_badge_controller.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_notification_dismiss_controller.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/profile_refresh_controller.dart';
import 'package:smart_emission_tracker/core/settings/notification_prefs_cubit.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/repositories/emission_insight_repository.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/get_emission_insights_usecase.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/get_admin_emission_insights_usecase.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/create_emission_insight_usecase.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/update_emission_insight_usecase.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/delete_emission_insight_usecase.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/repositories/eco_tip_repository.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/usecases/get_eco_tips_usecase.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/usecases/get_admin_eco_tips_usecase.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/usecases/create_eco_tip_usecase.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/usecases/update_eco_tip_usecase.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/usecases/delete_eco_tip_usecase.dart';
import 'package:smart_emission_tracker/features/privacy_policy/domain/repositories/privacy_policy_repository.dart';
import 'package:smart_emission_tracker/features/privacy_policy/domain/usecases/get_privacy_policy_usecase.dart';
import 'package:smart_emission_tracker/features/privacy_policy/domain/usecases/update_privacy_policy_usecase.dart';

import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_bloc.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/usecases/get_about_usecase.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/usecases/get_my_login_history_usecase.dart';
import 'package:smart_emission_tracker/shared/data/datasource/activity_log_remote_datasource.dart';
import 'package:smart_emission_tracker/shared/data/repository/activity_log_repository_impl.dart';
import 'package:smart_emission_tracker/shared/domain/repository/activity_log_repository.dart';
import 'package:smart_emission_tracker/shared/domain/usecases/get_my_activity_log_usecase.dart';
import 'package:smart_emission_tracker/shared/domain/usecases/report_activity_usecase.dart';
import 'package:smart_emission_tracker/features/admin/security/data/datasources/security_remote_data_source.dart';
import 'package:smart_emission_tracker/features/admin/security/data/repositories/security_repository_impl.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/repositories/security_repository.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/usecases/get_security_stats_usecase.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/usecases/get_active_sessions_usecase.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/usecases/revoke_session_usecase.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/usecases/get_login_attempts_usecase.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/usecases/get_security_policy_usecase.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/usecases/update_security_policy_usecase.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/usecases/get_security_activity_usecase.dart';
import 'package:smart_emission_tracker/shared/data/datasource/profile_remote_datasource.dart';
import 'package:smart_emission_tracker/shared/data/repository/profile_repository_impl.dart';
import 'package:smart_emission_tracker/shared/domain/repository/profile_repository.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_bloc.dart';
import 'package:smart_emission_tracker/features/splash/bloc/splash_bloc.dart';
import 'package:smart_emission_tracker/features/vehicle_history/data/remote_datasource/vehicle_history_remote_datasource.dart';
import 'package:smart_emission_tracker/features/vehicle_history/data/repositories/vehicle_history_repository_impl.dart';
import 'package:smart_emission_tracker/features/vehicle_history/domain/usecases/fetch_vehicle_history.dart';
import 'package:smart_emission_tracker/features/vehicle_history/domain/usecases/fetch_vehicle_history_detail.dart';
import 'package:smart_emission_tracker/features/vehicle_history/presentation/bloc/vehicle_history_bloc.dart';
import 'package:smart_emission_tracker/features/vehicle_history/presentation/bloc/vehicle_trip_history_bloc.dart';
import 'package:smart_emission_tracker/features/trip_detail/data/datasources/trip_detail_remote_datasource.dart';
import 'package:smart_emission_tracker/features/trip_detail/data/repositories/trip_detail_repository_impl.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/repositories/trip_detail_repository.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/usecases/fetch_trip_detail_usecase.dart';
import 'package:smart_emission_tracker/features/trip_detail/presentation/cubit/trip_detail_cubit.dart';
import 'package:smart_emission_tracker/features/weekly_report/presentation/bloc/weekly_bloc.dart';

import 'features/admin/home_admin/domain/usecases/change_status_users_usecase.dart';
import 'features/admin/home_admin/domain/usecases/change_user_role_usecase.dart';
import 'features/home/history/domain/usecases/delete_vehicle_usecase.dart';
import 'shared/data/datasource/question_remote_data_source.dart';
import 'shared/data/repository/question_repository_impl.dart';
import 'shared/domain/repository/question_repository.dart';
import 'shared/domain/usecase/update_profile_usecase.dart';
import 'features/vehicle_history/domain/repositories/vehicle_history_repository.dart';
import 'features/home/auto_drive/auto_drive_controller.dart';
import 'imports.dart';

final sl = GetIt.instance;

Future init() async {
  // Core
  sl.registerSingleton(DioClient());
  // ThemeCubit sengaja TIDAK didaftarkan di sini - state awalnya harus
  // sudah di-resolve dari secure storage sebelum runApp() (lihat main.dart)
  // supaya build pertama semua widget langsung dapat warna yang benar.

  // Data Sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<TrackingRemoteDataSource>(
    () => TrackingRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<HistoryRemoteDataSource>(
    () => HistoryRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AdminRemoteDataSource>(
    () => AdminRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ActivityLogRemoteDataSource>(
    () => ActivityLogRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<SecurityRemoteDataSource>(
    () => SecurityRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton(
    () => VehicleHistoryRemoteDatasource(client: sl()),
  );
  sl.registerLazySingleton(
    () => TripDetailRemoteDatasource(client: sl()),
  );
  sl.registerLazySingleton<AboutRemoteDataSource>(
    () => AboutRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<QuestionRemoteDataSource>(
    () => QuestionRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<NotificationRemoteDataSource>(
    () => NotificationRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<EmissionInsightRemoteDataSource>(
    () => EmissionInsightRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<EcoTipRemoteDataSource>(
    () => EcoTipRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<PrivacyPolicyRemoteDataSource>(
    () => PrivacyPolicyRemoteDataSourceImpl(sl()),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<TrackingRepository>(
    () => TrackingRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<HistoryRepository>(
    () => HistoryRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<AdminRepository>(
    () => AdminRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(sl()));
  sl.registerLazySingleton<ActivityLogRepository>(
      () => ActivityLogRepositoryImpl(sl()));
  sl.registerLazySingleton<SecurityRepository>(
      () => SecurityRepositoryImpl(sl()));
  sl.registerLazySingleton<VehicleHistoryRepository>(
    () => VehicleHistoryRepositoryImpl(remoteDatasource: sl()),
  );
  sl.registerLazySingleton<TripDetailRepository>(
    () => TripDetailRepositoryImpl(remoteDatasource: sl()),
  );
  sl.registerLazySingleton<AboutRepository>(
    () => AboutRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<QuestionRepository>(
    () => QuestionRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<EmissionInsightRepository>(
    () => EmissionInsightRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<EcoTipRepository>(
    () => EcoTipRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<PrivacyPolicyRepository>(
    () => PrivacyPolicyRepositoryImpl(sl()),
  );

  // Use Cases
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RequestOtpUsecase(repository: sl()));
  sl.registerLazySingleton(() => SubmitOtpUsecase(repository: sl()));
  sl.registerLazySingleton(() => ChangePasswordUsecase(repository: sl()));
  sl.registerLazySingleton(() => UpdatePasswordUsecase(repository: sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => ResendVerificationUsecase(repository: sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => StoreTrackingUseCase(sl()));
  sl.registerLazySingleton(() => ReverseGeocodeUseCase(sl()));
  sl.registerLazySingleton(() => SessionHeartbeatUseCase(sl()));
  sl.registerLazySingleton(() => GetHistoryUseCase(sl()));
  sl.registerLazySingleton(() => GetAdminDashboardUseCase(sl()));
  sl.registerLazySingleton(() => GetAdminUsersUseCase(sl()));
  sl.registerLazySingleton(() => SearchAdminUsersUseCase(sl()));
  sl.registerLazySingleton(() => UpdateProfileUsecase(sl()));
  sl.registerLazySingleton(() => GetAboutUsecase(repository: sl()));
  sl.registerLazySingleton(() => GetMyLoginHistoryUseCase(sl()));
  sl.registerLazySingleton(() => GetMyActivityLogUseCase(sl()));
  sl.registerLazySingleton(() => ReportActivityUseCase(sl()));
  sl.registerLazySingleton(() => GetSecurityStatsUseCase(sl()));
  sl.registerLazySingleton(() => GetActiveSessionsUseCase(sl()));
  sl.registerLazySingleton(() => RevokeSessionUseCase(sl()));
  sl.registerLazySingleton(() => GetLoginAttemptsUseCase(sl()));
  sl.registerLazySingleton(() => GetSecurityPolicyUseCase(sl()));
  sl.registerLazySingleton(() => UpdateSecurityPolicyUseCase(sl()));
  sl.registerLazySingleton(() => GetSecurityActivityUseCase(sl()));
  sl.registerLazySingleton(() => GetRecapUseCase(sl()));
  sl.registerLazySingleton(() => GetTripListUseCase(sl()));
  sl.registerLazySingleton(() => GetVehicleEmissionSummaryUseCase(sl()));
  sl.registerLazySingleton(() => NotificationBadgeController());
  sl.registerLazySingleton(() => AdminNotificationDismissController());
  sl.registerLazySingleton(() => ProfileRefreshController());
  sl.registerLazySingleton(() => VehicleRefreshController());
  sl.registerLazySingleton(() => AutoDriveController());
  sl.registerLazySingleton(() => NotificationPrefsCubit()..load());
  sl.registerLazySingleton(() => UnitPrefsCubit()..load());
  sl.registerLazySingleton(() => DeleteVehicleUseCase(sl()));
  sl.registerLazySingleton(() => FetchVehicleHistoryUsecase(repository: sl()));
  sl.registerLazySingleton(() => FetchTripDetailUsecase(repository: sl()));
  sl.registerLazySingleton(
      () => FetchVehicleHistoryDetailUsecase(repository: sl()));
  sl.registerLazySingleton(() => ChangeStatusUsersUseCase(sl()));
  sl.registerLazySingleton(() => ChangeUserRoleUseCase(sl()));
  sl.registerLazySingleton(() => DeleteUsersUseCase(sl()));
  sl.registerLazySingleton(() => GetAdminVehiclesUseCase(sl()));
  sl.registerLazySingleton(() => ChangeStatusVehicleUseCase(sl()));
  sl.registerLazySingleton(() => DeleteAdminVehicleUseCase(sl()));
  sl.registerLazySingleton(() => GetAiReportUseCase(sl()));
  sl.registerLazySingleton(() => GetUserLoginLogsUseCase(sl()));
  sl.registerLazySingleton(() => GetUserTripsUseCase(sl()));
  sl.registerLazySingleton(() => GetVehicleTripsUseCase(sl()));
  sl.registerLazySingleton(() => GetNotificationsUseCase(sl()));
  sl.registerLazySingleton(() => GetUnreadNotificationCountUseCase(sl()));
  sl.registerLazySingleton(() => MarkNotificationReadUseCase(sl()));
  sl.registerLazySingleton(() => MarkAllNotificationsReadUseCase(sl()));
  sl.registerLazySingleton(() => GetEmissionInsightsUseCase(sl()));
  sl.registerLazySingleton(() => GetAdminEmissionInsightsUseCase(sl()));
  sl.registerLazySingleton(() => CreateEmissionInsightUseCase(sl()));
  sl.registerLazySingleton(() => UpdateEmissionInsightUseCase(sl()));
  sl.registerLazySingleton(() => DeleteEmissionInsightUseCase(sl()));
  sl.registerLazySingleton(() => GetEcoTipsUseCase(sl()));
  sl.registerLazySingleton(() => GetAdminEcoTipsUseCase(sl()));
  sl.registerLazySingleton(() => CreateEcoTipUseCase(sl()));
  sl.registerLazySingleton(() => UpdateEcoTipUseCase(sl()));
  sl.registerLazySingleton(() => DeleteEcoTipUseCase(sl()));
  sl.registerLazySingleton(() => GetPrivacyPolicyUseCase(sl()));
  sl.registerLazySingleton(() => UpdatePrivacyPolicyUseCase(sl()));

  // BLoCs
  sl.registerFactory(
    () => SplashBloc(),
  );

  sl.registerFactory(
    () => AuthBloc(
        loginUseCase: sl(),
        registerUseCase: sl(),
        logoutUseCase: sl(),
        changePasswordUsecase: sl(),
        updatePasswordUsecase: sl(),
        requestOtpUsecase: sl(),
        submitOtpUsecase: sl(),
        resendVerificationUsecase: sl()),
  );

  sl.registerFactory(
    () => DashboardBloc(
      storeTrackingUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => HistoryBloc(
        getHistoryUseCase: sl(),
        getRecapUseCase: sl(),
        deleteVehicleUseCase: sl(),
        vehicleRefreshController: sl()),
  );

  sl.registerFactory(
    () => WeeklyBloc(
      getHistoryUseCase: sl(),
    ),
  );

  sl.registerFactory(() => AddVehicleBloc(vehicleRefreshController: sl()));

  sl.registerFactory(
    () => ProfileBloc(updateProfileUsecase: sl(), getAboutUsecase: sl()),
  );

  sl.registerFactory(
    () => VehicleHistoryBloc(fetchVehicleHistoryUsecase: sl()),
  );
  sl.registerFactory(
    () => TripDetailCubit(fetchTripDetailUsecase: sl()),
  );
  sl.registerFactory(
    () => VehicleTripHistoryBloc(fetchVehicleHistoryDetailUsecase: sl()),
  );
  sl.registerFactory(() => FaqBloc(sl()));

  sl.registerFactory(() => BugReportCubit());

  sl.registerFactory(
    () => UserLoginLogsBloc(getUserLoginLogsUseCase: sl()),
  );

  sl.registerFactory(
    () => HomeAdminBloc(
        getAdminDashboardUseCase: sl(),
        getAdminUsersUseCase: sl(),
        searchAdminUsersUseCase: sl(),
        changeStatusUsersUseCase: sl(),
        changeUserRoleUseCase: sl(),
        deleteUsersUseCase: sl(),
        changeStatusVehicleUseCase: sl(),
        getAdminVehiclesUseCase: sl(),
        deleteVehicleUseCase: sl(),
        getAiReportUseCase: sl()),
  );

  sl.registerFactory(
    () => AdminProfileBloc(updateProfileUsecase: sl()),
  );

  sl.registerFactory(
    () => AboutBloc(sl()),
  );

  sl.registerFactory(
    () => QuestionBloc(sl()),
  );

  sl.registerFactory(
    () => EditVehicleBloc(),
  );
}
