import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/features/home/dashboard/domain/home_tracking_entity.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/widgets/desktop_measurement_dashboard.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../helpers/widget_test_helper.dart';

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

  testWidgets('pengukuran desktop menampilkan data tracking tanpa overflow',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final controller = MapController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<LocaleCubit>.value(
          value: sl<LocaleCubit>(),
          child: Scaffold(
            body: DesktopMeasurementDashboard(
              state: DashboardState.initial(),
              mapController: controller,
              markers: const [],
              polylines: const [],
              isMapReady: true,
              isLocationAcquired: false,
              status: 'idle',
              onLocate: () {},
              onShowRoute: () {},
              onPrimaryAction: () {},
              onMapReady: () {},
              onProfileTap: () {},
              onHistoryTap: () {},
              onVehiclesTap: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Pengukuran Emisi'), findsOneWidget);
    expect(find.text('Estimasi Emisi Total'), findsOneWidget);
    expect(find.text('Mulai Pengukuran'), findsWidgets);
    expect(find.text('Peta Perjalanan'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('nilai GPS dan emisi aktif ditampilkan dari state tracking',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final controller = MapController();
    addTearDown(controller.dispose);
    final state = DashboardState.initial().copyWith(
      trackingEntity: const HomeTrackingEntity(
        distance: 12.4,
        duration: '00:47:32',
        speed: 35.4,
        eTotal: 1900,
        co2: 1600,
        nmvoc: 31,
        n2o: 12,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<LocaleCubit>.value(
          value: sl<LocaleCubit>(),
          child: Scaffold(
            body: DesktopMeasurementDashboard(
              state: state,
              mapController: controller,
              markers: const [],
              polylines: const [],
              isMapReady: true,
              isLocationAcquired: true,
              status: 'tracking',
              onLocate: () {},
              onShowRoute: () {},
              onPrimaryAction: () {},
              onMapReady: () {},
              onProfileTap: () {},
              onHistoryTap: () {},
              onVehiclesTap: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('12.40 km'), findsOneWidget);
    expect(find.text('00:47:32'), findsOneWidget);
    expect(find.text('35.4 km/jam'), findsOneWidget);
    expect(find.text('1.90 kg'), findsOneWidget);
    expect(find.text('Akhiri Perjalanan'), findsWidgets);
    expectNoOverflow(tester);
  });
}
