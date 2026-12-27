import 'dart:async';

import 'package:flutter/scheduler.dart';

/// Drives a scene like a [Ticker], but asks the engine only for the frames the
/// scene will paint.
///
/// A ticker wakes the whole pipeline on every refresh of the display, so a
/// scene of 30 frames per second on a 120 Hz phone pays for 120. Between two
/// paints this one sleeps on a timer and lets the phone rest.
class ScenePacer {
  ScenePacer(TickerProvider vsync, this._onTick) {
    _ticker = vsync.createTicker((elapsed) => _onTick(elapsed));
  }

  /// Told the time since [start]; answers whether it used the frame.
  final bool Function(Duration elapsed) _onTick;
  late final Ticker _ticker;

  /// Time between two paints; zero follows the display.
  Duration interval = Duration.zero;

  Timer? _sleep;
  int? _frame;
  Duration? _origin;
  bool _active = false;
  bool get isActive => _active;

  /// Wakes up this much before the frame is due: more than a refresh at 90 Hz,
  /// less than one at 60 Hz, so the timer never costs the frame it waits for.
  static const _lead = Duration(milliseconds: 12);

  void start() {
    if (_active) return;
    _active = true;
    if (interval == Duration.zero) {
      _ticker.start();
    } else {
      _request();
    }
  }

  void stop() {
    if (!_active) return;
    _active = false;
    _ticker.stop();
    _sleep?.cancel();
    _sleep = null;
    final frame = _frame;
    if (frame != null) SchedulerBinding.instance.cancelFrameCallbackWithId(frame);
    _frame = null;
    _origin = null;
  }

  void dispose() {
    stop();
    _ticker.dispose();
  }

  void _request() {
    _sleep = null;
    _frame = SchedulerBinding.instance.scheduleFrameCallback(_onFrame);
  }

  void _onFrame(Duration timestamp) {
    _frame = null;
    final used = _onTick(timestamp - (_origin ??= timestamp));
    if (!_active || _frame != null || _sleep != null) return;
    if (used && interval > _lead) {
      _sleep = Timer(interval - _lead, _request);
    } else {
      _request();
    }
  }
}
