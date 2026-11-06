import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_controller.dart';
import 'package:smart_emission_tracker/core/theme.dart';

import 'sky_ambience.dart';
import 'living_landscape.dart';

/// The landscape follows actual daylight, independently of the user's choice
/// of light/dark form controls. Existing page overlays protect text contrast.
class AuthSkyBackdrop extends StatefulWidget {
  const AuthSkyBackdrop({
    super.key,
    this.alignment = Alignment.centerRight,
    this.controller,
    this.conditions,
    this.photographic = false,
    this.scene = AuthLandscapeScene.roadside,
  });

  final Alignment alignment;
  final AtmosphereController? controller;
  final AtmosphereConditions? conditions;
  final bool photographic;
  final AuthLandscapeScene scene;

  @override
  State<AuthSkyBackdrop> createState() => _AuthSkyBackdropState();
}

class _AuthSkyBackdropState extends State<AuthSkyBackdrop> {
  AtmosphereController? _controller;
  bool _attached = false;
  ImageStream? _photoStream;
  ImageStreamListener? _photoListener;
  ImageInfo? _photoInfo;
  String? _photoAsset;
  ImageStream? _cloudStream;
  ImageStreamListener? _cloudListener;
  ImageInfo? _cloudInfo;
  bool? _cloudCompact;
  int _cloudRevision = 0;
  ImageStream? _duckStream;
  ImageStreamListener? _duckListener;
  ImageInfo? _duckInfo;
  bool? _duckCompact;

  void _resolveDucks(bool compact) {
    if (_duckStream != null && _duckCompact == compact) return;
    if (_duckListener != null) _duckStream?.removeListener(_duckListener!);
    final oldDucks = _duckInfo;
    _duckInfo = null;
    if (oldDucks != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => oldDucks.dispose());
    }
    _duckCompact = compact;
    _duckStream = ResizeImage.resizeIfNeeded(
      compact ? 768 : null,
      null,
      const AssetImage(AuthLandscapeGeometry.duckAsset),
    ).resolve(createLocalImageConfiguration(context));
    _duckListener = ImageStreamListener((info, synchronous) {
      if (synchronous) {
        _duckInfo = info;
      } else if (mounted) {
        setState(() => _duckInfo = info);
      } else {
        info.dispose();
      }
    });
    _duckStream!.addListener(_duckListener!);
  }

  void _resolveCloud(bool compact) {
    if (_cloudStream != null && _cloudCompact == compact) return;
    if (_cloudListener != null) _cloudStream?.removeListener(_cloudListener!);
    final oldCloud = _cloudInfo;
    _cloudInfo = null;
    if (oldCloud != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => oldCloud.dispose());
    }
    _cloudCompact = compact;
    final revision = ++_cloudRevision;
    _cloudStream = ResizeImage.resizeIfNeeded(
      compact ? 1536 : null,
      null,
      const AssetImage(AuthLandscapeGeometry.cloudAsset),
    ).resolve(createLocalImageConfiguration(context));
    _cloudListener = ImageStreamListener(
      (info, _) => _prepareCloud(info, revision),
    );
    _cloudStream!.addListener(_cloudListener!);
  }

  Future<void> _prepareCloud(ImageInfo info, int revision) async {
    ImageInfo prepared;
    try {
      final image = await LivingCloudMesh.prepareTexture(info.image);
      prepared = ImageInfo(image: image, scale: info.scale);
      info.dispose();
    } catch (_) {
      // Keep the original soft-alpha texture if offscreen image creation is
      // unavailable; never lose the photographic cloud or fail the form.
      prepared = info;
    }
    if (!mounted || revision != _cloudRevision) {
      prepared.dispose();
      return;
    }
    final previous = _cloudInfo;
    setState(() => _cloudInfo = prepared);
    if (previous != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
    }
  }

  void _resolvePhoto(String asset) {
    if (_photoAsset == asset) return;
    _photoAsset = asset;
    if (_photoListener != null) _photoStream?.removeListener(_photoListener!);
    final oldPhoto = _photoInfo;
    _photoInfo = null;
    if (oldPhoto != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => oldPhoto.dispose());
    }
    _photoStream = AssetImage(
      asset,
    ).resolve(createLocalImageConfiguration(context));
    _photoListener = ImageStreamListener((info, synchronous) {
      final previous = _photoInfo;
      if (synchronous) {
        _photoInfo = info;
      } else if (mounted) {
        setState(() => _photoInfo = info);
      } else {
        info.dispose();
      }
      // A previous painter can still be using the old texture this frame.
      if (previous != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
      }
    });
    _photoStream!.addListener(_photoListener!);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _connect();
  }

  @override
  void didUpdateWidget(AuthSkyBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller ||
        (oldWidget.conditions == null) != (widget.conditions == null)) {
      _connect();
    }
  }

  void _connect() {
    if (widget.conditions != null) {
      _disconnect();
      _controller = null;
      return;
    }
    final next = widget.controller ?? AtmosphereScope.of(context);
    if (next != _controller) {
      _disconnect();
      _controller = next;
      next.addListener(_changed);
      // A network completion cannot notify/rebuild while the parent is building.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller == next) {
          _attached = true;
          next.attach();
        }
      });
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  void _disconnect() {
    _controller?.removeListener(_changed);
    if (_attached) _controller?.detach();
    _attached = false;
  }

  @override
  void dispose() {
    _cloudRevision++;
    _disconnect();
    if (_photoListener != null) _photoStream?.removeListener(_photoListener!);
    _photoInfo?.dispose();
    if (_cloudListener != null) _cloudStream?.removeListener(_cloudListener!);
    _cloudInfo?.dispose();
    if (_duckListener != null) _duckStream?.removeListener(_duckListener!);
    _duckInfo?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final conditions = widget.conditions ?? _controller!.conditions;
    if (widget.photographic) return _photographicScene(conditions);
    final phase = conditions.phase;
    final tint = switch (phase) {
      SkyPhase.sunrise => const Color(0xFFFFD8B4),
      SkyPhase.day => Colors.white,
      SkyPhase.afternoon => const Color(0xFFFFE2B7),
      SkyPhase.sunset => const Color(0xFFDB9B89),
      SkyPhase.night => const Color(0xFFB5C4DF),
    };
    final daylightSky = switch (phase) {
      SkyPhase.sunrise => const Color(0xFFEDA785),
      SkyPhase.day => const Color(0xFFB8E7FA),
      SkyPhase.afternoon => const Color(0xFFEAC385),
      SkyPhase.sunset => const Color(0xFFAA6A7C),
      SkyPhase.night => const Color(0xFF081329),
    };
    final grey =
        conditions.wet ||
        conditions.kind == SkyWeather.overcast ||
        conditions.kind == SkyWeather.snow;
    final skyColor = conditions.storm
        ? const Color(0xFF526579)
        : grey && !conditions.night
        ? const Color(0xFF9AAEBE)
        : daylightSky;
    return ExcludeSemantics(
      child: IgnorePointer(
        child: Stack(
          fit: StackFit.expand,
          children: [
            TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: tint),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(seconds: 5),
              builder: (context, color, child) => ColorFiltered(
                colorFilter: ColorFilter.mode(
                  color ?? tint,
                  BlendMode.modulate,
                ),
                child: child!,
              ),
              child: Image.asset(
                conditions.night
                    ? 'assets/images/login_eco_city_dark.webp'
                    : 'assets/images/login_eco_city.webp',
                key: ValueKey(
                  conditions.night ? 'atmosphere-night' : 'atmosphere-day',
                ),
                fit: BoxFit.cover,
                alignment: widget.alignment,
                gaplessPlayback: true,
              ),
            ),
            AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(seconds: 5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    skyColor.withValues(
                      alpha: grey
                          ? .62
                          : phase == SkyPhase.day
                          ? .12
                          : .48,
                    ),
                    skyColor.withValues(alpha: .02),
                  ],
                  stops: const [0, .68],
                ),
              ),
            ),
            if (conditions.wet ||
                conditions.kind == SkyWeather.overcast ||
                conditions.kind == SkyWeather.snow)
              ColoredBox(
                color: const Color(0xFF263D55).withValues(
                  alpha: conditions.storm
                      ? .38
                      : conditions.wet
                      ? .22
                      : .12,
                ),
              ),
            SkyAmbience(isDark: conditions.night, conditions: conditions),
          ],
        ),
      ),
    );
  }

  Widget _photographicScene(AtmosphereConditions conditions) {
    final compact = MediaQuery.sizeOf(context).shortestSide < 600;
    _resolveCloud(compact);
    _resolveDucks(compact);
    final asset = conditions.night
        ? AuthLandscapeGeometry.nightFor(widget.scene)
        : AuthLandscapeGeometry.dayFor(widget.scene);
    _resolvePhoto(asset);
    final tint = switch (conditions.phase) {
      SkyPhase.sunrise => const Color(0xFFFFCFAD),
      SkyPhase.day => Colors.white,
      SkyPhase.afternoon => const Color(0xFFFFE4BD),
      SkyPhase.sunset => const Color(0xFFCF9B9F),
      SkyPhase.night => Colors.white,
    };
    final weatherTint = conditions.storm
        ? const Color(0xFF677C91)
        : conditions.wet || conditions.kind == SkyWeather.overcast
        ? const Color(0xFFBDC7CE)
        : Colors.white;
    return ExcludeSemantics(
      child: IgnorePointer(
        child: ClipRect(
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(
              end: Color.lerp(
                tint,
                weatherTint,
                conditions.storm
                    ? .72
                    : conditions.wet
                    ? .48
                    : 0,
              ),
            ),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(seconds: 3),
            builder: (context, color, child) => color == Colors.white
                ? child!
                : ColorFiltered(
                    colorFilter: ColorFilter.mode(
                      color ?? tint,
                      BlendMode.modulate,
                    ),
                    child: child!,
                  ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_photoInfo == null)
                  Image.asset(
                    asset,
                    fit: BoxFit.cover,
                    alignment: widget.alignment,
                    gaplessPlayback: true,
                    key: ValueKey(
                      conditions.night ? 'atmosphere-night' : 'atmosphere-day',
                    ),
                  ),
                SkyAmbience(
                  isDark: conditions.night,
                  conditions: conditions,
                  photographic: true,
                  scene: widget.scene,
                  landscapeImage: _photoInfo?.image,
                  cloudImage: _cloudInfo?.image,
                  duckImage: _duckInfo?.image,
                  landscapeAlignment: widget.alignment,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Whether the scene behind the copy is dark: either the app theme is dark or
/// the photo is the night one (the photo follows the clock, not the theme).
bool authSceneDark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ||
    AtmosphereScope.of(context).conditions.night;

/// Keeps copy that sits directly on the scene readable without a gradient
/// veil: a night photo under a light theme re-themes [child] as dark, and every
/// text inherits a soft shadow so it holds up against bright clouds or foliage.
/// Cards that should follow the user's theme must stay outside it.
class AuthSceneTheme extends StatelessWidget {
  const AuthSceneTheme({super.key, this.child, this.builder, this.controller})
    : assert(child != null || builder != null);

  final Widget? child;
  final WidgetBuilder? builder;
  final AtmosphereController? controller;

  @override
  Widget build(BuildContext context) {
    final source = controller ?? AtmosphereScope.of(context);
    final light = Theme.of(context).brightness == Brightness.light;
    return ListenableBuilder(
      listenable: source,
      builder: (context, _) {
        final retheme = light && source.conditions.night;
        final dark = !light || retheme;
        final inner = Builder(
          builder: (context) => DefaultTextStyle.merge(
            style: TextStyle(
              shadows: [
                Shadow(
                  color: dark
                      ? const Color(0x8C040B16)
                      : const Color(0xB3FFFFFF),
                  blurRadius: 10,
                ),
                Shadow(
                  color: dark
                      ? const Color(0x66040B16)
                      : const Color(0x80FFFFFF),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: builder != null ? Builder(builder: builder!) : child!,
          ),
        );
        if (!retheme) return inner;
        return Theme(data: appTheme(isDark: true), child: inner);
      },
    );
  }
}

/// No gradient veil anywhere. Light scenes get nothing over the photo; dark
/// scenes (dark theme or the night photo) get an even, barely-there dim so
/// light copy holds up against bright clouds. Copy legibility mostly comes from
/// [AuthSceneTheme]'s text shadow.
class AuthLandscapeScrim extends StatelessWidget {
  const AuthLandscapeScrim({super.key, this.controller});

  final AtmosphereController? controller;

  @override
  Widget build(BuildContext context) {
    final themeDark = Theme.of(context).brightness == Brightness.dark;
    final source = controller ?? AtmosphereScope.of(context);
    return ListenableBuilder(
      listenable: source,
      builder: (context, _) {
        if (!themeDark && !source.conditions.night) {
          return const SizedBox.shrink();
        }
        return IgnorePointer(
          child: ColoredBox(
            color: const Color(0xFF081426).withValues(alpha: .16),
            child: const SizedBox.expand(),
          ),
        );
      },
    );
  }
}
