import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';

import 'living_landscape.dart';
import 'scene_frame_budget.dart';

/// Shared, non-interactive atmosphere. All motion repaints an isolated canvas;
/// forms never rebuild at animation speed. A still composition remains when
/// reduced motion is requested, when hidden, or when the app is backgrounded.
class SkyAmbience extends StatefulWidget {
  const SkyAmbience({
    super.key,
    required this.isDark,
    this.conditions,
    this.landscapeImage,
    this.cloudImage,
    this.duckImage,
    this.landscapeAlignment = Alignment.centerRight,
    this.photographic = false,
    this.scene = AuthLandscapeScene.roadside,
  });

  final bool isDark;
  final AtmosphereConditions? conditions;
  final ui.Image? landscapeImage;
  final ui.Image? cloudImage;
  final ui.Image? duckImage;
  final Alignment landscapeAlignment;
  final bool photographic;
  final AuthLandscapeScene scene;

  @override
  State<SkyAmbience> createState() => _SkyAmbienceState();
}

class _SkyAmbienceState extends State<SkyAmbience>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker = createTicker(_onTick);
  final _SkyClock _clock = _SkyClock();
  final _frameBudget = SceneFrameBudget();
  bool _foreground = true;
  bool _watchingTimings = false;
  bool _preparingSkyMask = false;
  ui.Image? _skyMask;

  AtmosphereConditions get _conditions =>
      widget.conditions ?? AtmosphereConditions(now: DateTime.now());

  void _onTick(Duration elapsed) {
    final previous = _frameBudget.quality;
    final dt = _frameBudget.take(elapsed);
    _qualityChanged(previous);
    if (dt == null) return;
    _clock.advance(dt, _conditions);
  }

  void _onTimings(List<ui.FrameTiming> timings) {
    final previous = _frameBudget.quality;
    for (final timing in timings) {
      _frameBudget.recordFrameCost(
        timing.buildDuration > timing.rasterDuration
            ? timing.buildDuration
            : timing.rasterDuration,
      );
    }
    _qualityChanged(previous);
  }

  void _qualityChanged(SceneQuality previous) {
    if (!mounted || previous == _frameBudget.quality) return;
    setState(() {});
    _prepareSkyMask();
    _syncTicker();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _frameBudget.setViewport(MediaQuery.sizeOf(context));
    _prepareSkyMask();
    _syncTicker();
  }

  Future<void> _prepareSkyMask() async {
    if (!widget.photographic ||
        _frameBudget.quality == SceneQuality.rich ||
        _preparingSkyMask ||
        _skyMask != null) {
      return;
    }
    _preparingSkyMask = true;
    try {
      final mask = await AuthLandscapeGeometry.prepareSkyMask();
      if (!mounted) {
        mask.dispose();
        return;
      }
      setState(() => _skyMask = mask);
    } catch (_) {
      // Retain the full feathered mask on engines without image snapshots.
    } finally {
      _preparingSkyMask = false;
    }
  }

  void _syncTicker() {
    final enabled =
        _foreground &&
        !_frameBudget.isStill &&
        !MediaQuery.disableAnimationsOf(context) &&
        (ModalRoute.isCurrentOf(context) ?? true) &&
        TickerMode.valuesOf(context).enabled;
    if (enabled != _watchingTimings) {
      _watchingTimings = enabled;
      if (enabled) {
        SchedulerBinding.instance.addTimingsCallback(_onTimings);
      } else {
        SchedulerBinding.instance.removeTimingsCallback(_onTimings);
      }
    }
    if (enabled && !_ticker.isActive) {
      _frameBudget.reset();
      _ticker.start();
    } else if (!enabled && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _syncTicker();
  }

  @override
  void dispose() {
    if (_watchingTimings) {
      SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    }
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _clock.dispose();
    _skyMask?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: RepaintBoundary(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Keep the full photograph out of the animated display list on
            // constrained devices. Only the transparent overlay repaints.
            if (widget.landscapeImage != null &&
                (_frameBudget.quality != SceneQuality.rich ||
                    MediaQuery.disableAnimationsOf(context)))
              RepaintBoundary(
                child: RawImage(
                  image: widget.landscapeImage,
                  fit: BoxFit.cover,
                  alignment: widget.landscapeAlignment,
                  filterQuality: FilterQuality.medium,
                ),
              ),
            RepaintBoundary(
              child: CustomPaint(
                key: ValueKey('sky-${_frameBudget.quality.name}'),
                painter: _SkyPainter(
                  clock: _clock,
                  conditions: _conditions,
                  animate: !MediaQuery.disableAnimationsOf(context),
                  quality: _frameBudget.quality,
                  skyMask: _skyMask,
                  landscapeImage: widget.landscapeImage,
                  cloudImage: widget.cloudImage,
                  duckImage: widget.duckImage,
                  landscapeAlignment: widget.landscapeAlignment,
                  photographic: widget.photographic,
                  scene: widget.scene,
                ),
                size: Size.infinite,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SkyClock extends ChangeNotifier {
  double t = 12;
  double wind = 0;
  double gust = .5;

  void advance(double dt, AtmosphereConditions conditions) {
    t += dt;
    final weather = conditions.current;
    gust = AuthSceneMotion.gustAt(t);
    final speed = weather?.windSpeed ?? 2;
    final peak = math.max(speed, weather?.windGusts ?? 4);
    wind +=
        AuthSceneMotion.horizontalWindVelocity(
          speed: speed,
          peak: peak,
          direction: weather?.windDirection ?? 270,
          gust: gust,
        ) *
        dt;
    notifyListeners();
  }
}

class _SkyPainter extends CustomPainter {
  _SkyPainter({
    required this.clock,
    required this.conditions,
    required this.animate,
    required this.quality,
    this.skyMask,
    this.landscapeImage,
    this.cloudImage,
    this.duckImage,
    this.landscapeAlignment = Alignment.centerRight,
    this.photographic = false,
    this.scene = AuthLandscapeScene.roadside,
  }) : super(repaint: clock);

  final _SkyClock clock;
  final AtmosphereConditions conditions;
  final bool animate;
  final SceneQuality quality;
  final ui.Image? skyMask;
  bool get _rich => quality == SceneQuality.rich;
  bool get _lite => quality.index >= SceneQuality.lite.index;
  int _count(int full) => math.max(1, (full * quality.particleScale).round());
  final ui.Image? landscapeImage;
  final ui.Image? cloudImage;
  final ui.Image? duckImage;
  final Alignment landscapeAlignment;
  final bool photographic;
  final AuthLandscapeScene scene;
  final LivingLandscapeMesh _mesh = LivingLandscapeMesh();
  final LivingLandscapeMesh _compactMesh = LivingLandscapeMesh(
    columns: 30,
    rows: 24,
  );
  final LivingCloudMesh _cloudMesh = LivingCloudMesh();
  final LivingCloudMesh _compactCloudMesh = LivingCloudMesh(
    columns: 12,
    rows: 6,
  );
  static const _tau = math.pi * 2;
  // Stable, deterministic noise: clouds, leaves, and precipitation do not
  // regenerate or teleport when the minute / weather / theme changes.
  static final _seeds = List.generate(640, (i) {
    final r = math.Random(7189 + i * 31);
    return List<double>.generate(8, (_) => r.nextDouble(), growable: false);
  }, growable: false);
  static final _leaf = Path()
    ..moveTo(0, -1)
    ..cubicTo(.62, -.68, .72, .20, 0, 1)
    ..cubicTo(-.52, .35, -.57, -.48, 0, -1)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    if (landscapeImage != null && _rich && animate) {
      (size.shortestSide < 600 ? _compactMesh : _mesh).paint(
        canvas,
        size,
        landscapeImage!,
        landscapeAlignment,
        clock.t,
        conditions.current?.windSpeed ?? 2,
        animate,
        scene: scene,
      );
    }
    if (photographic) {
      final rect = AuthLandscapeGeometry.imageRect(size, landscapeAlignment);
      final bounds = Rect.fromLTWH(
        rect.left,
        rect.top,
        rect.width * .74,
        rect.height * .57,
      ).intersect(Offset.zero & size);
      // A feathered depth mask lets vapour disappear behind the canopy without
      // cutting a straight polygon edge through a moving cloud bank.
      final sky = AuthLandscapeGeometry.skyMaskFor(rect);
      canvas.saveLayer(bounds, Paint());
      // Both celestial objects and birds belong behind the photographed canopy.
      _celestial(canvas, size);
      if (quality != SceneQuality.still) _clouds(canvas, size);
      if (!conditions.storm &&
          conditions.kind != SkyWeather.snow &&
          !conditions.night) {
        canvas.save();
        canvas.translate(rect.left, rect.top);
        canvas.scale(rect.width / 1555, rect.height / 1011);
        _birds(canvas);
        canvas.restore();
      }
      if (!_rich && skyMask != null) {
        // One bounded composite with a cached feather mask replaces the two
        // full-resolution layers and live mask blur on the lightweight path.
        canvas.drawImageRect(
          skyMask!,
          Rect.fromLTWH(
            0,
            0,
            skyMask!.width.toDouble(),
            skyMask!.height.toDouble(),
          ),
          Rect.fromLTWH(
            rect.left,
            rect.top,
            rect.width * .74,
            rect.height * .57,
          ),
          Paint()
            ..blendMode = BlendMode.dstIn
            ..filterQuality = FilterQuality.low,
        );
      } else {
        canvas.saveLayer(bounds, Paint()..blendMode = BlendMode.dstIn);
        canvas.drawPath(
          sky,
          Paint()
            ..color = Colors.white
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
        );
        canvas.restore();
      }
      canvas.restore();
    } else {
      _celestial(canvas, size);
      _clouds(canvas, size);
    }
    if (photographic && quality != SceneQuality.still) {
      _landscapeLife(canvas, size);
    }
    if (conditions.kind == SkyWeather.fog) _fog(canvas, size);
    if (quality != SceneQuality.still) {
      _wind(canvas, size);
      _leaves(canvas, size);
    }
    if (conditions.wet) _rain(canvas, size);
    if (conditions.kind == SkyWeather.snow) _snow(canvas, size);
    if (conditions.kind == SkyWeather.hail) _hail(canvas, size);
    if (conditions.storm && animate) _lightning(canvas, size);
    canvas.restore();
  }

  void _celestial(Canvas canvas, Size size) {
    final obscured = conditions.cloudCover;
    final p = conditions.sunProgress;
    final night = conditions.night;
    if (night) {
      for (var i = 0; i < _count(70); i++) {
        final s = _seeds[i];
        final twinkle =
            .25 +
            .75 *
                (.5 + .5 * math.sin(clock.t * (1.2 + s[3] * 2) + s[2] * _tau));
        canvas.drawCircle(
          photographic
              ? _worldPoint(size, Offset(s[0] * .53, s[1] * .47))
              : Offset(s[0] * size.width, s[1] * size.height * .48),
          .45 + s[3] * .9,
          Paint()
            ..color = const Color(
              0xFFDBE7FF,
            ).withValues(alpha: (1 - obscured) * twinkle * .7),
        );
      }
    }
    final center = photographic
        ? _worldPoint(
            size,
            night
                ? const Offset(.36, .13)
                : Offset(
                    .39 + p * .06,
                    .14 + math.pow((p - .5).abs() * 2, 3) * .20,
                  ),
          )
        : night
        ? Offset(size.width * .72, size.height * .14)
        : Offset(
            size.width * (.18 + p * .32),
            size.height * (.23 - math.sin(p * math.pi) * .13),
          );
    final radius = photographic
        ? (size.width * (night ? .014 : .0045)).clamp(
            night ? 11.0 : 4.0,
            night ? 22.0 : 8.0,
          )
        : (size.width * (night ? .019 : .021)).clamp(11.0, 30.0);
    final warm =
        conditions.phase == SkyPhase.sunrise ||
        conditions.phase == SkyPhase.sunset ||
        conditions.phase == SkyPhase.afternoon;
    final light = night
        ? const Color(0xFFDAE5F7)
        : warm
        ? const Color(0xFFFFD29A)
        : const Color(0xFFFFF7D5);
    final visible = (1 - obscured * .9) * (conditions.storm ? .28 : 1);
    final glowRadius =
        radius * (night ? 3.8 : 7) * (1 + math.sin(clock.t * .32) * .025);
    canvas.drawCircle(
      center,
      glowRadius,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          glowRadius,
          [
            light.withValues(alpha: visible * (night ? .20 : .28)),
            light.withValues(alpha: visible * (night ? .08 : .06)),
            light.withValues(alpha: 0),
          ],
          const [0, .32, 1],
        ),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          center - Offset(radius * .3, radius * .3),
          radius * 1.5,
          [
            light.withValues(alpha: visible),
            (night ? const Color(0xFF9BAECF) : const Color(0xFFFFCB7A))
                .withValues(alpha: visible),
          ],
        ),
    );
    if (!night && !photographic) {
      for (var ray = 0; ray < 12; ray++) {
        final angle = ray * _tau / 12 + clock.t * .018;
        final vector = Offset(math.cos(angle), math.sin(angle));
        final start = center + vector * radius * 1.2;
        final end = center + vector * radius * (3.2 + math.sin(ray * 3.1) * .6);
        canvas.drawLine(
          start,
          end,
          Paint()
            ..strokeWidth = 1.7
            ..shader = ui.Gradient.linear(start, end, [
              light.withValues(alpha: visible * .10),
              light.withValues(alpha: 0),
            ]),
        );
      }
    }
    if (night) _moonSurface(canvas, center, radius, visible);
  }

  void _moonSurface(
    Canvas canvas,
    Offset center,
    double radius,
    double visible,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(radius);
    canvas.clipPath(Path()..addOval(const Rect.fromLTWH(-1, -1, 2, 2)));
    // Broad, irregular maria establish a recognisable lunar face. Craters are
    // secondary surface relief, with their highlights facing the same light.
    const seas = [
      (Offset(-.32, -.36), .34, .24, -.3),
      (Offset(.19, -.49), .27, .31, .5),
      (Offset(.40, -.10), .28, .36, -.2),
      (Offset(-.42, .08), .23, .33, .3),
      (Offset(.04, .16), .20, .17, -.4),
    ];
    for (var i = 0; i < seas.length; i++) {
      final (point, width, height, rotation) = seas[i];
      final coast = Path();
      for (var j = 0; j <= 24; j++) {
        final angle = j / 24 * _tau;
        final edge =
            1 + math.sin(angle * 5 + i) * .12 + math.cos(angle * 7 - i) * .07;
        final x = math.cos(angle) * width * edge;
        final y = math.sin(angle) * height * edge;
        final px = point.dx + x * math.cos(rotation) - y * math.sin(rotation);
        final py = point.dy + x * math.sin(rotation) + y * math.cos(rotation);
        if (j == 0) {
          coast.moveTo(px, py);
        } else {
          coast.lineTo(px, py);
        }
      }
      coast.close();
      canvas.drawPath(
        coast,
        Paint()
          ..color = const Color(0xFF64758C).withValues(alpha: visible * .32)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .035),
      );
    }
    for (var i = 0; i < 90; i++) {
      final seed = _seeds[80 + i];
      final angle = seed[0] * _tau;
      final distance = math.sqrt(seed[1]) * .96;
      final point = Offset(math.cos(angle), math.sin(angle)) * distance;
      final r = .009 + seed[2] * seed[2] * .09;
      final oval = Rect.fromCenter(
        center: point,
        width: r * 2,
        height: r * (1.35 + seed[3] * .5),
      );
      canvas.drawOval(
        oval,
        Paint()
          ..shader = ui.Gradient.radial(point - Offset(r * .25, r * .25), r, [
            const Color(0xFF5D6F88).withValues(alpha: visible * .32),
            const Color(0xFFA5B2C3).withValues(alpha: visible * .09),
          ]),
      );
      canvas.drawArc(
        oval,
        .25,
        2.1,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .009
          ..color = const Color(0xFFF7F6EB).withValues(alpha: visible * .32),
      );
    }
    // A bright rayed impact near the southern highlands, kept fine enough to
    // read as terrain at phone sizes rather than a ring pattern.
    const impact = Offset(.17, .57);
    for (var ray = 0; ray < 11; ray++) {
      final angle = ray * _tau / 11 + .2;
      final end =
          impact +
          Offset(math.cos(angle), math.sin(angle)) *
              (.16 + _seeds[ray][0] * .31);
      canvas.drawLine(
        impact,
        end,
        Paint()
          ..strokeWidth = .007
          ..shader = ui.Gradient.linear(impact, end, [
            const Color(0xFFFFF9E7).withValues(alpha: visible * .28),
            Colors.transparent,
          ]),
      );
    }
    canvas.drawCircle(
      impact,
      .042,
      Paint()..color = const Color(0xFFF4F0DC).withValues(alpha: visible * .6),
    );
    // Limb darkening rounds the disk; a narrow illuminated edge sits inside
    // the silhouette, with a diffuse halo outside it drawn by _celestial.
    canvas.drawCircle(
      Offset.zero,
      1,
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(-.28, -.24),
          1.38,
          [
            Colors.transparent,
            const Color(0xFF31445F).withValues(alpha: visible * .08),
            const Color(0xFF223650).withValues(alpha: visible * .46),
          ],
          const [0, .65, 1],
        ),
    );
    canvas.restore();
  }

  // Union the lobes once so overlap never looks like transparent bubbles.
  static final _cloudShapes = List<Path>.generate(9, (index) {
    var path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(.12, .48, .76, .38),
          const Radius.circular(.16),
        ),
      );
    for (var j = 0; j < 9; j++) {
      final noise = _seeds[120 + index * 9 + j];
      final along = j / 8;
      final dome = math.sin(along * math.pi);
      final oval = Path()
        ..addOval(
          Rect.fromCenter(
            center: Offset(
              .08 + along * .84,
              .63 - dome * .25 + noise[1] * .08,
            ),
            width: .17 + dome * .13 + noise[0] * .035,
            height: .30 + dome * .40 + noise[2] * .12,
          ),
        );
      path = Path.combine(PathOperation.union, path, oval);
    }
    return path;
  }, growable: false);

  void _clouds(Canvas canvas, Size size) {
    final cover = conditions.cloudCover;
    final count = math.max(
      2,
      ((photographic ? 4 + (cover * 4).round() : 2 + (cover * 7).round()) *
              (_rich
                  ? 1
                  : _lite
                  ? .5
                  : .75))
          .round(),
    );
    final night = conditions.night;
    final warm =
        conditions.phase == SkyPhase.sunrise ||
        conditions.phase == SkyPhase.sunset;
    final grey = conditions.wet || conditions.kind == SkyWeather.overcast;
    final upper = conditions.storm
        ? const Color(0xFF8191A3)
        : night
        ? const Color(0xFF7284A1)
        : grey
        ? const Color(0xFFC7D0D7)
        : warm
        ? const Color(0xFFFFE7D5)
        : const Color(0xFFFFFEFA);
    final lower = conditions.storm
        ? const Color(0xFF303F53)
        : night
        ? const Color(0xFF253C5D)
        : grey
        ? const Color(0xFF708592)
        : warm
        ? const Color(0xFFB69EA2)
        : const Color(0xFF9EBDCF);
    for (var i = 0; i < count; i++) {
      final s = _seeds[100 + i];
      final width = photographic
          ? (size.width * (.25 + s[2] * .20)).clamp(220.0, 620.0)
          : (size.width * (.17 + s[2] * .16)).clamp(120.0, 420.0);
      final height = width * (.20 + s[3] * .06);
      final span = size.width + width * 1.5;
      // Every bank is advected by the same signed wind as gusts and leaves.
      // No extra time-based drift can overpower or reverse that direction.
      final origin = photographic ? i / count * span + s[0] * 80 : s[0] * span;
      final x =
          (origin +
                  clock.wind *
                      (photographic ? .65 + s[4] * .28 : .3 + s[4] * .2)) %
              span -
          width;
      final y = photographic
          ? size.height * (.015 + (i * .147) % .30) +
                math.sin(clock.t * .17 + i) * 7
          : size.height * (.025 + s[1] * .28);
      final opacity =
          (photographic ? .70 + cover * .24 : .68 + cover * .27) *
          (i % 3 == 0 ? .9 : 1);
      if (x + width < 0 || x > size.width) continue;
      // While the photo texture loads, retain the photographed sky instead
      // of briefly flashing the rounded vector fallback over it.
      if (photographic && cloudImage == null) continue;
      if (photographic && cloudImage != null) {
        final cloud = cloudImage!;
        final target = Rect.fromLTWH(
          x,
          y,
          width,
          width * cloud.height / cloud.width * (.84 + s[5] * .24),
        );
        if (_lite) {
          // The prepared alpha edge stays smooth without per-frame mesh
          // allocation or a blur pass on the lightweight path.
          canvas.save();
          if (i.isOdd) {
            canvas.translate(target.left + target.right, 0);
            canvas.scale(-1, 1);
          }
          canvas.drawImageRect(
            cloud,
            Rect.fromLTWH(
              0,
              0,
              cloud.width.toDouble(),
              cloud.height.toDouble(),
            ),
            target,
            Paint()
              ..filterQuality = FilterQuality.medium
              ..colorFilter = ColorFilter.mode(
                upper.withValues(alpha: opacity),
                BlendMode.modulate,
              ),
          );
          canvas.restore();
        } else {
          (_rich ? _cloudMesh : _compactCloudMesh).paint(
            canvas,
            cloud,
            target,
            clock.t,
            i * 1.7,
            upper,
            opacity,
            mirrored: i.isOdd,
          );
        }
        continue;
      }
      final path = _cloudShapes[i];
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(width, height);
      canvas.drawPath(
        path,
        Paint()
          ..maskFilter = photographic
              ? const MaskFilter.blur(BlurStyle.normal, .035)
              : null
          ..shader = ui.Gradient.linear(
            const Offset(0, .12),
            const Offset(0, .98),
            [
              upper.withValues(alpha: opacity),
              Color.lerp(upper, lower, .18)!.withValues(alpha: opacity),
              lower.withValues(alpha: opacity * .83),
            ],
            const [0, .46, 1],
          ),
      );
      canvas.clipPath(path);
      // Broad soft illumination models volume without tracing each lobe.
      canvas.drawRect(
        const Rect.fromLTWH(-.1, -.1, 1.2, 1.3),
        Paint()
          ..shader = ui.Gradient.radial(const Offset(.36, .18), .75, [
            Colors.white.withValues(alpha: night ? .06 : .18),
            Colors.white.withValues(alpha: 0),
          ]),
      );
      canvas.restore();
    }
  }

  Offset _worldPoint(Size size, Offset normalized) {
    final rect = AuthLandscapeGeometry.imageRect(size, landscapeAlignment);
    return Offset(
      rect.left + normalized.dx * rect.width,
      rect.top + normalized.dy * rect.height,
    );
  }

  void _landscapeLife(Canvas canvas, Size size) {
    final rect = AuthLandscapeGeometry.imageRect(size, landscapeAlignment);
    final visibleLeft = (-rect.left / rect.width * 1555).clamp(0.0, 1555.0);
    final visibleRight = ((size.width - rect.left) / rect.width * 1555).clamp(
      0.0,
      1555.0,
    );
    canvas.save();
    canvas.translate(rect.left, rect.top);
    canvas.scale(rect.width / 1555, rect.height / 1011);
    if (conditions.night) _cityLights(canvas, visibleLeft, visibleRight);
    _lake(canvas, visibleLeft, visibleRight);
    _ducks(canvas, visibleLeft, visibleRight);
    if (scene == AuthLandscapeScene.roadside &&
        visibleLeft <= AuthLandscapeGeometry.tailpipe.dx + 80 &&
        visibleRight >= AuthLandscapeGeometry.tailpipe.dx - 80) {
      if (!_lite) _exhaust(canvas);
    }
    canvas.restore();
  }

  // Window groups follow the facades in each photograph's world coordinates.
  // Cropping on phones uses the same transform as the city underneath.
  static final _cityWindows = {
    AuthLandscapeScene.roadside: _windowGroups(const [
      (587.0, 551.0, 3, 8, 6.0, 7.0, 2.7, 2.3),
      (530.0, 569.0, 2, 6, 5.0, 6.0, 2.0, 2.2),
      (662.0, 582.0, 2, 5, 5.0, 6.0, 2.0, 2.4),
      (677.0, 579.0, 2, 5, 5.0, 6.0, 2.0, 2.3),
      (708.0, 543.0, 2, 10, 6.0, 6.5, 1.8, 2.4),
      (781.0, 538.0, 2, 11, 5.0, 6.5, 2.0, 2.3),
      (855.0, 565.0, 2, 7, 5.0, 6.0, 2.0, 2.0),
      (898.0, 579.0, 2, 5, 4.0, 6.0, 1.5, 2.0),
    ]),
    AuthLandscapeScene.resetLake: _windowGroups(const [
      (507.0, 581.0, 3, 5, 6.0, 7.0, 2.0, 2.5),
      (693.0, 569.0, 4, 6, 7.0, 7.0, 3.0, 3.0),
      (806.0, 541.0, 4, 8, 7.0, 8.0, 3.0, 3.0),
      (876.0, 533.0, 3, 3, 7.0, 7.0, 3.0, 3.0),
      (927.0, 512.0, 4, 5, 8.0, 8.0, 3.0, 3.2),
      (1081.0, 510.0, 4, 6, 8.0, 8.0, 3.0, 3.0),
      (1131.0, 498.0, 4, 8, 9.0, 8.0, 3.0, 3.0),
    ]),
  };

  static List<Rect> _windowGroups(
    List<(double, double, int, int, double, double, double, double)> groups,
  ) => [
    for (final (x, y, columns, floors, dx, dy, width, height) in groups)
      for (var row = 0; row < floors; row++)
        for (var column = 0; column < columns; column++)
          Rect.fromLTWH(x + column * dx, y + row * dy, width, height),
  ];

  void _cityLights(Canvas canvas, double visibleLeft, double visibleRight) {
    final windows = _cityWindows[scene]!;
    for (
      var i = 0;
      i < windows.length;
      i += _rich
          ? 1
          : _lite
          ? 6
          : 3
    ) {
      final window = windows[i];
      if (window.right < visibleLeft || window.left > visibleRight) continue;
      final seed = _seeds[i];
      // Independent, slow fades: occupied floors glow steadily while some
      // rooms dim and brighten. The skyline never flashes as one block.
      final wave = math.sin(clock.t * (.24 + seed[2] * .38) + seed[0] * _tau);
      final brightness = (.35 + wave * .65).clamp(0.0, 1.0);
      final warm = Color.lerp(
        const Color(0xFFFFBE66),
        const Color(0xFFFFE9B8),
        seed[3],
      )!;
      canvas.drawRect(
        window.inflate(.35),
        Paint()
          ..color = const Color(
            0xFF172639,
          ).withValues(alpha: (1 - brightness) * .7),
      );
      if (_rich) {
        canvas.drawRect(
          window.inflate(.8),
          Paint()
            ..color = warm.withValues(alpha: brightness * .34)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
        );
      }
      canvas.drawRect(
        window,
        Paint()..color = warm.withValues(alpha: brightness * .84),
      );
    }
  }

  void _lake(Canvas canvas, double visibleLeft, double visibleRight) {
    final night = conditions.night;
    canvas.save();
    canvas.clipPath(AuthLandscapeGeometry.lakeFor(scene));
    // Travelling wavelets have a shaded trough and a moving specular crest.
    // Perspective makes ripples wider near the camera, not larger circles.
    for (var i = 0; i < _count(190); i++) {
      final s = _seeds[440 + i];
      final depth = s[1];
      final span = scene == AuthLandscapeScene.resetLake ? 1555.0 : 1300.0;
      final x = (s[0] * span + clock.t * (2 + depth * 4)) % span;
      if (x < visibleLeft - 60 || x > visibleRight + 20) continue;
      final y =
          697 +
          depth * (scene == AuthLandscapeScene.resetLake ? 310 : 235) +
          math.sin(clock.t * 1.1 + s[2] * _tau) * 1.5;
      final pulse = .5 + .5 * math.sin(clock.t * 2 + s[2] * _tau);
      final length = 7 + depth * 21 + s[3] * 16;
      final wave = Path()
        ..moveTo(x, y)
        ..cubicTo(
          x + length * .3,
          y - 1.4 - pulse,
          x + length * .7,
          y + .8,
          x + length,
          y - .5,
        );
      canvas.drawPath(
        wave.shift(const Offset(0, 1.1)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .8 + depth * .6
          ..strokeCap = StrokeCap.round
          ..color = const Color(
            0xFF345D70,
          ).withValues(alpha: night ? .16 : .12),
      );
      canvas.drawPath(
        wave,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .7 + depth * .75
          ..strokeCap = StrokeCap.round
          ..shader = ui.Gradient.linear(
            Offset(x, y),
            Offset(x + length, y),
            [
              Colors.white.withValues(alpha: 0),
              (night ? const Color(0xFFB0D0F1) : const Color(0xFFF3FCFF))
                  .withValues(alpha: .13 + pulse * .26),
              Colors.white.withValues(alpha: 0),
            ],
            const [0, .4, 1],
          ),
      );
    }
    // The moon's path on the water breaks into small moving reflections.
    if (night ||
        conditions.phase == SkyPhase.sunrise ||
        conditions.phase == SkyPhase.sunset) {
      final light = night ? const Color(0xFFBFD4EC) : const Color(0xFFFFD19A);
      for (var i = 0; i < _count(20); i++) {
        final y = 699.0 + i * 5;
        final x = 557 + math.sin(clock.t * 1.2 + i * 1.7) * (3 + i * .35);
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: 9 + i * 1.8, height: .8),
          Paint()..color = light.withValues(alpha: (1 - i / 22) * .12),
        );
      }
    }
    canvas.restore();
  }

  void _birds(Canvas canvas) {
    final visibility = conditions.wet ? .55 : .90;
    // A small flock glides above the far shore, with independent wing beats.
    for (var i = 0; i < (_lite ? 2 : 5); i++) {
      final t = (clock.t * 20 + i * 190 + 260) % 1800;
      final x = t - 120;
      final y = 422 + math.sin(t / 310 + i * .4) * 45 + i * 11;
      final span = 10.0 + (i % 3) * 2;
      final flap = math.sin(clock.t * (4.2 + i * .19) + i * 1.8);
      final path = Path()
        ..moveTo(x - span, y - flap * span * .55)
        ..cubicTo(x - span * .55, y - 2.7, x - 2, y - 1, x, y + 1)
        ..cubicTo(
          x + 2,
          y - 1,
          x + span * .55,
          y - 2.7,
          x + span,
          y - flap * span * .55,
        );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF394D5B).withValues(alpha: visibility),
      );
      canvas.drawLine(
        Offset(x - 1, y),
        Offset(x + 2.5, y + 2.4),
        Paint()
          ..strokeWidth = 1.5
          ..color = const Color(0xFF35464C).withValues(alpha: visibility),
      );
    }
  }

  void _ducks(Canvas canvas, double visibleLeft, double visibleRight) {
    canvas.save();
    canvas.clipPath(AuthLandscapeGeometry.lakeFor(scene));
    for (
      var i = 0;
      i <
          (_rich
              ? AuthDuckSchool.countFor(scene)
              : _lite
              ? 3
              : 6);
      i++
    ) {
      final pose = AuthDuckSchool.poseAt(i, clock.t, scene: scene);
      if (pose.center.dx < visibleLeft - 100 ||
          pose.center.dx > visibleRight + 100) {
        continue;
      }
      canvas.save();
      canvas.translate(pose.center.dx, pose.center.dy);
      canvas.scale(pose.direction * pose.scale, pose.scale);
      // The wake stretches with swimming speed and opens behind the tail.
      final wakeLength = 36 + pose.velocity.abs() * 1.2;
      for (
        var ripple = 0;
        ripple <
            (_lite
                ? 0
                : _rich
                ? 4
                : 2);
        ripple++
      ) {
        final life = (clock.t * .65 + ripple / 4 + i * .23) % 1;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(-life * wakeLength * .65, 3),
            width: 24 + life * 38,
            height: 3 + life * 9,
          ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = .9
            ..color = const Color(
              0xFFDCEEF3,
            ).withValues(alpha: (1 - life) * .48),
        );
      }
      if (!_lite) {
        for (final side in [-1.0, 1.0]) {
          final trail = Path()
            ..moveTo(-4, 2)
            ..cubicTo(
              -18,
              2 + side * 3,
              -wakeLength * .6,
              3 + side * 7,
              -wakeLength,
              3 + side * 12,
            );
          canvas.drawPath(
            trail,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.0
              ..shader = ui.Gradient.linear(
                const Offset(-4, 2),
                Offset(-wakeLength, 4),
                [
                  const Color(0xFFE3F2F1).withValues(alpha: .42),
                  Colors.transparent,
                ],
              ),
          );
        }
        canvas.save();
        canvas.translate(0, 4);
        canvas.scale(1, -.32);
        _duckVisual(canvas, i % 3 != 0, .22);
        canvas.restore();
      }
      canvas.rotate(math.sin(clock.t * 3.4 + i * 1.7) * .016);
      _duckVisual(canvas, i % 3 != 0, conditions.night ? .78 : 1);
      canvas.restore();
    }
    canvas.restore();
  }

  void _duckVisual(Canvas canvas, bool female, double opacity) {
    if (duckImage == null) {
      _duckBody(canvas, female, opacity);
      return;
    }
    final atlas = duckImage!;
    final source = Rect.fromLTWH(
      female ? atlas.width / 2 : 0,
      atlas.height * .18,
      atlas.width / 2,
      atlas.height * .64,
    );
    final height = 48 * source.height / source.width;
    final tint = conditions.night
        ? const Color(0xFF8094B6)
        : conditions.storm
        ? const Color(0xFFC1CDD3)
        : Colors.white;
    canvas.drawOval(
      const Rect.fromLTWH(-20, -1, 37, 4),
      Paint()..color = const Color(0xFF263F42).withValues(alpha: opacity * .14),
    );
    canvas.drawImageRect(
      atlas,
      source,
      Rect.fromLTWH(-24, -height, 48, height),
      Paint()
        ..filterQuality = FilterQuality.high
        ..colorFilter = ColorFilter.mode(
          tint.withValues(alpha: opacity),
          BlendMode.modulate,
        ),
    );
  }

  void _duckBody(Canvas canvas, bool female, double opacity) {
    Color tone(Color color) => Color.lerp(
      color,
      const Color(0xFF132B3E),
      conditions.night
          ? .62
          : conditions.storm
          ? .27
          : 0,
    )!.withValues(alpha: opacity);
    const body = Rect.fromLTWH(-13, -5, 25, 11);
    canvas.drawOval(
      body,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, -5),
          const Offset(0, 6),
          [
            tone(female ? const Color(0xFFAC8C62) : const Color(0xFFDED5BD)),
            tone(const Color(0xFF705D48)),
            tone(const Color(0xFF443E33)),
          ],
          const [0, .65, 1],
        ),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-11, -1)
        ..lineTo(-18, -5)
        ..lineTo(-14, 3)
        ..lineTo(-7, 4)
        ..close(),
      Paint()..color = tone(const Color(0xFF4C4437)),
    );
    canvas.drawOval(
      const Rect.fromLTWH(-8, -3.5, 15, 7),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(-4, -3),
          const Offset(3, 4),
          [tone(const Color(0xFFC4B699)), tone(const Color(0xFF6F6958))],
        ),
    );
    for (var feather = 0; feather < 4; feather++) {
      canvas.drawLine(
        Offset(-7 + feather * 2.7, -1),
        Offset(-3 + feather * 2.2, 2.8),
        Paint()
          ..color = tone(const Color(0xFFB7AA8F))
          ..strokeWidth = .4,
      );
    }
    canvas.drawOval(
      const Rect.fromLTWH(4, -10, 7, 12),
      Paint()
        ..color = tone(
          female ? const Color(0xFF826447) : const Color(0xFF28664F),
        ),
    );
    canvas.drawCircle(
      const Offset(8.5, -11),
      4.8,
      Paint()
        ..shader = ui.Gradient.radial(const Offset(7, -13), 7, [
          tone(female ? const Color(0xFFA78D64) : const Color(0xFF469477)),
          tone(female ? const Color(0xFF6C573D) : const Color(0xFF153E38)),
        ]),
    );
    if (!female) {
      canvas.drawLine(
        const Offset(5.5, -5),
        const Offset(10, -5),
        Paint()
          ..color = tone(const Color(0xFFEAE8CF))
          ..strokeWidth = 1.1,
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(12, -12)
        ..lineTo(18, -10)
        ..lineTo(12, -9)
        ..close(),
      Paint()..color = tone(const Color(0xFFD2A64D)),
    );
    canvas.drawCircle(
      const Offset(10, -12),
      .85,
      Paint()..color = tone(const Color(0xFF121A17)),
    );
    canvas.drawCircle(
      const Offset(10.2, -12.3),
      .25,
      Paint()..color = tone(Colors.white),
    );
  }

  void _exhaust(Canvas canvas) {
    // A continuous stream leaves the actual tailpipe, rolls upward, spreads
    // with the breeze, then dissipates. Light and shaded wisps show on tarmac.
    const origin = AuthLandscapeGeometry.tailpipe;
    final curl = math.sin(clock.t * 1.7) * 7;
    final ribbon = Path()
      ..moveTo(origin.dx, origin.dy)
      ..cubicTo(
        origin.dx - 16,
        origin.dy - 1,
        origin.dx - 32,
        origin.dy - 17 + curl,
        origin.dx - 51,
        origin.dy - 13,
      )
      ..cubicTo(
        origin.dx - 71,
        origin.dy - 8 - curl,
        origin.dx - 77,
        origin.dy - 28,
        origin.dx - 105,
        origin.dy - 24,
      );
    canvas.drawPath(
      ribbon,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2)
        ..shader = ui.Gradient.linear(
          origin,
          origin - const Offset(105, 24),
          [
            const Color(0xFF8E9FA2).withValues(alpha: .18),
            const Color(0xFFA4B4B3).withValues(alpha: .32),
            Colors.transparent,
          ],
          const [0, .35, 1],
        ),
    );
    for (var i = 0; i < _count(17); i++) {
      final life = (clock.t * .32 + i / 17) % 1;
      final center = Offset(
        origin.dx -
            life * (91 + clock.gust * 17) +
            math.sin(clock.t * 2 + i) * life * 3,
        origin.dy -
            math.pow(life, 1.3).toDouble() * 29 +
            math.sin(clock.t * 1.8 + i * .9) * life * 6,
      );
      final radius = 2.5 + life * 19;
      final alpha =
          math.pow(math.sin(life * math.pi), .8).toDouble() *
          (conditions.night ? .30 : .46);
      canvas.drawCircle(
        center + Offset(0, radius * .17),
        radius * .90,
        Paint()
          ..shader = ui.Gradient.radial(center, radius, [
            const Color(0xFF43545C).withValues(alpha: alpha * .45),
            Colors.transparent,
          ]),
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(
            center,
            radius,
            [
              (conditions.night
                      ? const Color(0xFFC6D6DA)
                      : const Color(0xFF819295))
                  .withValues(alpha: alpha),
              const Color(0xFFD6E1DB).withValues(alpha: alpha * .50),
              Colors.transparent,
            ],
            const [0, .6, 1],
          ),
      );
    }
  }

  void _wind(Canvas canvas, Size size) {
    final speed = conditions.current?.windSpeed ?? 2;
    final direction = AuthSceneMotion.horizontalWindVelocity(
      speed: speed,
      peak: conditions.current?.windGusts ?? 4,
      direction: conditions.current?.windDirection ?? 270,
      gust: clock.gust,
    ).sign;
    if (direction == 0) return;
    final strength = (.20 + speed / 160 + clock.gust * .24).clamp(.22, .50);
    // Air is revealed as passing, tapered veils and coherent leaf motion.
    // The darker underside makes each gust readable against a pale sky too.
    for (var i = 0; i < _count(speed > 8 ? 19 : 11); i++) {
      final s = _seeds[220 + i];
      final span = size.width + 500;
      final x = (s[0] * span + clock.wind * (3 + s[3])) % span - 200;
      final y = size.height * (.07 + s[1] * .78);
      final length = 110 + s[2] * 170;
      final life = (clock.t * .19 + s[4]) % 1;
      final opacity = strength * math.sin(life * math.pi);
      for (var strand = 0; strand < (_lite ? 1 : 2); strand++) {
        final yy = y + strand * (3 + s[5] * 3);
        final bend = math.sin(clock.t * .9 + s[2] * _tau) * 10;
        final tail = x - length * direction;
        final path = Path()
          ..moveTo(tail, yy + 3)
          ..cubicTo(
            x - length * .65 * direction,
            yy + bend,
            x - length * .28 * direction,
            yy - bend * .5,
            x,
            yy,
          );
        final color = conditions.night
            ? const Color(0xFFD4E6EF)
            : strand == 0
            ? const Color(0xFF5F8084)
            : const Color(0xFFF3FAFC);
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = strand == 0 ? 1.8 : 2.4
            ..strokeCap = StrokeCap.round
            ..shader = ui.Gradient.linear(
              Offset(tail, yy),
              Offset(x, yy),
              [
                color.withValues(alpha: 0),
                color.withValues(alpha: opacity),
                color.withValues(alpha: 0),
              ],
              const [0, .58, 1],
            ),
        );
      }
    }
  }

  void _leaves(Canvas canvas, Size size) {
    final count = _count(
      conditions.kind == SkyWeather.snow
          ? 3
          : conditions.wet
          ? 24
          : size.width > 900
          ? 46
          : 27,
    );
    final speed = conditions.current?.windSpeed ?? 2;
    for (var i = count - 1; i >= 0; i--) {
      final s = _seeds[250 + i];
      final near = i < 3;
      final depth = near ? 1.0 : .30 + s[2] * .5;
      final spanX = size.width + 90;
      final spanY = size.height + 100;
      final x =
          (s[0] * spanX +
                  // Flutter stays smaller than advection, so a leaf can roll
                  // and tumble without travelling against the breeze.
                  AuthSceneMotion.leafDrift(clock.wind, depth, s[4] * _tau)) %
              spanX -
          45;
      final y =
          (s[1] * spanY +
                  clock.t * (12 + depth * 23) -
                  math.sin(clock.t * .8 + s[3] * _tau) *
                      clock.gust *
                      (15 + speed * 2)) %
              spanY -
          50;
      final radius = (near ? 18 + s[5] * 6 : 5 + s[5] * 10);
      final flip = math.cos(clock.t * (1.1 + s[3]) + s[4] * _tau);
      final bend =
          math.sin(clock.t * 3.1 + s[0] * 12) * (.10 + clock.gust * .08);
      final dim = conditions.night
          ? .46
          : conditions.storm
          ? .23
          : 0.0;
      Color tone(Color c) =>
          Color.lerp(c, const Color(0xFF112934), dim + (flip < 0 ? .12 : 0))!;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(
        s[6] * _tau + math.sin(clock.t * .65 + s[3] * 4) * .9 + clock.t * .22,
      );
      canvas.scale(radius * math.max(.09, flip.abs()), radius * (1 + bend));
      canvas.drawPath(
        _leaf,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(-.5, -.6),
            const Offset(.5, .8),
            [
              tone(const Color(0xFFA2C74F)),
              tone(const Color(0xFF4C8A38)),
              tone(const Color(0xFF27633E)),
            ],
            const [0, .5, 1],
          )
          ..maskFilter = near && _rich
              ? const MaskFilter.blur(BlurStyle.normal, .035)
              : null,
      );
      final veins = Paint()
        ..color = tone(const Color(0xFFCCD491))
        ..strokeWidth = .035
        ..style = PaintingStyle.stroke;
      canvas.drawPath(
        Path()
          ..moveTo(0, -.92)
          ..quadraticBezierTo(.10, 0, -.03, 1.16),
        veins,
      );
      for (final v in const [-.48, -.16, .18, .45]) {
        canvas.drawLine(Offset(0, v), Offset(.30, v - .23), veins);
        canvas.drawLine(Offset(0, v), Offset(-.28, v - .23), veins);
      }
      canvas.restore();
    }
  }

  void _rain(Canvas canvas, Size size) {
    final intensity = conditions.rainStrength;
    final count = _count(((size.width > 900 ? 380 : 210) * intensity).round());
    final wind = conditions.current?.windSpeed ?? 2;
    final direction = -math.sin(
      (conditions.current?.windDirection ?? 270) * math.pi / 180,
    );
    final slant = direction * (wind / 40).clamp(.03, .6);
    for (var i = 0; i < count; i++) {
      final s = _seeds[i];
      final depth = .35 + s[2] * .65;
      final speed =
          (conditions.kind == SkyWeather.drizzle ? 260 : 650) + depth * 400;
      final spanY = size.height + 80;
      final y = (s[1] * spanY + clock.t * speed) % spanY - 40;
      final x =
          (s[0] * (size.width + 240) + clock.t * speed * slant) %
              (size.width + 240) -
          120;
      final length =
          (conditions.kind == SkyWeather.drizzle ? 3 : 11) +
          depth * intensity * 16;
      final head = Offset(x, y);
      final tail = head - Offset(length * slant, length);
      canvas.drawLine(
        tail,
        head,
        Paint()
          ..strokeWidth = .35 + depth * .8
          ..strokeCap = StrokeCap.round
          ..shader = ui.Gradient.linear(tail, head, [
            const Color(0xFFC4DCEE).withValues(alpha: .05),
            const Color(0xFFF1F8FF).withValues(alpha: .24 + depth * .3),
          ]),
      );
    }
    // Fleeting, elliptical impacts on the lower road plane.
    for (var i = 0; i < (_lite ? 0 : _count((intensity * 25).round())); i++) {
      final s = _seeds[400 + i];
      final phase = (clock.t * (1.6 + s[3]) + s[0]) % 1;
      final c = Offset(s[1] * size.width, size.height * (.88 + s[2] * .12));
      canvas.drawOval(
        Rect.fromCenter(
          center: c,
          width: 3 + phase * 13,
          height: 1 + phase * 3,
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .7
          ..color = const Color(
            0xFFE7F4FF,
          ).withValues(alpha: (1 - phase) * intensity * .3),
      );
    }
  }

  void _snow(Canvas canvas, Size size) {
    final heavy = const [75, 86].contains(conditions.current?.code);
    final count = _count(
      size.width > 900 ? (heavy ? 125 : 75) : (heavy ? 80 : 45),
    );
    for (var i = 0; i < count; i++) {
      final s = _seeds[i];
      final depth = .25 + s[2] * .75;
      final radius = .8 + depth * 3.1;
      final x =
          (s[0] * (size.width + 50) +
                  clock.wind * depth +
                  math.sin(clock.t * (.5 + s[4]) + s[1] * 8) * 20) %
              (size.width + 50) -
          25;
      final y =
          (s[1] * (size.height + 50) + clock.t * (17 + depth * 39)) %
              (size.height + 50) -
          25;
      final paint = Paint()
        ..color = const Color(0xFFF3F9FF).withValues(alpha: .45 + depth * .5);
      if (i < 12) {
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(clock.t * .35 + s[0]);
        paint
          ..strokeWidth = .65
          ..strokeCap = StrokeCap.round;
        for (var branch = 0; branch < 3; branch++) {
          canvas.rotate(math.pi / 3);
          canvas.drawLine(Offset(0, -radius), Offset(0, radius), paint);
        }
        canvas.restore();
      } else {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  void _hail(Canvas canvas, Size size) {
    for (var i = 0; i < _count(size.width > 900 ? 85 : 45); i++) {
      final s = _seeds[440 + i];
      final x =
          (s[0] * (size.width + 90) + clock.wind * 2) % (size.width + 90) - 45;
      final y =
          (s[1] * (size.height + 40) + clock.t * (550 + s[2] * 250)) %
              (size.height + 40) -
          20;
      canvas.drawCircle(
        Offset(x, y),
        1 + s[3] * 1.9,
        Paint()..color = const Color(0xFFE1EEF8).withValues(alpha: .7),
      );
    }
  }

  void _fog(Canvas canvas, Size size) {
    for (var i = 0; i < 4; i++) {
      final top =
          size.height * (.28 + i * .17) + math.sin(clock.t * .12 + i) * 12;
      final rect = Rect.fromLTWH(0, top, size.width, size.height * .25);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(
            rect.topCenter,
            rect.bottomCenter,
            [
              const Color(0xFFC5D4DF).withValues(alpha: 0),
              const Color(
                0xFFC5D4DF,
              ).withValues(alpha: conditions.night ? .14 : .28),
              const Color(0xFFC5D4DF).withValues(alpha: 0),
            ],
            const [0, .5, 1],
          ),
      );
    }
  }

  void _lightning(Canvas canvas, Size size) {
    final phase = clock.t % 17;
    if (phase > .22) return;
    final alpha = math.sin(phase / .22 * math.pi) * .38;
    final position = photographic
        ? _worldPoint(size, const Offset(.48, .18))
        : Offset(size.width * .78, size.height * .06);
    final x = position.dx;
    final y = position.dy;
    final path = Path()
      ..moveTo(x, y)
      ..lineTo(x - 17, y + 33)
      ..lineTo(x + 2, y + 27)
      ..lineTo(x - 25, y + 78)
      ..lineTo(x - 14, y + 45)
      ..lineTo(x - 33, y + 49);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6)
        ..color = const Color(0xFFCDDFFF).withValues(alpha: alpha * .6),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFDFE9FF).withValues(alpha: alpha),
    );
  }

  @override
  bool shouldRepaint(_SkyPainter old) =>
      old.conditions != conditions ||
      old.animate != animate ||
      old.quality != quality ||
      old.skyMask != skyMask ||
      old.landscapeImage != landscapeImage ||
      old.cloudImage != cloudImage ||
      old.duckImage != duckImage ||
      old.landscapeAlignment != landscapeAlignment ||
      old.photographic != photographic ||
      old.scene != scene;
}
