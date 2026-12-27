import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'scene_noise.dart';

/// Every soft or detailed shape of the auth scene, rasterised once per
/// process. Per-frame painting only draws these images, so no blur or
/// gradient is evaluated while the scene animates. Blur is used here and
/// nowhere else. Images are shared for the life of the process and are never
/// disposed.
class SceneSprites {
  SceneSprites._({
    required this.leafAtlas,
    required this.glow,
    required this.moon,
    required this.moonGlow,
    required this.rippleTile,
    required this.glint,
    required this.wake,
    required this.streak,
    required this.rain,
    required this.cloud,
    required this.shadow,
  });

  /// 192 x (64 * [leafFlipStages]): three 64x64 leaf shapes across, each
  /// squashed sideways a little more per row, with a neutral tint so
  /// `drawAtlas` colours can modulate them. `drawAtlas` scales uniformly,
  /// so a tumbling leaf turning edge-on picks a squashed row instead.
  final ui.Image leafAtlas;

  /// 64x64 radial white to transparent.
  final ui.Image glow;

  /// 256x256 lunar disc, transparent outside the disc.
  final ui.Image moon;

  /// 256x256 radial halo for the moon.
  final ui.Image moonGlow;

  /// 256x128 water texture that tiles on both axes.
  final ui.Image rippleTile;

  /// 32x8 soft oval highlight.
  final ui.Image glint;

  /// 96x24 soft elliptical ring.
  final ui.Image wake;

  /// 256x8 tapered white stroke.
  final ui.Image streak;

  /// 8x96 falling drop: clear at the top, bright at the bottom, soft sides.
  final ui.Image rain;

  /// 512x128 vector cumulus, white at the top to pale blue-grey below.
  final ui.Image cloud;

  /// 128x64 soft ellipse.
  final ui.Image shadow;

  static Future<SceneSprites>? _shared;

  /// Replaces the bake in tests, e.g. with one that fails.
  @visibleForTesting
  static Future<SceneSprites> Function()? debugBake;

  /// Replaces `decodeImageFromPixels` for the ripple tile in tests, e.g.
  /// with one that never calls back.
  @visibleForTesting
  static void Function(
    Uint8List pixels,
    int width,
    int height,
    ui.PixelFormat format,
    ui.ImageDecoderCallback callback,
  )?
  debugDecodePixels;

  /// How long the ripple tile decode may take before the bake fails.
  @visibleForTesting
  static Duration rippleDecodeTimeout = const Duration(seconds: 10);

  /// Forgets the cached sprites, so the next [shared] bakes again.
  @visibleForTesting
  static void debugReset() => _shared = null;

  /// Bakes on first use and caches the future for the rest of the process.
  /// A failed bake is not cached: the error reaches every caller waiting on
  /// it, and the next call bakes again.
  static Future<SceneSprites> shared() =>
      _shared ??= (debugBake ?? _bake)().then(
        (sprites) => sprites,
        onError: (Object error, StackTrace stack) {
          _shared = null;
          Error.throwWithStackTrace(error, stack);
        },
      );

  /// Rows of [leafAtlas]: the leaf turned 0°, 15°, ... 90° about its long
  /// axis (the last row keeps 9% of its width, never a hairline).
  static const leafFlipStages = 7;

  /// Pixels per unit of the leaf outline (which spans -1..1 lengthwise) in
  /// [leafAtlas], before the per-shape stretch.
  static const leafUnit = 27.0;

  static const _leafWidths = [1.0, 1.22, .82];
  static const _leafBends = [0.0, .06, -.10];

  /// Source rectangle of leaf shape [index] (0..2) inside [leafAtlas],
  /// squashed to [flipStage] (0 = face on).
  static Rect leafCell(int index, [int flipStage = 0]) {
    assert(index >= 0 && index < 3);
    assert(flipStage >= 0 && flipStage < leafFlipStages);
    return Rect.fromLTWH(index * 64.0, flipStage * 64.0, 64, 64);
  }

  /// The row of [leafAtlas] closest to a leaf whose width is scaled by
  /// [width] (the cosine of its turn; the sign only says which face shows).
  /// Rows are even steps of the turn angle, so a steady tumble steps evenly.
  static int leafFlipStage(double width) {
    final angle = math.acos(width.abs().clamp(0.0, 1.0));
    return (angle / (math.pi / 2) * (leafFlipStages - 1)).round();
  }

  /// The stem end of leaf shape [index], in cell coordinates. The leaf
  /// points up in its cell, so a leaf hanging from a twig is turned by π.
  static Offset leafStem(int index) =>
      Offset(32, 32 + leafUnit * (1 + _leafBends[index].abs()));

  static const _tau = math.pi * 2;

  static Future<SceneSprites> _bake() async {
    final leafAtlas = await _picture(192, 64 * leafFlipStages, _paintLeafAtlas);
    final glow = await _picture(
      64,
      64,
      (c) => _radial(c, 64, const [1, .38, 0], const [0, .4, 1]),
    );
    final moon = await _picture(256, 256, _paintMoon);
    final moonGlow = await _picture(
      256,
      256,
      (c) => _radial(c, 256, const [1, .42, 0], const [0, .32, 1]),
    );
    final rippleTile = await _rippleTile();
    final glint = await _picture(32, 8, (c) {
      c.drawOval(
        const Rect.fromLTWH(5, 2, 22, 4),
        Paint()
          ..color = const Color(0xFFFFFFFF)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
      );
    });
    final wake = await _picture(96, 24, (c) {
      c.drawOval(
        const Rect.fromLTWH(9, 6, 78, 12),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8
          ..color = const Color(0xFFFFFFFF)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
      );
    });
    final streak = await _picture(256, 8, (c) {
      final path = Path()
        ..moveTo(0, 4)
        ..quadraticBezierTo(150, 0, 256, 3)
        ..lineTo(256, 5)
        ..quadraticBezierTo(150, 8, 0, 4)
        ..close();
      c.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            const Offset(256, 0),
            const [Color(0x00FFFFFF), Color(0xFFFFFFFF)],
          ),
      );
    });
    final rain = await _picture(8, 96, (c) {
      final path = Path()
        ..moveTo(4, 2)
        ..quadraticBezierTo(5.6, 60, 5.3, 91)
        ..quadraticBezierTo(4, 95, 2.7, 91)
        ..quadraticBezierTo(2.4, 60, 4, 2)
        ..close();
      c.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, 2),
            const Offset(0, 95),
            const [Color(0x00FFFFFF), Color(0x99FFFFFF), Color(0xFFFFFFFF)],
            const [0, .6, 1],
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .7),
      );
    });
    final cloud = await _picture(512, 128, _paintCloud);
    final shadow = await _picture(128, 64, (c) {
      c.drawOval(
        const Rect.fromLTWH(18, 14, 92, 36),
        Paint()
          ..color = const Color(0xFF000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    });
    return SceneSprites._(
      leafAtlas: leafAtlas,
      glow: glow,
      moon: moon,
      moonGlow: moonGlow,
      rippleTile: rippleTile,
      glint: glint,
      wake: wake,
      streak: streak,
      rain: rain,
      cloud: cloud,
      shadow: shadow,
    );
  }

  static Future<ui.Image> _picture(
    int width,
    int height,
    void Function(Canvas canvas) draw,
  ) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    );
    draw(canvas);
    final picture = recorder.endRecording();
    return picture.toImage(width, height).whenComplete(picture.dispose);
  }

  static void _radial(
    Canvas canvas,
    double side,
    List<double> alphas,
    List<double> stops,
  ) {
    final c = Offset(side / 2, side / 2);
    canvas.drawCircle(
      c,
      side / 2,
      Paint()
        ..shader = ui.Gradient.radial(c, side / 2, [
          for (final a in alphas) Color.fromRGBO(255, 255, 255, a),
        ], stops),
    );
  }

  // Same leaf outline and vein layout as the former per-frame leaf, with a
  // grey ramp in place of the green one so atlas colours tint it.
  static final _leaf = Path()
    ..moveTo(0, -1)
    ..cubicTo(.62, -.68, .72, .20, 0, 1)
    ..cubicTo(-.52, .35, -.57, -.48, 0, -1)
    ..close();

  static void _paintLeafAtlas(Canvas canvas) {
    // Three silhouettes across: plain, broad, and a slightly bent narrow
    // leaf. Down the rows each turns further edge-on.
    for (var stage = 0; stage < leafFlipStages; stage++) {
      final turn = stage / (leafFlipStages - 1) * math.pi / 2;
      final squash = math.max(.09, math.cos(turn));
      for (var i = 0; i < 3; i++) {
        _paintLeaf(canvas, leafCell(i, stage), i, squash);
      }
    }
  }

  /// Leaf shape [i] in [cell], its width scaled by [squash].
  static void _paintLeaf(Canvas canvas, Rect cell, int i, double squash) {
    canvas.save();
    canvas.translate(cell.center.dx, cell.center.dy);
    canvas.scale(
      leafUnit * _leafWidths[i] * squash,
      leafUnit * (1 + _leafBends[i].abs()),
    );
    canvas.drawPath(
      _leaf,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(-.5, -.6),
          const Offset(.5, .8),
          const [Color(0xFFFFFFFF), Color(0xFFCFCFCF), Color(0xFF9A9A9A)],
          const [0, .5, 1],
        ),
    );
    final veins = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = .06
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(0, -.92)
        ..quadraticBezierTo(.10 + _leafBends[i], 0, -.03, 1.16),
      veins,
    );
    for (final v in const [-.48, -.16, .18, .45]) {
      canvas.drawLine(Offset(0, v), Offset(.30, v - .23), veins);
      canvas.drawLine(Offset(0, v), Offset(-.28, v - .23), veins);
    }
    canvas.restore();
  }

  static void _paintMoon(Canvas canvas) {
    const visible = 1.0;
    canvas.translate(128, 128);
    canvas.scale(128);
    canvas.clipPath(Path()..addOval(const Rect.fromLTWH(-1, -1, 2, 2)));
    canvas.drawCircle(
      Offset.zero,
      1,
      Paint()
        ..shader = ui.Gradient.radial(const Offset(-.3, -.3), 1.5, const [
          Color(0xFFDAE5F7),
          Color(0xFF9BAECF),
        ]),
    );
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
    final seeds = SceneNoise.seeds;
    for (var i = 0; i < 90; i++) {
      final seed = seeds[80 + i];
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
              (.16 + seeds[ray][0] * .31);
      canvas.drawLine(
        impact,
        end,
        Paint()
          ..strokeWidth = .007
          ..shader = ui.Gradient.linear(impact, end, [
            const Color(0xFFFFF9E7).withValues(alpha: visible * .28),
            const Color(0x00000000),
          ]),
      );
    }
    canvas.drawCircle(
      impact,
      .042,
      Paint()..color = const Color(0xFFF4F0DC).withValues(alpha: visible * .6),
    );
    // Limb darkening rounds the disc.
    canvas.drawCircle(
      Offset.zero,
      1,
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(-.28, -.24),
          1.38,
          [
            const Color(0x00000000),
            const Color(0xFF31445F).withValues(alpha: visible * .08),
            const Color(0xFF223650).withValues(alpha: visible * .46),
          ],
          const [0, .65, 1],
        ),
    );
  }

  // Union of lobes, as the former vector cloud, with its vertical gradient
  // and soft top light baked in. Shape 0 of the old family.
  static void _paintCloud(Canvas canvas) {
    var path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(.12, .48, .76, .38),
          const Radius.circular(.16),
        ),
      );
    for (var j = 0; j < 9; j++) {
      final noise = SceneNoise.seeds[120 + j];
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
    canvas.scale(512, 128);
    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, .12),
          const Offset(0, .98),
          const [Color(0xFFFFFFFF), Color(0xFFE6EEF3), Color(0xFFB4C6D3)],
          const [0, .46, 1],
        ),
    );
  }

  // Every term has an integer number of cycles across the tile, so opposite
  // edges are continuous. Crests are light, troughs dark.
  //
  // `rgba8888` raw pixels are read as premultiplied, and the crests store
  // full white with a low alpha (colour above alpha). Drawn `srcOver`, a
  // crest therefore adds light rather than blending towards white, and a
  // trough darkens: the tile behaves as additive light. That look was
  // approved by eye; do not "fix" the premultiplication without retuning.
  static Future<ui.Image> _rippleTile() {
    const w = 256, h = 128;
    final pixels = Uint8List(w * h * 4);
    for (var y = 0; y < h; y++) {
      final v = y / h;
      for (var x = 0; x < w; x++) {
        final u = x / w;
        final f =
            .5 * math.sin(_tau * (3 * u + v) + 1.1) +
            .3 * math.sin(_tau * (5 * u - 2 * v) + 2.3) +
            .2 * math.sin(_tau * (u + 3 * v) + .4);
        final o = (y * w + x) * 4;
        if (f >= 0) {
          pixels[o] = 255;
          pixels[o + 1] = 255;
          pixels[o + 2] = 255;
          pixels[o + 3] = (f * 150).round().clamp(0, 255);
        } else {
          pixels[o] = 16;
          pixels[o + 1] = 40;
          pixels[o + 2] = 58;
          pixels[o + 3] = (-f * 110).round().clamp(0, 255);
        }
      }
    }
    // `decodeImageFromPixels` on every platform: on the web it hands the
    // pixels to CanvasKit as premultiplied, which the look above depends on
    // (an `ImageDescriptor.raw` decode goes through a straight-alpha BMP
    // there and dims the crests). Its callback can silently never fire on
    // the web, so a timeout turns that into a failed bake, which [shared]
    // does not cache and retries.
    final done = Completer<ui.Image>();
    // The guard timer lives in the root zone: it is a plain timer in the
    // app, and a widget test's fake clock neither owns it nor reports it as
    // pending when a bake was first requested inside `testWidgets`.
    final guard = Zone.root.createTimer(rippleDecodeTimeout, () {
      if (done.isCompleted) return;
      done.completeError(
        TimeoutException(
          'SceneSprites: the ripple tile decode never called back',
          rippleDecodeTimeout,
        ),
      );
    });
    (debugDecodePixels ?? ui.decodeImageFromPixels)(
      pixels,
      w,
      h,
      ui.PixelFormat.rgba8888,
      (image) {
        if (done.isCompleted) {
          // Too late: the bake has already failed and will be retried.
          image.dispose();
          return;
        }
        guard.cancel();
        done.complete(image);
      },
    );
    return done.future;
  }
}
