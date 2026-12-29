import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/auth_form.dart';

void main() {
  group('AuthOtpInput', () {
    late String code;

    Future<void> pump(WidgetTester tester) async {
      code = '';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AuthOtpInput(autofocus: true, onChanged: (v) => code = v),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('one field takes the code and shows a digit per box', (
      tester,
    ) async {
      await pump(tester);
      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.focusNode.hasFocus, isTrue);
      expect(field.keyboardType, TextInputType.number);
      await tester.enterText(find.byType(TextField), '123456');
      await tester.pump();
      expect(code, '123456');
      for (var i = 1; i <= 6; i++) {
        expect(find.text('$i'), findsOneWidget);
      }
    });

    testWidgets('a pasted code loses everything but its digits', (
      tester,
    ) async {
      await pump(tester);
      await tester.enterText(find.byType(TextField), 'Kode: 908 172');
      expect(code, '908172');
    });

    testWidgets('a digit after a full code starts a new one', (tester) async {
      await pump(tester);
      await tester.enterText(find.byType(TextField), '123456');
      await tester.enterText(find.byType(TextField), '1234567');
      expect(code, '7');
    });

    testWidgets('deleting takes the last digit away', (tester) async {
      await pump(tester);
      await tester.enterText(find.byType(TextField), '12');
      await tester.enterText(find.byType(TextField), '1');
      expect(code, '1');
    });

    testWidgets('deleting still works after a tap on the first box', (
      tester,
    ) async {
      await pump(tester);
      await tester.enterText(find.byType(TextField), '123456');
      await tester.pump(const Duration(seconds: 1));
      final box = tester.getRect(find.byType(AuthOtpInput));
      await tester.tapAt(box.topLeft + const Offset(2, 8));
      await tester.pump(const Duration(seconds: 1));
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pump();
      expect(code, '12345');
    });

    testWidgets('the keyboard stays while a code is checked, and a rejected '
        'code can be typed again', (tester) async {
      var rejections = 0;
      var busy = false;
      var code = '';
      late StateSetter update;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                update = setState;
                return AuthOtpInput(
                  autofocus: true,
                  busy: busy,
                  rejections: rejections,
                  onChanged: (v) => code = v,
                );
              },
            ),
          ),
        ),
      );
      await tester.pump();
      tester.testTextInput.enterText('111111');
      await tester.pump();
      tester.testTextInput.log.clear();

      update(() => busy = true);
      await tester.pump();
      // Typing goes nowhere while the server looks at the code.
      tester.testTextInput.enterText('11111');
      await tester.pump();
      expect(code, '111111');
      expect(find.text('1'), findsNWidgets(6));

      update(() {
        busy = false;
        rejections++;
      });
      await tester.pumpAndSettle();
      expect(find.text('1'), findsNothing);
      // Phone browsers do not open a keyboard again once it was closed.
      expect(
        tester.testTextInput.log.map((call) => call.method),
        isNot(anyOf(contains('TextInput.hide'), contains('TextInput.clearClient'))),
      );

      // Without a new tap.
      tester.testTextInput.enterText('222222');
      await tester.pump();
      expect(code, '222222');
      expect(find.text('2'), findsNWidgets(6));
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
