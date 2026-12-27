import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';

import 'scene/canopy_cutout.dart';
import 'scene/canopy_layer.dart';
import 'scene/night_layer.dart';
import 'scene/particle_layer.dart';
import 'scene/scene_art.dart';
import 'scene/scene_clock.dart';
import 'scene/scene_descriptor.dart';
import 'scene/scene_frame.dart';
import 'scene/scene_layers.dart';
import 'scene/scene_models.dart';
import 'scene/scene_mood.dart';
import 'scene/scene_pacer.dart';
import 'scene/scene_sprites.dart';
import 'scene/sky_layer.dart';
import 'scene/water_layer.dart';
import 'scene/weather_layer.dart';
import 'living_landscape.dart';
import 'scene_frame_budget.dart';

/// Shared, non-interactive atmosphere. All motion repaints an isolated canvas;
/// forms never rebuild at animation speed. A still composition remains when
/// reduced motion is requested, when hidden, or when the app is backgrounded.
class SkyAmbience extends StatefulWidget {
  const SkyAmbience({
    super.key,
    required this.isDark,
    this.conditions,
    this.landscapeImage,
    this.cloudImage,
    this.duckImage,
    this.landscapeAlignment = Alignment.centerRight,
    this.photographic = false,
    this.scene = AuthLandscapeScene.roadside,
    this.sprites,
    this.art,
    this.plateTint = SceneFrame.noTint,
    this.mood,
    this.staticOnly = false,
    this.cover,
    this.onReady,
    @visibleForTesting this.debugQuality,
  });

  final bool isDark;
  final AtmosphereConditions? conditions;
  final ui.Image? landscapeImage;
  final ui.Image? cloudImage;
  final ui.Image? duckImage;
  final Alignment landscapeAlignment;
  final bool photographic;
  final AuthLandscapeScene scene;

  /// Baked scene sprites; null until they are ready. Every layer paints
  /// without them.
  final SceneSprites? sprites;

  /// Shaders, boats and masks; null until loaded. The scene paints without.
  final SceneArt? art;

  /// Light of the hour multiplied into the whole scene: the plate and the
  /// canopy take it as their images' colour filter and every other layer
  /// multiplies its own colours (see [SceneFrame.tint]). Unlike a
  /// ColorFiltered over the stack it costs no offscreen layer, and changing
  /// it never changes the widget tree.
  final Color plateTint;

  /// The light [landscapeImage] has been regraded to; null while it is the
  /// photograph as shot.
  final SceneMood? mood;

  /// When true (reduced motion, data saver, or the smallest devices),
  /// skips all sprite/canopy baking, tickers, and animated overlay painters.
  final bool staticOnly;

  /// What stands in front of the scene, in its own coordinates.
  final Rect? cover;

  /// Called when the plate and its canopy are complete.
  final VoidCallback? onReady;

  /// Pins the quality tier instead of letting the frame budget choose it.
  /// Tests only. A pinned `still` never starts the ticker.
  final SceneQuality? debugQuality;

  @override
  State<SkyAmbience> createState() => _SkyAmbienceState();
}

class _SkyAmbienceState extends State<SkyAmbience>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final ScenePacer _pacer = ScenePacer(this, _onTick);
  final SceneClock _clock = SceneClock();
  final _frameBudget = SceneFrameBudget();

  /// 3D objects of the lakes; null where they stay sprites.
  SceneModels? _models;

  /// What the layers painted last; the 3D objects are drawn for it.
  SceneFrame? _frame;
  bool _foreground = true;
  bool _focused = true;
  bool _watchingTimings = false;

  /// Baked canopy cutouts, least recently used first: one per plate image,
  /// so the day and night plates each keep theirs. Each entry is (this
  /// state's own clone of the plate, its cutout); both are disposed here.
  final List<(ui.Image, ui.Image)> _cutouts = [];
  final Set<ui.Image> _baking = {};
  static const _cachedCutouts = 2;

  SceneQuality get _quality => widget.staticOnly
      ? SceneQuality.still
      : (widget.debugQuality ?? _frameBudget.quality);

  AtmosphereConditions get _conditions =>
      widget.conditions ?? AtmosphereConditions(now: DateTime.now());

  bool _onTick(Duration elapsed) {
    final previous = _frameBudget.quality;
    final dt = _frameBudget.take(elapsed, allowDegrade: _focused);
    _qualityChanged(previous);
    if (dt == null) return false;
    _clock.advance(dt, _conditions);
    _renderModels();
    return true;
  }

  void _renderModels() {
    final frame = _frame;
    final size = context.size;
    if (frame == null || size == null) return;
    _models?.render(
      frame,
      size,
      MediaQuery.devicePixelRatioOf(context),
      cover: widget.cover,
    );
  }

  void _loadModels() {
    if (widget.staticOnly || !_hasCanopy || _models != null) return;
    if (!SceneModels.supported) return;
    _models = SceneModels();
    SceneModels.load().then((ready) {
      if (!mounted || !ready || _pacer.isActive) return;
      // Nothing moves (reduced motion): show one finished frame.
      _renderModels();
      _clock.advance(0, _conditions);
    });
  }

  void _onTimings(List<ui.FrameTiming> timings) {
    if (!_focused) return;
    final previous = _frameBudget.quality;
    for (final timing in timings) {
      _frameBudget.recordFrameCost(
        timing.buildDuration > timing.rasterDuration
            ? timing.buildDuration
            : timing.rasterDuration,
      );
    }
    _qualityChanged(previous);
  }

  void _qualityChanged(SceneQuality previous) {
    if (!mounted || previous == _frameBudget.quality) return;
    setState(() {});
    _syncTicker();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bakeCutout();
    _loadModels();
  }

  @override
  void didUpdateWidget(SkyAmbience oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.debugQuality != widget.debugQuality ||
        oldWidget.staticOnly != widget.staticOnly) {
      _syncTicker();
    }
    if (oldWidget.landscapeImage != widget.landscapeImage ||
        oldWidget.photographic != widget.photographic ||
        oldWidget.scene != widget.scene ||
        oldWidget.staticOnly != widget.staticOnly) {
      _bakeCutout();
      _loadModels();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _frameBudget.setViewport(MediaQuery.sizeOf(context));
    _syncTicker();
  }

  bool get _hasCanopy =>
      widget.photographic && widget.scene != AuthLandscapeScene.ecoCity;

  /// Whether the cached handle [a] and [b] are the same plate (a clone shares
  /// the pixels). The web engine asserts that the receiver of `isCloneOf` is
  /// not disposed; the same check here makes the VM tests catch it too.
  static bool _samePlate(ui.Image a, ui.Image? b) {
    assert(!a.debugDisposed, 'a cached plate handle was disposed');
    return b != null && (a == b || a.isCloneOf(b));
  }

  /// The cached cutout for [plate], marked as most recently used.
  ui.Image? _cutoutFor(ui.Image? plate) {
    if (plate == null) return null;
    for (var i = 0; i < _cutouts.length; i++) {
      final entry = _cutouts[i];
      if (_samePlate(entry.$1, plate)) {
        if (i != _cutouts.length - 1) {
          _cutouts
            ..removeAt(i)
            ..add(entry);
        }
        return entry.$2;
      }
    }
    return null;
  }

  /// Bakes the cutout of the current plate unless it is cached or already
  /// baking. A day/night swap or a resized plate gets its own cutout.
  ///
  /// The cache and the bake hold their own clone of the plate: the backdrop
  /// disposes its handle after the frame that swaps plates, and a disposed
  /// handle must never be asked `isCloneOf`.
  void _bakeCutout() {
    if (widget.staticOnly) return;
    final plate = widget.landscapeImage;
    if (!_hasCanopy || plate == null) return;
    if (_cutoutFor(plate) != null ||
        _baking.any((baking) => _samePlate(baking, plate))) {
      return;
    }
    final key = plate.clone();
    _baking.add(key);
    CanopyCutout.bake(key).then(
      (cutout) {
        _baking.remove(key);
        if (!mounted) {
          key.dispose();
          cutout.dispose();
          return;
        }
        setState(() => _cutouts.add((key, cutout)));
        while (_cutouts.length > _cachedCutouts) {
          // Least recently used first, never the plate on screen.
          final (evictedKey, evicted) = _cutouts.removeAt(
            _cutouts.indexWhere(
              (entry) => !_samePlate(entry.$1, widget.landscapeImage),
            ),
          );
          evictedKey.dispose();
          // A painter can still be using the old cutout this frame.
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => evicted.dispose(),
          );
        }
      },
      onError: (Object _) {
        // Engines without image snapshots keep the static plate: no canopy
        // motion, and clouds stay hidden rather than cross the tree.
        _baking.remove(key);
        key.dispose();
      },
    );
  }

  /// The on-screen keyboard is up: the scene holds its pose, so every frame
  /// of a phone goes to the field being filled in.
  bool get _typing {
    final view = View.of(context);
    return view.viewInsets.bottom / view.devicePixelRatio > 120;
  }

  @override
  void didChangeMetrics() {
    if (mounted) _syncTicker();
  }

  /// A menu, sheet or dialog leaves the scene in view, so it keeps moving
  /// behind them; a page that covers it turns [TickerMode] off.
  void _syncTicker() {
    final enabled =
        !widget.staticOnly &&
        _foreground &&
        _quality != SceneQuality.still &&
        !_typing &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    if (enabled != _watchingTimings) {
      _watchingTimings = enabled;
      if (enabled) {
        SchedulerBinding.instance.addTimingsCallback(_onTimings);
      } else {
        SchedulerBinding.instance.removeTimingsCallback(_onTimings);
      }
    }
    final interval = _frameBudget.pace;
    if (_pacer.isActive && (!enabled || _pacer.interval != interval)) {
      _pacer.stop();
    }
    if (enabled && !_pacer.isActive) {
      _frameBudget.reset();
      _pacer
        ..interval = interval
        ..start();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Clicking the browser URL bar or leaving the window unfocused emits
    // `inactive` while the scene is still visible on screen — keep animating
    // smoothly and only pause when the tab/app is actually hidden or paused.
    _focused = state == AppLifecycleState.resumed;
    _foreground =
        state == AppLifecycleState.resumed ||
        state == AppLifecycleState.inactive;
    _syncTicker();
  }

  @override
  void dispose() {
    if (_watchingTimings) {
      SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    }
    WidgetsBinding.instance.removeObserver(this);
    _pacer.dispose();
    _clock.dispose();
    _models?.dispose();
    for (final (key, cutout) in _cutouts) {
      key.dispose();
      cutout.dispose();
    }
    _cutouts.clear();
    // A bake still running keeps its key until it completes, then disposes
    // both (the bake may still be reading the key's pixels).
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.staticOnly) {
      if (!widget.photographic || widget.landscapeImage == null) {
        return const SizedBox.shrink();
      }
      final hasTint =
          widget.mood == null && widget.plateTint != SceneFrame.noTint;
      return ExcludeSemantics(
        child: IgnorePointer(
          child: RepaintBoundary(
            key: const ValueKey(SceneLayerKeys.plate),
            child: RawImage(
              image: widget.landscapeImage,
              fit: BoxFit.cover,
              alignment: widget.landscapeAlignment,
              filterQuality: FilterQuality.medium,
              color: hasTint ? widget.plateTint : null,
              colorBlendMode: BlendMode.modulate,
            ),
          ),
        ),
      );
    }
    final animate = !MediaQuery.disableAnimationsOf(context);
    // In `still` the ticker is stopped and every layer paints one finished
    // frame at the clock's current time: lights steady, moon and glints on.
    final quality = _quality;
    final canopy = _hasCanopy && widget.landscapeImage != null;
    final cutout = canopy ? _cutoutFor(widget.landscapeImage) : null;
    if (canopy && cutout != null && widget.art != null) widget.onReady?.call();
    final frame = SceneFrame(
      clock: _clock,
      conditions: _conditions,
      quality: quality,
      descriptor: AuthSceneDescriptor.of(widget.scene),
      photographic: widget.photographic,
      animate: animate,
      alignment: widget.landscapeAlignment,
      sprites: widget.sprites,
      art: widget.art,
      models: _hasCanopy ? _models : null,
      mood: widget.mood,
      tint: widget.mood?.objects ?? widget.plateTint,
    );
    _frame = frame;
    Widget layer(String key, CustomPainter painter, {Key? paintKey}) =>
        RepaintBoundary(
          key: ValueKey(key),
          child: CustomPaint(
            key: paintKey,
            painter: painter,
            size: Size.infinite,
          ),
        );
    return ExcludeSemantics(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: Stack(
            fit: StackFit.expand,
            children: [
              // The plate is a static image in its own boundary; only the
              // transparent layers above it repaint.
              if (widget.photographic)
                RepaintBoundary(
                  key: const ValueKey(SceneLayerKeys.plate),
                  child: RawImage(
                    image: widget.landscapeImage,
                    fit: BoxFit.cover,
                    alignment: widget.landscapeAlignment,
                    filterQuality: FilterQuality.medium,
                    color: frame.plateTint != SceneFrame.noTint
                        ? frame.plateTint
                        : null,
                    colorBlendMode: BlendMode.modulate,
                  ),
                ),
              layer(
                SceneLayerKeys.sky,
                SkyLayerPainter(
                  frame,
                  plate: widget.landscapeImage,
                  cloudImage: widget.cloudImage,
                  canopyReady: !_hasCanopy || cutout != null,
                ),
                paintKey: ValueKey('sky-${quality.name}'),
              ),
              // The canopy cutout covers the sky layer where the tree is, so
              // sky objects pass behind it without a per-frame saveLayer.
              if (canopy)
                layer(
                  SceneLayerKeys.canopy,
                  CanopyLayerPainter(
                    frame,
                    plate: widget.landscapeImage!,
                    cutout: cutout,
                  ),
                ),
              layer(
                SceneLayerKeys.water,
                WaterLayerPainter(
                  frame,
                  duckImage: widget.duckImage,
                  plate: widget.landscapeImage,
                ),
              ),
              layer(SceneLayerKeys.night, NightLayerPainter(frame)),
              layer(SceneLayerKeys.particles, ParticleLayerPainter(frame)),
              layer(SceneLayerKeys.weather, WeatherLayerPainter(frame)),
            ],
          ),
        ),
      ),
    );
  }
}
