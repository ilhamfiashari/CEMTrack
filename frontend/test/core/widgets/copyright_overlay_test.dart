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

  testWidgets('desktop: label berada di pojok kiri bawah layar',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1400, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(app(home: const Scaffold(body: SizedBox.expand())));

    final finder = find.text(CopyrightOverlay.label());
    expect(finder, findsOneWidget);
    final rect = tester.getRect(finder);
    expect(rect.left, lessThan(24));
    expect(rect.bottom, greaterThan(860));
    expect(rect.bottom, lessThanOrEqualTo(900));
  });

  testWidgets('menu samping diciutkan: label pendek, lalu kembali utuh', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1400, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final short = '© ${DateTime.now().year}';

    await tester.pumpWidget(
      app(home: const ShortCopyright(child: SizedBox.expand())),
    );
    await tester.pump();
    expect(find.text(short), findsOneWidget);

    await tester.pumpWidget(app(home: const SizedBox.expand()));
    await tester.pumpAndSettle();
    expect(find.text(CopyrightOverlay.label()), findsOneWidget);
  });

  testWidgets('HP: label tidak ditampilkan', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(app(home: const Scaffold(body: SizedBox.expand())));
    expect(find.text(CopyrightOverlay.label()), findsNothing);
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
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1400, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(app(
        home: const Scaffold(body: SizedBox.expand()), mode: ThemeMode.dark));
    final text = tester.widget<Text>(find.text(CopyrightOverlay.label()));
    expect(text.style?.color, Colors.white54);
  });

  testWidgets('tidak dibacakan pembaca layar', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1400, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(home: const Scaffold(body: SizedBox.expand())));
    expect(find.bySemanticsLabel(CopyrightOverlay.label()), findsNothing);
    handle.dispose();
  });
}
