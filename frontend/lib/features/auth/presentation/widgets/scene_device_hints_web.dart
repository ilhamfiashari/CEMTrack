import 'package:web/web.dart' as web;

bool get preferLightweightScene {
  final navigator = web.window.navigator;
  final agent = navigator.userAgent;
  final webKit =
      agent.contains('AppleWebKit') &&
      !RegExp(r'Chrome/|Chromium/|Edg/|OPR/').hasMatch(agent);
  final lowCoreCount =
      navigator.hardwareConcurrency > 0 && navigator.hardwareConcurrency <= 2;
  // iOS browsers also use the conservative path. Actual frame cadence can
  // lower detail further, including when these hints are unavailable.
  return webKit || lowCoreCount;
}
