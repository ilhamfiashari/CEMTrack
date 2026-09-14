import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/entities/trip_detail_entity.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/repositories/trip_detail_repository.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/usecases/fetch_trip_detail_usecase.dart';
import 'package:smart_emission_tracker/features/trip_detail/presentation/cubit/trip_detail_cubit.dart';
import 'package:smart_emission_tracker/features/trip_detail/presentation/trip_detail_dialog.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../helpers/widget_test_helper.dart';

class _FakeTripDetailRepository implements TripDetailRepository {
  @override
  Future<Either<Failure, TripDetailEntity>> fetchTripDetail({
    required int tripId,
    bool asAdmin = false,
  }) async =>
      const Right(TripDetailEntity(
        id: 1,
        startLat: -6.2,
        startLng: 106.8,
        endLat: -6.25,
        endLng: 106.85,
        distanceKm: 5,
        durationMinutes: 20,
        avgSpeedKmh: 30,
        maxSpeedKmh: 50,
        startLocationName: 'Jatimulyo',
        endLocationName: 'Jatimulyo',
        // >= 5 titik ("_sparseRouteThreshold" di RoutePreviewMap) supaya
        // widget peta TIDAK memicu fallback fetch rute asli ke Geoapify
        // Routing API (panggilan jaringan sungguhan yang tidak pernah
        // selesai di lingkungan test, bikin timer nyangkut).
        routePoints: [
          RoutePointEntity(lat: -6.2, lng: 106.8),
          RoutePointEntity(lat: -6.21, lng: 106.81),
          RoutePointEntity(lat: -6.22, lng: 106.82),
          RoutePointEntity(lat: -6.23, lng: 106.83),
          RoutePointEntity(lat: -6.24, lng: 106.84),
          RoutePointEntity(lat: -6.25, lng: 106.85),
        ],
      ));
}

void main() {
  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
  });
  tearDown(() {
    unregisterThemeCubit();
  });

  Future<void> pumpAndOpen(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final cubit = TripDetailCubit(
      fetchTripDetailUsecase:
          FetchTripDetailUsecase(repository: _FakeTripDetailRepository()),
    )..fetchDetail(1);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<LocaleCubit>.value(
          value: sl<LocaleCubit>(),
          child: Scaffold(
            body: BlocProvider<TripDetailCubit>.value(
              value: cubit,
              child: const TripDetailDialog(tripId: 1),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets(
      'popup rute perjalanan tampil dengan lebar terbatas, bukan selebar '
      'layar desktop, tanpa overflow', (tester) async {
    await pumpAndOpen(tester, const Size(1920, 1080));

    expect(find.text('Rute Perjalanan'), findsOneWidget);
    expect(find.text('Buka di Google Maps'), findsOneWidget);

    // Ukur permukaan Material dialog yang sebenarnya, bukan widget Dialog
    // itu sendiri (itu bisa melaporkan ukuran pembungkus/barrier yang
    // menutupi seluruh layar, bukan kotak dialog yang terlihat) - sama
    // seperti pola verifikasi UpdatePasswordDialog.
    final materialSize = tester.getSize(find
        .descendant(of: find.byType(Dialog), matching: find.byType(Material))
        .first);
    expect(materialSize.width, lessThan(700),
        reason: 'Popup rute perjalanan harus tetap terbatas lebarnya di '
            'layar desktop, sebelumnya melebar hampir sepanjang layar.');
    expectNoOverflow(tester);
  });

  testWidgets('tetap aman tanpa overflow di layar HP', (tester) async {
    await pumpAndOpen(tester, const Size(390, 800));

    expect(find.text('Rute Perjalanan'), findsOneWidget);
    expectNoOverflow(tester);
  });
}
