enum SkyPhase { sunrise, day, afternoon, sunset, night }

enum SkyWeather {
  unknown,
  clear,
  cloudy,
  overcast,
  fog,
  drizzle,
  rain,
  snow,
  storm,
  hail,
}

/// All provider codes are interpreted once, consistently across the three pages.
class AtmosphereWeather {
  const AtmosphereWeather({
    required this.code,
    required this.observedAt,
    this.temperature,
    this.cloudCover = .3,
    this.precipitation = 0,
    this.windSpeed = 0,
    this.windGusts = 0,
    this.windDirection = 270,
    this.sunrise = const [],
    this.sunset = const [],
    this.isDay = true,
    this.location,
  });

  final int code;
  final DateTime observedAt;
  final double? temperature;
  final double cloudCover;
  final double precipitation;
  final double windSpeed;
  final double windGusts;
  final double windDirection;
  final List<DateTime> sunrise;
  final List<DateTime> sunset;
  final bool isDay;
  final String? location;

  SkyWeather get kind => switch (code) {
    0 || 1 => SkyWeather.clear,
    2 => SkyWeather.cloudy,
    3 => SkyWeather.overcast,
    45 || 48 => SkyWeather.fog,
    51 || 53 || 55 || 56 || 57 => SkyWeather.drizzle,
    61 || 63 || 65 || 66 || 67 || 80 || 81 || 82 => SkyWeather.rain,
    71 || 73 || 75 || 77 || 85 || 86 => SkyWeather.snow,
    95 || 97 => SkyWeather.storm,
    96 || 99 => SkyWeather.hail,
    _ => SkyWeather.unknown,
  };

  bool isFresh(DateTime now) =>
      now.difference(observedAt).inSeconds.abs() <= 5400;

  static AtmosphereWeather? fromJson(Map<dynamic, dynamic> json) {
    if (json['available'] != true ||
        json['weather_code'] is! num ||
        json['observed_at'] is! num) {
      return null;
    }
    double number(String key, double fallback, double min, double max) {
      final value = json[key];
      return value is num && value.isFinite
          ? value.toDouble().clamp(min, max)
          : fallback;
    }

    List<DateTime> dates(String key) =>
        (json[key] is List ? json[key] as List : [])
            .whereType<num>()
            .where((n) => n.isFinite && n > 0 && n < 4102444800)
            .map(
              (n) => DateTime.fromMillisecondsSinceEpoch(
                n.toInt() * 1000,
                isUtc: true,
              ),
            )
            .toList(growable: false);
    final stamp = number('observed_at', 0, 0, 4102444800);
    return AtmosphereWeather(
      code: number('weather_code', -1, -1, 999).toInt(),
      observedAt: DateTime.fromMillisecondsSinceEpoch(
        stamp.toInt() * 1000,
        isUtc: true,
      ),
      temperature:
          json['temperature'] is num && (json['temperature'] as num).isFinite
          ? number('temperature', 0, -100, 70)
          : null,
      cloudCover: number('cloud_cover', 30, 0, 100) / 100,
      precipitation: number('precipitation', 0, 0, 200),
      windSpeed: number('wind_speed', 0, 0, 100),
      windGusts: number('wind_gusts', 0, 0, 120),
      windDirection: number('wind_direction', 270, 0, 360),
      sunrise: dates('sunrise'),
      sunset: dates('sunset'),
      isDay: json['is_day'] == true,
      location: json['location'] is String ? json['location'] as String : null,
    );
  }
}

class AtmosphereConditions {
  const AtmosphereConditions({required this.now, this.weather});

  final DateTime now;
  final AtmosphereWeather? weather;

  AtmosphereWeather? get current =>
      weather?.isFresh(now) == true ? weather : null;
  SkyWeather get kind => current?.kind ?? SkyWeather.unknown;

  SkyPhase get phase {
    final data = current;
    if (data != null) {
      for (final rise in data.sunrise) {
        final minutes = now.difference(rise).inSeconds / 60;
        if (minutes >= -45 && minutes <= 70) return SkyPhase.sunrise;
      }
      for (final set in data.sunset) {
        final minutes = now.difference(set).inSeconds / 60;
        if (minutes >= -75 && minutes <= 40) return SkyPhase.sunset;
      }
      for (var i = 0; i < data.sunrise.length && i < data.sunset.length; i++) {
        if (now.isAfter(data.sunrise[i]) && now.isBefore(data.sunset[i])) {
          return data.sunset[i].difference(now).inMinutes < 180
              ? SkyPhase.afternoon
              : SkyPhase.day;
        }
      }
      // Polar night/day has no usable sunrise or sunset.
      return data.isDay ? SkyPhase.day : SkyPhase.night;
    }
    final hour = now.hour + now.minute / 60;
    if (hour >= 5 && hour < 7) return SkyPhase.sunrise;
    if (hour >= 7 && hour < 15) return SkyPhase.day;
    if (hour >= 15 && hour < 17) return SkyPhase.afternoon;
    if (hour >= 17 && hour < 18.5) return SkyPhase.sunset;
    return SkyPhase.night;
  }

  bool get night => phase == SkyPhase.night;

  /// Minutes the sun has been up at sunrise, or has left at sunset; negative
  /// when it is still below, or still above, the horizon.
  double? get _lowSunMinutes {
    final low = phase;
    if (low != SkyPhase.sunrise && low != SkyPhase.sunset) return null;
    final data = current;
    if (data != null) {
      for (final at in low == SkyPhase.sunrise ? data.sunrise : data.sunset) {
        final minutes = now.difference(at).inSeconds / 60;
        if (minutes.abs() <= 80) return minutes;
      }
    }
    final hour = now.hour + now.minute / 60;
    return (hour - (low == SkyPhase.sunrise ? 6 : 17.9)) * 60;
  }

  /// How far the sun is below the horizon around sunrise and sunset: 0 while
  /// it is up, 1 when the sky is about to turn to night.
  double get twilight {
    final minutes = _lowSunMinutes;
    if (minutes == null) return 0;
    return phase == SkyPhase.sunrise
        ? (-minutes / 45).clamp(0, 1)
        : (minutes / 40).clamp(0, 1);
  }

  /// How golden the light is around sunrise and sunset: 1 with the sun on the
  /// horizon, falling to 0 an hour away from it.
  double get goldenHour {
    final minutes = _lowSunMinutes;
    if (minutes == null) return 0;
    return phase == SkyPhase.sunrise
        ? (1 - (minutes - 10) / 60).clamp(0, 1)
        : (1 + (minutes + 15) / 60).clamp(0, 1);
  }

  bool get storm => kind == SkyWeather.storm || kind == SkyWeather.hail;
  bool get wet =>
      kind == SkyWeather.drizzle || kind == SkyWeather.rain || storm;
  double get cloudCover => current?.cloudCover ?? .28;
  double get rainStrength => !wet
      ? 0
      : kind == SkyWeather.drizzle
      ? .18
      : storm
      ? .95
      : (.35 + (current?.precipitation ?? 1) / 12).clamp(.35, .9);

  double get sunProgress {
    final data = current;
    if (data != null) {
      for (var i = 0; i < data.sunrise.length && i < data.sunset.length; i++) {
        final duration = data.sunset[i].difference(data.sunrise[i]).inSeconds;
        final position = now.difference(data.sunrise[i]).inSeconds;
        if (duration > 0 && position >= -2700 && position <= duration + 2700) {
          return (position / duration).clamp(0, 1);
        }
      }
    }
    return ((now.hour + now.minute / 60 - 6) / 12).clamp(0, 1);
  }
}
