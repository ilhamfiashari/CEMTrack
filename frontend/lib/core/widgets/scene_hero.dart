import 'package:flutter/rendering.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/auth_sky_backdrop.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/living_landscape.dart';

import '../../imports.dart';

/// The living lakeside of the sign-in pages as the opening of a screen: the
/// main figure stands on it, a card with a second one beside it.
///
/// The scene follows the real hour and weather. It rests while the hero is
/// scrolled away or its tab is not the open one.
class SceneHero extends StatefulWidget {
  const SceneHero({
    super.key,
    required this.child,
    this.aside,
    this.scene = AuthLandscapeScene.roadside,
    this.alignment = const Alignment(-.2, .45),
  });

  /// Stands on the dark side of the scene; its text is light in both themes.
  final Widget child;

  /// A panel at the right, on wide screens only.
  final Widget? aside;
  final AuthLandscapeScene scene;
  final Alignment alignment;

  /// Whether a hero of [width] has room for [aside].
  static bool isWide(double width) => width >= 760;

  /// Light text that stands on the scene.
  static const ink = Color(0xFFFFFFFF);
  static const inkSoft = Color(0xE0FFFFFF);

  @override
  State<SceneHero> createState() => _SceneHeroState();
}

class _SceneHeroState extends State<SceneHero> {
  static const _shade = Color(0xFF0A1F14);

  /// On a phone the scene stands above the words, as wide as its photograph.
  static const _phoneScene = 240.0;

  ScrollPosition? _position;
  bool _seen = true;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Scrollable.maybeOf(context)?.position;
    if (next == _position) return;
    _position?.removeListener(_check);
    _position = next?..addListener(_check);
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    super.dispose();
  }

  void _shown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _ready = true);
    });
  }

  void _check() {
    final box = context.findRenderObject();
    final position = _position;
    if (box is! RenderBox || !box.hasSize || position == null) return;
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null) return;
    final top = viewport.getOffsetToReveal(box, 0).offset;
    final seen = position.pixels < top + box.size.height;
    if (seen != _seen) setState(() => _seen = seen);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = SceneHero.isWide(constraints.maxWidth);
        const asideWidth = 300.0;
        return ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: constraints.maxWidth,
              minHeight: wide ? 340 : 0,
            ),
            child: Stack(
              alignment: wide ? Alignment.centerLeft : Alignment.bottomLeft,
              children: [
                const Positioned.fill(child: ColoredBox(color: _shade)),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  bottom: wide ? 0 : null,
                  height: wide ? null : _phoneScene,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      TickerMode(
                        enabled: _seen,
                        child: AuthSkyBackdrop(
                          photographic: true,
                          scene: widget.scene,
                          alignment: widget.alignment,
                          onReady: _shown,
                        ),
                      ),
                      // Boats and lights never stand on an empty ground.
                      IgnorePointer(
                        child: AnimatedOpacity(
                          opacity: _ready ? 0 : 1,
                          duration: const Duration(milliseconds: 600),
                          child: const ColoredBox(color: _shade),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: wide ? 0 : _phoneScene - 110,
                  bottom: wide ? 0 : null,
                  height: wide ? null : 111,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: wide
                              ? Alignment.centerLeft
                              : Alignment.bottomCenter,
                          end: wide
                              ? Alignment.centerRight
                              : Alignment.topCenter,
                          colors: [
                            _shade.withValues(alpha: wide ? .84 : 1),
                            _shade.withValues(alpha: wide ? .66 : .74),
                            _shade.withValues(alpha: wide ? .16 : .26),
                            _shade.withValues(alpha: 0),
                          ],
                          stops: wide
                              ? const [0, .26, .52, .66]
                              : const [0, .36, .7, 1],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: wide
                      ? const EdgeInsets.fromLTRB(36, 32, 28, 32)
                      : const EdgeInsets.fromLTRB(20, _phoneScene - 44, 20, 20),
                  child: wide && widget.aside != null
                      ? Row(
                          children: [
                            Expanded(child: widget.child),
                            const SizedBox(width: 24),
                            SizedBox(width: asideWidth, child: widget.aside),
                          ],
                        )
                      : widget.child,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Greeting, figure and what it means, on the scene.
class SceneHeroText extends StatelessWidget {
  const SceneHeroText({
    super.key,
    required this.greeting,
    required this.label,
    required this.value,
    this.unit = '',
    this.note,
    this.noteIcon,
    this.action,
  });

  final String greeting;
  final String label;
  final String value;
  final String unit;
  final String? note;
  final IconData? noteIcon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          greeting,
          style: TextStyle(
            color: SceneHero.ink,
            fontSize: wide ? 24 : 20,
            height: 1.25,
            fontWeight: FontWeight.w700,
            letterSpacing: -.3,
          ),
        ),
        SizedBox(height: wide ? 22 : 12),
        Text(
          label,
          style: const TextStyle(
            color: SceneHero.inkSoft,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              text: value,
              style: TextStyle(
                color: SceneHero.ink,
                fontSize: wide ? 60 : 46,
                height: 1.1,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.6,
                fontFeatures: AppPalette.figures,
              ),
              children: [
                if (unit.isNotEmpty)
                  TextSpan(
                    text: ' $unit',
                    style: TextStyle(
                      fontSize: wide ? 22 : 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (note != null) ...[
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (noteIcon != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2, right: 5),
                    child: Icon(noteIcon, size: 17, color: SceneHero.ink),
                  ),
                Flexible(
                  child: Text(
                    note!,
                    style: const TextStyle(
                      color: SceneHero.ink,
                      fontSize: 14.5,
                      height: 1.45,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (action != null) ...[
          SizedBox(height: wide ? 22 : 16),
          SizedBox(width: wide ? null : double.infinity, child: action),
        ],
      ],
    );
  }
}

/// "Good morning", by the clock of the device.
String greetingFor(AppLocalizations l10n, DateTime now) => switch (now.hour) {
  < 4 => l10n.greetingEvening,
  < 11 => l10n.greetingMorning,
  < 15 => l10n.greetingNoon,
  < 18 => l10n.greetingAfternoon,
  _ => l10n.greetingEvening,
};
