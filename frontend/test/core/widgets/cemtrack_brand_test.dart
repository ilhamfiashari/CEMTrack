import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/widgets/cemtrack_brand.dart';

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

void main() {
  Future<void> show(WidgetTester tester, Widget child, {bool dark = false}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: dark ? ThemeData.dark() : ThemeData.light(),
          home: Center(child: child),
        ),
      );

  /// The colour [text] is painted with, inherited from its parents if needed.
  Color colorOf(WidgetTester tester, String text) {
    Color? search(InlineSpan span, Color? inherited) {
      final own = span.style?.color ?? inherited;
      if (span is! TextSpan) return null;
      if (span.text == text) return own;
      for (final child in span.children ?? const <InlineSpan>[]) {
        final found = search(child, own);
        if (found != null) return found;
      }
      return null;
    }

    final rich = tester.widget<RichText>(
      find.descendant(
        of: find.byType(CemTrackWordmark),
        matching: find.byType(RichText),
      ),
    );
    return search(rich.text, null)!;
  }

  testWidgets('CEM hijau dan Track warna tinta, di terang maupun gelap', (
    tester,
  ) async {
    for (final dark in [false, true]) {
      await show(tester, const CemTrackWordmark(fontSize: 25), dark: dark);
      await tester.pumpAndSettle();
      final b = dark ? Brightness.dark : Brightness.light;
      expect(colorOf(tester, 'CEM'), CemTrackColors.green(b));
      expect(colorOf(tester, 'Track'), CemTrackColors.ink(b));
    }
  });

  testWidgets('emblem menyisakan ruang di semua sisi pada tiap ukuran', (
    tester,
  ) async {
    for (final size in [40.0, 58.0, 148.0]) {
      await show(tester, CemTrackEmblem(size: size));
      final lens = tester.getRect(find.byKey(const ValueKey('cemtrack-emblem')));
      final image = tester.getRect(
        find.byKey(const ValueKey('cemtrack-emblem-image')),
      );
      expect(lens.size, Size.square(size));
      expect(lens.bottom - image.bottom, closeTo(size * 17 / 148, 1));
      expect(image.left - lens.left, closeTo(size * 17 / 148, 1));
    }
  });

  test('splash HTML dan email memakai warna dan bentuk yang sama', () {
    final html = File('web/index.html').readAsStringSync();
    expect(html, contains('.cemtrack-boot-title span { color: #148a2e; }'));
    expect(html, contains('font-size: 40px;'));
    expect(html, contains('letter-spacing: -1.2px;'));
    expect(40 * CemTrackWordmark.tracking, closeTo(-1.2, .001));
    expect(html, contains(_hex(CemTrackColors.greenNight)));

    final mail = File('../backend/resources/views/partials/brand.blade.php')
        .readAsStringSync();
    expect(mail, contains(_hex(CemTrackColors.greenDay)));
    expect(mail, contains(_hex(CemTrackColors.inkDay)));
    expect(mail, contains('font-weight:800'));
    expect(mail, contains('letter-spacing:-0.03em'));
  });
}
