import 'dart:math' as math;

import 'package:flutter/painting.dart';

const _tau = math.pi * 2;

/// The boats of the lake; their meshes live in `web/scene3d.bin`.
enum SceneBoatKind {
  /// A 7.4 m sailing boat.
  sail(length: 7.4),

  /// An 11.5 m solar-electric passenger launch.
  ferry(length: 11.5);

  const SceneBoatKind({required this.length});

  final double length;
}

/// The plate's camera: where the horizon is and how height on the picture
/// maps to distance over the water.
class SceneCamera {
  const SceneCamera({
    required this.horizon,
    required this.depth,
    this.centre = 777,
    this.focal = 1346,
  });

  /// Reference y of the horizon.
  final double horizon;

  /// Focal length times camera height, in reference pixel metres.
  final double depth;
  final double centre;
  final double focal;

  /// Reference position of the water point [x] metres right of the camera
  /// axis and [z] metres away.
  Offset project(double x, double z) =>
      Offset(centre + focal * x / z, horizon + depth / z);

  /// Metres left and right of the axis that a picture showing the plate from
  /// [left] to [right] covers at every distance between [near] and [far].
  (double, double) span(double left, double right, double near, double far) {
    double at(double px, double z) => (px - centre) * z / focal;
    return (
      math.max(at(left, near), at(left, far)),
      math.min(at(right, near), at(right, far)),
    );
  }

  /// Reference pixels per metre at distance [z].
  double scaleAt(double z) => focal / z;
}

/// A closed course on the lake, in metres.
class SceneBoatCourse {
  const SceneBoatCourse({
    required this.kind,
    required this.x,
    required this.z,
    required this.radiusX,
    required this.radiusZ,
    required this.speed,
    required this.phase,
    this.size = 1,
    this.clockwise = false,
  });

  final SceneBoatKind kind;
  final double x;
  final double z;
  final double radiusX;
  final double radiusZ;

  /// Metres per second; a walking pace, like a real boat on a calm lake.
  final double speed;
  final double phase;

  /// Artistic size correction on top of the perspective.
  final double size;
  final bool clockwise;

  /// The same course held inside the part of the plate that is on screen, so
  /// a boat turns round before the edge of the picture.
  SceneBoatCourse within(Rect window, SceneCamera camera) {
    final (low, high) = camera.span(
      window.left,
      window.right,
      z - radiusZ,
      z + radiusZ,
    );
    final margin = kind.length * size * .6;
    // Half of the water that is both on screen and part of the full course.
    final left = math.max(low + margin, x - radiusX);
    final right = math.min(high - margin, x + radiusX);
    final radius = math.max((right - left) / 2, 9.0);
    if (radius >= radiusX) return this;
    return SceneBoatCourse(
      kind: kind,
      x: ((left + right) / 2).clamp(x - radiusX + radius, x + radiusX - radius),
      z: z,
      radiusX: radius,
      radiusZ: radiusZ,
      speed: speed,
      phase: phase,
      size: size,
      clockwise: clockwise,
    );
  }

  /// Position and heading at [t] seconds.
  SceneBoatPose poseAt(double t, SceneCamera camera) {
    final perimeter =
        math.pi *
        (3 * (radiusX + radiusZ) -
            math.sqrt((3 * radiusX + radiusZ) * (radiusX + 3 * radiusZ)));
    final turn = clockwise ? -1.0 : 1.0;
    final angle = phase * _tau + turn * t * speed / perimeter * _tau;
    final px = x + math.cos(angle) * radiusX;
    final pz = z + math.sin(angle) * radiusZ;
    final dx = -math.sin(angle) * radiusX * turn;
    final dz = math.cos(angle) * radiusZ * turn;
    final heading = math.atan2(dz, dx);
    return SceneBoatPose(
      position: camera.project(px, pz),
      scale: camera.scaleAt(pz) * size,
      heading: heading % _tau,
      x: px,
      distance: pz,
    );
  }
}

class SceneBoatPose {
  const SceneBoatPose({
    required this.position,
    required this.scale,
    required this.heading,
    required this.x,
    required this.distance,
  });

  /// Reference position of the hull's centre on the waterline.
  final Offset position;

  /// Reference pixels per metre.
  final double scale;

  /// Anticlockwise from "bow to the right" seen from above, 0..2π.
  final double heading;

  /// Metres right of the camera axis and metres away.
  final double x;
  final double distance;

  /// Direction of the bow across the picture, -1..1.
  double get across => math.cos(heading + math.atan2(x, distance));
}
