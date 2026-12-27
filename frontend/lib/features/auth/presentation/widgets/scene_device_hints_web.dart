import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

String get _agent => web.window.navigator.userAgent;

/// Safari and every iOS browser. They report neither memory nor the real
/// number of cores, so the numbers below must not be read for them.
bool get _webKit =>
    _agent.contains('AppleWebKit') &&
    !RegExp(r'Chrome/|Chromium/|Edg/|OPR/').hasMatch(_agent);

/// Phones and tablets, the ones that present themselves as a Mac included.
bool get mobileDevice {
  if (RegExp(
    r'Android|iPhone|iPad|iPod|Mobile|IEMobile|Opera Mini',
    caseSensitive: false,
  ).hasMatch(_agent)) {
    return true;
  }
  return _agent.contains('Macintosh') &&
      web.window.navigator.maxTouchPoints > 1;
}

/// Gigabytes of memory, or null where the browser does not say.
double? get _memory {
  final value = (web.window.navigator as JSObject).getProperty<JSAny?>(
    'deviceMemory'.toJS,
  );
  return value != null && value.isA<JSNumber>()
      ? (value as JSNumber).toDartDouble
      : null;
}

bool get _savesData {
  final connection = (web.window.navigator as JSObject).getProperty<JSAny?>(
    'connection'.toJS,
  );
  if (connection == null || !connection.isA<JSObject>()) return false;
  final value = (connection as JSObject).getProperty<JSAny?>('saveData'.toJS);
  return value != null &&
      value.isA<JSBoolean>() &&
      (value as JSBoolean).toDart;
}

bool _weakerThan({required int cores, required double memory}) {
  if (_webKit) return false;
  final reported = web.window.navigator.hardwareConcurrency;
  return (reported > 0 && reported <= cores) ||
      (_memory ?? double.infinity) <= memory;
}

/// One finished picture and no animation loop: people who ask for less motion
/// or less data, and devices with next to nothing to spare.
bool get preferStaticScene =>
    web.window.matchMedia('(prefers-reduced-motion: reduce)').matches ||
    _savesData ||
    _weakerThan(cores: 2, memory: 2);

/// Sprites only, no GPU programs over the whole screen.
bool get preferLightweightScene =>
    preferStaticScene || _webKit || _weakerThan(cores: 4, memory: 4);
