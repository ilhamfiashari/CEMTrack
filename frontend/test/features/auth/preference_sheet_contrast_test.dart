import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_controller.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/core/theme.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/auth_sky_backdrop.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/language_bottom_sheet.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/theme_mode_bottom_sheet.dart';

import '../../helpers/widget_test_helper.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
}

void main() {
  for (final dark in [false, true]) {
    for (final night in [false, true]) {
      for (final language in [false, true]) {
        testWidgets(
          'preference text has contrast with global dark=$dark, night=$night, language=$language',
          (tester) async {
            final themeCubit = registerThemeCubit(
              mode: dark ? ThemeMode.dark : ThemeMode.light,
            );
            final locale = LocaleCubit(const Locale('id'));
            final atmosphere = AtmosphereController(
              automaticallyRefresh: false,
              now: () => DateTime(2026, 11, 6, night ? 22 : 12),
            );
            addTearDown(() async {
              atmosphere.dispose();
              await locale.close();
              unregisterThemeCubit();
              await themeCubit.close();
            });
            await tester.pumpWidget(
              BlocProvider.value(
                value: locale,
                child: MaterialApp(
                  theme: appTheme(isDark: dark),
                  locale: const Locale('id'),
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  home: Scaffold(
                    body: AtmosphereScope(
                      controller: atmosphere,
                      child: AuthSceneTheme(
                        builder: (context) => TextButton(
                          onPressed: () => language
                              ? LanguageBottomSheet.show(context)
                              : ThemeModeBottomSheet.show(context),
                          child: const Text('Open preferences'),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.tap(find.text('Open preferences'));
            await tester.pumpAndSettle();
            final sheet = language
                ? find.byType(LanguageBottomSheet)
                : find.byType(ThemeModeBottomSheet);
            final theme = Theme.of(tester.element(sheet));
            expect(
              theme.brightness,
              dark || night ? Brightness.dark : Brightness.light,
            );
            final surface = theme.bottomSheetTheme.backgroundColor!;
            final selection = Color.alphaBlend(
              theme.colorScheme.primary.withAlpha(dark || night ? 30 : 15),
              surface,
            );
            final texts = tester.widgetList<Text>(
              find.descendant(of: sheet, matching: find.byType(Text)),
            );
            expect(texts.length, greaterThanOrEqualTo(3));
            for (final text in texts) {
              final color = text.style!.color!;
              expect(
                contrast(color, surface),
                greaterThanOrEqualTo(4.5),
                reason: '${text.data} on sheet',
              );
              expect(
                contrast(color, selection),
                greaterThanOrEqualTo(4.5),
                reason: '${text.data} on selected option',
              );
            }
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
