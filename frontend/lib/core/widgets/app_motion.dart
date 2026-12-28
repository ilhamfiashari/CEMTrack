import 'dart:async';

import '../../imports.dart';

/// Durations and curves of the app, so that everything moves alike.
abstract final class AppMotion {
  static const quick = Duration(milliseconds: 160);
  static const settle = Duration(milliseconds: 320);
  static const enter = Duration(milliseconds: 420);
  static const curve = Curves.easeOutCubic;
}

/// A duotone icon: a soft body under a crisp outline, both in one colour.
class AppDuoIcon extends StatelessWidget {
  const AppDuoIcon(this.data, {super.key, this.size = 22, required this.color});

  final DuotoneIconData data;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          Icon(data.body, size: size, color: color.withValues(alpha: .24)),
          Icon(data.outline, size: size, color: color),
        ],
      ),
    ),
  );
}

/// A duotone icon on a flat field of its own colour, to open a card or a row.
class AppIconTile extends StatelessWidget {
  const AppIconTile(this.data, {super.key, this.size = 38, this.color});

  final DuotoneIconData data;
  final double size;

  /// The accent when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? AppPalette.of(context).accent;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .13),
        borderRadius: BorderRadius.circular(size * .32),
      ),
      child: AppDuoIcon(data, size: size * .56, color: color),
    );
  }
}

/// Lets [child] rise into place once, [order] steps after the first one.
///
/// Only the first time: scrolling back or new data does not repeat it.
class AppReveal extends StatefulWidget {
  const AppReveal({super.key, this.order = 0, required this.child});

  final int order;
  final Widget child;

  @override
  State<AppReveal> createState() => _AppRevealState();
}

class _AppRevealState extends State<AppReveal>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.enter,
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.curve,
  );
  Timer? _wait;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _wait = Timer(
        Duration(milliseconds: 55 * widget.order.clamp(0, 8)),
        _controller.forward,
      );
    }
  }

  @override
  void dispose() {
    _wait?.cancel();
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curve,
    child: AnimatedBuilder(
      animation: _curve,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, 18 * (1 - _curve.value)),
        child: child,
      ),
      child: widget.child,
    ),
  );
}

/// Lets the parts of a page rise one after the other. The gaps between them,
/// which are [SizedBox]es, stay as they are.
List<Widget> revealInOrder(List<Widget> parts) {
  var order = 0;
  return [
    for (final part in parts)
      part is SizedBox ? part : AppReveal(order: order++, child: part),
  ];
}

/// Fades the page in when [index] changes, for tabs that live in one
/// [IndexedStack] and so have no route transition of their own.
class AppTabTransition extends StatefulWidget {
  const AppTabTransition({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<AppTabTransition> createState() => _AppTabTransitionState();
}

class _AppTabTransitionState extends State<AppTabTransition>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    value: 1,
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.curve,
  );

  @override
  void didUpdateWidget(AppTabTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index &&
        !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curve,
    child: AnimatedBuilder(
      animation: _curve,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, 10 * (1 - _curve.value)),
        child: child,
      ),
      child: widget.child,
    ),
  );
}

/// Gives a little under the finger. Does not take the tap itself.
class AppPressScale extends StatefulWidget {
  const AppPressScale({super.key, required this.child, this.scale = .97});

  final Widget child;
  final double scale;

  @override
  State<AppPressScale> createState() => _AppPressScaleState();
}

class _AppPressScaleState extends State<AppPressScale> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _set(true),
    onPointerUp: (_) => _set(false),
    onPointerCancel: (_) => _set(false),
    child: AnimatedScale(
      scale: _down && !MediaQuery.disableAnimationsOf(context)
          ? widget.scale
          : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: widget.child,
    ),
  );
}

/// A figure that counts up to [value] when it appears or changes.
///
/// Screen readers and tests get the final figure at once.
class AppCountUp extends StatelessWidget {
  const AppCountUp({super.key, required this.value, required this.builder});

  /// Text of the figure; one that is not a plain number is shown as it is.
  final String value;
  final Widget Function(BuildContext context, String text) builder;

  static final _plain = RegExp(r'^\d{1,9}(\.\d+)?$');

  @override
  Widget build(BuildContext context) {
    if (!_plain.hasMatch(value) || MediaQuery.disableAnimationsOf(context)) {
      return builder(context, value);
    }
    final dot = value.indexOf('.');
    final decimals = dot < 0 ? 0 : value.length - dot - 1;
    final target = double.parse(value);
    return Semantics(
      label: value,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: target),
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOutCubic,
        builder: (context, now, _) => builder(
          context,
          now == target ? value : now.toStringAsFixed(decimals),
        ),
      ),
    );
  }
}
