import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_pacer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_sprites.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_wind.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene_device_hints_stub.dart'
    if (dart.library.js_interop) 'package:smart_emission_tracker/features/auth/presentation/widgets/scene_device_hints_web.dart'
    as device;
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene_frame_budget.dart';

/// A locally rendered maintenance scene. Only its canvas repaints per frame;
/// the status card and its server polling are independent of the animation.
class MaintenanceScene extends StatefulWidget {
  const MaintenanceScene({super.key, required this.isDark});

  final bool isDark;

  @override
  State<MaintenanceScene> createState() => _MaintenanceSceneState();
}

class _MaintenanceSceneState extends State<MaintenanceScene>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final ScenePacer _pacer = ScenePacer(this, _onTick);
  final _frameBudget = SceneFrameBudget();
  final _motion = _MaintenanceClock();
  bool _foreground = true;
  bool _focused = true;
  ImageStream? _stream;
  ImageInfo? _technician;
  ui.Image? _shadow;
  bool _requestedSprites = false;
  late final ImageStreamListener _listener = ImageStreamListener((info, _) {
    if (!mounted) {
      info.dispose();
      return;
    }
    setState(() {
      _technician?.dispose();
      _technician = info;
    });
  });

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _ensureSprites() {
    if (_requestedSprites) return;
    _requestedSprites = true;
    SceneSprites.shared().then(
      (sprites) {
        if (mounted) setState(() => _shadow = sprites.shadow);
      },
      onError: (Object _) {
        // Shadows are decoration; the scene paints without them.
      },
    );
  }

  bool _onTick(Duration elapsed) {
    final previous = _frameBudget.quality;
    final dt = _frameBudget.take(elapsed, allowDegrade: _focused);
    if (_frameBudget.quality != previous) _syncTicker();
    if (dt == null) return false;
    _motion.advance(dt);
    return true;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final size = MediaQuery.sizeOf(context);
    _frameBudget.setViewport(size);
    final staticScene =
        device.preferStaticScene ||
        _frameBudget.isStill ||
        MediaQuery.disableAnimationsOf(context);
    if (!staticScene) _ensureSprites();
    if (_stream == null) {
      final compact = size.shortestSide > 0 && size.shortestSide < 600;
      _stream = ResizeImage.resizeIfNeeded(
        compact ? 960 : null,
        null,
        const AssetImage('assets/images/maintenance_technician.png'),
      ).resolve(createLocalImageConfiguration(context));
      _stream!.addListener(_listener);
    }
    _syncTicker();
  }

  /// A menu or dialog leaves the scene in view, so it keeps moving behind it;
  /// a page that covers it turns [TickerMode] off.
  void _syncTicker() {
    final enabled =
        _foreground &&
        !_frameBudget.isStill &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    final interval = _frameBudget.pace;
    if (_pacer.isActive && (!enabled || _pacer.interval != interval)) {
      _pacer.stop();
    }
    if (enabled && !_pacer.isActive) {
      _frameBudget.reset();
      _pacer
        ..interval = interval
        ..start();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _focused = state == AppLifecycleState.resumed;
    _foreground =
        state == AppLifecycleState.resumed ||
        state == AppLifecycleState.inactive;
    _syncTicker();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stream?.removeListener(_listener);
    _technician?.dispose();
    _pacer.dispose();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          key: const ValueKey('maintenance-scene'),
          painter: _MaintenancePainter(
            motion: _motion,
            technician: _technician?.image,
            shadow: _shadow,
            isDark: widget.isDark,
          ),
          size: Size.infinite,
        ),
      ),
    ),
  );
}

class _MaintenanceClock extends ChangeNotifier {
  /// Loops every 24 seconds; the gears and the technician's poses divide it
  /// evenly, so the wrap is invisible.
  double time = 0;

  /// Unwrapped seconds, so the gust envelope has no seam at the 24 s wrap.
  double _elapsed = 0;
  double get elapsed => _elapsed;

  /// Canvas distance the wind has carried the airflow, wrapped to one span.
  double travel = 0;

  static const _windScale = 3.0;

  /// Distance the shared wind carries the air during [dt] seconds starting at
  /// [elapsed], scaled up from the full-screen scene to this 480 x 620 canvas.
  static double travelStep(double elapsed, double dt) =>
      SceneWind.direction *
      SceneWind.velocity(speed: 2, peak: 4, gust: SceneWind.gustAt(elapsed)) *
      _windScale *
      dt;

  void advance(double dt) {
    time = (time + dt) % 24;
    travel = (travel + travelStep(_elapsed, dt)) % _MaintenancePainter.span;
    _elapsed += dt;
    notifyListeners();
  }
}

/// A painter over a still clock, for tests.
@visibleForTesting
CustomPainter debugMaintenancePainter({
  double time = 0,
  double? elapsed,
  double travel = 0,
  ui.Image? shadow,
  bool isDark = false,
}) => _MaintenancePainter(
  motion: _MaintenanceClock()
    ..time = time
    .._elapsed = elapsed ?? time
    ..travel = travel,
  technician: null,
  shadow: shadow,
  isDark: isDark,
);

/// Horizontal head position of airflow streak [lane] after the wind has
/// carried the air [travel] canvas pixels.
@visibleForTesting
double debugMaintenanceAirflowX(double travel, int lane) =>
    _MaintenancePainter.airflowX(travel, lane);

/// Canvas pixels the shared wind carries the air in [dt] seconds.
@visibleForTesting
double debugMaintenanceTravel({required double elapsed, required double dt}) =>
    _MaintenanceClock.travelStep(elapsed, dt);

class _MaintenancePainter extends CustomPainter {
  _MaintenancePainter({
    required this.motion,
    required this.technician,
    required this.shadow,
    required this.isDark,
  }) : super(repaint: motion);

  final _MaintenanceClock motion;
  final ui.Image? technician;

  /// Baked soft ellipse from [SceneSprites]; shadows are skipped until loaded.
  final ui.Image? shadow;
  final bool isDark;

  static const _tau = math.pi * 2;

  /// Airflow wraps over the canvas plus a streak's length on either side.
  static const span = 480.0 + _streakLength;
  static const _streakLength = 170.0;
  static const _laneY = [92.0, 188.0, 318.0];

  static double airflowX(double travel, int lane) =>
      (travel + lane * span / 3) % span;
  static final _largeGear = _gearPath(122, 12);
  static final _smallGear = _gearPath(55, 8);
  static final _leaf = Path()
    ..moveTo(-27, 30)
    ..cubicTo(-52, -11, -15, -51, 42, -47)
    ..cubicTo(44, -9, 18, 32, -17, 31)
    ..quadraticBezierTo(-7, 6, 21, -22)
    ..quadraticBezierTo(-13, -3, -27, 30)
    ..close();

  // Rounded teeth and a genuine cutout in the hub, instead of an icon scaled up.
  static Path _gearPath(double radius, int teeth) {
    final points = <Offset>[];
    for (var tooth = 0; tooth < teeth; tooth++) {
      for (final (fraction, depth) in const [
        (0.0, .83),
        (.16, .83),
        (.25, 1.0),
        (.65, 1.0),
        (.74, .83),
      ]) {
        final angle = (tooth + fraction) / teeth * _tau;
        points.add(Offset(math.cos(angle), math.sin(angle)) * radius * depth);
      }
    }
    final path = Path()..fillType = PathFillType.evenOdd;
    for (var i = 0; i < points.length; i++) {
      final previous = points[(i + points.length - 1) % points.length];
      final point = points[i];
      final next = points[(i + 1) % points.length];
      final start = Offset.lerp(point, previous, .16)!;
      final end = Offset.lerp(point, next, .16)!;
      if (i == 0) {
        path.moveTo(start.dx, start.dy);
      } else {
        path.lineTo(start.dx, start.dy);
      }
      path.quadraticBezierTo(point.dx, point.dy, end.dx, end.dy);
    }
    path.close();
    path.addOval(Rect.fromCircle(center: Offset.zero, radius: radius * .49));
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final scale = math.min(size.width / 480, size.height / 620);
    final t = motion.time;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(
      (size.width - 480 * scale) / 2,
      (size.height - 620 * scale) / 2,
    );
    canvas.scale(scale);

    _shadow(canvas, const Rect.fromLTWH(70, 550, 345, 32), .15);
    _airflow(canvas, motion.elapsed, motion.travel);

    // The two gears turn in opposite directions at their tooth-count ratio.
    _gear(
      canvas,
      center: const Offset(318, 132),
      path: _smallGear,
      radius: 55,
      angle: -motion.time / 24 * _tau * 1.5 + .13,
      depth: 9,
    );
    _gear(
      canvas,
      center: const Offset(177, 235),
      path: _largeGear,
      radius: 122,
      angle: motion.time / 24 * _tau,
      depth: 16,
    );
    _ecoHub(canvas);
    _toolbox(canvas);
    _drawTechnician(canvas, t);
    canvas.restore();
  }

  // The baked sprite is a black ellipse at (18, 14, 92, 36) inside 128 x 64,
  // already softened once at load time.
  static const _shadowCore = Rect.fromLTWH(18, 14, 92, 36);

  /// Draws the baked soft ellipse so its core fills [rect].
  void _softEllipse(Canvas canvas, Rect rect, Color color) {
    final image = shadow;
    if (image == null) return;
    final sx = rect.width / _shadowCore.width;
    final sy = rect.height / _shadowCore.height;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(
        rect.left - _shadowCore.left * sx,
        rect.top - _shadowCore.top * sy,
        image.width * sx,
        image.height * sy,
      ),
      Paint()
        ..filterQuality = FilterQuality.low
        ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn),
    );
  }

  void _shadow(Canvas canvas, Rect rect, double opacity) {
    _softEllipse(
      canvas,
      rect,
      const Color(
        0xFF102C4C,
      ).withValues(alpha: isDark ? opacity * 1.8 : opacity),
    );
  }

  void _gear(
    Canvas canvas, {
    required Offset center,
    required Path path,
    required double radius,
    required double angle,
    required int depth,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final transform = Matrix4.rotationZ(angle).storage;
    final face = path.transform(transform);
    // A round gear casts the same footprint whatever its angle.
    _softEllipse(
      canvas,
      Rect.fromCircle(center: const Offset(8, 22), radius: radius * .95),
      const Color(0xFF284F79).withValues(alpha: .16),
    );
    for (var z = depth; z > 0; z -= 2) {
      canvas.drawPath(
        face.shift(Offset(z * .55, z.toDouble())),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(-radius, -radius),
            Offset(radius, radius),
            isDark
                ? const [Color(0xFF54779F), Color(0xFF192E4A)]
                : const [Color(0xFF92B9E7), Color(0xFF426EA4)],
          ),
      );
    }
    final rect = Rect.fromCircle(center: Offset.zero, radius: radius);
    canvas.drawPath(
      face,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFFC2DAEF), Color(0xFF7398BF), Color(0xFF405F85)]
              : const [Color(0xFFF7FCFF), Color(0xFFC6DFF8), Color(0xFF93BAE7)],
          stops: const [0, .5, 1],
        ).createShader(rect),
    );
    canvas.drawPath(
      face,
      Paint()
        ..color = (isDark ? const Color(0xFFB7D7F7) : Colors.white).withValues(
          alpha: .7,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // Fine concentric machining around the inset face.
    canvas.drawCircle(
      Offset.zero,
      radius * .73,
      Paint()
        ..color = const Color(0xFF5D88B9).withValues(alpha: .23)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    if (radius < 80) {
      canvas.drawCircle(
        const Offset(3, 5),
        radius * .40,
        Paint()..color = const Color(0xFF497999),
      );
      canvas.drawCircle(
        Offset.zero,
        radius * .37,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(-radius, -radius),
            Offset(radius, radius),
            const [Color(0xFF8EDD9C), Color(0xFF15845B)],
          ),
      );
    }
    canvas.restore();
  }

  void _ecoHub(Canvas canvas) {
    canvas.save();
    canvas.translate(177, 235);
    final rect = Rect.fromCircle(center: Offset.zero, radius: 60);
    canvas.drawCircle(
      const Offset(3, 5),
      60,
      Paint()..color = const Color(0xFF48789A),
    );
    canvas.drawCircle(
      Offset.zero,
      59,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF6FFFC), Color(0xFFC7E7DE)],
        ).createShader(rect),
    );
    canvas.drawPath(
      _leaf.shift(const Offset(1, 2)),
      Paint()..color = const Color(0xFF13744F).withValues(alpha: .24),
    );
    canvas.drawPath(
      _leaf,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(-30, -45),
          const Offset(28, 30),
          const [Color(0xFF7ADC6A), Color(0xFF21AC62), Color(0xFF08764E)],
          const [0, .5, 1],
        ),
    );
    // The service bolt is where the technician's wrench meets the assembly.
    canvas.drawCircle(
      const Offset(59, 5),
      9,
      Paint()..color = const Color(0xFF5487A7),
    );
    canvas.drawCircle(
      const Offset(58, 3),
      7,
      Paint()..color = const Color(0xFFDDEDF5),
    );
    canvas.drawLine(
      const Offset(54, 3),
      const Offset(62, 3),
      Paint()
        ..color = const Color(0xFF6C90AA)
        ..strokeWidth = 2,
    );
    canvas.restore();
  }

  void _drawTechnician(Canvas canvas, double t) {
    final image = technician;
    if (image == null) return;
    // The atlas holds eight poses; each is cropped on the GPU without decoding
    // another bitmap or rebuilding the surrounding Flutter widgets.
    // Favor the planted-foot poses. The generated crouching pose is omitted
    // so the worker's feet stay in contact with the ground throughout the loop.
    const poses = [0, 1, 2, 3, 3, 2, 1, 0, 5, 6, 7, 0];
    final index = (t * 7).floor() % poses.length;
    final width = image.width / 4;
    final height = image.height / 2;
    Rect source(int frame) => Rect.fromLTWH(
      (frame % 4) * width,
      (frame ~/ 4) * height,
      width,
      height,
    );
    const target = Rect.fromLTWH(155, 196, 285, 380);
    _shadow(canvas, const Rect.fromLTWH(280, 552, 116, 14), .3);
    canvas.drawImageRect(
      image,
      source(poses[index]),
      target,
      Paint()
        ..filterQuality = FilterQuality.medium
        // Tint the illumination while preserving the character's opacity.
        ..colorFilter = isDark
            ? const ColorFilter.mode(Color(0xFFB5C2D5), BlendMode.modulate)
            : null,
    );
  }

  void _toolbox(Canvas canvas) {
    _shadow(canvas, const Rect.fromLTWH(119, 542, 104, 17), .25);
    final side = Path()
      ..moveTo(203, 497)
      ..lineTo(221, 488)
      ..lineTo(221, 540)
      ..lineTo(203, 551)
      ..close();
    canvas.drawPath(side, Paint()..color = const Color(0xFF103C55));
    final box = RRect.fromRectAndRadius(
      const Rect.fromLTWH(119, 497, 85, 54),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      box,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(120, 497),
          const Offset(200, 550),
          const [Color(0xFF21806E), Color(0xFF124A5E)],
        ),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(117, 491, 88, 15),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF38AA72),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(147, 477, 31, 18),
        const Radius.circular(5),
      ),
      Paint()
        ..color = const Color(0xFF163C55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    for (final x in const [132.0, 184.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 500, 7, 15),
          const Radius.circular(2),
        ),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(x, 500),
            Offset(x + 7, 515),
            const [Color(0xFFEDF9FF), Color(0xFF749AB7)],
          ),
      );
    }
    canvas.save();
    canvas.translate(164, 529);
    canvas.scale(.2);
    canvas.drawPath(_leaf, Paint()..color = const Color(0xFFC6EFC2));
    canvas.restore();
  }

  void _airflow(Canvas canvas, double elapsed, double travel) {
    // Streaks ride the shared wind from left to right, leaning downwind, and
    // fade in and out over one crossing so the wrap never shows. Their lift
    // follows the same gust envelope as the background's foliage, on
    // unwrapped time so it does not pop when the 24 s pose loop wraps.
    final gust = SceneWind.gustAt(elapsed);
    for (var lane = 0; lane < _laneY.length; lane++) {
      final head = airflowX(travel, lane);
      final progress = head / span;
      final opacity = math.sin(progress * math.pi) * (.25 + gust * .35);
      if (opacity <= .01) continue;
      final path = Path();
      const steps = 10;
      for (var step = 0; step <= steps; step++) {
        final x = head - _streakLength + _streakLength * step / steps;
        final y =
            _laneY[lane] +
            14 * math.sin(x / 70 + lane * 1.7) +
            SceneWind.slope * x * .5;
        if (step == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = (isDark ? const Color(0xFFABCFE8) : Colors.white)
              .withValues(alpha: opacity)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = lane == 0 ? 2.2 : 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(_MaintenancePainter oldDelegate) =>
      oldDelegate.isDark != isDark ||
      oldDelegate.technician != technician ||
      oldDelegate.shadow != shadow;
}
