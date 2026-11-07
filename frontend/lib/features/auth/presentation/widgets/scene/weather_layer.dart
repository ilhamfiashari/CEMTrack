import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';

import 'scene_frame.dart';
import 'scene_layers.dart';
import 'scene_noise.dart';
import 'scene_wind.dart';

/// Fog, rain, snow, hail and lightning. The one layer excluded from the
/// scene's no-blur rule: the lightning glow uses `MaskFilter.blur`, only
/// during a storm's 0.22 s flash. It never calls `saveLayer`.
class WeatherLayerPainter extends SceneLayerPainter {
  WeatherLayerPainter(super.frame) : super(animated: drawsAnything(frame));

  /// Whether the weather in [frame] has anything to draw: fog, rain (and
  /// storms), snow or hail. Clear and cloudy skies draw nothing here.
  @visibleForTesting
  static bool drawsAnything(SceneFrame frame) {
    final conditions = frame.conditions;
    return conditions.kind == SkyWeather.fog ||
        conditions.wet ||
        conditions.kind == SkyWeather.snow ||
        conditions.kind == SkyWeather.hail;
  }

  @override
  void paintLayer(Canvas canvas, Size size) {
    if (conditions.kind == SkyWeather.fog) _fog(canvas, size);
    if (conditions.wet) _rain(canvas, size);
    if (conditions.kind == SkyWeather.snow) _snow(canvas, size);
    if (conditions.kind == SkyWeather.hail) _hail(canvas, size);
    if (conditions.storm && animate) _lightning(canvas, size);
  }

  void _rain(Canvas canvas, Size size) {
    final intensity = conditions.rainStrength;
    final count = particleCount(
      ((size.width > 900 ? 380 : 210) * intensity).round(),
    );
    // Rain leans with the scene's one wind (left to right); the report's
    // speed only sets how far it leans, never which way.
    final wind = conditions.current?.windSpeed ?? 2;
    final slant = SceneWind.direction * (wind / 40).clamp(.03, .6);
    for (var i = 0; i < count; i++) {
      final s = SceneNoise.seeds[i];
      final depth = .35 + s[2] * .65;
      final speed =
          (conditions.kind == SkyWeather.drizzle ? 260 : 650) + depth * 400;
      final spanY = size.height + 80;
      final y = (s[1] * spanY + clock.t * speed) % spanY - 40;
      final x =
          (s[0] * (size.width + 240) + clock.t * speed * slant) %
              (size.width + 240) -
          120;
      final length =
          (conditions.kind == SkyWeather.drizzle ? 3 : 11) +
          depth * intensity * 16;
      final head = Offset(x, y);
      final tail = head - Offset(length * slant, length);
      canvas.drawLine(
        tail,
        head,
        Paint()
          ..strokeWidth = .35 + depth * .8
          ..strokeCap = StrokeCap.round
          ..shader = ui.Gradient.linear(tail, head, [
            tinted(const Color(0xFFC4DCEE).withValues(alpha: .05)),
            tinted(const Color(0xFFF1F8FF).withValues(alpha: .24 + depth * .3)),
          ]),
      );
    }
    // Fleeting, elliptical impacts on the lower road plane.
    for (
      var i = 0;
      i < (lite ? 0 : particleCount((intensity * 25).round()));
      i++
    ) {
      final s = SceneNoise.seeds[400 + i];
      final phase = (clock.t * (1.6 + s[3]) + s[0]) % 1;
      final c = Offset(s[1] * size.width, size.height * (.88 + s[2] * .12));
      canvas.drawOval(
        Rect.fromCenter(
          center: c,
          width: 3 + phase * 13,
          height: 1 + phase * 3,
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .7
          ..color = tinted(
            const Color(
              0xFFE7F4FF,
            ).withValues(alpha: (1 - phase) * intensity * .3),
          ),
      );
    }
  }

  void _snow(Canvas canvas, Size size) {
    final heavy = const [75, 86].contains(conditions.current?.code);
    final count = particleCount(
      size.width > 900 ? (heavy ? 125 : 75) : (heavy ? 80 : 45),
    );
    for (var i = 0; i < count; i++) {
      final s = SceneNoise.seeds[i];
      final depth = .25 + s[2] * .75;
      final radius = .8 + depth * 3.1;
      final x =
          (s[0] * (size.width + 50) +
                  clock.wind * depth +
                  math.sin(clock.t * (.5 + s[4]) + s[1] * 8) * 20) %
              (size.width + 50) -
          25;
      final y =
          (s[1] * (size.height + 50) + clock.t * (17 + depth * 39)) %
              (size.height + 50) -
          25;
      final paint = Paint()
        ..color = tinted(
          const Color(0xFFF3F9FF).withValues(alpha: .45 + depth * .5),
        );
      if (i < 12) {
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(clock.t * .35 + s[0]);
        paint
          ..strokeWidth = .65
          ..strokeCap = StrokeCap.round;
        for (var branch = 0; branch < 3; branch++) {
          canvas.rotate(math.pi / 3);
          canvas.drawLine(Offset(0, -radius), Offset(0, radius), paint);
        }
        canvas.restore();
      } else {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  void _hail(Canvas canvas, Size size) {
    for (var i = 0; i < particleCount(size.width > 900 ? 85 : 45); i++) {
      final s = SceneNoise.seeds[440 + i];
      final x =
          (s[0] * (size.width + 90) + clock.wind * 2) % (size.width + 90) - 45;
      final y =
          (s[1] * (size.height + 40) + clock.t * (550 + s[2] * 250)) %
              (size.height + 40) -
          20;
      canvas.drawCircle(
        Offset(x, y),
        1 + s[3] * 1.9,
        Paint()..color = tinted(const Color(0xFFE1EEF8).withValues(alpha: .7)),
      );
    }
  }

  void _fog(Canvas canvas, Size size) {
    for (var i = 0; i < 4; i++) {
      final top =
          size.height * (.28 + i * .17) + math.sin(clock.t * .12 + i) * 12;
      final rect = Rect.fromLTWH(0, top, size.width, size.height * .25);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(
            rect.topCenter,
            rect.bottomCenter,
            tintedAll([
              const Color(0xFFC5D4DF).withValues(alpha: 0),
              const Color(
                0xFFC5D4DF,
              ).withValues(alpha: conditions.night ? .14 : .28),
              const Color(0xFFC5D4DF).withValues(alpha: 0),
            ]),
            const [0, .5, 1],
          ),
      );
    }
  }

  void _lightning(Canvas canvas, Size size) {
    final phase = clock.t % 17;
    if (phase > .22) return;
    final alpha = math.sin(phase / .22 * math.pi) * .38;
    final position = photographic
        ? frame.worldPoint(size, const Offset(.48, .18))
        : Offset(size.width * .78, size.height * .06);
    final x = position.dx;
    final y = position.dy;
    final path = Path()
      ..moveTo(x, y)
      ..lineTo(x - 17, y + 33)
      ..lineTo(x + 2, y + 27)
      ..lineTo(x - 25, y + 78)
      ..lineTo(x - 14, y + 45)
      ..lineTo(x - 33, y + 49);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6)
        ..color = tinted(const Color(0xFFCDDFFF).withValues(alpha: alpha * .6)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = tinted(const Color(0xFFDFE9FF).withValues(alpha: alpha)),
    );
  }
}
