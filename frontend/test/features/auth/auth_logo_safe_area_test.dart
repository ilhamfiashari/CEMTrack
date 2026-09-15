import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/widgets/app_logo.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/cemtrack_brand.dart';

import '../../helpers/widget_test_helper.dart';

void main() {
  setUp(registerThemeCubit);
  tearDown(unregisterThemeCubit);

  testWidgets('logo mark menyisakan ruang aman di sisi bawah', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(child: CemTrackLogoMark(size: 80)),
      ),
    );
    await tester.pump();

    final safeArea = tester.getRect(
      find.byKey(const ValueKey('cemtrack-logo-safe-area')),
    );
    final image = tester.getRect(
      find.byKey(const ValueKey('cemtrack-logo-image')),
    );

    expect(safeArea.bottom - image.bottom, greaterThanOrEqualTo(1.5));
  });

  testWidgets('logo mark memakai plate putih berbentuk lingkaran saat gelap',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        themeMode: ThemeMode.dark,
        home: const Center(child: CemTrackLogoMark(size: 80)),
      ),
    );
    await tester.pumpAndSettle();

    final logoPlate = tester.widget<AnimatedContainer>(
      find.byKey(const ValueKey('cemtrack-logo-safe-area')),
    );
    final decoration = logoPlate.decoration! as BoxDecoration;

    expect(decoration.color, const Color(0xFFF8FBFF));
    expect(decoration.shape, BoxShape.circle);
  });

  testWidgets('logo lengkap tidak memakai crop dan memiliki padding bawah',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(child: AppLogo(width: 144, height: 174)),
      ),
    );
    await tester.pump();

    final safeArea = tester.getRect(
      find.byKey(const ValueKey('app-logo-safe-area')),
    );
    final image = tester.getRect(
      find.byKey(const ValueKey('app-logo-image')),
    );

    expect(safeArea.bottom - image.bottom, greaterThanOrEqualTo(4));
  });
}
