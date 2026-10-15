import 'package:fpdart/fpdart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/users/recent_user_activity_panel.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/repositories/security_repository.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/entities/active_session_entity.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/entities/login_attempt_entity.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/entities/security_policy_entity.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/entities/security_stats_entity.dart';
import 'package:smart_emission_tracker/features/admin/security/domain/usecases/get_security_activity_usecase.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';
import 'package:smart_emission_tracker/shared/domain/entities/activity_log_entity.dart';

import '../../../helpers/widget_test_helper.dart';

class _FakeSecurityRepository implements SecurityRepository {
  final Either<Failure, ActivityLogPageEntity> Function() onGetActivity;

  _FakeSecurityRepository(this.onGetActivity);

  @override
  Future<Either<Failure, ActivityLogPageEntity>> getSecurityActivity({
    int? page,
  }) async =>
      onGetActivity();

  @override
  Future<Either<Failure, SecurityStatsEntity>> getStats() async =>
      Right(SecurityStatsEntity.empty());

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

void _register(
    Either<Failure, ActivityLogPageEntity> Function() onGetActivity) {
  if (sl.isRegistered<GetSecurityActivityUseCase>()) {
    sl.unregister<GetSecurityActivityUseCase>();
  }
  sl.registerFactory<GetSecurityActivityUseCase>(
    () => GetSecurityActivityUseCase(_FakeSecurityRepository(onGetActivity)),
  );
}

Future<void> _pump(WidgetTester tester,
    {Locale locale = const Locale('id')}) async {
  await tester.pumpWidget(MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const Scaffold(
      body: SingleChildScrollView(child: RecentUserActivityPanel()),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  setUp(registerThemeCubit);

  tearDown(() {
    unregisterThemeCubit();
    if (sl.isRegistered<GetSecurityActivityUseCase>()) {
      sl.unregister<GetSecurityActivityUseCase>();
    }
  });

  testWidgets('menampilkan judul panel dan daftar aktivitas user',
      (tester) async {
    _register(() => Right(ActivityLogPageEntity(
          items: [
            ActivityLogEntryEntity(
              id: 1,
              type: ActivityLogType.userUpdate,
              description: 'Mengubah role user',
              status: 'success',
              createdAt: DateTime(2026, 10, 14, 9, 30),
              userName: 'Budi Santoso',
              userEmail: 'budi.santoso@cemtrack.id',
            ),
          ],
          currentPage: 1,
          lastPage: 1,
          total: 1,
          perPage: 10,
        )));

    await _pump(tester);

    expect(find.text('Aktivitas User Terbaru'), findsOneWidget);
    expect(find.textContaining('budi.santoso@cemtrack.id'), findsOneWidget);
    expect(find.text('Mengubah role user'), findsOneWidget);
  });

  testWidgets('menampilkan pesan kosong kalau belum ada aktivitas',
      (tester) async {
    _register(() => Right(ActivityLogPageEntity.empty()));

    await _pump(tester);

    expect(find.text('Belum ada aktivitas untuk filter ini.'), findsOneWidget);
  });

  testWidgets('menampilkan pesan error dan tombol coba lagi kalau gagal',
      (tester) async {
    _register(() => Left(ServerFailure('gagal')));

    await _pump(tester);

    expect(find.text('Gagal memuat riwayat aktivitas.'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });

  testWidgets('tampil dalam bahasa Inggris', (tester) async {
    _register(() => Right(ActivityLogPageEntity.empty()));

    await _pump(tester, locale: const Locale('en'));

    expect(find.text('Recent User Activity'), findsOneWidget);
  });
}
