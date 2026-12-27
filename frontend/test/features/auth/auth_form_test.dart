import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/auth_form.dart';

void main() {
  group('AuthOtpInput', () {
    late String code;

    Future<List<EditableText>> pump(WidgetTester tester) async {
      code = '';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AuthOtpInput(onChanged: (v) => code = v)),
        ),
      );
      return tester
          .widgetList<EditableText>(find.byType(EditableText))
          .toList();
    }

    testWidgets('a digit moves the cursor to the next box', (tester) async {
      final boxes = await pump(tester);
      for (var i = 0; i < 6; i++) {
        await tester.enterText(find.byType(TextField).at(i), '${i + 1}');
      }
      expect(code, '123456');
      expect(boxes.last.focusNode.hasFocus, isTrue);
    });

    testWidgets('a pasted code fills every box', (tester) async {
      await pump(tester);
      await tester.enterText(find.byType(TextField).at(2), '908 172');
      expect(code, '908172');
    });

    testWidgets('a new digit replaces the one in the box', (tester) async {
      await pump(tester);
      await tester.enterText(find.byType(TextField).first, '4');
      await tester.enterText(find.byType(TextField).first, '47');
      expect(code, '7');
      await tester.enterText(find.byType(TextField).first, '77');
      expect(code, '7');
    });

    testWidgets('backspace in an empty box clears the one before', (
      tester,
    ) async {
      final boxes = await pump(tester);
      await tester.enterText(find.byType(TextField).at(0), '1');
      await tester.enterText(find.byType(TextField).at(1), '2');
      expect(boxes[2].focusNode.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pump();
      expect(code, '1');
      expect(boxes[1].focusNode.hasFocus, isTrue);
    });
  });

  test('addresses with several domain parts are accepted', () {
    for (final email in [
      'a@b.co',
      'nama@if.kampus.ac.id',
      'x.y+z@my-host.io',
    ]) {
      expect(authEmailPattern.hasMatch(email), isTrue, reason: email);
    }
    for (final email in ['a', 'a@b', 'a@b.', 'a@.id', 'a b@c.id', 'a@b.id x']) {
      expect(authEmailPattern.hasMatch(email), isFalse, reason: email);
    }
  });
}
