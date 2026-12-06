import 'dart:ui';

import 'scene_device_hints_stub.dart'
    if (dart.library.js_interop) 'scene_device_hints_web.dart'
    as device;

enum SceneQuality {
  rich(30, 1),
  balanced(24, .5),
  lite(12, .22),
  still(0, 0);

  const SceneQuality(this.framesPerSecond, this.particleScale);
  final int framesPerSecond;
  final double particleScale;
}

/// Decorations yield to the form. Mobile viewports and constrained/older
/// devices stay crisp and static ([SceneQuality.still]) with zero animation
/// loops; capable desktops animate smoothly and degrade quickly to [still]
/// whenever frame rendering becomes heavy.
class SceneFrameBudget {
  SceneFrameBudget({bool? conservative, bool? preferStatic})
    : _preferStatic = preferStatic ?? device.preferStaticScene,
      _conservative = conservative ?? device.preferLightweightScene;

  static const compactInterval = Duration(microseconds: 41667);
  final bool _preferStatic;
  final bool _conservative;
  bool compact = false;
  bool _configured = false;
  SceneQuality _quality = SceneQuality.rich;
  SceneQuality get quality => _quality;
  bool get isStill => _quality == SceneQuality.still;
  Duration get interval => isStill
      ? Duration.zero
      : Duration(microseconds: (1000000 / _quality.framesPerSecond).round());

  Duration _last = Duration.zero;
  Duration _next = Duration.zero;
  Duration _lastTick = Duration.zero;
  int _cadenceTime = 0;
  int _slowCadenceTime = 0;
  int _cadenceSamples = 0;
  int _costSamples = 0;
  int _slowCosts = 0;

  void setViewport(Size size) {
    compact = size.shortestSide > 0 && size.shortestSide < 600;
    final initial = (_preferStatic || compact)
        ? SceneQuality.still
        : _conservative
        ? SceneQuality.lite
        : SceneQuality.rich;
    if (!_configured || initial.index > _quality.index) _quality = initial;
    _configured = true;
    _next = _last + interval;
  }

  void reset() {
    _last = Duration.zero;
    _lastTick = Duration.zero;
    _next = interval;
    _clearSamples();
  }

  void _clearSamples() {
    _cadenceTime = 0;
    _slowCadenceTime = 0;
    _cadenceSamples = 0;
    _costSamples = 0;
    _slowCosts = 0;
  }

  void _degrade() {
    if (isStill) return;
    _quality = SceneQuality.values[_quality.index + 1];
    _next = _last + interval;
    _clearSamples();
  }

  /// Native renderers supply GPU/build timings. Some web engines do not, so
  /// take() also monitors actual animation-frame cadence as a fallback.
  void recordFrameCost(Duration cost) {
    if (isStill || _lastTick < const Duration(seconds: 2)) return;
    final limit = switch (_quality) {
      SceneQuality.rich => 32000,
      SceneQuality.balanced => 48000,
      SceneQuality.lite => 75000,
      SceneQuality.still => 0,
    };
    _costSamples++;
    if (cost.inMicroseconds > limit) _slowCosts++;
    if (_costSamples < 20) return;
    if (_slowCosts / _costSamples >= .45) {
      _degrade();
    } else {
      _costSamples = 0;
      _slowCosts = 0;
    }
  }

  /// Small tolerance so slight 60 Hz frame jitter (e.g. 32.5 ms vs 33.3 ms)
  /// never skips an entire extra frame and causes visible micro-pauses.
  static const _jitterToleranceUs = 2000;

  double? take(Duration elapsed, {bool allowDegrade = true}) {
    if (isStill) return null;
    final tickDelta = (elapsed - _lastTick).inMicroseconds;
    _lastTick = elapsed;
    // Ignore initial image decoding, unfocused/idle browser throttling,
    // resumed tabs, and isolated long pauses.
    if (allowDegrade &&
        elapsed > const Duration(seconds: 2) &&
        tickDelta > 0 &&
        tickDelta < 1000000) {
      _cadenceTime += tickDelta;
      _cadenceSamples++;
      final limit = _quality == SceneQuality.lite ? 95000 : 65000;
      if (tickDelta > limit) _slowCadenceTime += tickDelta;
      if (_cadenceTime >= 2000000 && _cadenceSamples >= 12) {
        if (_slowCadenceTime / _cadenceTime >= .45) {
          _degrade();
        } else {
          _cadenceTime = 0;
          _slowCadenceTime = 0;
          _cadenceSamples = 0;
        }
      }
    }
    if (isStill ||
        elapsed.inMicroseconds + _jitterToleranceUs < _next.inMicroseconds) {
      return null;
    }
    final delta = elapsed - _last;
    _last = elapsed;
    final step = interval.inMicroseconds;
    final slot = (elapsed.inMicroseconds + _jitterToleranceUs) ~/ step;
    _next = Duration(microseconds: (slot + 1) * step);
    return (delta.inMicroseconds / 1000000).clamp(0.0, .25);
  }
}
