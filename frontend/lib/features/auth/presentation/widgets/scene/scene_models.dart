import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';

import '../living_landscape.dart';
import '../scene_frame_budget.dart';
import 'scene_boats.dart';
import 'scene_frame.dart';
import 'scene_models_stub.dart'
    if (dart.library.js_interop) 'scene_models_web.dart'
    as platform;

const _tau = math.pi * 2;

/// The 3D objects of the scenery; the order is that of `web/scene3d.js`.
enum SceneModelKind {
  sail,
  ferry,
  drake,
  hen,
  gull;

  bool get boat => index < 2;
}

/// One object in the world of the photograph's camera: [x] metres to the
/// right, [y] up from the water, [z] away. Angles are in radians.
class SceneModelPose {
  const SceneModelPose({
    required this.kind,
    required this.x,
    this.y = 0,
    required this.z,
    required this.heading,
    this.pitch = 0,
    this.roll = 0,
    this.size = 1,
    this.bendA = 0,
    this.bendB = 0,
    this.speed = 1,
    this.seed = 0,
  });

  final SceneModelKind kind;
  final double x;
  final double y;
  final double z;

  /// Anticlockwise from "to the right", seen from above.
  final double heading;
  final double pitch;
  final double roll;
  final double size;

  /// Joints: head yaw and nod of a duck, arm and hand of a wing, wind in a
  /// sail.
  final double bendA;
  final double bendB;

  /// Strength of the wake, 0..1.
  final double speed;
  final double seed;
}

/// What a renderer returns: one image and, per object, source and plate
/// rectangles of its body and of its mirror image with the wake.
typedef SceneModelImage = ({ui.Image image, Float32List places});

abstract interface class SceneModelRenderer {
  SceneModelImage? render(int count, Float32List objects, Float32List view);
}

/// How ducks swim: closed figure-eights on the water plane, so a duck turns
/// through every angle instead of flipping.
abstract final class SceneDucks {
  /// Seconds between two dives for food, and how long one lasts.
  static const _cycle = 67.0;
  static const _dive = 5.0;
  static const _ease = 1.6;

  /// Length of a mallard in metres and, for the eye, in plate pixels.
  static const _metres = .66;
  static const _pixels = 39.0;

  /// Whether the ducks are out: at night and in the rain they are ashore.
  static bool swimming(AtmosphereConditions conditions) =>
      !conditions.night && !conditions.wet;

  /// 0 swimming, 1 upended.
  static double dive(int index, double t) {
    final at = (t + index * 7.3) % _cycle - (_cycle - _dive - 2 * _ease);
    if (at <= 0) return 0;
    final into = (at / _ease).clamp(0.0, 1.0);
    final out = ((at - _ease - _dive) / _ease).clamp(0.0, 1.0);
    return _smooth(into) - _smooth(out);
  }

  static double _smooth(double x) => x * x * (3 - 2 * x);

  /// Seconds actually swum by [t]: a duck stops while it is upended.
  static double swum(int index, double t) {
    final shifted = t + index * 7.3;
    final laps = (shifted / _cycle).floorToDouble();
    const start = _cycle - _dive - 2 * _ease;
    final at = shifted - laps * _cycle;
    double sum(double x) => x * x * x - x * x * x * x / 2;
    final into = ((at - start) / _ease).clamp(0.0, 1.0);
    final hold = (at - start - _ease).clamp(0.0, _dive);
    final out = ((at - start - _ease - _dive) / _ease).clamp(0.0, 1.0);
    final lost = sum(into) * _ease + hold + (out - sum(out)) * _ease;
    return laps * (_cycle - _dive - _ease) + at - lost;
  }

  static SceneModelPose poseAt(
    int index,
    double t, {
    required AuthLandscapeScene scene,
    required SceneCamera camera,
  }) {
    final (centre, range, waterline, scale, rate) = AuthDuckSchool.laneOf(
      index,
      scene,
    );
    final z = camera.depth / (waterline - camera.horizon);
    final perMetre = camera.scaleAt(z);
    final reach = range / perMetre;
    // Half of the ducks turn towards the shore, half towards the viewer.
    final drift = (1.0 + (index % 3) * .35) * z / 70 * (index.isEven ? 1 : -1);
    final phase = swum(index, t) * rate * .8 + index * 2.399;
    final x = (centre - camera.centre) / perMetre + math.sin(phase) * reach;
    final depth = z + math.sin(phase * 2) * drift;
    final vx = math.cos(phase) * reach;
    final vz = math.cos(phase * 2) * 2 * drift;
    final speed = math.sqrt(vx * vx + vz * vz) * rate * .8;
    final under = dive(index, t);
    // Ducks look about between strokes: quick turns, long looks.
    final glance = math.sin(t * .37 + index * 1.9) * 1.4;
    final look = (glance * glance * glance).clamp(-1.0, 1.0) * .85;
    return SceneModelPose(
      kind: index % 3 == 0 ? SceneModelKind.drake : SceneModelKind.hen,
      x: x,
      y:
          (math.sin(t * 1.9 + index * 1.7) * .012 - under * .05) *
          _size(scale, perMetre),
      z: depth,
      heading: math.atan2(vz, vx) + math.sin(t * 2.3 + index) * .03,
      pitch:
          math.sin(t * 1.6 + index) * .022 -
          under * (1.18 + .07 * math.sin(t * 5.2)),
      roll: math.sin(t * 2.3 + index * 2.1) * .045,
      size: _size(scale, perMetre),
      bendA: look * (1 - under),
      bendB: (math.sin(t * 2.3 + index) * .06 - .02) * (1 - under),
      speed: (speed / .55).clamp(.25, 1.0) * (1 - under * .8),
      seed: index * 1.7,
    );
  }

  static double _size(double scale, double perMetre) =>
      _pixels * scale / (_metres * perMetre);
}

/// Gulls circling above the far shore: bursts of wing beats, then a glide,
/// banked into the turn.
abstract final class SceneGulls {
  /// Low enough to pass under the headline over the sky.
  ///
  /// Centre x, height, distance, radius, lap phase, direction, size.
  static const _flights = [
    (-1.0, 7.2, 37.0, 7.8, .00, 1, 1.30),
    (-1.8, 7.8, 40.0, 9.2, .42, 1, 1.25),
    (0.6, 6.4, 35.0, 7.0, .95, 1, 1.20),
    (-14.0, 12.0, 66.0, 14.0, 2.1, -1, 1.40),
    (-4.0, 16.0, 84.0, 19.0, 4.0, -1, 1.50),
  ];
  static const count = 5;
  static const _speed = 3.9;

  /// [window] is the part of the plate on screen: a gull turns before its
  /// edge, so none ever flies behind a panel or out of the picture.
  static SceneModelPose poseAt(
    int index,
    double t, {
    SceneCamera? camera,
    Rect? window,
  }) {
    var (cx, height, cz, radius, phase, way, size) = _flights[index];
    if (camera != null && window != null) {
      final depth = radius * .88;
      final (low, high) = camera.span(
        window.left,
        window.right,
        cz - depth,
        cz + depth,
      );
      final wing = size * .8;
      radius = math.min(radius, math.max(2, (high - low) / 2 - wing) / 1.1);
      final reach = radius * 1.1 + wing;
      cx = low + reach <= high - reach
          ? cx.clamp(low + reach, high - reach)
          : (low + high) / 2;
    }
    final angle = phase + way * t * _speed / radius;
    // Rings of a real flight are never perfect circles.
    final r = radius * (1 + .10 * math.sin(angle * 2 + index));
    final climb = math.sin(t * .23 + index * 1.4);
    // Flap for a while, glide for a while.
    final effort = ((math.sin(t * .62 + index * 2.3) + .35) * 2.2).clamp(
      0.0,
      1.0,
    );
    final beat = t * (11.5 + index * .5) + index * 1.7;
    return SceneModelPose(
      kind: SceneModelKind.gull,
      x: cx + math.cos(angle) * r,
      y: height + climb * 1.3 - math.sin(beat) * effort * .05,
      z: cz + math.sin(angle) * r * .8,
      heading: math.atan2(way * math.cos(angle) * .8, -way * math.sin(angle)),
      pitch: .05 + math.cos(t * .23 + index * 1.4) * .07,
      // A turn to the left (anticlockwise) lowers the left wing.
      roll: -way * (.34 + .06 * math.sin(t * .9 + index)),
      size: size,
      bendA: .13 + math.sin(beat) * .52 * effort,
      bendB: -.10 + math.sin(beat - 1.15) * .62 * effort - .05 * (1 - effort),
      speed: 0,
    );
  }
}

/// The latest 3D frame of one page. The ticker calls [render]; the sky layer
/// then draws the gulls and the water layer everything afloat.
class SceneModels {
  static const _stride = 16;
  static const _capacity = 24;

  /// Whether this platform draws the objects in 3D. Elsewhere the ducks keep
  /// their sprites and the lake has no boats.
  static bool get supported => platform.sceneModelsSupported;

  static Future<SceneModelRenderer?>? _loading;
  static SceneModelRenderer? _renderer;

  static Future<bool> load() async {
    if (!supported) return false;
    try {
      _renderer = await (_loading ??= platform.loadSceneModels());
    } catch (error) {
      debugPrint('3D scenery unavailable: $error');
    }
    return _renderer != null;
  }

  final Float32List _objects = Float32List(_stride * _capacity);
  final Float32List _view = Float32List(32);
  List<SceneModelPose> _poses = const [];
  SceneModelImage? _latest;
  final List<ui.Image> _retired = [];

  bool get ready => _latest != null;

  /// Every object of [frame] at its clock's time.
  /// [window] is the visible part of the plate; everything stays inside it.
  /// [cover] is the part of the plate behind a card: boats and gulls stay to
  /// its left, and no duck swims where it would pass behind.
  static List<SceneModelPose> layout(
    SceneFrame frame, {
    Rect? window,
    Rect? cover,
  }) {
    final seen = window;
    if (window != null && cover != null) {
      window = Rect.fromLTRB(
        window.left,
        window.top,
        math.max(window.left + 1, math.min(window.right, cover.left - 14)),
        window.bottom,
      );
    }
    final camera = frame.descriptor.camera;
    if (camera == null || !frame.photographic) return const [];
    final clock = frame.clock;
    final t = clock.t;
    final conditions = frame.conditions;
    // Waves lift and roll the boats: a hand's breadth on a calm day, half a
    // metre in a storm.
    final chop = .7 + clock.force * 2.6;
    final poses = <SceneModelPose>[];
    for (final course in frame.descriptor.boats) {
      final at = (window == null ? course : course.within(window, camera))
          .poseAt(t, camera);
      final p = course.phase * _tau;
      final sail = course.kind == SceneBoatKind.sail;
      poses.add(
        SceneModelPose(
          kind: sail ? SceneModelKind.sail : SceneModelKind.ferry,
          x: at.x,
          y:
              (math.sin(t * .92 + p) * .040 + math.sin(t * .57) * .025) *
              chop *
              (1 + clock.force * 1.6),
          z: at.distance,
          heading: at.heading + math.sin(t * .31 + p) * .025,
          pitch: (math.sin(t * .83 + p * 2) * .014 + (sail ? 0 : .008)) * chop,
          roll:
              (math.sin(t * 1.12 + p) * .018 + math.sin(t * .47) * .010) *
                  chop +
              (sail ? .035 + clock.gust * (.045 + clock.force * .13) : 0),
          size: course.size,
          bendA: sail ? clock.gust * .8 : .8,
          speed: sail ? .75 : 1,
          seed: p,
        ),
      );
    }
    final ducks = SceneDucks.swimming(conditions)
        ? frame.tier.duckCount(frame.descriptor)
        : 0;
    for (var i = 0; i < ducks; i++) {
      final (centre, range, waterline, _, _) = AuthDuckSchool.laneOf(
        i,
        frame.scene,
      );
      final lane = Rect.fromLTRB(
        centre - range - 30,
        waterline - 34,
        centre + range + 30,
        waterline + 14,
      );
      if (seen != null && (lane.left < seen.left || lane.right > seen.right)) {
        continue;
      }
      if (cover != null && lane.overlaps(cover)) continue;
      poses.add(SceneDucks.poseAt(i, t, scene: frame.scene, camera: camera));
    }
    if (frame.quality != SceneQuality.still &&
        !conditions.night &&
        !conditions.storm &&
        !conditions.wet &&
        conditions.kind != SkyWeather.snow) {
      final gulls = frame.quality == SceneQuality.lite ? 3 : SceneGulls.count;
      for (var i = 0; i < gulls; i++) {
        poses.add(SceneGulls.poseAt(i, t, camera: camera, window: window));
      }
    }
    return poses;
  }

  /// Draws the objects of [frame] for a [size] canvas. Synchronous, so the
  /// objects move in the same frame as the water below them.
  void render(
    SceneFrame frame,
    Size size,
    double devicePixelRatio, {
    Rect? cover,
  }) {
    final renderer = _renderer;
    final camera = frame.descriptor.camera;
    if (renderer == null || camera == null || size.isEmpty) return;
    final rect = frame.imageRect(size);
    final reference = frame.descriptor.referenceSize;
    final fit = rect.width / reference.width;
    final window = Rect.fromLTRB(
      -rect.left / fit,
      -rect.top / fit,
      (size.width - rect.left) / fit,
      (size.height - rect.top) / fit,
    );
    final poses = layout(
      frame,
      window: window,
      cover: cover == null
          ? null
          : Rect.fromLTRB(
              (cover.left - rect.left) / fit,
              (cover.top - rect.top) / fit,
              (cover.right - rect.left) / fit,
              (cover.bottom - rect.top) / fit,
            ),
    );
    if (poses.isEmpty) return;
    for (final (i, p) in poses.indexed) {
      _objects.setAll(i * _stride, [
        p.kind.index.toDouble(), p.x, p.y, p.z, //
        p.heading, p.pitch, p.roll, p.size,
        p.bendA, p.bendB, 0, 0,
        p.speed, p.seed,
      ]);
    }
    final density = devicePixelRatio.clamp(1.0, 2.0);
    _view.setAll(0, [
      camera.horizon,
      camera.depth / camera.focal,
      camera.centre,
      camera.focal,
      fit * density,
      rect.left * density,
      rect.top * density,
      window.left,
      window.top,
      window.right,
      window.bottom,
      ..._light(frame),
      frame.clock.t,
      frame.conditions.night ? 1 : (frame.mood?.lamps ?? 0) * .4,
      frame.mood?.fog ?? 0,
    ]);
    final image = renderer.render(poses.length, _objects, _view);
    if (image == null) return;
    final previous = _latest;
    _latest = image;
    _poses = poses;
    if (previous != null) _retired.add(previous.image);
    // The compositor may still hold the last two pictures.
    while (_retired.length > 2) {
      _retired.removeAt(0).dispose();
    }
  }

  /// Sun direction and colour, sky, haze, water and tint: 18 floats.
  static List<double> _light(SceneFrame frame) {
    final conditions = frame.conditions;
    final right = (frame.descriptor.sun?.dx ?? 777) > 777;
    if (frame.mood case final mood?) {
      return [...mood.modelLight(right: right), 1, 1, 1];
    }
    final side = right ? 1.0 : -1.0;
    final phase = conditions.phase;
    final low = phase == SkyPhase.sunrise || phase == SkyPhase.sunset;
    final grey =
        conditions.wet ||
        conditions.kind == SkyWeather.overcast ||
        conditions.kind == SkyWeather.fog ||
        conditions.kind == SkyWeather.snow;
    final (direction, sun, sky, haze, water) = conditions.night
        ? (
            (-.45, .75, .48),
            [.11, .145, .22],
            [.020, .036, .085],
            [.034, .050, .090],
            [.008, .018, .042],
          )
        : grey
        ? (
            (side * .3, .90, .30),
            [.55, .56, .58],
            [.50, .56, .64],
            [.66, .71, .77],
            [.10, .16, .20],
          )
        : low
        ? (
            (side * .80, .36, .46),
            [2.5, 1.55, .95],
            [.30, .38, .66],
            [.95, .74, .62],
            [.13, .16, .22],
          )
        : (
            (side * .58, .70, .42),
            [2.45, 2.22, 1.85],
            [.24, .46, .90],
            [.72, .85, .97],
            [.08, .19, .27],
          );
    final (x, y, z) = direction;
    final n = math.sqrt(x * x + y * y + z * z);
    final tint = frame.tint;
    return [
      x / n, y / n, z / n, //
      ...sun, ...sky, ...haze, ...water,
      tint.r, tint.g, tint.b,
    ];
  }

  static final _paint = Paint()..filterQuality = FilterQuality.low;

  void _cell(Canvas canvas, int index, int offset) {
    final latest = _latest!;
    final at = index * _stride + offset;
    final p = latest.places;
    if (p[at + 2] <= 0) return;
    canvas.drawImageRect(
      latest.image,
      Rect.fromLTWH(p[at], p[at + 1], p[at + 2], p[at + 3]),
      Rect.fromLTWH(p[at + 4], p[at + 5], p[at + 6], p[at + 7]),
      _paint,
    );
  }

  Iterable<int> _order(bool Function(SceneModelKind) take) {
    final order = [
      for (var i = 0; i < _poses.length; i++)
        if (take(_poses[i].kind)) i,
    ]..sort((a, b) => _poses[b].z.compareTo(_poses[a].z));
    return order;
  }

  /// Gulls, on a canvas in plate coordinates.
  void paintSky(Canvas canvas) {
    if (_latest == null) return;
    for (final i in _order((kind) => kind == SceneModelKind.gull)) {
      _cell(canvas, i, 0);
    }
  }

  /// Wakes and mirror images inside [lake], then hulls and ducks from far to
  /// near, on a canvas in plate coordinates.
  void paintWater(Canvas canvas, Path lake) {
    if (_latest == null) return;
    final order = _order((kind) => kind != SceneModelKind.gull);
    canvas.save();
    canvas.clipPath(lake);
    for (final i in order) {
      _cell(canvas, i, 8);
    }
    canvas.restore();
    for (final i in order) {
      _cell(canvas, i, 0);
    }
  }

  /// Lamps of the boats in the latest picture, in plate coordinates: where
  /// each burns, the waterline below it and the plate pixels per metre there.
  List<(Offset lamp, double water, double scale)> lamps(SceneCamera camera) {
    if (_latest == null) return const [];
    final eye = camera.depth / camera.focal;
    return [
      for (final p in _poses)
        if (p.kind.boat)
          for (final (along, up)
              in p.kind == SceneModelKind.sail
                  ? const [(.4, 2.6)]
                  : const [(-1.6, 2.3), (1.8, 2.3)])
            () {
              final x = p.x + math.cos(p.heading) * along * p.size;
              final z = p.z + math.sin(p.heading) * along * p.size;
              final scale = camera.scaleAt(z);
              return (
                Offset(
                  camera.centre + x * scale,
                  camera.horizon - (p.y + up * p.size - eye) * scale,
                ),
                camera.horizon + eye * scale,
                scale,
              );
            }(),
    ];
  }

  void dispose() {
    _latest?.image.dispose();
    _latest = null;
    for (final image in _retired) {
      image.dispose();
    }
    _retired.clear();
  }
}
