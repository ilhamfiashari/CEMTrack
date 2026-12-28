import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_controller.dart';
import 'package:smart_emission_tracker/core/theme.dart';

import 'scene/scene_art.dart';
import 'scene/scene_descriptor.dart';
import 'scene/scene_grade.dart';
import 'scene/scene_models.dart';
import 'scene/scene_mood.dart';
import 'scene/scene_sprites.dart';
import 'scene_device_hints_stub.dart'
    if (dart.library.js_interop) 'scene_device_hints_web.dart'
    as device;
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
    this.cover,
    this.onReady,
    this.picture = true,
  });

  final Alignment alignment;
  final AtmosphereController? controller;
  final AtmosphereConditions? conditions;
  final bool photographic;
  final AuthLandscapeScene scene;

  /// The card in front of the scene; boats, ducks and gulls keep clear of it.
  final Rect? cover;

  /// Called once, when the scene is fit to be shown.
  final VoidCallback? onReady;

  /// Whether a phone shows the picture with all the moving things in it.
  /// False leaves the bare photograph, for a page that adds its own.
  final bool picture;

  /// Phones and tablets draw no moving scene: it is more than many of them
  /// can do while a form is being filled in.
  static bool get onPhone => debugOnPhone ?? device.mobileDevice;

  @visibleForTesting
  static bool? debugOnPhone;

  /// Loads the picture of [scene] for this hour, ahead of the page with it.
  static void fetch(BuildContext context, AuthLandscapeScene scene) {
    if (!onPhone && device.preferStaticScene) return;
    final night = AtmosphereScope.of(context).conditions.night;
    precacheImage(
      AssetImage(
        onPhone
            ? AuthLandscapeGeometry.pictureFor(scene, night: night)
            : night
            ? AuthLandscapeGeometry.nightFor(scene)
            : AuthLandscapeGeometry.dayFor(scene),
      ),
      context,
      onError: (_, _) {},
    );
  }

  @override
  State<AuthSkyBackdrop> createState() => _AuthSkyBackdropState();
}

/// One finished picture of the scene: the plate in the light of [mood], and
/// the conditions everything in front of it is drawn for.
class _ScenePlate {
  const _ScenePlate(this.key, this.conditions, this.mood, this.image);

  final String key;
  final AtmosphereConditions conditions;
  final SceneMood? mood;

  /// Owned: a relit copy, or a clone of the photograph.
  final ui.Image image;
}

class _AuthSkyBackdropState extends State<AuthSkyBackdrop>
    with SingleTickerProviderStateMixin {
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
  SceneSprites? _sprites;
  SceneArt? _art;
  bool _requestedSprites = false;
  bool _requestedArt = false;

  /// Whether [SceneArt] has finished loading, with or without shaders.
  bool _artSettled = false;

  /// The plate on screen, and the key of the one being made.
  _ScenePlate? _plate;
  String? _making;

  /// The last frame of the previous light, dissolving over the new one.
  final _sceneKey = GlobalKey();
  ui.Image? _former;
  bool _fadeArmed = false;
  late final AnimationController _fade =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1600),
      )..addStatusListener((status) {
        if (status.isCompleted) _dropFormer();
      });
  late final Animation<double> _formerOpacity = Tween(
    begin: 1.0,
    end: 0.0,
  ).animate(CurvedAnimation(parent: _fade, curve: Curves.easeInOutSine));
  bool _reportedReady = false;

  void _reportReady() {
    if (_reportedReady) return;
    _reportedReady = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onReady?.call();
    });
  }

  bool _isStaticMode(BuildContext context) {
    return AuthSkyBackdrop.onPhone ||
        device.preferStaticScene ||
        MediaQuery.disableAnimationsOf(context);
  }

  int _staticCacheWidth(BuildContext context) {
    final media = MediaQuery.of(context);
    final logicalWidth = media.size.width > 0 ? media.size.width : 480.0;
    return (logicalWidth * media.devicePixelRatio).round().clamp(720, 1440);
  }

  void _ensureSprites() {
    if (_requestedSprites) return;
    _requestedSprites = true;
    SceneSprites.shared().then(
      (sprites) {
        if (mounted) setState(() => _sprites = sprites);
      },
      onError: (Object _) {
        // Layers paint without sprites; the scene never fails the page.
      },
    );
    if (widget.photographic) _ensureArt();
  }

  void _ensureArt() {
    if (_requestedArt) return;
    _requestedArt = true;
    SceneArt.shared().then((art) {
      if (!mounted) return;
      setState(() {
        _art = art;
        _artSettled = true;
      });
    });
  }

  /// Makes the plate for [key] unless it is on screen or on its way. The
  /// relit copy is painted once here; frames only ever sample it.
  void _preparePlate(
    String key,
    AtmosphereConditions conditions,
    SceneMood? mood,
  ) {
    if (_plate?.key == key || _making == key) return;
    final photo = _photoInfo?.image;
    if (photo == null || !_artSettled) return;
    _making = key;
    final source = photo.clone();
    final art = _art;
    final scene = widget.scene;
    Future<_ScenePlate> make() async {
      // Never during the build that asked for it.
      await null;
      if (mood == null || art == null || !SceneGrade.available(art, scene)) {
        return _ScenePlate(key, conditions, null, source);
      }
      try {
        final image = await SceneGrade.bake(
          source,
          art: art,
          mood: mood,
          scene: scene,
        );
        source.dispose();
        return _ScenePlate(key, conditions, mood, image);
      } catch (error) {
        debugPrint('Scene relighting unavailable: $error');
        return _ScenePlate(key, conditions, null, source);
      }
    }

    make().then((plate) {
      if (!mounted || _making != key) {
        plate.image.dispose();
        return;
      }
      _making = null;
      _showPlate(plate);
    });
  }

  void _showPlate(_ScenePlate plate) {
    final old = _plate;
    // The first plate dissolves in as well when its light differs from the
    // photograph that stood in for it.
    final former =
        old == null && plate.mood == null ||
            MediaQuery.disableAnimationsOf(context)
        ? null
        : _snapshot();
    if (former != null) {
      _dropFormer();
      _fade.reset();
      _former = former;
      _fadeArmed = true;
      // Start once the new canopy is cut; at the latest in half a second.
      Future<void>.delayed(const Duration(milliseconds: 500), _startFade);
    }
    setState(() => _plate = plate);
    if (old != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => old.image.dispose());
    }
  }

  /// The scene as it was last painted, or null where the renderer cannot say.
  ui.Image? _snapshot() {
    final boundary = _sceneKey.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary || !boundary.hasSize) return null;
    try {
      return boundary.toImageSync(
        pixelRatio: math.min(1.5, MediaQuery.devicePixelRatioOf(context)),
      );
    } catch (_) {
      return null;
    }
  }

  void _startFade() {
    if (!mounted || !_fadeArmed) return;
    _fadeArmed = false;
    _fade.forward(from: 0);
  }

  void _dropFormer() {
    final former = _former;
    if (former == null) return;
    _former = null;
    if (mounted) setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) => former.dispose());
  }

  /// The scene has its plate and canopy.
  void _sceneReady() {
    if (_plate == null) return;
    _reportReady();
    if (_fadeArmed) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _startFade());
    }
  }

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
      (info, _) => _takeCloud(info, revision),
    );
    _cloudStream!.addListener(_cloudListener!);
  }

  /// The cloud texture's own soft alpha edge is drawn as is: no blur pass at
  /// load time and none per frame.
  void _takeCloud(ImageInfo info, int revision) {
    if (!mounted || revision != _cloudRevision) {
      info.dispose();
      return;
    }
    final previous = _cloudInfo;
    setState(() => _cloudInfo = info);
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
    _plate?.image.dispose();
    _former?.dispose();
    _former = null;
    _fade.dispose();
    if (_cloudListener != null) _cloudStream?.removeListener(_cloudListener!);
    _cloudInfo?.dispose();
    if (_duckListener != null) _duckStream?.removeListener(_duckListener!);
    _duckInfo?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final conditions = widget.conditions ?? _controller!.conditions;
    final staticMode = _isStaticMode(context);
    if (!staticMode) _ensureSprites();
    if (widget.photographic) {
      return _photographicScene(conditions, staticMode: staticMode);
    }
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
    final overlayDecoration = BoxDecoration(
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
    );
    final plateAsset = _illustratedAsset(conditions.night);
    final plateKey = ValueKey(
      conditions.night ? 'atmosphere-night' : 'atmosphere-day',
    );
    return ExcludeSemantics(
      child: IgnorePointer(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (staticMode)
              Image.asset(
                plateAsset,
                key: plateKey,
                fit: BoxFit.cover,
                alignment: widget.alignment,
                cacheWidth: _staticCacheWidth(context),
                filterQuality: FilterQuality.medium,
                gaplessPlayback: true,
                color: tint,
                colorBlendMode: BlendMode.modulate,
              )
            else
              // The tint is the image's own paint colour filter: the same
              // modulate as a ColorFiltered, without an offscreen layer.
              TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: tint),
                duration: const Duration(seconds: 5),
                builder: (context, color, _) => Image.asset(
                  plateAsset,
                  key: plateKey,
                  fit: BoxFit.cover,
                  alignment: widget.alignment,
                  gaplessPlayback: true,
                  color: color ?? tint,
                  colorBlendMode: BlendMode.modulate,
                ),
              ),
            if (staticMode)
              DecoratedBox(decoration: overlayDecoration)
            else
              AnimatedContainer(
                duration: const Duration(seconds: 5),
                decoration: overlayDecoration,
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
            SkyAmbience(
              isDark: conditions.night,
              conditions: conditions,
              scene: widget.scene,
              landscapeAlignment: widget.alignment,
              sprites: staticMode ? null : _sprites,
              staticOnly: staticMode,
            ),
          ],
        ),
      ),
    );
  }

  /// The illustrated plate. Only scenes with their own illustration use the
  /// descriptor; the roadside default keeps the eco city plate it always had.
  String _illustratedAsset(bool night) {
    if (widget.scene == AuthLandscapeScene.ecoCity) {
      final descriptor = AuthSceneDescriptor.of(widget.scene);
      return night ? descriptor.nightAsset : descriptor.dayAsset;
    }
    return night
        ? 'assets/images/login_eco_city_dark.webp'
        : 'assets/images/login_eco_city.webp';
  }

  /// Stands in while the full photograph downloads: the small copy the web
  /// splash already fetched, over the colours of the scene. Never blank.
  Widget _placeholder(bool night, Color tint) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: night
            ? const [Color(0xFF0A1A38), Color(0xFF1D3358), Color(0xFF0A1B33)]
            : const [Color(0xFF5FB0EE), Color(0xFFD4EBFA), Color(0xFF4D93B4)],
      ),
    ),
    child:
        kIsWeb &&
            widget.scene == AuthLandscapeScene.roadside &&
            MediaQuery.sizeOf(context).aspectRatio > .75
        ? Image.network(
            night ? 'splash/night.webp' : 'splash/day.webp',
            fit: BoxFit.cover,
            alignment: widget.alignment,
            color: tint,
            colorBlendMode: BlendMode.modulate,
            errorBuilder: (_, _, _) => const SizedBox.expand(),
          )
        : const SizedBox.expand(),
  );

  Widget _phonePicture(bool night, Color tint) => ExcludeSemantics(
    child: IgnorePointer(
      child: Image.asset(
        AuthLandscapeGeometry.pictureFor(widget.scene, night: night),
        key: ValueKey(night ? 'atmosphere-night' : 'atmosphere-day'),
        fit: BoxFit.cover,
        alignment: AuthLandscapeGeometry.pictureAlignment,
        width: double.infinity,
        height: double.infinity,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        color: tint,
        colorBlendMode: BlendMode.modulate,
        frameBuilder: (context, child, frame, _) {
          if (frame == null) return _placeholder(night, tint);
          _reportReady();
          return child;
        },
      ),
    ),
  );

  Widget _photographicScene(
    AtmosphereConditions conditions, {
    required bool staticMode,
  }) {
    final asset = conditions.night
        ? AuthLandscapeGeometry.nightFor(widget.scene)
        : AuthLandscapeGeometry.dayFor(widget.scene);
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
    final target = Color.lerp(
      tint,
      weatherTint,
      conditions.storm
          ? .72
          : conditions.wet
          ? .48
          : 0,
    )!;
    final mood = SceneMood.of(conditions, scene: widget.scene);
    final key = '$asset ${mood?.name}';
    // The photograph while its relit copy is on the way. Copy on a dark sky
    // is light already, so the sky must not still be that of noon.
    final standIn = !conditions.night && (mood?.readsDark ?? false)
        ? Color.lerp(target, const Color(0xFF000000), .32)!
        : target;
    if (AuthSkyBackdrop.onPhone && widget.picture) {
      return _phonePicture(conditions.night, standIn);
    }
    // Relighting is a GPU program, which phones are spared as well.
    if (!staticMode || (mood != null && !AuthSkyBackdrop.onPhone)) {
      _ensureArt();
      _resolvePhoto(asset);
      _preparePlate(key, conditions, mood);
    }
    if (staticMode && mood != null && _plate?.key == key) {
      // The relit photograph, still.
      _reportReady();
      return ExcludeSemantics(
        child: IgnorePointer(
          child: ClipRect(
            child: SkyAmbience(
              key: const ValueKey('auth-sky-ambience'),
              isDark: conditions.night,
              conditions: conditions,
              photographic: true,
              scene: widget.scene,
              landscapeImage: _plate!.image,
              landscapeAlignment: widget.alignment,
              mood: _plate!.mood,
              plateTint: _plate!.mood == null ? target : Colors.white,
              staticOnly: true,
            ),
          ),
        ),
      );
    }
    if (staticMode) {
      // Crisp photograph for reduced motion, data saver and the smallest
      // devices: no sprite baking, no cloud/duck texture decode, no canopy
      // blur cutout, no ticker, and exact physical-width decode for sharp UI.
      final glazeTop = switch (conditions.phase) {
        SkyPhase.sunrise => const Color(0x28FFB98A),
        SkyPhase.day => const Color(0x1493D8FF),
        SkyPhase.afternoon => const Color(0x22FFD599),
        SkyPhase.sunset => const Color(0x2CD67E8A),
        SkyPhase.night => const Color(0x260A1931),
      };
      return ExcludeSemantics(
        child: IgnorePointer(
          child: ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: Image.asset(
                    asset,
                    key: ValueKey(
                      conditions.night ? 'atmosphere-night' : 'atmosphere-day',
                    ),
                    fit: BoxFit.cover,
                    alignment: widget.alignment,
                    cacheWidth: _staticCacheWidth(context),
                    filterQuality: FilterQuality.medium,
                    gaplessPlayback: true,
                    frameBuilder: (context, child, frame, _) {
                      if (frame == null) {
                        return _placeholder(conditions.night, standIn);
                      }
                      _reportReady();
                      return child;
                    },
                    color: target,
                    colorBlendMode: BlendMode.modulate,
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        glazeTop,
                        Colors.transparent,
                        conditions.night
                            ? const Color(0x2E061022)
                            : const Color(0x160C2233),
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
                SkyAmbience(
                  key: const ValueKey('auth-sky-ambience'),
                  isDark: conditions.night,
                  conditions: conditions,
                  photographic: true,
                  scene: widget.scene,
                  landscapeAlignment: widget.alignment,
                  plateTint: target,
                  staticOnly: true,
                ),
              ],
            ),
          ),
        ),
      );
    }
    final compact = MediaQuery.sizeOf(context).shortestSide < 600;
    _resolveCloud(compact);
    if (!SceneModels.supported) _resolveDucks(compact);
    // Until the plate for the new light is ready, the scene stays in the old
    // one: sky, lake and boats change together.
    final plate = _plate;
    final shown = plate == null || plate.key == key
        ? conditions
        : plate.conditions;
    // The tint is each image's own colour filter (plate, canopy), never a
    // ColorFiltered over the animated stack: that would be an offscreen
    // layer on every frame, and wrapping or unwrapping it would remount
    // SkyAmbience. The tree below keeps one shape whatever the tint.
    return ExcludeSemantics(
      child: IgnorePointer(
        child: ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                key: _sceneKey,
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: target),
                  duration: const Duration(seconds: 3),
                  builder: (context, color, _) => Stack(
                    fit: StackFit.expand,
                    children: [
                      if (plate == null)
                        Image.asset(
                          asset,
                          fit: BoxFit.cover,
                          alignment: widget.alignment,
                          gaplessPlayback: true,
                          frameBuilder: (context, child, frame, _) =>
                              frame == null
                              ? _placeholder(conditions.night, standIn)
                              : child,
                          color: standIn,
                          colorBlendMode: BlendMode.modulate,
                          key: ValueKey(
                            conditions.night
                                ? 'atmosphere-night'
                                : 'atmosphere-day',
                          ),
                        ),
                      SkyAmbience(
                        key: const ValueKey('auth-sky-ambience'),
                        isDark: shown.night,
                        conditions: shown,
                        photographic: true,
                        scene: widget.scene,
                        landscapeImage: plate?.image,
                        mood: plate?.mood,
                        cloudImage: _cloudInfo?.image,
                        duckImage: _duckInfo?.image,
                        landscapeAlignment: widget.alignment,
                        sprites: _sprites,
                        art: _art,
                        plateTint: color ?? target,
                        cover: widget.cover,
                        onReady: _sceneReady,
                      ),
                    ],
                  ),
                ),
              ),
              if (_former case final former?)
                RawImage(
                  image: former,
                  fit: BoxFit.fill,
                  opacity: _formerOpacity,
                ),
            ],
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
    sceneReadsDark(AtmosphereScope.of(context).conditions);

/// Whether copy on the sky has to be light: at night, after sunset and under
/// the black clouds of a storm.
bool sceneReadsDark(AtmosphereConditions conditions) =>
    conditions.night || (SceneMood.of(conditions)?.readsDark ?? false);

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
        final retheme = light && sceneReadsDark(source.conditions);
        final dark = !light || retheme;
        final inner = Builder(
          builder: (context) {
            final shortest = MediaQuery.sizeOf(context).shortestSide;
            final lightweightShadow =
                device.preferLightweightScene ||
                (shortest > 0 && shortest < 600);
            return DefaultTextStyle.merge(
              style: TextStyle(
                shadows: lightweightShadow
                    ? [
                        Shadow(
                          color: dark
                              ? const Color(0xB3040B16)
                              : const Color(0xE6FFFFFF),
                          blurRadius: 7,
                        ),
                        Shadow(
                          color: dark
                              ? const Color(0x99040B16)
                              : const Color(0xD9FFFFFF),
                          blurRadius: 3,
                        ),
                      ]
                    : [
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
            );
          },
        );
        if (!retheme) return inner;
        return Theme(data: appTheme(isDark: true), child: inner);
      },
    );
  }
}

/// No gradient veil anywhere. Light scenes get nothing over the photo; dark
/// scenes (dark theme or the night photo) get an even dim, stronger when the
/// dark theme meets a daytime photo, so light copy holds up against clouds. Copy legibility mostly comes from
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
            // Pale copy of the dark theme over a sunlit sky needs more.
            color: const Color(
              0xFF081426,
            ).withValues(alpha: source.conditions.night ? .16 : .42),
            child: const SizedBox.expand(),
          ),
        );
      },
    );
  }
}
