import 'dart:ui';

/// Keeps expensive scenery paint work near 24 fps on narrow screens. The
/// animation clock still uses elapsed time, so clouds and water do not slow
/// down when a device cannot render every display refresh.
class SceneFrameBudget {
  static const compactInterval = Duration(microseconds: 41667);

  bool compact = false;
  Duration _last = Duration.zero;
  Duration _next = compactInterval;

  void setViewport(Size size) {
    compact = size.shortestSide < 600;
    _next = _last + compactInterval;
  }

  void reset() {
    _last = Duration.zero;
    _next = compactInterval;
  }

  /// Returns elapsed seconds only when it is time to paint another frame.
  double? take(Duration elapsed) {
    final delta = elapsed - _last;
    if (compact && elapsed < _next) return null;
    _last = elapsed;
    if (compact) {
      final slot = elapsed.inMicroseconds ~/ compactInterval.inMicroseconds;
      _next = Duration(
        microseconds: (slot + 1) * compactInterval.inMicroseconds,
      );
    }
    return (delta.inMicroseconds / Duration.microsecondsPerSecond).clamp(
      0.0,
      .25,
    );
  }
}
