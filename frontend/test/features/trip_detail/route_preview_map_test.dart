import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/theme/app_icons.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/entities/trip_detail_entity.dart';
import 'package:smart_emission_tracker/features/trip_detail/presentation/widgets/route_preview_map.dart';

import '../../helpers/widget_test_helper.dart';

void main() {
  setUp(() {
    registerThemeCubit();
  });

  tearDown(() {
    unregisterThemeCubit();
  });

  const detailWithRoute = TripDetailEntity(
    id: 1,
    startLat: -6.2,
    startLng: 106.8,
    endLat: -6.25,
    endLng: 106.85,
    distanceKm: 5,
    durationMinutes: 20,
    avgSpeedKmh: 30,
    maxSpeedKmh: 50,
    routePoints: [
      RoutePointEntity(lat: -6.2, lng: 106.8),
      RoutePointEntity(lat: -6.22, lng: 106.82),
      RoutePointEntity(lat: -6.25, lng: 106.85),
      RoutePointEntity(lat: -6.26, lng: 106.86),
      RoutePointEntity(lat: -6.27, lng: 106.87),
      RoutePointEntity(lat: -6.28, lng: 106.88),
    ],
  );

  testWidgets(
      'gestur sentuh/scroll dimatikan (InteractiveFlag.none) supaya peta '
      'tidak ikut bergeser tak sengaja', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 300,
            child: RoutePreviewMap(detail: detailWithRoute),
          ),
        ),
      ),
    );
    await tester.pump();

    final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
    expect(map.options.interactionOptions.flags, InteractiveFlag.none,
        reason: 'Peta rute perjalanan harus tetap diam saat disentuh - '
            'zoom hanya lewat tombol +/-.');
    expectNoOverflow(tester);
  });

  testWidgets('tombol zoom +/- tersedia dan memanggil MapController.move',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 300,
            child: RoutePreviewMap(detail: detailWithRoute),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byIcon(AppIcons.plus), findsOneWidget);
    expect(find.byIcon(AppIcons.minus), findsOneWidget);

    final mapBefore = tester.widget<FlutterMap>(find.byType(FlutterMap));
    final zoomBefore = mapBefore.mapController!.camera.zoom;

    await tester.tap(find.byIcon(AppIcons.plus));
    await tester.pump();

    final mapAfter = tester.widget<FlutterMap>(find.byType(FlutterMap));
    expect(mapAfter.mapController!.camera.zoom, greaterThan(zoomBefore));
    expectNoOverflow(tester);
  });
}
