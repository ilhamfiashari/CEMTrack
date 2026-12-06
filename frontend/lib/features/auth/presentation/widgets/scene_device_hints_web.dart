import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

/// Mobile browsers, low-core CPUs, low-RAM devices, and users requesting
/// reduced motion use a crisp static scene with zero animation loops.
bool get preferStaticScene {
  final navigator = web.window.navigator;
  final agent = navigator.userAgent;
  final mobileBrowser = RegExp(
    r'Android|iPhone|iPad|iPod|Mobile|IEMobile|Opera Mini',
    caseSensitive: false,
  ).hasMatch(agent);
  final lowCoreCount =
      navigator.hardwareConcurrency > 0 && navigator.hardwareConcurrency <= 4;
  final memoryValue = (navigator as JSObject).getProperty<JSAny?>(
    'deviceMemory'.toJS,
  );
  final lowMemory =
      memoryValue != null &&
      memoryValue.isA<JSNumber>() &&
      (memoryValue as JSNumber).toDartDouble <= 4;
  final reducedMotion =
      web.window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  return mobileBrowser || lowCoreCount || lowMemory || reducedMotion;
}

bool get preferLightweightScene {
  if (preferStaticScene) return true;
  final navigator = web.window.navigator;
  final agent = navigator.userAgent;
  final webKit =
      agent.contains('AppleWebKit') &&
      !RegExp(r'Chrome/|Chromium/|Edg/|OPR/').hasMatch(agent);
  return webKit;
}
