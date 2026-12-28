import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/startup/first_picture.dart';

void main() {
  testWidgets('the first frame waits for the picture, never for ever', (
    tester,
  ) async {
    final binding = tester.binding;
    binding.resetFirstFrameSent();
    final picture = Completer<void>();
    FirstPicture.holdFor(binding, picture.future);
    expect(binding.sendFramesToEngine, isFalse);
    picture.complete();
    await tester.pump();
    expect(binding.sendFramesToEngine, isTrue);

    binding.resetFirstFrameSent();
    FirstPicture.holdFor(binding, Completer<void>().future);
    await tester.pump(FirstPicture.patience ~/ 2);
    expect(binding.sendFramesToEngine, isFalse);
    await tester.pump(FirstPicture.patience);
    expect(binding.sendFramesToEngine, isTrue);
  });

  // main() passes the result of Future.wait, a Future<List<void>>. On a phone
  // that once threw before runApp, and the app stayed on its opening screen.
  testWidgets('a list of pictures is waited for like one', (tester) async {
    final binding = tester.binding;
    binding.resetFirstFrameSent();
    FirstPicture.holdFor(binding, Future.wait([Future<void>.value()]));
    await tester.pump();
    expect(binding.sendFramesToEngine, isTrue);
  });

  testWidgets('emblem and lake are decoded ahead', (tester) async {
    await tester.runAsync(() => FirstPicture.load(withLandscape: true));
    expect(tester.takeException(), isNull);
    expect(PaintingBinding.instance.imageCache.currentSize, greaterThan(0));
  });
}
