import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/widgets/desktop_history_dashboard.dart';

import '../../../helpers/widget_test_helper.dart';

void main() {
  setUp(() {
    registerThemeCubit();
    registerHeaderWidgetUseCaseStubs();
    registerNotificationPrefsCubit();
  });
  tearDown(() {
    unregisterThemeCubit();
    unregisterHeaderWidgetUseCaseStubs();
    unregisterNotificationPrefsCubit();
  });

  testWidgets('riwayat desktop memakai header dan kartu metrik konsisten',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: DesktopHistoryDashboard(
          recap: null,
          isLoading: false,
          onRefresh: () async {},
          onProfileTap: () {},
          onVehiclesTap: () {},
        ),
      ),
    ));

    expect(find.text('Riwayat Perjalanan'), findsOneWidget);
    expect(find.text('Total Perjalanan'), findsOneWidget);
    expect(find.text('Daftar Riwayat Perjalanan'), findsOneWidget);
    expectNoOverflow(tester);
  });
}
