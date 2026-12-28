import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/theme/app_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/trip_history_entity.dart';
import 'package:smart_emission_tracker/features/home/history/domain/repositories/history_repository.dart';
import 'package:smart_emission_tracker/features/home/history/domain/usecases/get_trip_list_usecase.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/widgets/desktop_history_dashboard.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/widgets/saved_trip_highlight.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/widgets/trip_history_explorer.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/entities/trip_detail_entity.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/repositories/trip_detail_repository.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/usecases/fetch_trip_detail_usecase.dart';
import 'package:smart_emission_tracker/features/trip_detail/presentation/cubit/trip_detail_cubit.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../../helpers/widget_test_helper.dart';

class _Repository implements HistoryRepository {
  final sorts = <String>[];
  List<int> ids = [2, 1];

  @override
  Future<Either<Failure, TripHistoryPageEntity>> getTripList({
    required int page,
    required int perPage,
    required String sort,
    String? vehicleId,
    String? startDate,
    String? endDate,
    String? query,
  }) async {
    sorts.add(sort);
    return Right(
      TripHistoryPageEntity(
        items: [
          for (final id in ids)
            TripHistoryItemEntity(
              id: id,
              distanceKm: 5.3,
              durationMinutes: 8,
              avgSpeedKmh: 30,
              totalEmissionGram: 3.25,
            ),
        ],
        currentPage: 1,
        perPage: perPage,
        total: ids.length,
        lastPage: 1,
        totals: const TripHistoryTotalsEntity(),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _DetailRepository implements TripDetailRepository {
  @override
  Future<Either<Failure, TripDetailEntity>> fetchTripDetail({
    required int tripId,
    bool asAdmin = false,
  }) async => Left(ServerFailure('tanpa server'));
}

void main() {
  late _Repository repository;

  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
    repository = _Repository();
    sl.registerFactory(() => GetTripListUseCase(repository));
  });

  tearDown(() {
    unregisterThemeCubit();
    if (sl.isRegistered<GetTripListUseCase>()) {
      sl.unregister<GetTripListUseCase>();
    }
  });

  Future<void> pump(WidgetTester tester, SavedTrip? saved) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<LocaleCubit>.value(
          value: sl<LocaleCubit>(),
          child: Scaffold(
            body: SingleChildScrollView(
              child: TripHistoryExplorer(vehicles: const [], savedTrip: saved),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  List<bool> highlighted(WidgetTester tester) => [
    for (final row in tester.widgetList<SavedTripHighlight>(
      find.byType(SavedTripHighlight),
    ))
      row.active,
  ];

  testWidgets('tanpa perjalanan baru tidak ada baris yang ditandai', (
    tester,
  ) async {
    await pump(tester, null);
    expect(highlighted(tester), [false, false]);
  });

  testWidgets(
    'perjalanan baru dimuat ulang, diurutkan terbaru, lalu ditandai',
    (tester) async {
      await pump(tester, null);
      await tester.tap(find.byIcon(AppIcons.arrowsDownUp));
      await tester.pumpAndSettle();
      expect(repository.sorts.last, 'asc');

      repository.ids = [3, 2, 1];
      await pump(tester, SavedTrip(3));

      expect(repository.sorts.last, 'desc');
      expect(highlighted(tester), [true, false, false]);
    },
  );

  testWidgets('tanpa id dari server, baris teratas yang ditandai', (
    tester,
  ) async {
    await pump(tester, null);
    repository.ids = [3, 2, 1];
    await pump(tester, SavedTrip(null));
    expect(highlighted(tester), [true, false, false]);
  });

  testWidgets('desktop: pencarian dikosongkan dan perjalanan baru ditandai', (
    tester,
  ) async {
    registerHeaderWidgetUseCaseStubs();
    addTearDown(unregisterHeaderWidgetUseCaseStubs);
    registerNotificationPrefsCubit();
    addTearDown(unregisterNotificationPrefsCubit);
    sl.unregister<GetTripListUseCase>();
    sl.registerFactory(() => GetTripListUseCase(repository));
    sl.registerFactory(
      () => TripDetailCubit(
        fetchTripDetailUsecase: FetchTripDetailUsecase(
          repository: _DetailRepository(),
        ),
      ),
    );
    addTearDown(() => sl.unregister<TripDetailCubit>());
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    Future<void> pumpDashboard(SavedTrip? saved) async {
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
                savedTrip: saved,
              ),
            ),
          ),
        ),
      );
      // Panel detail terus memutar spinner tanpa server.
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));
    }

    await pumpDashboard(null);
    await tester.enterText(find.byType(TextField), 'kampus');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    repository.ids = [3, 2, 1];
    await pumpDashboard(SavedTrip(3));

    expect(find.byType(SavedTripNoticeBar), findsOneWidget);
    expect(find.text('kampus'), findsNothing);
    expect(highlighted(tester), [true, false, false]);
    expect(tester.takeException(), isNull);
  });
}
