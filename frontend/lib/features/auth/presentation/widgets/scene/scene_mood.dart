import 'dart:math' as math;
import 'dart:ui';

import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';

import '../living_landscape.dart';
import 'scene_descriptor.dart';

/// The light of one hour in one kind of weather: what the photograph is
/// relit with (see `shaders/scene_grade.frag`) and what every moving thing in
/// front of it is lit with, so a boat, a leaf and the hills always share one
/// sky.
///
/// Noon and a clear night have no mood: the photographs were taken in them.
class SceneMood {
  const SceneMood({
    this.name = '',
    this.night = false,
    this.deck = 0,
    this.fog = 0,
    this.wet = 0,
    this.snow = 0,
    this.sunU = .33,
    this.low = 0,
    this.glowHeight = .3,
    this.twilight = 0,
    this.burst = 0,
    this.exposure = 1,
    this.direct = 0,
    this.saturation = 1,
    this.contrast = 1,
    required this.zenith,
    required this.horizon,
    this.glow = const Color(0xFFFFFFFF),
    required this.cloudLit,
    required this.cloudShade,
    required this.haze,
    this.key = const Color(0xFFFFFFFF),
    this.fill = const Color(0xFFFFFFFF),
    this.objects = const Color(0xFFFFFFFF),
    this.lamps = 0,
  });

  /// Identity: two moods with the same name are the same picture.
  final String name;
  final bool night;

  /// Closed cloud cover, 0 clear .. 1 no blue left.
  final double deck;
  final double fog;
  final double wet;
  final double snow;

  /// The low sun: where it stands (fraction of the plate width), how strongly
  /// it colours the sky, how far its glow climbs, and how far it has set.
  final double sunU;
  final double low;
  final double glowHeight;
  final double twilight;

  /// How much of the photographed sun and its flare is taken out.
  final double burst;

  final double exposure;

  /// Share of the photographed direct sunlight that is kept.
  final double direct;
  final double saturation;

  /// Contrast of the folds in the cloud deck.
  final double contrast;

  final Color zenith;
  final Color horizon;
  final Color glow;
  final Color cloudLit;
  final Color cloudShade;
  final Color haze;
  final Color key;
  final Color fill;

  /// Multiplied into leaves, exhaust and sprites.
  final Color objects;

  /// How far windows and street lamps are on.
  final double lamps;

  /// Whether copy on the sky must be light to be read.
  bool get readsDark => night || zenith.computeLuminance() < .17;

  /// Sunlight on the water and in the air: none under a closed deck.
  double get clear => (1 - deck) * (1 - fog.clamp(0.0, 1.0));

  static SceneMood? of(
    AtmosphereConditions conditions, {
    AuthLandscapeScene scene = AuthLandscapeScene.roadside,
  }) {
    final kind = conditions.kind;
    final phase = conditions.phase;
    final weather = conditions.storm
        ? 'storm'
        : switch (kind) {
            SkyWeather.overcast => 'overcast',
            SkyWeather.fog => 'fog',
            SkyWeather.drizzle => 'drizzle',
            SkyWeather.rain => 'rain',
            SkyWeather.snow => 'snow',
            _ => 'clear',
          };
    // The reset lake was photographed towards a sun at its left edge.
    final sunU = scene == AuthLandscapeScene.resetLake ? .10 : .33;
    if (phase == SkyPhase.night) {
      final mood = switch (weather) {
        'overcast' => _nightCloud,
        'drizzle' => lerp(_nightCloud, _nightRain, .6),
        'rain' => _nightRain,
        'storm' => _nightStorm,
        'fog' => _nightFog,
        'snow' => _nightSnow,
        _ => null,
      };
      return mood?._named('night-$weather', scene == _reset ? .55 : .45);
    }
    final low = phase == SkyPhase.sunrise || phase == SkyPhase.sunset;
    final day = switch (weather) {
      'overcast' => _overcast,
      'drizzle' => lerp(_overcast, _rain, .6),
      'rain' => _rain,
      'storm' => _storm,
      'fog' => _fog,
      'snow' => _snow,
      _ => null,
    };
    if (!low) {
      if (day != null) return day._named('day-$weather', sunU);
      return phase == SkyPhase.afternoon
          ? _afternoon._named('afternoon', sunU)
          : null;
    }
    // Steps of a few minutes: each one is a new picture, faded into the next.
    final twilight = (conditions.twilight * 4).round() / 4;
    final height = (conditions.goldenHour * 3).round() / 3;
    final SceneMood mood;
    if (day == null) {
      final gold = phase == SkyPhase.sunrise ? _sunrise : _sunset;
      mood = twilight > 0
          ? lerp(gold, _dusk, twilight)
          : lerp(_afternoon, gold, .40 + .60 * height);
    } else {
      final grey = switch (weather) {
        'overcast' => lerp(_lowRain, _overcast, .38),
        'drizzle' => lerp(_lowRain, _overcast, .15),
        'fog' => _lowFog,
        'snow' => lerp(_lowRain, _snow, .55),
        'storm' => lerp(_lowRain, _storm, .7),
        _ => _lowRain,
      };
      mood = twilight > 0
          ? lerp(grey, grey._dimmed(.52), twilight)
          : lerp(day, grey, .40 + .60 * height);
    }
    return mood._named('${phase.name}-$weather-$twilight-$height', sunU);
  }

  static const _reset = AuthLandscapeScene.resetLake;

  static const _sunrise = SceneMood(
    fog: .10,
    low: .95,
    burst: .9,
    exposure: .80,
    direct: .55,
    saturation: .88,
    zenith: Color(0xFF6FA0C8),
    horizon: Color(0xFFF3D9BC),
    glow: Color(0xFFFFD08A),
    cloudLit: Color(0xFFFFE2BE),
    cloudShade: Color(0xFFA9B4C6),
    haze: Color(0xFFEFD3B8),
    key: Color(0xFFFFD9A6),
    fill: Color(0xFFC2CBD6),
    objects: Color(0xFFEFD9BC),
    lamps: .12,
  );
  static const _afternoon = SceneMood(
    fog: .03,
    low: .25,
    glowHeight: .40,
    direct: 1,
    saturation: .96,
    zenith: Color(0xFF5E9FD8),
    horizon: Color(0xFFF1E6D2),
    glow: Color(0xFFFFE3AE),
    cloudLit: Color(0xFFFFF6E6),
    cloudShade: Color(0xFFCBD3DD),
    haze: Color(0xFFEDE3D2),
    key: Color(0xFFFFEBC8),
    fill: Color(0xFFE6E6E6),
    objects: Color(0xFFFFF0DC),
  );
  static const _sunset = SceneMood(
    fog: .08,
    low: 1,
    glowHeight: .27,
    burst: 1,
    exposure: .52,
    direct: .5,
    saturation: .85,
    zenith: Color(0xFF3E7391),
    horizon: Color(0xFFEDB878),
    glow: Color(0xFFFFB04E),
    cloudLit: Color(0xFFFFB878),
    cloudShade: Color(0xFF76828F),
    haze: Color(0xFFD99A6A),
    key: Color(0xFFFFC07C),
    fill: Color(0xFFA6B0B4),
    objects: Color(0xFFC9A27C),
    lamps: .35,
  );
  static const _dusk = SceneMood(
    fog: .03,
    low: .9,
    glowHeight: .12,
    twilight: 1,
    burst: 1,
    exposure: .36,
    direct: .2,
    saturation: .75,
    zenith: Color(0xFF1D4260),
    horizon: Color(0xFF8C9698),
    glow: Color(0xFFEF9440),
    cloudLit: Color(0xFFB98A62),
    cloudShade: Color(0xFF3A5066),
    haze: Color(0xFF56697A),
    key: Color(0xFFD8B090),
    fill: Color(0xFFA4B8C6),
    objects: Color(0xFF6C7880),
    lamps: 1,
  );
  static const _overcast = SceneMood(
    deck: 1,
    fog: .12,
    burst: 1,
    exposure: .72,
    saturation: .62,
    contrast: .85,
    zenith: Color(0xFFAEBBC0),
    horizon: Color(0xFFD8E0DF),
    cloudLit: Color(0xFFD9E1E1),
    cloudShade: Color(0xFF96A4AB),
    haze: Color(0xFFC6D1D3),
    fill: Color(0xFFDFE7E7),
    objects: Color(0xFFC3CECD),
    lamps: .10,
  );
  static const _rain = SceneMood(
    deck: 1,
    fog: .15,
    wet: 1,
    burst: 1,
    exposure: .60,
    saturation: .58,
    zenith: Color(0xFF8C9AA1),
    horizon: Color(0xFFB9C5C8),
    cloudLit: Color(0xFFB4C0C4),
    cloudShade: Color(0xFF6F7E86),
    haze: Color(0xFFA9B7BC),
    fill: Color(0xFFD3DDDF),
    objects: Color(0xFF9CAAA9),
    lamps: .75,
  );
  static const _storm = SceneMood(
    deck: 1,
    fog: .24,
    wet: 1,
    burst: 1,
    exposure: .27,
    saturation: .45,
    contrast: 1.35,
    zenith: Color(0xFF4A5961),
    horizon: Color(0xFF8C9A9C),
    cloudLit: Color(0xFF758388),
    cloudShade: Color(0xFF334148),
    haze: Color(0xFF76858A),
    fill: Color(0xFFC4D2D5),
    objects: Color(0xFF6B7878),
    lamps: .95,
  );
  static const _fog = SceneMood(
    deck: 1,
    fog: .74,
    wet: .2,
    burst: 1,
    exposure: .80,
    saturation: .55,
    contrast: .5,
    zenith: Color(0xFFC9D4D5),
    horizon: Color(0xFFDDE5E3),
    cloudLit: Color(0xFFD6DFDF),
    cloudShade: Color(0xFFC3CED0),
    haze: Color(0xFFD5DEDD),
    fill: Color(0xFFE2E9E7),
    objects: Color(0xFFCBD5D2),
    lamps: .7,
  );
  static const _snow = SceneMood(
    deck: 1,
    fog: .55,
    wet: .2,
    snow: 1,
    burst: 1,
    exposure: .80,
    saturation: .40,
    contrast: .6,
    zenith: Color(0xFFBCC9CD),
    horizon: Color(0xFFE0E8E8),
    cloudLit: Color(0xFFDDE6E7),
    cloudShade: Color(0xFFA9B7BD),
    haze: Color(0xFFD3DDDF),
    fill: Color(0xFFE3ECEE),
    objects: Color(0xFFCFDADB),
    lamps: .5,
  );
  static const _lowRain = SceneMood(
    deck: 1,
    fog: .20,
    wet: 1,
    low: .45,
    glowHeight: .14,
    burst: 1,
    exposure: .29,
    saturation: .5,
    contrast: 1.1,
    zenith: Color(0xFF56666F),
    horizon: Color(0xFFA69C8C),
    glow: Color(0xFFD9A070),
    cloudLit: Color(0xFF929694),
    cloudShade: Color(0xFF475660),
    haze: Color(0xFF8E928F),
    fill: Color(0xFFC8D1D3),
    objects: Color(0xFF7D8481),
    lamps: .9,
  );
  static const _lowFog = SceneMood(
    deck: 1,
    fog: 1,
    wet: .2,
    low: .6,
    glowHeight: .40,
    burst: 1,
    exposure: .42,
    saturation: .5,
    contrast: .5,
    zenith: Color(0xFF929C9E),
    horizon: Color(0xFFCDBFA8),
    glow: Color(0xFFEBC290),
    cloudLit: Color(0xFFC2BCAE),
    cloudShade: Color(0xFF9AA0A0),
    haze: Color(0xFFBFB6A6),
    fill: Color(0xFFD0D2D6),
    objects: Color(0xFFA7A69C),
    lamps: .8,
  );
  static const _nightCloud = SceneMood(
    night: true,
    deck: 1,
    fog: .10,
    low: .35,
    glowHeight: .22,
    saturation: .8,
    zenith: Color(0xFF0D1726),
    horizon: Color(0xFF232D3D),
    glow: Color(0xFF4A4138),
    cloudLit: Color(0xFF2A3648),
    cloudShade: Color(0xFF101A29),
    haze: Color(0xFF1D2838),
    objects: Color(0xFFE6EAF0),
    lamps: 1,
  );
  static const _nightRain = SceneMood(
    night: true,
    deck: 1,
    fog: .20,
    wet: 1,
    low: .45,
    glowHeight: .25,
    exposure: .85,
    saturation: .65,
    zenith: Color(0xFF0C131E),
    horizon: Color(0xFF2A3240),
    glow: Color(0xFF51463B),
    cloudLit: Color(0xFF2B3442),
    cloudShade: Color(0xFF0E1621),
    haze: Color(0xFF262F3C),
    fill: Color(0xFFF0F4FA),
    objects: Color(0xFFD0D6DD),
    lamps: .9,
  );
  static const _nightStorm = SceneMood(
    night: true,
    deck: 1,
    fog: .26,
    wet: 1,
    low: .35,
    glowHeight: .22,
    exposure: .72,
    saturation: .55,
    contrast: 1.35,
    zenith: Color(0xFF0A1019),
    horizon: Color(0xFF262D38),
    glow: Color(0xFF453D36),
    cloudLit: Color(0xFF2A323E),
    cloudShade: Color(0xFF0A111A),
    haze: Color(0xFF222A35),
    fill: Color(0xFFF0F4FA),
    objects: Color(0xFFB8C0C8),
    lamps: .85,
  );
  static const _nightFog = SceneMood(
    night: true,
    deck: 1,
    fog: 1,
    wet: .2,
    low: .6,
    glowHeight: .4,
    exposure: .9,
    saturation: .6,
    contrast: .5,
    zenith: Color(0xFF1A222E),
    horizon: Color(0xFF353E4B),
    glow: Color(0xFF66594B),
    cloudLit: Color(0xFF323B48),
    cloudShade: Color(0xFF212A36),
    haze: Color(0xFF343D49),
    fill: Color(0xFFF0F4FA),
    objects: Color(0xFFC4CAD2),
    lamps: .75,
  );
  static const _nightSnow = SceneMood(
    night: true,
    deck: 1,
    fog: .55,
    snow: .16,
    low: .5,
    glowHeight: .4,
    exposure: 1.15,
    saturation: .5,
    contrast: .6,
    zenith: Color(0xFF1C2531),
    horizon: Color(0xFF3C4654),
    glow: Color(0xFF6A5F54),
    cloudLit: Color(0xFF3A4452),
    cloudShade: Color(0xFF232C39),
    haze: Color(0xFF3A4452),
    fill: Color(0xFFF0F4FA),
    objects: Color(0xFFCAD0D8),
    lamps: .9,
  );

  SceneMood _named(String name, double sunU) => _with(name: name, sunU: sunU);

  /// The same air with less light in it.
  SceneMood _dimmed(double light) {
    Color dim(Color c) => Color.from(
      alpha: 1,
      red: c.r * light,
      green: c.g * light * 1.03,
      blue: c.b * light * 1.12,
    );
    return _with(
      low: low * .6,
      exposure: exposure * light * light,
      zenith: dim(zenith),
      horizon: dim(horizon),
      glow: dim(glow),
      cloudLit: dim(cloudLit),
      cloudShade: dim(cloudShade),
      haze: dim(haze),
      objects: dim(objects),
      lamps: 1,
    );
  }

  SceneMood _with({
    String? name,
    double? sunU,
    double? low,
    double? exposure,
    Color? zenith,
    Color? horizon,
    Color? glow,
    Color? cloudLit,
    Color? cloudShade,
    Color? haze,
    Color? objects,
    double? lamps,
  }) => SceneMood(
    name: name ?? this.name,
    night: night,
    deck: deck,
    fog: fog,
    wet: wet,
    snow: snow,
    sunU: sunU ?? this.sunU,
    low: low ?? this.low,
    glowHeight: glowHeight,
    twilight: twilight,
    burst: burst,
    exposure: exposure ?? this.exposure,
    direct: direct,
    saturation: saturation,
    contrast: contrast,
    zenith: zenith ?? this.zenith,
    horizon: horizon ?? this.horizon,
    glow: glow ?? this.glow,
    cloudLit: cloudLit ?? this.cloudLit,
    cloudShade: cloudShade ?? this.cloudShade,
    haze: haze ?? this.haze,
    key: key,
    fill: fill,
    objects: objects ?? this.objects,
    lamps: lamps ?? this.lamps,
  );

  /// The light between two moods.
  static SceneMood lerp(SceneMood a, SceneMood b, double t) {
    double n(double x, double y) => x + (y - x) * t;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    // A glow without strength has no colour to blend with.
    final glow = a.low == 0
        ? b.glow
        : b.low == 0
        ? a.glow
        : c(a.glow, b.glow);
    return SceneMood(
      night: t < .5 ? a.night : b.night,
      deck: n(a.deck, b.deck),
      fog: n(a.fog, b.fog),
      wet: n(a.wet, b.wet),
      snow: n(a.snow, b.snow),
      sunU: n(a.sunU, b.sunU),
      low: n(a.low, b.low),
      glowHeight: n(a.glowHeight, b.glowHeight),
      twilight: n(a.twilight, b.twilight),
      burst: n(a.burst, b.burst),
      exposure: n(a.exposure, b.exposure),
      direct: n(a.direct, b.direct),
      saturation: n(a.saturation, b.saturation),
      contrast: n(a.contrast, b.contrast),
      zenith: c(a.zenith, b.zenith),
      horizon: c(a.horizon, b.horizon),
      glow: glow,
      cloudLit: c(a.cloudLit, b.cloudLit),
      cloudShade: c(a.cloudShade, b.cloudShade),
      haze: c(a.haze, b.haze),
      key: c(a.key, b.key),
      fill: c(a.fill, b.fill),
      objects: c(a.objects, b.objects),
      lamps: n(a.lamps, b.lamps),
    );
  }

  /// Uniforms of `scene_grade.frag` for a [size] picture, in declaration
  /// order.
  List<double> uniforms(Size size, AuthSceneDescriptor descriptor) {
    final reference = descriptor.referenceSize;
    final sun = descriptor.sun ?? Offset.zero;
    return [
      size.width, size.height, //
      (descriptor.camera?.horizon ?? 652) / reference.height, night ? 1 : 0,
      deck, fog, wet, snow,
      sunU, low, glowHeight, twilight,
      sun.dx / reference.width, sun.dy / reference.height,
      // The flare of a sun just outside the picture spreads wider.
      sun.dx < 0 ? .30 : .115, burst,
      exposure, direct, saturation, contrast,
      for (final color in [
        zenith,
        horizon,
        glow,
        cloudLit,
        cloudShade,
        haze,
        key,
        fill,
      ]) ...[color.r, color.g, color.b],
    ];
  }

  /// Light for the 3D objects: sun direction and colour, sky, haze and water,
  /// all linear, 15 floats. [right] is the side the photographed sun is on.
  List<double> modelLight({required bool right}) {
    List<double> linear(Color c, double gain) => [
      for (final v in [c.r, c.g, c.b]) math.pow(v, 2.2) * gain,
    ];
    final side = right ? 1.0 : -1.0;
    final sunlit = low > .3 && deck < .5;
    final (x, y, z) = night
        ? (-.45, .75, .48)
        : sunlit
        // Low and behind: hulls show their shaded side with a lit rim.
        ? (sunU * 2 - 1.1, .30, .10)
        : deck > .5
        ? (side * .3, .90, .30)
        : (side * .58, .70, .42);
    final n = math.sqrt(x * x + y * y + z * z);
    final sun = night
        ? const [.08, .10, .15]
        : linear(key, (1 - deck) * exposure * 2.6 + deck * exposure * .75);
    return [
      x / n, y / n, z / n, //
      ...sun,
      ...linear(zenith, night ? .9 : 1),
      ...linear(haze, night ? .8 : 1),
      ...linear(Color.lerp(zenith, horizon, .4)!, .28),
    ];
  }

  @override
  bool operator ==(Object other) =>
      other is SceneMood && other.name == name && other.sunU == sunU;

  @override
  int get hashCode => Object.hash(name, sunU);
}
