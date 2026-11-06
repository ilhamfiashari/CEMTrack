import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

enum AuthLandscapeScene { roadside, resetLake }

/// All world objects use the photograph's coordinates, including on a cropped
/// phone viewport. A duck can never drift onto the road after a resize.
class AuthLandscapeGeometry {
  static const referenceSize = Size(1555, 1011);
  static const tailpipe = Offset(1448, 883);
  static const dayAsset = 'assets/images/auth_lakeside_day.webp';
  static const nightAsset = 'assets/images/auth_lakeside_night.webp';
  static const cloudAsset = 'assets/images/auth_cloud.png';
  static const duckAsset = 'assets/images/auth_mallards.png';

  static String dayFor(AuthLandscapeScene scene) =>
      scene == AuthLandscapeScene.resetLake
      ? 'assets/images/reset_lakeside_day.webp'
      : dayAsset;
  static String nightFor(AuthLandscapeScene scene) =>
      scene == AuthLandscapeScene.resetLake
      ? 'assets/images/reset_lakeside_night.webp'
      : nightAsset;

  static Path lakeFor(AuthLandscapeScene scene) {
    if (scene == AuthLandscapeScene.roadside) return lakeMask;
    return _resetLakeMask;
  }

  static final Path _resetLakeMask = Path()
    ..moveTo(0, 700)
    ..lineTo(1555, 700)
    ..lineTo(1555, 795)
    ..lineTo(1460, 800)
    ..lineTo(1430, 930)
    ..lineTo(1210, 1011)
    ..lineTo(805, 1011)
    ..lineTo(700, 945)
    ..lineTo(540, 905)
    ..lineTo(430, 836)
    ..lineTo(300, 794)
    ..lineTo(180, 760)
    ..lineTo(0, 720)
    ..close();

  /// Excludes the foreground shrubs and the road from wakes and water glints.
  static Path get lakeMask => Path()
    ..moveTo(0, 691)
    ..lineTo(470, 676)
    ..lineTo(1000, 709)
    ..lineTo(1260, 756)
    ..lineTo(1190, 797)
    ..lineTo(1040, 815)
    ..lineTo(870, 820)
    ..lineTo(760, 844)
    ..lineTo(650, 820)
    ..lineTo(540, 782)
    ..lineTo(455, 804)
    ..lineTo(407, 883)
    ..lineTo(290, 921)
    ..lineTo(0, 937)
    ..close();

  /// The canopy mask is shared by full and lightweight rendering paths.
  static Path skyMaskFor(Rect rect) {
    return Path()
      ..moveTo(rect.left, rect.top)
      ..lineTo(rect.left + rect.width * .40, rect.top)
      ..cubicTo(
        rect.left + rect.width * .47,
        rect.top + rect.height * .07,
        rect.left + rect.width * .57,
        rect.top + rect.height * .12,
        rect.left + rect.width * .60,
        rect.top + rect.height * .23,
      )
      ..cubicTo(
        rect.left + rect.width * .62,
        rect.top + rect.height * .31,
        rect.left + rect.width * .50,
        rect.top + rect.height * .38,
        rect.left + rect.width * .55,
        rect.top + rect.height * .44,
      )
      ..quadraticBezierTo(
        rect.left + rect.width * .57,
        rect.top + rect.height * .49,
        rect.left + rect.width * .68,
        rect.top + rect.height * .50,
      )
      ..lineTo(rect.left, rect.top + rect.height * .55)
      ..close();
  }

  static Future<ui.Image> prepareSkyMask() async {
    const scale = .5;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(scale);
    canvas.drawPath(
      skyMaskFor(Offset.zero & referenceSize),
      Paint()
        ..color = Colors.white
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(
        (referenceSize.width * .74 * scale).ceil(),
        (referenceSize.height * .57 * scale).ceil(),
      );
    } finally {
      picture.dispose();
    }
  }

  static Rect imageRect(Size viewport, Alignment alignment) {
    final scale = math.max(
      viewport.width / referenceSize.width,
      viewport.height / referenceSize.height,
    );
    final width = referenceSize.width * scale;
    final height = referenceSize.height * scale;
    return Rect.fromLTWH(
      (viewport.width - width) * (alignment.x + 1) / 2,
      (viewport.height - height) * (alignment.y + 1) / 2,
      width,
      height,
    );
  }
}

class AuthSceneMotion {
  /// Weather directions describe where wind comes FROM. A west wind (270°)
  /// carries everything east, which is right on this canvas.
  static double horizontalWindVelocity({
    required double speed,
    required double peak,
    required double direction,
    required double gust,
  }) {
    final horizontal = -math.sin(direction * math.pi / 180);
    if (horizontal.abs() < 1e-6) return 0;
    return (12 + speed * 3.5 + math.max(0, peak - speed) * gust * 5) *
        horizontal;
  }

  static double leafDrift(double wind, double depth, double phase) =>
      wind * depth * 3.2 + math.sin(wind * .025 + phase) * (3 + depth * 3);

  static double gustAt(double time) {
    final swell = .5 + .5 * math.sin(time * .55 - .3);
    return .22 +
        .63 * swell * swell +
        .15 * (.5 + .5 * math.sin(time * 1.07 + 1.1));
  }
}

class AuthDuckPose {
  const AuthDuckPose(this.center, this.scale, this.velocity);
  final Offset center;
  final double scale;
  final double velocity;
  double get direction => velocity >= 0 ? 1 : -1;
}

/// Separate swimming lanes stay inside open water. Phase, speed and depth vary
/// across the school, so some ducks turn while others pass in the opposite way.
class AuthDuckSchool {
  static const count = 10;
  static int countFor(AuthLandscapeScene scene) =>
      scene == AuthLandscapeScene.resetLake ? 6 : count;
  static const _resetLanes = [
    (710.0, 95.0, 806.0, .94, .17),
    (740.0, 100.0, 845.0, 1.08, .18),
    (790.0, 90.0, 885.0, 1.20, .19),
    (930.0, 100.0, 872.0, 1.00, .15),
    (1100.0, 105.0, 905.0, 1.12, .17),
    (1260.0, 75.0, 871.0, .86, .19),
  ];
  static const _lanes = [
    (260.0, 90.0, 842.0, 1.14, .18),
    (270.0, 70.0, 866.0, 1.05, .20),
    (290.0, 65.0, 885.0, 1.22, .21),
    (350.0, 40.0, 854.0, .88, .23),
    (665.0, 65.0, 792.0, .85, .20),
    (744.0, 60.0, 806.0, .91, .19),
    (818.0, 55.0, 810.0, .76, .21),
    (888.0, 35.0, 764.0, .72, .22),
    (895.0, 35.0, 782.0, .78, .20),
    (905.0, 30.0, 799.0, .80, .23),
  ];

  static AuthDuckPose poseAt(
    int index,
    double time, {
    AuthLandscapeScene scene = AuthLandscapeScene.roadside,
  }) {
    final (center, range, waterline, scale, rate) =
        (scene == AuthLandscapeScene.resetLake ? _resetLanes : _lanes)[index];
    final phase = time * rate + index * 2.399;
    return AuthDuckPose(
      Offset(
        center + math.sin(phase) * range,
        waterline +
            math.sin(phase * 1.3 + index) * 2.1 +
            math.sin(time * 2.4 + index * 1.7) * .6,
      ),
      scale,
      math.cos(phase) * range * rate,
    );
  }
}

/// Texture deformation gives the cloud bank changing wispy edges instead of
/// translating a rigid cutout. All cells retain the sprite's original alpha.
class LivingCloudMesh {
  /// Feather the alpha texture once at load time. Per-frame image filters on
  /// each cloud otherwise create expensive offscreen passes on mobile WebKit.
  static Future<ui.Image> prepareTexture(ui.Image source) async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawImage(
      source,
      Offset.zero,
      Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: 2, sigmaY: 2),
    );
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(source.width, source.height);
    } finally {
      picture.dispose();
    }
  }

  final int columns;
  final int rows;
  late final Float32List _positions = Float32List(
    (columns + 1) * (rows + 1) * 2,
  );
  late final Float32List _texture = Float32List((columns + 1) * (rows + 1) * 2);
  late final Uint16List _indices = Uint16List(columns * rows * 6);

  LivingCloudMesh({this.columns = 16, this.rows = 8}) {
    var offset = 0;
    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        final a = row * (columns + 1) + column;
        for (final index in [
          a,
          a + 1,
          a + columns + 1,
          a + 1,
          a + columns + 2,
          a + columns + 1,
        ]) {
          _indices[offset++] = index;
        }
      }
    }
  }

  void paint(
    Canvas canvas,
    ui.Image image,
    Rect rect,
    double time,
    double phase,
    Color tint,
    double opacity, {
    bool mirrored = false,
  }) {
    for (var row = 0; row <= rows; row++) {
      final v = row / rows;
      for (var column = 0; column <= columns; column++) {
        final u = column / columns;
        final i = (row * (columns + 1) + column) * 2;
        final envelope = math.sin(u * math.pi) * math.sin(v * math.pi);
        _positions[i] =
            rect.left +
            (u + math.sin(time * .27 + v * 7 + phase) * .030 * envelope) *
                rect.width;
        _positions[i + 1] =
            rect.top +
            (v + math.sin(time * .31 + u * 8 + phase) * .045 * envelope) *
                rect.height;
        _texture[i] = (mirrored ? 1 - u : u) * image.width;
        _texture[i + 1] = v * image.height;
      }
    }
    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      _positions,
      textureCoordinates: _texture,
      indices: _indices,
    );
    canvas.drawVertices(
      vertices,
      BlendMode.srcOver,
      Paint()
        ..shader = ui.ImageShader(
          image,
          TileMode.clamp,
          TileMode.clamp,
          LivingLandscapeMesh._identity,
        )
        ..colorFilter = ColorFilter.mode(
          tint.withValues(alpha: opacity),
          BlendMode.modulate,
        )
        // The texture is feathered once at load time. Do not antialias
        // internal triangle edges separately:
        // translucent triangles would reveal the mesh as fine seams.
        ..isAntiAlias = false
        ..filterQuality = FilterQuality.high,
    );
    vertices.dispose();
  }
}

/// A fixed mesh samples the actual photograph. Only foliage and water deform;
/// the city, shoreline, road and car stay anchored. No extra painted tree is
/// placed on top of a static tree, and no per-frame widget layout is needed.
class LivingLandscapeMesh {
  final int columns;
  final int rows;
  late final Float32List _positions = Float32List(
    (columns + 1) * (rows + 1) * 2,
  );
  late final Float32List _texture = Float32List((columns + 1) * (rows + 1) * 2);
  late final Uint16List _indices = Uint16List(columns * rows * 6);
  static final _identity = Float64List.fromList([
    1,
    0,
    0,
    0,
    0,
    1,
    0,
    0,
    0,
    0,
    1,
    0,
    0,
    0,
    0,
    1,
  ]);

  LivingLandscapeMesh({this.columns = 60, this.rows = 48}) {
    var offset = 0;
    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        final a = row * (columns + 1) + column;
        for (final index in [
          a,
          a + 1,
          a + columns + 1,
          a + 1,
          a + columns + 2,
          a + columns + 1,
        ]) {
          _indices[offset++] = index;
        }
      }
    }
  }

  static double _smooth(double from, double to, double value) {
    final t = ((value - from) / (to - from)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  void paint(
    Canvas canvas,
    Size size,
    ui.Image image,
    Alignment alignment,
    double time,
    double wind,
    bool animate, {
    AuthLandscapeScene scene = AuthLandscapeScene.roadside,
  }) {
    final rect = AuthLandscapeGeometry.imageRect(size, alignment);
    canvas.save();
    canvas.translate(rect.left, rect.top);
    canvas.scale(rect.width / image.width, rect.height / image.height);
    for (var row = 0; row <= rows; row++) {
      final v = row / rows;
      for (var column = 0; column <= columns; column++) {
        final u = column / columns;
        final i = (row * (columns + 1) + column) * 2;
        _positions[i] = u * image.width;
        _positions[i + 1] = v * image.height;
        // Two regions follow the real canopy silhouette; the trunk is still.
        final reset = scene == AuthLandscapeScene.resetLake;
        final canopy = reset
            ? _smooth(.30, .62, u) * (1 - _smooth(.14, .33, v))
            : _smooth(.37, .68, u) * (1 - _smooth(.16, .49, v));
        final branch = reset
            ? _smooth(.83, 1, u) * (1 - _smooth(.23, .37, v))
            : _smooth(.54, .83, u) *
                  _smooth(.19, .29, v) *
                  (1 - _smooth(.40, .58, v));
        final vegetationEdge = 2.73 - v * 2.25;
        final foreground = reset
            ? _smooth(.79, .98, v) * (1 - _smooth(.19, .32, u)) +
                  _smooth(.86, 1, v) * _smooth(.82, 1, u)
            : _smooth(.83, 1, v) *
                  (1 - _smooth(vegetationEdge - .05, vegetationEdge + .03, u));
        final foliage = math.max(canopy, branch) + foreground * .65;
        final breeze =
            (1 + wind.clamp(0, 24) * .11) *
            (.8 + AuthSceneMotion.gustAt(time) * .7);
        final dx =
            (math.sin(time * .83 + u * 11 + v * 5) * 3.4 +
                math.sin(time * 1.71 + v * 19) * 1.1) *
            foliage *
            breeze;
        final dy = math.sin(time * 1.05 + u * 15) * foliage * breeze * 1.7;
        final lake = reset
            ? _smooth(.685, .72, v) *
                  _smooth((v - .68) * 1.8 - .025, (v - .68) * 1.8 + .025, u) *
                  (1 - _smooth(.88, .99, u) * _smooth(.80, .98, v))
            : _smooth(.665 + u * .035, .705 + u * .035, v) *
                  (1 - _smooth(.86 - u * .055, .92 - u * .055, v)) *
                  (1 - _smooth(.69, .82, u));
        final waveX =
            (math.sin(v * 180 - time * 2.1 + u * 12) * 3.2 +
                math.sin(u * 65 + v * 70 + time * 1.3) * 1.1) *
            lake;
        final waveY = math.sin(u * 90 + time * 1.6 + v * 60) * lake * 1.15;
        _texture[i] = u * image.width + (animate ? dx + waveX : 0);
        _texture[i + 1] = v * image.height + (animate ? dy + waveY : 0);
      }
    }
    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      _positions,
      textureCoordinates: _texture,
      indices: _indices,
    );
    canvas.drawVertices(
      vertices,
      BlendMode.srcOver,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..shader = ui.ImageShader(
          image,
          TileMode.clamp,
          TileMode.clamp,
          _identity,
        ),
    );
    vertices.dispose();
    canvas.restore();
  }
}
