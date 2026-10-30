import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_controller.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/auth_sky_backdrop.dart';

void main() {
  Future<Brightness> sceneBrightness(
    WidgetTester tester, {
    required int hour,
    required ThemeData theme,
  }) async {
    final atmosphere = AtmosphereController(
      automaticallyRefresh: false,
      now: () => DateTime(2026, 10, 29, hour),
    );
    addTearDown(atmosphere.dispose);
    late Brightness seen;
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: AtmosphereScope(
          controller: atmosphere,
          child: AuthSceneTheme(
            builder: (context) {
              seen = Theme.of(context).brightness;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    return seen;
  }

  testWidgets('light theme at night renders scene copy as dark theme', (
    tester,
  ) async {
    expect(
      await sceneBrightness(tester, hour: 22, theme: ThemeData.light()),
      Brightness.dark,
    );
  });

  testWidgets('light theme at midday keeps the light theme', (tester) async {
    expect(
      await sceneBrightness(tester, hour: 12, theme: ThemeData.light()),
      Brightness.light,
    );
  });
}
