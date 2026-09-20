import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../helpers/widget_test_helper.dart';

/// Kartu statistik tidak boleh memotong teks dengan "..." - teks yang panjang
/// (Indonesia maupun Inggris) harus membungkus ke baris berikutnya, dan
/// tinggi kartu dalam satu baris grid harus sama.
void main() {
  setUp(() => registerThemeCubit());
  tearDown(unregisterThemeCubit);

  // Teks kartu sungguhan dari layar Pengaturan dan Pengukuran Emisi.
  List<MiniStatCard> settingsCards(AppLocalizations l) => [
        MiniStatCard(
          icon: Icons.shield_outlined,
          iconColor: Colors.indigo,
          label: l.settingsSecurityLabel,
          value: l.settingsSecurityValue,
          subtitle: l.settingsSecuritySubtitle,
        ),
        MiniStatCard(
          icon: Icons.notifications_none_rounded,
          iconColor: Colors.indigo,
          label: l.settingsNotifLabel,
          value: l.settingsNotifActive,
          subtitle: l.settingsNotifSubtitleOn,
        ),
        MiniStatCard(
          icon: Icons.sync_rounded,
          iconColor: Colors.blue,
          label: l.settingsSyncLabel,
          value: l.settingsSyncAutomatic,
        ),
        MiniStatCard(
          icon: Icons.settings_outlined,
          iconColor: Colors.orange,
          label: l.settingsLanguageModeLabel,
          value: l.languageIndonesian,
          subtitle: l.settingsLanguageModeSubtitle,
        ),
      ];

  List<MiniStatCard> measurementCards(AppLocalizations l) => [
        MiniStatCard(
          icon: Icons.route_rounded,
          iconColor: Colors.indigo,
          label: l.overviewTableDistance,
          value: '0.00',
          unit: 'km',
          subtitle: l.measurementDistanceUpdatedFromGps,
        ),
        MiniStatCard(
          icon: Icons.timer_outlined,
          iconColor: Colors.blue,
          label: l.measurementDurationLabel,
          value: '00:00:00',
          subtitle: l.measurementSinceStarted,
        ),
        MiniStatCard(
          icon: Icons.speed_rounded,
          iconColor: Colors.indigo,
          label: l.measurementAvgSpeedLabel,
          value: '0.0',
          unit: 'km/h',
          subtitle: l.measurementGpsSampleSubtitle,
        ),
        MiniStatCard(
          icon: Icons.eco_rounded,
          iconColor: Colors.green,
          label: l.measurementTotalEmissionEstimate,
          value: '0.00',
          unit: 'g',
          subtitle: l.measurementEmissionFromVehicle,
        ),
      ];

  /// Tidak ada paragraf di dalam kartu yang dipotong: tanpa ellipsis, tanpa
  /// batas baris.
  void expectNoTruncation(WidgetTester tester) {
    final paragraphs = find.descendant(
      of: find.byType(MiniStatCard),
      matching: find.byType(RichText),
    );
    expect(paragraphs, findsWidgets);
    for (final element in paragraphs.evaluate()) {
      final rich = element.widget as RichText;
      expect(rich.overflow, isNot(TextOverflow.ellipsis),
          reason: 'teks "${rich.text.toPlainText()}" tidak boleh berellipsis');
      expect(rich.maxLines, isNull,
          reason:
              'teks "${rich.text.toPlainText()}" tidak boleh dibatasi baris');
      final render = element.renderObject! as RenderParagraph;
      expect(render.didExceedMaxLines, isFalse);
    }
  }

  /// Viewport test default 800px; set supaya lebar yang diuji benar-benar
  /// berlaku (mis. 1400px -> 4 kolom).
  void useViewport(WidgetTester tester, double width, double height) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, height);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }

  for (final locale in const [Locale('id'), Locale('en')]) {
    for (final width in const [280.0, 360.0, 420.0, 640.0, 1000.0, 1400.0]) {
      final columns = width >= 900
          ? 4
          : width >= 560
              ? 2
              : 1;
      testWidgets(
          'teks kartu membungkus, tidak terpotong (${locale.languageCode}, '
          '${width.toInt()}px)', (tester) async {
        useViewport(tester, width, 2400);
        final l10n = lookupAppLocalizations(locale);
        await tester.pumpWidget(wrapForTest(
          SingleChildScrollView(
            child: Column(
              children: [
                MiniStatCardGrid(cards: settingsCards(l10n)),
                const SizedBox(height: 14),
                MiniStatCardGrid(cards: measurementCards(l10n)),
              ],
            ),
          ),
          width: width,
          height: 2400,
        ));

        expectNoOverflow(tester);
        expectNoTruncation(tester);
        // Setiap teks tampil utuh (bukan hanya sebagian di awal).
        for (final text in [
          l10n.measurementTotalEmissionEstimate,
          l10n.measurementEmissionFromVehicle,
          l10n.measurementGpsSampleSubtitle,
          l10n.settingsSyncAutomatic,
          l10n.settingsSecuritySubtitle,
        ]) {
          expect(find.text(text), findsOneWidget);
        }

        // Kartu di baris yang sama setinggi kartu tertinggi.
        final settingsRows = find.byType(MiniStatCard).evaluate().toList();
        expect(settingsRows.length, 8);
        for (final grid in [0, 4]) {
          final group = settingsRows.skip(grid).take(4).toList();
          for (var start = 0; start < group.length; start += columns) {
            final heights = group
                .skip(start)
                .take(columns)
                .map((e) => (e.renderObject! as RenderBox).size.height)
                .toSet();
            expect(heights.length, 1,
                reason: 'tinggi kartu satu baris harus sama, dapat $heights');
          }
        }
      });
    }
  }

  testWidgets(
      'teks panjang di kolom sempit membungkus dan menambah tinggi kartu',
      (tester) async {
    useViewport(tester, 240, 900);
    await tester.pumpWidget(wrapForTest(
      const MiniStatCardGrid(cards: [
        MiniStatCard(
          icon: Icons.settings_outlined,
          iconColor: Colors.orange,
          label: 'Bahasa / Mode Tampilan Aplikasi',
          value: 'Bahasa Indonesia Standar',
          subtitle: 'Sesuai preferensi Anda yang tersimpan di perangkat ini',
          trendChangePct: 12.5,
          trendLabel: 'dibanding periode sebelumnya yang lebih panjang lagi',
        ),
      ]),
      width: 240,
      height: 900,
    ));

    expectNoOverflow(tester);
    expectNoTruncation(tester);
    final height = tester.getSize(find.byType(MiniStatCard)).height;
    // Satu baris per teks butuh ~140px; membungkus membuatnya jauh lebih tinggi.
    expect(height, greaterThan(180));
    expect(find.text('Bahasa / Mode Tampilan Aplikasi'), findsOneWidget);
    expect(find.text('dibanding periode sebelumnya yang lebih panjang lagi'),
        findsOneWidget);
  });
}
