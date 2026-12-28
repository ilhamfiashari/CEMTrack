import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:smart_emission_tracker/core/widgets/copyright_overlay.dart';
import 'package:smart_emission_tracker/imports.dart';

import 'auth_language_button.dart';
import 'auth_shell.dart';
import 'auth_sky_backdrop.dart';
import 'living_landscape.dart';

/// What one page shows around its form.
@immutable
class AuthScenery {
  const AuthScenery({
    required this.title,
    required this.lead,
    this.scene = AuthLandscapeScene.roadside,
    this.showApkDownload = false,
    this.foreground,
  });

  final String title;
  final String lead;
  final AuthLandscapeScene scene;
  final bool showApkDownload;
  final Widget? foreground;

  @override
  bool operator ==(Object other) =>
      other is AuthScenery &&
      other.title == title &&
      other.lead == lead &&
      other.scene == scene &&
      other.showApkDownload == showApkDownload &&
      other.foreground == foreground;

  @override
  int get hashCode =>
      Object.hash(title, lead, scene, showApkDownload, foreground);
}

/// How one form takes the place of another: the old one is nearly gone when the
/// new one arrives, both moving a little the same way. The card, the landscape and
/// the header stay where they are.
Page<void> authStagePage({required LocalKey key, required Widget child}) =>
    CustomTransitionPage<void>(
      key: key,
      transitionDuration: AuthStage.change,
      reverseTransitionDuration: AuthStage.change,
      transitionsBuilder: _changeForms,
      child: child,
    );

Widget _changeForms(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondary,
  Widget child,
) {
  final still = MediaQuery.disableAnimationsOf(context);
  return AnimatedBuilder(
    animation: Listenable.merge([animation, secondary]),
    child: child,
    builder: (context, child) {
      final enter = animation.value;
      final leave = secondary.value;
      final opacity =
          const Interval(.26, .9, curve: Curves.easeOut).transform(enter) *
          (1 - const Interval(0, .44, curve: Curves.easeOut).transform(leave));
      final shift = still
          ? 0.0
          : 22 * (1 - Curves.easeOutCubic.transform(enter)) -
                22 * Curves.easeInOutCubic.transform(leave);
      return Opacity(
        opacity: opacity.clamp(0, 1),
        child: Transform.translate(offset: Offset(shift, 0), child: child),
      );
    },
  );
}

/// Where things stand for one window size.
@immutable
class _Plan {
  const _Plan._({
    required this.wide,
    required this.size,
    required this.column,
    required this.top,
    required this.alignment,
    required this.short,
  });

  factory _Plan.of(Size size, EdgeInsets safe) {
    if (size.width < AuthShell.wideBreakpoint) {
      return _Plan._(
        wide: false,
        size: size,
        column: Rect.zero,
        top: safe.top,
        alignment: _carInSight,
        short: false,
      );
    }
    final short = size.height < 820;
    // The car stands at the right edge of the photograph. The card keeps to
    // its left, on every scene, so it stays put from page to page.
    final plate = AuthLandscapeGeometry.imageRect(size, _carInSight);
    final car =
        plate.left +
        plate.width *
            AuthLandscapeGeometry.car.left /
            AuthLandscapeGeometry.referenceSize.width;
    final right = math.min(car - 20, size.width - safe.right - 32);
    final width = (size.width * .31).clamp(400.0, 468.0);
    return _Plan._(
      wide: true,
      size: size,
      column: Rect.fromLTRB(
        right - width,
        safe.top + (short ? 56 : 78),
        right,
        size.height - safe.bottom - (short ? 10 : 26),
      ),
      top: safe.top,
      alignment: _carInSight,
      short: short,
    );
  }

  /// The right edge of the photograph is always in the picture.
  static const _carInSight = Alignment(1, .6);

  final bool wide;
  final Size size;

  /// The space a card may take (wide). It stands in the middle of it.
  final Rect column;

  /// What the status bar takes.
  final double top;
  final Alignment alignment;

  /// A desktop window less than 820 px high.
  final bool short;

  bool get tablet => size.width >= 600;

  static const radius = 24.0;

  /// The lowest the sheet starts (narrow). The landscape is as high as this
  /// and stays so; the sheet lies over the rest of it.
  double get lowest => math.max(top + 200, size.height * .56);

  /// Where the sheet starts (narrow): as low as a form of [form] height lets
  /// it, so that the landscape gets all the room the form does not need. While
  /// somebody types ([keyboard] high) the form comes first.
  double sheetTop(double form, double keyboard) {
    final highest =
        top + (keyboard > 0 ? 66 : math.min(188, size.height * .26));
    return (size.height - keyboard - form).clamp(highest, lowest);
  }

  EdgeInsets get cardPadding => short
      ? const EdgeInsets.symmetric(horizontal: 32, vertical: 18)
      : EdgeInsets.symmetric(
          horizontal: 36,
          vertical: size.height < 980 ? 25 : 34,
        );

  @override
  bool operator ==(Object other) =>
      other is _Plan &&
      other.size == size &&
      other.column == column &&
      other.top == top;

  @override
  int get hashCode => Object.hash(size, column, top);
}

class _StageScope extends InheritedWidget {
  const _StageScope({
    required this.stage,
    required this.plan,
    required super.child,
  });

  final _AuthStageState stage;
  final _Plan plan;

  @override
  bool updateShouldNotify(_StageScope old) =>
      old.plan != plan || old.stage != stage;
}

/// The landscape, the header and the card that the sign-in pages share.
///
/// Wide: the landscape fills the window and the card floats in front of it,
/// beside the car. Narrow: the form lies on a sheet over the foot of the
/// landscape, no higher than it needs to be; when the keyboard comes up the
/// sheet moves above it. [child] holds the pages; each one tells the stage
/// what to show through [AuthStagePage].
class AuthStage extends StatefulWidget {
  const AuthStage({super.key, this.initial, required this.child});

  /// What to show before the first page has spoken.
  final AuthScenery? initial;
  final Widget child;

  /// The time one page takes to become another.
  static const change = Duration(milliseconds: 460);

  static bool isAround(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_StageScope>() != null;

  /// Shows [page] as a further step on the card, over the page that is there.
  /// Without a stage it is a page of its own.
  static Future<T?> push<T>(Widget page) async {
    final under = _AuthStageState._live?._owner?.context;
    final navigator = under != null
        ? Navigator.of(under)
        : rootNavigatorKey.currentState;
    return navigator?.push<T>(
      PageRouteBuilder<T>(
        transitionDuration: change,
        reverseTransitionDuration: change,
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: _changeForms,
      ),
    );
  }

  /// What the page on the stage shows around its form.
  static AuthScenery? sceneryOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_StageScope>()?.stage._scenery;

  @override
  State<AuthStage> createState() => _AuthStageState();
}

class _AuthStageState extends State<AuthStage> with TickerProviderStateMixin {
  /// The stage on screen, for steps that start outside the widget tree.
  static _AuthStageState? _live;

  late AuthScenery? _scenery = widget.initial;
  _AuthStagePageState? _owner;

  /// Height of the card, and how far the current page is scrolled.
  late final _height = AnimationController.unbounded(vsync: this);
  late final _scroll = AnimationController.unbounded(vsync: this);

  /// The height the card is going to; the scene keeps clear of it.
  final _target = ValueNotifier<double>(0);

  /// Where the sheet of the form starts (narrow).
  late final _sheet = AnimationController.unbounded(vsync: this);
  double? _sheetTarget;

  /// Where the sheet starts while nobody types (narrow).
  late final _rest = AnimationController.unbounded(vsync: this);
  double? _restTarget;
  _Plan? _plan;
  double _keyboard = 0;

  /// Moves the sheet to where the form on it and the keyboard want it. It is
  /// placed for the form as it first stood: error messages under the fields do
  /// not push the sheet about, the form scrolls on it instead.
  void _placeSheet() {
    final plan = _plan;
    if (plan == null || plan.wide || _target.value == 0) return;
    final form = _owner?._restHeight ?? _target.value;
    final rest = plan.sheetTop(form, 0);
    final top = plan.sheetTop(form, _keyboard);
    if (top == _sheetTarget && rest == _restTarget) return;
    final first = _sheetTarget == null || _restTarget == null;
    _sheetTarget = top;
    _restTarget = rest;
    for (final (controller, to) in [(_sheet, top), (_rest, rest)]) {
      if (first || _still) {
        controller.value = to;
      } else if (controller.value != to) {
        controller.animateTo(
          to,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  bool get _still => MediaQuery.disableAnimationsOf(context);

  void _show(_AuthStagePageState page) {
    final changed = _owner != null && _owner != page;
    _owner = page;
    if (_scenery != page.widget.scenery) {
      setState(() => _scenery = page.widget.scenery);
    }
    _measured(page, changed: changed);
    // Two forms of one height can rest at different places.
    _placeSheet();
    if (_scroll.value != page._offset) {
      if (changed && !_still) {
        _scroll.animateTo(
          page._offset,
          duration: AuthStage.change,
          curve: Curves.easeInOutCubic,
        );
      } else {
        _scroll.value = page._offset;
      }
    }
  }

  void _measured(_AuthStagePageState page, {bool changed = false}) {
    final height = page._height;
    if (page != _owner || height == null || height == _target.value) return;
    final first = _target.value == 0;
    _target.value = height;
    _placeSheet();
    if (first || _still) {
      _height.value = height;
    } else {
      _height.animateTo(
        height,
        // A growing card is there before the longer form has faded in.
        duration: Duration(
          milliseconds: !changed ? 220 : (height > _height.value ? 300 : 420),
        ),
        curve: changed && height > _height.value
            ? Curves.easeOutCubic
            : Curves.easeInOutCubic,
      );
    }
  }

  void _scrolled(_AuthStagePageState page) {
    if (page == _owner) _scroll.value = page._offset;
  }

  void _left(_AuthStagePageState page) {
    if (page == _owner) _owner = null;
  }

  @override
  void initState() {
    super.initState();
    _live = this;
  }

  @override
  void dispose() {
    if (_live == this) _live = null;
    _height.dispose();
    _sheet.dispose();
    _rest.dispose();
    _scroll.dispose();
    _target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final safe = MediaQuery.viewPaddingOf(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Material(
      color: palette.surface,
      child: LayoutBuilder(
        builder: (context, box) {
          final plan = _Plan.of(box.biggest, safe);
          if (plan != _plan || keyboard != _keyboard) {
            // Some phone browsers shrink the window for the keyboard instead
            // of saying how high it is.
            final before = _plan?.size;
            final closed =
                (_keyboard > 0 && keyboard == 0) ||
                (before != null &&
                    before.width == plan.size.width &&
                    plan.size.height - before.height > 120);
            if (plan != _plan) _sheetTarget = null;
            _plan = plan;
            _keyboard = keyboard;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              _placeSheet();
              // Back to the page as it was opened.
              if (closed) _owner?._rewind();
            });
          }
          return _StageScope(
            stage: this,
            plan: plan,
            child: Stack(
              fit: StackFit.expand,
              children: plan.wide
                  ? _wide(plan, palette)
                  : _narrow(plan, palette),
            ),
          );
        },
      ),
    );
  }

  /// Keeps its state (the page stack) when the window crosses the breakpoint.
  final _pagesKey = GlobalKey();
  final _sceneKey = GlobalKey();
  Widget get _pages => KeyedSubtree(key: _pagesKey, child: widget.child);

  List<Widget> _wide(_Plan plan, AppPalette palette) {
    final scenery = _scenery;
    const left = 44.0;
    return [
      ValueListenableBuilder<double>(
        valueListenable: _target,
        builder: (context, height, _) => _Landscapes(
          key: _sceneKey,
          scene: scenery?.scene,
          alignment: plan.alignment,
          cover: height == 0 ? plan.column : _cardRect(plan, height),
          fetchNext: widget.initial == null,
        ),
      ),
      if (scenery?.foreground != null)
        Positioned(
          left: plan.column.left - plan.size.width * .38,
          width: plan.size.width * .37,
          bottom: 0,
          height: plan.size.height * .66,
          child: scenery!.foreground!,
        ),
      Positioned(
        left: left,
        top: plan.short ? 92 : 122,
        width: math.max(120, plan.column.left - left - 28),
        child: IgnorePointer(
          child: AuthSceneTheme(
            child: _Headline(
              scenery: scenery,
              size: (plan.size.width * .031).clamp(28, 52).toDouble(),
              withLead: true,
            ),
          ),
        ),
      ),
      AnimatedBuilder(
        animation: _height,
        builder: (context, _) => _height.value == 0
            ? const SizedBox.shrink()
            : Positioned.fromRect(
                rect: _cardRect(plan, _height.value),
                child: const _CardSurface(key: ValueKey('auth-card')),
              ),
      ),
      _pages,
      Positioned(
        left: left,
        right: 32,
        top: MediaQuery.viewPaddingOf(context).top + (plan.short ? 12 : 22),
        child: _Header(scenery: scenery, compact: false),
      ),
    ];
  }

  Rect _cardRect(_Plan plan, double height) => Rect.fromCenter(
    center: plan.column.center,
    width: plan.column.width,
    height: math.min(height, plan.column.height),
  );

  List<Widget> _narrow(_Plan plan, AppPalette palette) {
    final scenery = _scenery;
    final side = plan.tablet ? 32.0 : 20.0;
    final headline = plan.tablet ? 32.0 : 24.0;
    final headlineTop = plan.top + (plan.tablet ? 92 : 74);
    final moves = Listenable.merge([_sheet, _rest, _scroll]);
    double sheetNow() =>
        (_sheetTarget == null ? plan.lowest : _sheet.value) -
        math.max(0.0, _scroll.value);
    // A phone shows a picture: it is given just the room above the form, so
    // that all of it is seen. The moving scene keeps its size.
    double pictureRoom() => AuthSkyBackdrop.onPhone && _restTarget != null
        ? _rest.value
        : plan.lowest;
    // On a short phone the words would lie over all of the picture; the
    // picture goes first.
    bool wordsFit() =>
        !AuthSkyBackdrop.onPhone ||
        pictureRoom() - headlineTop - headline * 2.4 > 110;
    return [
      // The landscape keeps its size and gives way at half the speed.
      AnimatedBuilder(
        animation: moves,
        builder: (context, child) => Positioned(
          left: 0,
          right: 0,
          top: (sheetNow() - pictureRoom()) * .5,
          height: pictureRoom() + _Plan.radius,
          child: child!,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _Landscapes(
              key: _sceneKey,
              scene: scenery?.scene,
              alignment: plan.alignment,
            ),
            if (scenery?.foreground != null)
              Align(
                alignment: Alignment.bottomRight,
                child: FractionallySizedBox(
                  widthFactor: .52,
                  heightFactor: .72,
                  child: scenery!.foreground,
                ),
              ),
          ],
        ),
      ),
      // On a phone the words stand on the tree: calm the leaves behind them.
      Positioned(
        left: 0,
        right: 0,
        top: 0,
        height: headlineTop + headline * 2.4 + 56,
        child: IgnorePointer(
          child: AnimatedBuilder(
            animation: moves,
            builder: (context, veil) =>
                wordsFit() ? veil! : const SizedBox.shrink(),
            child: const AuthSceneTheme(child: _HeadlineVeil()),
          ),
        ),
      ),
      AnimatedBuilder(
        animation: moves,
        builder: (context, child) {
          // Gone before the sheet reaches the words.
          final room = sheetNow() - headlineTop - headline * 2.4;
          return Positioned(
            left: side,
            right: side,
            top: headlineTop,
            child: Opacity(
              opacity: wordsFit() ? (room / 24).clamp(0, 1) : 0,
              child: child,
            ),
          );
        },
        child: IgnorePointer(
          child: AuthSceneTheme(
            child: _Headline(scenery: scenery, size: headline, withLead: false),
          ),
        ),
      ),
      AnimatedBuilder(
        animation: moves,
        builder: (context, child) => Positioned(
          left: 0,
          right: 0,
          top: sheetNow(),
          // Far enough down for a form that is scrolled to its end.
          height: plan.size.height + 400,
          child: child!,
        ),
        child: DecoratedBox(
          key: const ValueKey('auth-sheet'),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(_Plan.radius),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x2E101F18),
                blurRadius: 28,
                offset: Offset(0, -4),
              ),
            ],
          ),
        ),
      ),
      Positioned.fill(
        bottom: _keyboard,
        // The stage makes room for the keyboard; the pages must not do it again.
        child: MediaQuery.removeViewInsets(
          context: context,
          removeBottom: true,
          child: _pages,
        ),
      ),
      AnimatedBuilder(
        animation: _scroll,
        builder: (context, child) => Positioned(
          left: side,
          right: plan.tablet ? 32 : 16,
          top: plan.top + 14 - math.max(0.0, _scroll.value),
          child: child!,
        ),
        child: _Header(scenery: scenery, compact: true),
      ),
    ];
  }
}

class _CardSurface extends StatelessWidget {
  const _CardSurface({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(_Plan.radius),
        border: dark ? Border.all(color: palette.line) : null,
        // It floats in front of a photograph, so it casts one soft shadow.
        boxShadow: const [
          BoxShadow(
            color: Color(0x33101F18),
            blurRadius: 40,
            offset: Offset(0, 14),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.scenery, required this.compact});

  final AuthScenery? scenery;
  final bool compact;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: IgnorePointer(
          child: AuthSceneTheme(child: CemTrackBrand(compact: compact)),
        ),
      ),
      const SizedBox(width: 12),
      AuthDisplayControls(
        compact: compact,
        showWeather: true,
        showApkDownload: scenery?.showApkDownload ?? false,
      ),
    ],
  );
}

/// Haze over the top of the landscape, light under dark words and dark under
/// light ones.
class _HeadlineVeil extends StatelessWidget {
  const _HeadlineVeil();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final colour = dark ? const Color(0xFF0B1714) : const Color(0xFFF4FAFB);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, .62, 1],
          colors: [
            colour.withValues(alpha: dark ? .62 : .78),
            colour.withValues(alpha: dark ? .44 : .62),
            colour.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}

/// The words over the sky. They change by fading, in the same time as the form.
class _Headline extends StatelessWidget {
  const _Headline({
    required this.scenery,
    required this.size,
    required this.withLead,
  });

  final AuthScenery? scenery;
  final double size;
  final bool withLead;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final scenery = this.scenery;
    return AnimatedSwitcher(
      duration: AuthStage.change,
      switchInCurve: const Interval(.26, .9, curve: Curves.easeOut),
      switchOutCurve: const Interval(.56, 1, curve: Curves.easeIn),
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topLeft,
        children: [...previous, ?current],
      ),
      child: scenery == null
          ? const SizedBox.shrink()
          : Column(
              key: ValueKey((scenery.title, scenery.lead)),
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  scenery.title,
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: size,
                    height: 1.12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: size * -.024,
                  ),
                ),
                if (withLead) ...[
                  const SizedBox(height: 18),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Text(
                      scenery.lead,
                      style: TextStyle(
                        color: palette.ink,
                        fontSize: 16,
                        height: 1.55,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

/// The landscapes of the pages. Each is built once and kept; one melts into
/// the other when a page with another scene arrives.
class _Landscapes extends StatefulWidget {
  const _Landscapes({
    super.key,
    required this.scene,
    required this.alignment,
    this.cover,
    this.fetchNext = false,
  });

  final AuthLandscapeScene? scene;
  final Alignment alignment;

  /// The card in front of the landscape.
  final Rect? cover;

  /// Whether other pages can follow on this stage.
  final bool fetchNext;

  @override
  State<_Landscapes> createState() => _LandscapesState();
}

class _LandscapesState extends State<_Landscapes>
    with SingleTickerProviderStateMixin {
  /// The scene of the password pages lies over the other one.
  static bool _isUpper(AuthLandscapeScene scene) =>
      scene == AuthLandscapeScene.resetLake;

  /// How much of the upper scene shows.
  late final _upper = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..addStatusListener((_) => setState(() {}));
  final _mounted = <AuthLandscapeScene>[];
  final _ready = <AuthLandscapeScene>{};
  Timer? _patience;
  Timer? _next;

  @override
  void initState() {
    super.initState();
    _meet(first: true);
  }

  @override
  void didUpdateWidget(_Landscapes old) {
    super.didUpdateWidget(old);
    if (old.scene != widget.scene) _meet(first: old.scene == null);
  }

  void _meet({required bool first}) {
    final scene = widget.scene;
    if (scene == null) return;
    if (!_mounted.contains(scene)) {
      _mounted
        ..add(scene)
        ..sort((a, b) => (_isUpper(a) ? 1 : 0) - (_isUpper(b) ? 1 : 0));
    }
    _patience?.cancel();
    if (first) {
      _upper.value = _isUpper(scene) ? 1 : 0;
    } else if (_ready.contains(scene)) {
      _melt();
    } else {
      // Do not wait for ever on a slow line: the scene has a placeholder.
      _patience = Timer(const Duration(seconds: 2), _melt);
    }
  }

  void _melt() {
    _patience?.cancel();
    final scene = widget.scene;
    if (!mounted || scene == null) return;
    final target = _isUpper(scene) ? 1.0 : 0.0;
    if (MediaQuery.disableAnimationsOf(context)) {
      _upper.value = target;
    } else {
      _upper.animateTo(target, curve: Curves.easeInOut);
    }
  }

  void _arrived(AuthLandscapeScene scene) {
    if (!mounted || !_ready.add(scene)) return;
    if (scene == widget.scene) _melt();
    if (widget.fetchNext && scene == AuthLandscapeScene.roadside) {
      // Have the picture of the password pages at hand before it is asked for.
      _next = Timer(const Duration(seconds: 2), () {
        if (mounted) {
          AuthSkyBackdrop.fetch(context, AuthLandscapeScene.resetLake);
        }
      });
    }
  }

  @override
  void dispose() {
    _patience?.cancel();
    _next?.cancel();
    _upper.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final scene in _mounted)
          () {
            final current = scene == widget.scene;
            final hidden =
                !current &&
                !_upper.isAnimating &&
                _upper.value == (_isUpper(scene) ? 0 : 1);
            final landscape = TickerMode(
              enabled: current,
              child: AuthSkyBackdrop(
                // The eco city is a drawing; the others are photographs.
                photographic: scene != AuthLandscapeScene.ecoCity,
                scene: scene,
                alignment: widget.alignment,
                cover: widget.cover,
                onReady: () => _arrived(scene),
              ),
            );
            return Offstage(
              key: ValueKey(scene),
              offstage: hidden,
              child: FadeTransition(
                opacity: _isUpper(scene) ? _upper : kAlwaysCompleteAnimation,
                child: landscape,
              ),
            );
          }(),
        const AuthLandscapeScrim(),
      ],
    );
  }
}

/// The form of one page. It lies on the card of the stage, reports how high it
/// is, and tells the stage what to show while it is the page on top.
class AuthStagePage extends StatefulWidget {
  const AuthStagePage({super.key, required this.scenery, required this.child});

  final AuthScenery scenery;
  final Widget child;

  @override
  State<AuthStagePage> createState() => _AuthStagePageState();
}

class _AuthStagePageState extends State<AuthStagePage> {
  final _controller = ScrollController();
  _AuthStageState? _stage;
  double? _height;

  /// The height of the form until it is first touched. The sheet of a phone
  /// is placed for this one.
  double? _restHeight;
  bool _touched = false;

  double get _offset => _controller.hasClients ? _controller.offset : 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => _stage?._scrolled(this));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stage = context.dependOnInheritedWidgetOfExactType<_StageScope>()!.stage;
    _announce();
  }

  @override
  void didUpdateWidget(AuthStagePage old) {
    super.didUpdateWidget(old);
    if (old.scenery != widget.scenery) _announce();
  }

  void _announce() {
    if (!(ModalRoute.isCurrentOf(context) ?? true)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _stage?._show(this);
    });
  }

  void _rewind() {
    if (!_controller.hasClients || _controller.offset <= 0) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpTo(0);
    } else {
      _controller.animateTo(
        0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _measured(double height) {
    _height = height;
    if (!_touched) _restHeight = height;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _stage?._measured(this);
    });
  }

  @override
  void dispose() {
    _stage?._left(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_StageScope>()!;
    final plan = scope.plan;
    if (plan.wide) {
      return Stack(
        children: [
          Positioned.fromRect(
            rect: plan.column,
            child: ClipRRect(
              clipper: _CardClip(scope.stage._height),
              child: Center(
                // Fits every desktop height as it is; scrolls only when error
                // messages make the form taller than the window.
                child: SingleChildScrollView(
                  controller: _controller,
                  child: _Measure(
                    onHeight: _measured,
                    child: Padding(
                      padding: plan.cardPadding,
                      child: widget.child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    final palette = AppPalette.of(context);
    final stage = scope.stage;
    return Listener(
      onPointerDown: (_) => _touched = true,
      // The controller says nothing when the room grows and the form is put
      // back without a scroll, as when the keyboard closes. The sheet would
      // then stay where the scrolled form had it.
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: (_) {
          _stage?._scrolled(this);
          return false;
        },
        child: _sheetForm(plan, stage, palette),
      ),
    );
  }

  Widget _sheetForm(_Plan plan, _AuthStageState stage, AppPalette palette) {
    return SingleChildScrollView(
      controller: _controller,
      // A form that fits cannot be dragged out of its place.
      physics: const ClampingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedBuilder(
            animation: stage._sheet,
            builder: (context, _) => SizedBox(
              height: stage._sheetTarget == null
                  ? plan.lowest
                  : stage._sheet.value,
            ),
          ),
          _Measure(
            onHeight: _measured,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                plan.tablet ? 28 : 20,
                20,
                10 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      widget.child,
                      const SizedBox(height: 8),
                      Text(
                        CopyrightOverlay.label(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: palette.inkFaint,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The part of the column that the card covers at this moment.
class _CardClip extends CustomClipper<RRect> {
  _CardClip(this.height) : super(reclip: height);

  final Animation<double> height;

  @override
  RRect getClip(Size size) => RRect.fromRectAndRadius(
    Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.width,
      height: height.value == 0
          ? size.height
          : math.min(height.value, size.height),
    ),
    const Radius.circular(_Plan.radius),
  );

  @override
  bool shouldReclip(_CardClip old) => old.height != height;
}

class _Measure extends SingleChildRenderObjectWidget {
  const _Measure({required this.onHeight, required super.child});

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasure(onHeight);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasure renderObject) =>
      renderObject.onHeight = onHeight;
}

class _RenderMeasure extends RenderProxyBox {
  _RenderMeasure(this.onHeight);

  ValueChanged<double> onHeight;
  double? _last;

  @override
  void performLayout() {
    super.performLayout();
    if (size.height == _last) return;
    _last = size.height;
    onHeight(size.height);
  }
}
