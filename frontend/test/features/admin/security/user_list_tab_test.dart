import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/theme/app_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/core/theme/theme_cubit.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_dashboard_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_user_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_vehicle_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/ai_report_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/login_log_entity.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/user_trip_entity.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/repositories/admin_repository.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/usecases/get_admin_users_usecase.dart';
import 'package:smart_emission_tracker/features/admin/security/presentation/widgets/user_list_tab.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../helpers/widget_test_helper.dart';

class _FakeAdminRepository implements AdminRepository {
  final List<UserData> users;

  _FakeAdminRepository(this.users);

  @override
  Future<Either<Failure, UserManagementResponse>> getUsers({
    String? period,
    int? vehicleId,
    int? page,
    int? perPage,
  }) async =>
      Right(UserManagementResponse(
        summary: const UserSummary(totalUser: 0, activeUser: 0, inactiveUser: 0),
        data: users,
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

UserData _user(int id, {required bool online}) => UserData(
      id: id,
      name: 'User $id',
      email: 'user$id@example.com',
      isActive: true,
      isOnline: online,
      role: 'user',
      stats: UserStats.empty(),
    );

void main() {
  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
  });

  tearDown(() {
    unregisterThemeCubit();
    if (sl.isRegistered<GetAdminUsersUseCase>()) {
      sl.unregister<GetAdminUsersUseCase>();
    }
  });

  Future<void> pumpTab(WidgetTester tester, List<UserData> users) async {
    sl.registerFactory<GetAdminUsersUseCase>(
      () => GetAdminUsersUseCase(_FakeAdminRepository(users)),
    );

    // Tinggi cukup besar supaya seluruh 10 baris + pager langsung terlihat
    // tanpa perlu discroll dulu - ukuran test default (800x600) terlalu
    // pendek untuk tabel 10 baris dan membuat tombol pager jatuh di luar
    // viewport (tap ke sana gagal "hit test").
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<ThemeCubit>.value(
          value: sl<ThemeCubit>(),
          child: BlocProvider<LocaleCubit>.value(
            value: sl<LocaleCubit>(),
            child: const Scaffold(body: SingleChildScrollView(child: UserListTab())),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('menampilkan 10 baris per halaman dan bisa pindah halaman',
      (tester) async {
    final users = List.generate(15, (i) => _user(i + 1, online: false));
    await pumpTab(tester, users);

    expect(find.text('User 1'), findsOneWidget);
    expect(find.text('User 10'), findsOneWidget);
    expect(find.text('User 11'), findsNothing);
    expect(find.text('Halaman 1 dari 2'), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.caretRight));
    await tester.pump();

    expect(find.text('User 11'), findsOneWidget);
    expect(find.text('User 15'), findsOneWidget);
    expect(find.text('User 1'), findsNothing);
    expect(find.text('Halaman 2 dari 2'), findsOneWidget);
  });

  testWidgets('tidak ada pager kalau pengguna 10 atau kurang', (tester) async {
    final users = List.generate(10, (i) => _user(i + 1, online: false));
    await pumpTab(tester, users);

    expect(find.byIcon(AppIcons.caretRight), findsNothing);
  });

  testWidgets(
      'status Aktif mengikuti sesi login (isOnline), bukan status akun aktif/nonaktif',
      (tester) async {
    final users = [
      _user(1, online: true),
      _user(2, online: false),
    ];
    await pumpTab(tester, users);

    expect(find.text('Aktif'), findsOneWidget);
    expect(find.text('Nonaktif'), findsOneWidget);
  });
}
