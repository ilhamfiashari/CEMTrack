import 'package:flutter/material.dart';

import '../living_landscape.dart';
import 'scene_boats.dart';

typedef _WindowGroup = (
  double,
  double,
  int,
  int,
  double,
  double,
  double,
  double,
);

/// Everything that differs between auth scenes, in the scene's own reference
/// coordinates: the plates, the water mask, lit windows, the duck count and
/// the canopy-edge leaf anchors.
class AuthSceneDescriptor {
  const AuthSceneDescriptor._({
    required this.scene,
    required this.referenceSize,
    required this.dayAsset,
    required this.nightAsset,
    required this.lake,
    required this.windows,
    required this.duckCount,
    this.treeLeafAnchors = const [],
    this.camera,
    this.boats = const [],
    this.sun,
    this.shafts = (0, 0),
  });

  final AuthLandscapeScene scene;
  final Size referenceSize;
  final String dayAsset;
  final String nightAsset;
  final Path lake;
  final List<Rect> windows;
  final int duckCount;

  /// Points on photographed leaves along the canopy's edge against the sky,
  /// outside the cutout's sky mask, where small leaf sprites hang and rock.
  /// The first five are spread along the edge because the lite tier keeps
  /// only those; lower tiers take a prefix. Empty for the eco-city plate.
  final List<Offset> treeLeafAnchors;

  /// Perspective of the lake; null where no boat sails.
  final SceneCamera? camera;

  /// The fleet, most important boat first: lower tiers take a prefix.
  final List<SceneBoatCourse> boats;

  /// The photographed sun, from which light shafts and glitter come.
  final Offset? sun;

  /// First and last direction of the light shafts, in radians clockwise from
  /// "to the right".
  final (double, double) shafts;

  static AuthSceneDescriptor of(AuthLandscapeScene scene) => _all[scene]!;

  static final Map<AuthLandscapeScene, AuthSceneDescriptor> _all = {
    AuthLandscapeScene.roadside: AuthSceneDescriptor._(
      scene: AuthLandscapeScene.roadside,
      referenceSize: AuthLandscapeGeometry.referenceSize,
      dayAsset: AuthLandscapeGeometry.dayAsset,
      nightAsset: AuthLandscapeGeometry.nightAsset,
      lake: AuthLandscapeGeometry.lakeMask,
      windows: _windowGroups(const [
        (587.0, 551.0, 3, 8, 6.0, 7.0, 2.7, 2.3),
        (530.0, 569.0, 2, 6, 5.0, 6.0, 2.0, 2.2),
        (662.0, 582.0, 2, 5, 5.0, 6.0, 2.0, 2.4),
        (677.0, 579.0, 2, 5, 5.0, 6.0, 2.0, 2.3),
        (708.0, 543.0, 2, 10, 6.0, 6.5, 1.8, 2.4),
        (781.0, 538.0, 2, 11, 5.0, 6.5, 2.0, 2.3),
        (855.0, 565.0, 2, 7, 5.0, 6.0, 2.0, 2.0),
        (898.0, 579.0, 2, 5, 4.0, 6.0, 1.5, 2.0),
      ]),
      duckCount: 10,
      // Lower edge of the big branch, the sky pocket inside the canopy and
      // the right-hand foliage of auth_lakeside_day.webp.
      treeLeafAnchors: const [
        Offset(869, 423),
        Offset(1040, 457),
        Offset(1217, 423),
        Offset(1006, 189),
        Offset(937, 457),
        Offset(1143, 423),
        Offset(922, 340),
        Offset(1286, 469),
        Offset(1057, 229),
        Offset(1042, 268),
        Offset(1064, 445),
        Offset(871, 386),
        Offset(1096, 212),
        Offset(1340, 501),
      ],
      camera: const SceneCamera(horizon: 640, depth: 11172),
      sun: const Offset(1283, 140),
      shafts: const (1.75, 2.75),
      // Both courses stay between the far shore and the shrubs in front.
      boats: const [
        SceneBoatCourse(
          kind: SceneBoatKind.ferry,
          x: -17,
          z: 94,
          radiusX: 28,
          radiusZ: 10,
          speed: 1.8,
          phase: .64,
          clockwise: true,
        ),
        SceneBoatCourse(
          kind: SceneBoatKind.sail,
          x: 2,
          z: 124,
          radiusX: 28,
          radiusZ: 13,
          speed: 1.15,
          phase: .74,
        ),
      ],
    ),
    AuthLandscapeScene.resetLake: AuthSceneDescriptor._(
      scene: AuthLandscapeScene.resetLake,
      referenceSize: AuthLandscapeGeometry.referenceSize,
      dayAsset: 'assets/images/reset_lakeside_day.webp',
      nightAsset: 'assets/images/reset_lakeside_night.webp',
      lake: _resetLakeMask(),
      windows: _windowGroups(const [
        (507.0, 581.0, 3, 5, 6.0, 7.0, 2.0, 2.5),
        (693.0, 569.0, 4, 6, 7.0, 7.0, 3.0, 3.0),
        (806.0, 541.0, 4, 8, 7.0, 8.0, 3.0, 3.0),
        (876.0, 533.0, 3, 3, 7.0, 7.0, 3.0, 3.0),
        (927.0, 512.0, 4, 5, 8.0, 8.0, 3.0, 3.2),
        (1081.0, 510.0, 4, 6, 8.0, 8.0, 3.0, 3.0),
        (1131.0, 498.0, 4, 8, 9.0, 8.0, 3.0, 3.0),
      ]),
      duckCount: 6,
      // Hanging leaves under the canopy of reset_lakeside_day.webp, right of
      // the sky mask (the leaves left of it are erased from the cutout).
      treeLeafAnchors: const [
        Offset(1077, 171),
        Offset(1206, 284),
        Offset(1413, 291),
        Offset(973, 162),
        Offset(1289, 210),
        Offset(1126, 205),
        Offset(1536, 310),
        Offset(1038, 168),
        Offset(1187, 271),
        Offset(1445, 304),
        Offset(1271, 226),
        Offset(909, 129),
        Offset(1374, 233),
        Offset(1161, 248),
      ],
      camera: const SceneCamera(horizon: 655, depth: 6730),
      sun: const Offset(-30, 190),
      shafts: const (.05, .85),
      boats: const [
        SceneBoatCourse(
          kind: SceneBoatKind.sail,
          x: -9,
          z: 84,
          radiusX: 24,
          radiusZ: 15,
          speed: 1.05,
          phase: .60,
        ),
        SceneBoatCourse(
          kind: SceneBoatKind.ferry,
          x: -6,
          z: 122,
          radiusX: 42,
          radiusZ: 15,
          speed: 1.8,
          phase: .20,
          clockwise: true,
        ),
      ],
    ),
    AuthLandscapeScene.ecoCity: AuthSceneDescriptor._(
      scene: AuthLandscapeScene.ecoCity,
      referenceSize: const Size(1672, 941),
      dayAsset: 'assets/images/login_eco_city.webp',
      nightAsset: 'assets/images/login_eco_city_dark.webp',
      lake: _ecoCityLake(),
      // Grid groups on the lit towers of the dark plate (1672x941 space).
      windows: _windowGroups(const [
        (1088.0, 335.0, 5, 10, 11.0, 14.0, 5.0, 6.0),
        (1242.0, 250.0, 5, 8, 13.0, 14.0, 6.0, 6.0),
        (1368.0, 275.0, 4, 7, 11.0, 14.0, 5.0, 6.0),
        (1442.0, 335.0, 5, 5, 13.0, 14.0, 6.0, 6.0),
        (908.0, 385.0, 3, 6, 11.0, 13.0, 5.0, 6.0),
        (1014.0, 395.0, 3, 6, 12.0, 14.0, 5.0, 6.0),
      ]),
      duckCount: 0,
    ),
  };

  static Path _resetLakeMask() => Path()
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

  /// The left-hand lake: from the far waterline down to the bottom edge,
  /// bounded on the right by the shrub-lined shore diagonal.
  static Path _ecoCityLake() => Path()
    ..moveTo(0, 662)
    ..lineTo(395, 655)
    ..lineTo(520, 668)
    ..lineTo(640, 685)
    ..lineTo(705, 700)
    ..lineTo(705, 740)
    ..lineTo(640, 765)
    ..lineTo(560, 780)
    ..lineTo(515, 805)
    ..lineTo(470, 840)
    ..lineTo(400, 860)
    ..lineTo(330, 890)
    ..lineTo(250, 941)
    ..lineTo(0, 941)
    ..close();

  static List<Rect> _windowGroups(List<_WindowGroup> groups) => [
    for (final (x, y, columns, floors, dx, dy, width, height) in groups)
      for (var row = 0; row < floors; row++)
        for (var column = 0; column < columns; column++)
          Rect.fromLTWH(x + column * dx, y + row * dy, width, height),
  ];
}
