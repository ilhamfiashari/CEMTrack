import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/widgets/copyright_overlay.dart';

/// Label "© <tahun> CEMTrack" tampil di pojok kiri bawah semua layar, tanpa
/// menghalangi sentuhan ke tombol di bawahnya.
void main() {
  Widget app({required Widget home, ThemeMode mode = ThemeMode.light}) =>
      MaterialApp(
        themeMode: mode,
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        builder: (context, child) => CopyrightOverlay(child: child!),
        home: home,
      );

  test('teks memakai tahun berjalan', () {
    expect(CopyrightOverlay.label(DateTime(2026, 9, 20)), '© 2026 CEMTrack');
    expect(CopyrightOverlay.label(DateTime(2027, 1, 1)), '© 2027 CEMTrack');
  });

  testWidgets('label berada di pojok kiri bawah layar', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(app(home: const Scaffold(body: SizedBox.expand())));

    final finder = find.text(CopyrightOverlay.label());
    expect(finder, findsOneWidget);
    final rect = tester.getRect(finder);
    expect(rect.left, lessThan(24));
    expect(rect.bottom, greaterThan(760));
    expect(rect.bottom, lessThanOrEqualTo(800));
  });

  testWidgets('desktop: tidak menghalangi tombol di bawahnya', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1400, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    var taps = 0;
    await tester.pumpWidget(app(
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomLeft,
          child: SizedBox(
            width: 200,
            height: 60,
            child: TextButton(
              onPressed: () => taps++,
              child: const Text('Tombol'),
            ),
          ),
        ),
      ),
    ));

    // Sentuh tepat di bawah label (pojok kiri bawah).
    final label = tester.getRect(find.text(CopyrightOverlay.label()));
    await tester.tapAt(label.center);
    expect(taps, 1);
  });

  testWidgets('tetap terbaca di mode gelap', (tester) async {
    await tester.pumpWidget(app(
        home: const Scaffold(body: SizedBox.expand()), mode: ThemeMode.dark));
    final text = tester.widget<Text>(find.text(CopyrightOverlay.label()));
    expect(text.style?.color, Colors.white54);
  });

  testWidgets('tidak dibacakan pembaca layar', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(home: const Scaffold(body: SizedBox.expand())));
    expect(find.bySemanticsLabel(CopyrightOverlay.label()), findsNothing);
    handle.dispose();
  });

  group('pita bawah untuk label', () {
    // Isi yang memakai SafeArea harus berhenti di atas label di layout HP.
    Future<double> safeAreaBottom(WidgetTester tester, Size size,
        {double keyboard = 0}) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetViewInsets);

      final key = GlobalKey();
      await tester.pumpWidget(app(
        home: Scaffold(
          body: SafeArea(child: SizedBox.expand(key: key)),
        ),
      ));
      return tester.getRect(find.byKey(key)).bottom;
    }

    testWidgets('HP: SafeArea naik setinggi pita', (tester) async {
      final bottom = await safeAreaBottom(tester, const Size(400, 800));
      expect(bottom, 800 - CopyrightOverlay.bandHeight);
    });

    testWidgets('HP: ListView ber-padding sendiri tidak menembus label',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(400, 800);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      final key = GlobalKey();
      await tester.pumpWidget(app(
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(28),
            children: [SizedBox(key: key, height: 3000)],
          ),
        ),
      ));
      final label = tester.getRect(find.text(CopyrightOverlay.label()));
      final body = tester.getRect(find.byType(ListView));
      expect(body.bottom, lessThanOrEqualTo(label.top));
    });

    testWidgets('desktop: tidak ada pita (label di sudut sidebar)',
        (tester) async {
      final bottom = await safeAreaBottom(tester, const Size(1400, 900));
      expect(bottom, 900);
    });

    testWidgets('keyboard terbuka: pita dimatikan', (tester) async {
      final bottom =
          await safeAreaBottom(tester, const Size(400, 800), keyboard: 300);
      // Scaffold sudah mengecilkan isi untuk keyboard; tidak ada tambahan 22px.
      expect(bottom, 500);
    });
  });
}
