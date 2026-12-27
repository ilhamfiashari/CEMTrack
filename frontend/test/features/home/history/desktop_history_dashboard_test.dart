import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:fpdart/fpdart.dart';
import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/trip_history_entity.dart';
import 'package:smart_emission_tracker/features/home/history/domain/repositories/history_repository.dart';
import 'package:smart_emission_tracker/features/home/history/domain/usecases/get_trip_list_usecase.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/widgets/desktop_history_dashboard.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/entities/trip_detail_entity.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/repositories/trip_detail_repository.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/usecases/fetch_trip_detail_usecase.dart';
import 'package:smart_emission_tracker/features/trip_detail/presentation/cubit/trip_detail_cubit.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../../helpers/widget_test_helper.dart';

/// Panel detail meminta detail perjalanan; jawab gagal supaya tidak memuat peta.
class _NoDetailRepository implements TripDetailRepository {
  @override
  Future<Either<Failure, TripDetailEntity>> fetchTripDetail({
    required int tripId,
    bool asAdmin = false,
  }) async => Left(ServerFailure('Detail tidak tersedia di test.'));
}

class _NoRepository implements HistoryRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Menyajikan 27 halaman (132 perjalanan) dan mencatat setiap permintaan.
class _PagedTripList extends GetTripListUseCase {
  _PagedTripList(this.calls) : super(_NoRepository());
  final List<GetTripListParams> calls;

  @override
  Future<Either<Failure, TripHistoryPageEntity>> call(
    GetTripListParams params,
  ) async {
    calls.add(params);
    return Right(
      TripHistoryPageEntity(
        items: [
          for (var i = 0; i < 5; i++)
            TripHistoryItemEntity(
              id: params.page * 10 + i,
              startLocationName: 'Asal ${params.page}-$i',
              endLocationName: 'Tujuan ${params.page}-$i',
              startTime: DateTime(2026, 9, 20, 8, i),
              endTime: DateTime(2026, 9, 20, 8, i + 10),
              distanceKm: 5.1,
              durationMinutes: 14,
              avgSpeedKmh: 22,
              totalEmissionGram: 12,
              vehicleName: 'Toyota Avanza',
            ),
        ],
        currentPage: params.page,
        perPage: 5,
        total: 132,
        lastPage: 27,
        totals: const TripHistoryTotalsEntity(trips: 132),
      ),
    );
  }
}

class _FailingTripList extends GetTripListUseCase {
  _FailingTripList() : super(_NoRepository());

  @override
  Future<Either<Failure, TripHistoryPageEntity>> call(
    GetTripListParams params,
  ) async => Left(ServerFailure('Exception: offline'));
}

void main() {
  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
    registerHeaderWidgetUseCaseStubs();
    registerNotificationPrefsCubit();
  });
  tearDown(() {
    unregisterThemeCubit();
    unregisterHeaderWidgetUseCaseStubs();
    unregisterNotificationPrefsCubit();
  });

  testWidgets('riwayat desktop memakai header dan kartu metrik konsisten', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<LocaleCubit>.value(
          value: sl<LocaleCubit>(),
          child: Scaffold(
            body: DesktopHistoryDashboard(
              recap: null,
              isLoading: false,
              onRefresh: () async {},
              onProfileTap: () {},
              onVehiclesTap: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Riwayat Perjalanan'), findsOneWidget);
    expect(find.text('Total Perjalanan'), findsOneWidget);
    expect(find.text('Daftar Riwayat Perjalanan'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('gagal memuat tidak tampil sebagai nol perjalanan', (
    tester,
  ) async {
    if (sl.isRegistered<GetTripListUseCase>()) {
      sl.unregister<GetTripListUseCase>();
    }
    sl.registerSingleton<GetTripListUseCase>(_FailingTripList());
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<LocaleCubit>.value(
          value: sl<LocaleCubit>(),
          child: Scaffold(
            body: DesktopHistoryDashboard(
              recap: null,
              isLoading: false,
              onRefresh: () async {},
              onProfileTap: () {},
              onVehiclesTap: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Data gagal dimuat.'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
    expect(find.textContaining('Exception'), findsNothing);
    expect(find.text('0'), findsNothing);
  });

  group('daftar riwayat dengan banyak halaman', () {
    late List<GetTripListParams> calls;

    // Ada animasi berulang (indikator muat/carousel), jadi pumpAndSettle tidak
    // pernah selesai; cukup beberapa frame agar future selesai dan UI tergambar.
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> pumpPaged(WidgetTester tester) async {
      calls = [];
      if (sl.isRegistered<GetTripListUseCase>()) {
        sl.unregister<GetTripListUseCase>();
      }
      sl.registerFactory<GetTripListUseCase>(() => _PagedTripList(calls));
      if (sl.isRegistered<TripDetailCubit>()) {
        sl.unregister<TripDetailCubit>();
      }
      sl.registerFactory<TripDetailCubit>(
        () => TripDetailCubit(
          fetchTripDetailUsecase: FetchTripDetailUsecase(
            repository: _NoDetailRepository(),
          ),
        ),
      );
      addTearDown(() {
        if (sl.isRegistered<TripDetailCubit>()) {
          sl.unregister<TripDetailCubit>();
        }
      });

      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1440, 1400);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<LocaleCubit>.value(
            value: sl<LocaleCubit>(),
            child: Scaffold(
              body: DesktopHistoryDashboard(
                recap: null,
                isLoading: false,
                onRefresh: () async {},
                onProfileTap: () {},
                onVehiclesTap: () {},
              ),
            ),
          ),
        ),
      );
      await settle(tester);
    }

    Finder pageButton(String label) => find.widgetWithText(FilledButton, label);

    testWidgets('pager ringkas: 1 2 3 4 5 ... 27, tidak melebar', (
      tester,
    ) async {
      await pumpPaged(tester);

      for (final label in ['1', '2', '3', '4', '5', '27']) {
        expect(pageButton(label), findsOneWidget, reason: 'tombol $label');
      }
      // Halaman di tengah dilewati.
      expect(pageButton('6'), findsNothing);
      expect(pageButton('24'), findsNothing);
      expect(find.text('…'), findsOneWidget);
      expect(find.text('Menampilkan 1-5 dari 132 perjalanan'), findsOneWidget);
      expectNoOverflow(tester);
    });

    testWidgets('pindah ke halaman terakhir menampilkan 1 ... 23 24 25 26 27', (
      tester,
    ) async {
      await pumpPaged(tester);

      await tester.tap(pageButton('27'));
      await settle(tester);

      expect(calls.last.page, 27);
      for (final label in ['1', '23', '24', '25', '26', '27']) {
        expect(pageButton(label), findsOneWidget, reason: 'tombol $label');
      }
      expect(pageButton('2'), findsNothing);
      expect(pageButton('22'), findsNothing);
      expectNoOverflow(tester);
    });

    testWidgets('tombol Export PDF aktif dan mengambil semua perjalanan', (
      tester,
    ) async {
      await pumpPaged(tester);

      final button = find.ancestor(
        of: find.text('Ekspor PDF'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      );
      expect(button, findsOneWidget);
      expect(tester.widget<ButtonStyleButton>(button).onPressed, isNotNull);

      calls.clear();
      await tester.tap(find.text('Ekspor PDF'));
      await settle(tester);

      // Ekspor menarik seluruh riwayat (50 per halaman), terbaru dulu, bukan
      // hanya 5 baris yang tampil di layar.
      expect(calls, isNotEmpty);
      expect(calls.first.perPage, 50);
      expect(calls.first.sort, 'desc');
      expect(calls.first.page, 1);
    });
  });
}
