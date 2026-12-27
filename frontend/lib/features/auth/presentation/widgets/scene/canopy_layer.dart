import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../living_landscape.dart';
import 'canopy_cutout.dart';
import 'scene_layers.dart';
import 'scene_wind.dart';

/// Swaying foliage of the photographic plates. The baked [CanopyCutout] is
/// drawn over the sky layer so sky objects pass behind the tree; two opaque
/// strips of the plate carry the canopy beyond the cutout and the foreground
/// shrubs. Each is a coarse mesh whose border never moves, so it meets the
/// static plate without seams. Lite and still draw the cutout as one image.
class CanopyLayerPainter extends SceneLayerPainter {
  CanopyLayerPainter(super.frame, {required this.plate, required this.cutout});

  final ui.Image plate;

  /// Null while the cutout is baking; the layer then draws nothing and the
  /// plate below shows the tree.
  final ui.Image? cutout;

  /// The cutout's area in plate fractions.
  static const cutoutRegion = Rect.fromLTWH(
    0,
    0,
    CanopyCutout.widthFraction,
    CanopyCutout.heightFraction,
  );

  /// Opaque plate strips (plate fractions) with foliage outside the cutout:
  /// the canopy right of it and the bottom foreground shrubs.
  static List<Rect> strips(AuthLandscapeScene scene) => switch (scene) {
    AuthLandscapeScene.resetLake => const [
      Rect.fromLTRB(CanopyCutout.widthFraction, 0, 1, .40),
      Rect.fromLTRB(0, .78, 1, 1),
    ],
    _ => const [
      Rect.fromLTRB(CanopyCutout.widthFraction, 0, 1, .60),
      Rect.fromLTRB(0, .80, .93, 1),
    ],
  };

  static final Float64List _identity = Float64List.fromList([
    1, 0, 0, 0, //
    0, 1, 0, 0,
    0, 0, 1, 0,
    0, 0, 0, 1,
  ]);
  static final Map<(int, int), Uint16List> _indexCache = {};

  /// One mesh shader per image, shared by every painter instance (a new
  /// painter is built on each rebuild); it lives as long as its image.
  static final _shaders = Expando<ui.ImageShader>();

  @override
  void paintLayer(Canvas canvas, Size size) {
    final cut = cutout;
    if (!photographic || scene == AuthLandscapeScene.ecoCity || cut == null) {
      return;
    }
    final rect = frame.imageRect(size);
    final tier = frame.tier;
    final columns = tier.canopyColumns;
    final rows = tier.canopyRows;
    // The cutout spans whole plate pixels, a hair beyond the 74% x 57% bound.
    final region = Rect.fromLTWH(
      0,
      0,
      cut.width / plate.width,
      cut.height / plate.height,
    );
    if (!animate || columns == 0 || rows == 0) {
      canvas.drawImageRect(
        cut,
        Rect.fromLTWH(0, 0, cut.width.toDouble(), cut.height.toDouble()),
        Rect.fromLTWH(
          rect.left,
          rect.top,
          rect.width * region.width,
          rect.height * region.height,
        ),
        frame.tintPaint(Paint()..filterQuality = FilterQuality.medium),
      );
      return;
    }
    _mesh(canvas, rect, cut, region, columns, rows);
    // Strips use the cutout's cell size so the whole tree moves alike.
    final cellU = region.width / columns;
    final cellV = region.height / rows;
    for (final strip in strips(scene)) {
      _mesh(
        canvas,
        rect,
        plate,
        strip,
        math.max(2, (strip.width / cellU).round()),
        math.max(2, (strip.height / cellV).round()),
      );
    }
  }

  /// Draws [region] (plate fractions) of [image] through a [columns] x [rows]
  /// mesh. [image] is the plate or the cutout; both share plate pixel
  /// coordinates because the cutout starts at the plate's top-left corner.
  void _mesh(
    Canvas canvas,
    Rect rect,
    ui.Image image,
    Rect region,
    int columns,
    int rows,
  ) {
    final offsets = displacements(
      columns: columns,
      rows: rows,
      t: clock.sway,
      gust: clock.gust,
      force: clock.force,
      scene: scene,
      region: region,
    );
    final reference = frame.descriptor.referenceSize;
    final sx = rect.width / reference.width;
    final sy = rect.height / reference.height;
    final positions = Float32List(offsets.length * 2);
    final texture = Float32List(offsets.length * 2);
    for (var row = 0; row <= rows; row++) {
      final v = region.top + region.height * row / rows;
      for (var column = 0; column <= columns; column++) {
        final u = region.left + region.width * column / columns;
        final k = row * (columns + 1) + column;
        final d = offsets[k];
        positions[k * 2] = rect.left + u * rect.width + d.dx * sx;
        positions[k * 2 + 1] = rect.top + v * rect.height + d.dy * sy;
        texture[k * 2] = u * plate.width;
        texture[k * 2 + 1] = v * plate.height;
      }
    }
    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      positions,
      textureCoordinates: texture,
      indices: _indices(columns, rows),
    );
    canvas.drawVertices(
      vertices,
      BlendMode.srcOver,
      frame.tintPaint(Paint())
        ..shader = _shaders[image] ??= ui.ImageShader(
          image,
          TileMode.clamp,
          TileMode.clamp,
          _identity,
        )
        // Shared triangle edges must not be antialiased separately, or the
        // mesh shows as fine seams.
        ..isAntiAlias = false
        ..filterQuality = FilterQuality.medium,
    );
    vertices.dispose();
  }

  static Uint16List _indices(int columns, int rows) =>
      _indexCache.putIfAbsent((columns, rows), () {
        final indices = Uint16List(columns * rows * 6);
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
              indices[offset++] = index;
            }
          }
        }
        return indices;
      });

  /// Vertex displacements in reference pixels, row-major, for a
  /// [columns] x [rows] mesh over [region] (plate fractions). The outer ring
  /// is always [Offset.zero].
  @visibleForTesting
  static List<Offset> displacements({
    required int columns,
    required int rows,
    required double t,
    required double gust,
    double force = 0,
    AuthLandscapeScene scene = AuthLandscapeScene.roadside,
    Rect region = cutoutRegion,
  }) => [
    for (var row = 0; row <= rows; row++)
      for (var column = 0; column <= columns; column++)
        if (row == 0 || row == rows || column == 0 || column == columns)
          Offset.zero
        else
          displacementAt(
            scene,
            region.left + region.width * column / columns,
            region.top + region.height * row / rows,
            t,
            gust,
            force,
          ),
  ];

  /// How far the swaying foliage at plate fraction ([u], [v]) has moved, in
  /// reference pixels. Mesh vertices take this value; the tree-edge leaves
  /// of the particle layer ride on it so they stay on their branch.
  static Offset displacementAt(
    AuthLandscapeScene scene,
    double u,
    double v,
    double t,
    double gust, [
    double force = 0,
  ]) {
    final weight = foliageWeight(scene, u, v);
    if (weight == 0) return Offset.zero;
    // [force] turns the breeze into a gale: wider swings, harder flutter and
    // branches that are pushed over and spring back with every gust.
    final breeze = (.8 + gust * .7) * weight * (1 + force * 1.3);
    final phase = _phase(u, v);
    // A slow branch sway shared by neighbours, a fast leaf flutter whose
    // phase differs per vertex, and a downwind lean that grows in a gust.
    final sway = math.sin(t * .83 + u * 11 + v * 5) * 3.4;
    final flutter = math.sin(t * 4.1 + phase) * 1.2 * gust * (1 + force * 1.6);
    final lean = gust * (1.4 + force * 4.5);
    final dx = SceneWind.direction * (sway + flutter + lean) * breeze;
    final dy =
        (math.sin(t * 1.05 + u * 15) * 1.1 +
            math.sin(t * 3.6 + phase * 1.3) * .7 * gust * (1 + force * 1.6) +
            lean * SceneWind.slope) *
        breeze;
    return Offset(dx, dy);
  }

  /// A per-vertex phase in 0..2π that looks random but never changes.
  static double _phase(double u, double v) {
    final h = math.sin(u * 127.1 + v * 311.7) * 43758.5453;
    return (h - h.floorToDouble()) * math.pi * 2;
  }

  static double _smooth(double from, double to, double value) {
    final t = ((value - from) / (to - from)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  /// How much the photo moves at plate fraction ([u], [v]): the canopy, its
  /// side branch and the foreground shrubs, following the photographed
  /// silhouettes. Trunk, city, shore and road stay at zero.
  static double foliageWeight(AuthLandscapeScene scene, double u, double v) {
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
    return math.max(canopy, branch) + foreground * .65;
  }

  @override
  bool shouldRepaint(CanopyLayerPainter oldDelegate) =>
      super.shouldRepaint(oldDelegate) ||
      oldDelegate.plate != plate ||
      oldDelegate.cutout != cutout;
}
