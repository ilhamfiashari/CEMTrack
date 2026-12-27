import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/auth_sky_backdrop.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/living_landscape.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_art.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_descriptor.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_grade.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_mood.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/weather_layer.dart';

const _codes = [0, 2, 3, 45, 51, 63, 75, 95, 99];
const _hours = [5.4, 6.0, 6.6, 9.0, 12.0, 16.0, 17.2, 17.9, 18.2, 18.6, 21.0];

AtmosphereConditions _at(double hour, int code, {bool sun = true}) {
  final now = DateTime(
    2026,
    12,
    27,
    hour.floor(),
    ((hour - hour.floor()) * 60).round(),
  );
  return AtmosphereConditions(
    now: now,
    weather: AtmosphereWeather(
      code: code,
      observedAt: now,
      isDay: hour > 6 && hour < 18,
      sunrise: sun ? [DateTime(2026, 12, 27, 6)] : const [],
      sunset: sun ? [DateTime(2026, 12, 27, 18)] : const [],
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('noon and a clear night stay as photographed', () {
    expect(SceneMood.of(_at(12, 0)), isNull);
    expect(SceneMood.of(_at(12, 2)), isNull);
    expect(SceneMood.of(_at(21, 0)), isNull);
  });

  test('every other hour and weather has its own light', () {
    final names = <String>{};
    for (final (hour, code) in [
      (6.0, 0),
      (16.0, 0),
      (17.9, 0),
      (18.6, 0),
      for (final hour in [12.0, 17.9, 21.0])
        for (final code in [3, 45, 51, 63, 75, 95]) (hour, code),
    ]) {
      final mood = SceneMood.of(_at(hour, code));
      expect(mood, isNotNull, reason: '$hour/$code');
      expect(names.add(mood!.name), isTrue, reason: '$hour/$code repeats');
    }
  });

  test('grey weather leaves no blue sky, no sun and no glitter', () {
    for (final hour in _hours) {
      for (final code in [3, 45, 51, 63, 75, 95, 99]) {
        final mood = SceneMood.of(_at(hour, code))!;
        expect(mood.deck, 1, reason: '$hour/$code');
        expect(mood.clear, 0, reason: '$hour/$code');
        if (!mood.night) expect(mood.burst, 1, reason: '$hour/$code');
      }
    }
  });

  test('no sky is purple', () {
    for (final hour in _hours) {
      for (final code in _codes) {
        final mood = SceneMood.of(_at(hour, code));
        if (mood == null) continue;
        for (final colour in [
          mood.zenith,
          mood.horizon,
          mood.haze,
          mood.cloudLit,
          mood.cloudShade,
        ]) {
          final hsv = HSVColor.fromColor(colour);
          expect(
            hsv.saturation > .12 && hsv.hue > 235 && hsv.hue < 345,
            isFalse,
            reason: '$hour/$code $colour',
          );
        }
      }
    }
  });

  test('the light fades after sunset and grows before sunrise', () {
    double exposure(double hour) => SceneMood.of(_at(hour, 0))!.exposure;
    expect(_at(17.9, 0).twilight, 0);
    expect(_at(18.6, 0).twilight, greaterThan(.8));
    expect(exposure(17.2), greaterThan(exposure(17.9)));
    expect(exposure(17.9), greaterThan(exposure(18.3)));
    expect(exposure(18.3), greaterThan(exposure(18.6)));
    expect(exposure(5.4), lessThan(exposure(6.1)));
    // Without sun times the clock alone decides.
    final plain = AtmosphereConditions(now: DateTime(2026, 12, 27, 18, 20));
    expect(plain.phase, SkyPhase.sunset);
    expect(plain.twilight, greaterThan(.5));
  });

  test('minutes that look alike share one picture', () {
    final a = SceneMood.of(_at(12.1, 63));
    final b = SceneMood.of(_at(12.9, 63));
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    // A day of clear weather asks for few pictures, not one a minute.
    final names = {
      for (var m = 0; m < 24 * 60; m++) SceneMood.of(_at(m / 60, 0))?.name,
    };
    expect(names.length, lessThan(24));
  });

  test('copy turns light where the sky is dark', () {
    expect(sceneReadsDark(_at(21, 0)), isTrue);
    expect(sceneReadsDark(_at(14, 95)), isTrue);
    expect(sceneReadsDark(_at(18.6, 0)), isTrue);
    for (final (hour, code) in [(12.0, 0), (12.0, 63), (9.0, 45), (16.0, 0)]) {
      expect(sceneReadsDark(_at(hour, code)), isFalse, reason: '$hour/$code');
    }
  });

  test('lightning is two soft pulses, then dark', () {
    var pulses = 0;
    var rising = false;
    for (var i = 0; i <= 1100; i++) {
      final now = WeatherLayerPainter.flash(i / 1000);
      final next = WeatherLayerPainter.flash((i + 1) / 1000);
      if (next > now + 1e-9) rising = true;
      if (next < now - 1e-9 && rising) {
        pulses++;
        rising = false;
      }
    }
    // Three flashes in a second is the accepted limit.
    expect(pulses, lessThanOrEqualTo(2));
    expect(WeatherLayerPainter.flash(-1), 0);
    expect(WeatherLayerPainter.flash(1), 0);
  });

  test('uniforms fill the program exactly', () {
    final descriptor = AuthSceneDescriptor.of(AuthLandscapeScene.roadside);
    final values = SceneMood.of(
      _at(12, 63),
    )!.uniforms(const Size(1555, 1011), descriptor);
    // Five vec4 and eight colours.
    expect(values, hasLength(5 * 4 + 8 * 3));
    expect(values.every((v) => v.isFinite), isTrue);
  });

  testWidgets('the photograph is relit', (tester) async {
    await tester.runAsync(() async {
      final art = await SceneArt.shared();
      expect(art.depths.keys, art.masks.keys);
      if (art.grade == null) return;
      Future<ui.Image> load(String asset) async {
        final data = await rootBundle.load(asset);
        final codec = await ui.instantiateImageCodec(
          data.buffer.asUint8List(),
          targetWidth: 390,
        );
        return (await codec.getNextFrame()).image;
      }

      final photo = await load(
        AuthLandscapeGeometry.dayFor(AuthLandscapeScene.roadside),
      );
      Future<Color Function(double, double)> relit(
        double hour,
        int code,
      ) async {
        final image = await SceneGrade.bake(
          photo,
          art: art,
          mood: SceneMood.of(_at(hour, code))!,
          scene: AuthLandscapeScene.roadside,
        );
        final bytes = (await image.toByteData())!;
        final (w, h) = (image.width, image.height);
        image.dispose();
        return (u, v) {
          final o = ((v * h).floor() * w + (u * w).floor()) * 4;
          return Color.fromARGB(
            255,
            bytes.getUint8(o),
            bytes.getUint8(o + 1),
            bytes.getUint8(o + 2),
          );
        };
      }

      final rain = await relit(12, 63);
      final sky = HSVColor.fromColor(rain(.10, .06));
      expect(sky.saturation, lessThan(.2), reason: 'blue sky in the rain');
      final sunset = await relit(17.9, 0);
      final glow = sunset(.33, .54);
      expect(glow.r, greaterThan(glow.b + .25), reason: 'no glow at sunset');
      final storm = await relit(12, 95);
      expect(
        storm(.10, .06).computeLuminance(),
        lessThan(rain(.10, .06).computeLuminance()),
      );
      photo.dispose();
    });
  });
}
