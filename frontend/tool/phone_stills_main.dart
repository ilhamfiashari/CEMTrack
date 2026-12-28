/// Draws the pictures that phones show instead of the moving scene: one frame
/// of that very scene, so every cloud, boat, duck and bird is in them. It is
/// a small web app of its own because the 3D objects exist only on the web.
/// Run `./scripts/render_phone_stills.sh` after the scene or a photograph
/// changes.
library;

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/living_landscape.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_art.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_sprites.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene_frame_budget.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/sky_ambience.dart';

Future<ui.Image> _load(String asset) async {
  final data = await rootBundle.load(asset);
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  return image;
}

/// `?scene=roadside|reset&day=1|0`
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final query = Uri.base.queryParameters;
  final scene = query['scene'] == 'reset'
      ? AuthLandscapeScene.resetLake
      : AuthLandscapeScene.roadside;
  final day = query['day'] != '0';
  final now = DateTime(2026, 10, 29, day ? 10 : 22);

  final plate = await _load(
    day
        ? AuthLandscapeGeometry.dayFor(scene)
        : AuthLandscapeGeometry.nightFor(scene),
  );
  final cloud = await _load(AuthLandscapeGeometry.cloudAsset);
  final ducks = await _load(AuthLandscapeGeometry.duckAsset);
  final sprites = await SceneSprites.shared();
  final art = await SceneArt.shared();

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SkyAmbience(
        isDark: !day,
        photographic: true,
        scene: scene,
        landscapeImage: plate,
        cloudImage: cloud,
        duckImage: ducks,
        sprites: sprites,
        art: art,
        // The right side of the photograph: the car, the tree, the town.
        landscapeAlignment: Alignment.centerRight,
        conditions: AtmosphereConditions(
          now: now,
          weather: AtmosphereWeather(
            code: 1,
            observedAt: now,
            isDay: day,
            cloudCover: day ? .3 : .1,
            windSpeed: 9,
            windGusts: 16,
          ),
        ),
        // Every boat and bird, whatever machine draws this.
        // ignore: invalid_use_of_visible_for_testing_member
        debugQuality: SceneQuality.rich,
      ),
    ),
  );
}
