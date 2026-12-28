import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'scene/scene_descriptor.dart';

enum AuthLandscapeScene { roadside, resetLake, ecoCity }

/// All world objects use the photograph's coordinates, including on a cropped
/// phone viewport. A duck can never drift onto the road after a resize.
class AuthLandscapeGeometry {
  static const referenceSize = Size(1555, 1011);
  static const tailpipe = Offset(1448, 883);

  /// The parked car of the roadside plate, at its right edge.
  static const car = Rect.fromLTRB(1420, 800, 1555, 910);
  static const dayAsset = 'assets/images/auth_lakeside_day.webp';
  static const nightAsset = 'assets/images/auth_lakeside_night.webp';
  static const cloudAsset = 'assets/images/auth_cloud.webp';
  static const duckAsset = 'assets/images/auth_mallards.png';

  /// What phones show instead of the moving scene: one frame of it, with the
  /// boats, ducks, birds and clouds (see tool/phone_stills_main.dart).
  static String pictureFor(AuthLandscapeScene scene, {required bool night}) {
    final name = scene == AuthLandscapeScene.resetLake ? 'reset' : 'roadside';
    return 'assets/images/phone_${name}_${night ? 'night' : 'day'}.webp';
  }

  /// Keeps the car at the right and the lake in sight where the room for the
  /// picture is taller or wider than the picture.
  static const pictureAlignment = Alignment(1, .6);

  static String dayFor(AuthLandscapeScene scene) =>
      AuthSceneDescriptor.of(scene).dayAsset;
  static String nightFor(AuthLandscapeScene scene) =>
      AuthSceneDescriptor.of(scene).nightAsset;

  static Path lakeFor(AuthLandscapeScene scene) =>
      AuthSceneDescriptor.of(scene).lake;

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

  /// The open sky over the canopy, in [rect]'s plate coordinates. The canopy
  /// cutout erases it from the plate once.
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

  static Rect imageRect(
    Size viewport,
    Alignment alignment, {
    Size reference = referenceSize,
  }) {
    final scale = math.max(
      viewport.width / reference.width,
      viewport.height / reference.height,
    );
    final width = reference.width * scale;
    final height = reference.height * scale;
    return Rect.fromLTWH(
      (viewport.width - width) * (alignment.x + 1) / 2,
      (viewport.height - height) * (alignment.y + 1) / 2,
      width,
      height,
    );
  }
}

class AuthSceneMotion {
  static double leafDrift(double wind, double depth, double phase) =>
      wind * depth * 3.2 + math.sin(wind * .025 + phase) * (3 + depth * 3);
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
  /// Ducks next to a boat have to look like ducks next to a boat.
  static const size = .66;
  static const count = 10;
  static int countFor(AuthLandscapeScene scene) =>
      AuthSceneDescriptor.of(scene).duckCount;
  static const _resetLanes = [
    (710.0, 95.0, 806.0, .94, .17),
    (740.0, 100.0, 845.0, 1.08, .18),
    (790.0, 90.0, 885.0, 1.20, .19),
    (965.0, 80.0, 862.0, 1.00, .15),
    (1100.0, 105.0, 905.0, 1.12, .17),
    (1260.0, 75.0, 871.0, .86, .19),
  ];
  static const _lanes = [
    (260.0, 90.0, 842.0, 1.14, .18),
    (270.0, 70.0, 866.0, 1.05, .20),
    (290.0, 65.0, 885.0, 1.22, .21),
    (350.0, 40.0, 854.0, .88, .23),
    (665.0, 55.0, 796.0, .85, .20),
    (744.0, 55.0, 808.0, .91, .19),
    (800.0, 45.0, 820.0, .82, .21),
    (885.0, 40.0, 794.0, .76, .19),
    (905.0, 35.0, 805.0, .80, .20),
    (1030.0, 45.0, 799.0, .80, .18),
  ];

  /// Centre x, half range, waterline, size and pace of a duck's water.
  static (double, double, double, double, double) laneOf(
    int index,
    AuthLandscapeScene scene,
  ) => (scene == AuthLandscapeScene.resetLake ? _resetLanes : _lanes)[index];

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
      scale * size,
      math.cos(phase) * range * rate,
    );
  }
}
