import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/features/home/vehicles/presentation/desktop_vehicles_dashboard.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../../helpers/widget_test_helper.dart';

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

  Future<void> pumpDashboard(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<LocaleCubit>.value(
        value: sl<LocaleCubit>(),
        child: Scaffold(
          body: DesktopVehiclesDashboard(
            vehicles: const [],
            totalEmissionGram: 0,
            onRefresh: () {},
            onProfileTap: () {},
            onHistoryTap: () {},
          ),
        ),
      ),
    ));
    await tester.pump();
  }

  testWidgets('lebar desktop (1440px) tanpa overflow', (tester) async {
    await pumpDashboard(tester, const Size(1440, 900));
    expect(find.text('Kendaraan Saya'), findsOneWidget);
    expect(find.text('Total Kendaraan'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets(
      // Widget ini dipakai TANPA cabang mobile terpisah - lebar sempit
      // harus tetap aman meski sekarang font-nya lebih besar dari
      // sebelumnya.
      'lebar mobile (390px) tanpa overflow', (tester) async {
    await pumpDashboard(tester, const Size(390, 1600));
    expect(find.text('Kendaraan Saya'), findsOneWidget);
    expectNoOverflow(tester);
  });
}
