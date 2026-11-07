import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../living_landscape.dart';

/// The photographed canopy with its sky erased, baked once per plate image.
///
/// Drawn over the sky layer, it hides sun, clouds and birds behind the tree
/// without a per-frame `saveLayer`: its alpha is the inverse of the feathered
/// sky mask, so the result equals the old `dstIn` composite.
abstract final class CanopyCutout {
  /// The cutout covers this top-left fraction of the plate. The sky mask
  /// never reaches beyond it.
  static const widthFraction = .74;
  static const heightFraction = .57;

  /// Feather of the sky edge in reference pixels.
  static const feather = 16.0;

  /// The cutout's area on a canvas where the plate covers [plateRect].
  static Rect region(Rect plateRect) => Rect.fromLTWH(
    plateRect.left,
    plateRect.top,
    plateRect.width * widthFraction,
    plateRect.height * heightFraction,
  );

  /// Copies the top-left region of [plate] and erases the sky with the
  /// blurred [AuthLandscapeGeometry.skyMaskFor] path. The blur runs here,
  /// once, never per frame.
  static Future<ui.Image> bake(
    ui.Image plate, {
    Size reference = AuthLandscapeGeometry.referenceSize,
  }) async {
    final width = (plate.width * widthFraction).ceil();
    final height = (plate.height * heightFraction).ceil();
    final area = Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawImageRect(plate, area, area, Paint());
    // The mask is drawn in reference coordinates, so the feather is the same
    // on every plate resolution.
    canvas.scale(
      plate.width / reference.width,
      plate.height / reference.height,
    );
    canvas.drawPath(
      AuthLandscapeGeometry.skyMaskFor(Offset.zero & reference),
      Paint()
        ..blendMode = BlendMode.dstOut
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, feather),
    );
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(width, height);
    } finally {
      picture.dispose();
    }
  }
}
