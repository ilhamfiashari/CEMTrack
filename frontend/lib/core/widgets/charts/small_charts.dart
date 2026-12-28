import 'dart:math' as math;

import '../../../imports.dart';
import 'chart_parts.dart';

/// The shape of a few values without axes, beside the figure they lead to.
class Sparkline extends StatelessWidget {
  const Sparkline({
    super.key,
    required this.values,
    required this.color,
    this.height = 40,
  });

  /// Null where nothing is known yet; the line ends at the last known value.
  final List<double?> values;
  final Color color;
  final double height;

  /// Fewer than three points, or nothing but zeros, make no shape.
  static bool hasShape(List<double?> values) =>
      values.nonNulls.length >= 3 && values.nonNulls.any((v) => v > 0);

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ChartReveal(
      trigger: Object.hashAll(values),
      builder: (context, t) => CustomPaint(
        size: Size(double.infinity, height),
        painter: _SparkPainter(
          values: values,
          color: color,
          surface: AppPalette.of(context).surface,
          t: Curves.easeInOutCubic.transform(t),
        ),
      ),
    ),
  );
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter({
    required this.values,
    required this.color,
    required this.surface,
    required this.t,
  });

  final List<double?> values;
  final Color color;
  final Color surface;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final max = values.nonNulls.fold<double>(0, math.max);
    if (max <= 0 || values.length < 2) return;
    const inset = 6.0;
    final points = [
      for (final (i, value) in values.indexed)
        if (value != null)
          Offset(
            inset + (size.width - inset * 2) * i / (values.length - 1),
            size.height - 3 - (size.height - inset - 3) * value / max,
          ),
    ];
    final line = monotonePath(points);
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(0, 0, size.width * t, size.height));
    canvas.drawPath(
      Path.from(line)
        ..lineTo(points.last.dx, size.height)
        ..lineTo(points.first.dx, size.height)
        ..close(),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: .2), color.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    canvas
      ..drawCircle(points.last, 5.5, Paint()..color = surface)
      ..drawCircle(points.last, 3.5, Paint()..color = color)
      ..restore();
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.t != t || old.color != color || old.values != values;
}

/// A share of a whole as an open ring, with the figure in its middle.
class ArcGauge extends StatelessWidget {
  const ArcGauge({
    super.key,
    required this.value,
    required this.color,
    required this.child,
    this.track,
    this.size = 132,
    this.stroke = 11,
  });

  /// 0..1.
  final double value;
  final Color color;
  final Color? track;
  final double size;
  final double stroke;
  final Widget child;

  @override
  // From where the needle stands, so that a live figure does not start over.
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 900),
    curve: Curves.easeOutCubic,
    builder: (context, value, _) => SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _GaugePainter(
          value: value,
          color: color,
          track: track ?? AppPalette.of(context).sunken,
          tick: AppPalette.of(context).lineStrong,
          knob: AppPalette.of(context).surface,
          stroke: stroke,
        ),
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(stroke + size * .11),
            child: child,
          ),
        ),
      ),
    ),
  );
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({
    required this.value,
    required this.color,
    required this.track,
    required this.tick,
    required this.knob,
    required this.stroke,
  });

  final double value;
  final Color color;
  final Color track;
  final Color tick;

  /// Centre of the mark at the end of the arc.
  final Color knob;
  final double stroke;

  /// Open at the bottom.
  static const _start = math.pi * .75;
  static const _sweep = math.pi * 1.5;
  static const _ticks = 30;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final centre = rect.center;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, _start, _sweep, false, paint..color = track);
    // The scale of an instrument, inside the arc; it fills with the value.
    final outer = rect.width / 2 - stroke / 2 - size.width * .035;
    for (var i = 0; i <= _ticks; i++) {
      final share = i / _ticks;
      final long = i % 10 == 0;
      final direction = Offset.fromDirection(_start + _sweep * share);
      canvas.drawLine(
        centre + direction * outer,
        centre + direction * (outer - size.width * (long ? .05 : .028)),
        Paint()
          ..strokeWidth = long ? 1.8 : 1.2
          ..strokeCap = StrokeCap.round
          ..color = value > 0 && share <= value ? color : tick,
      );
    }
    if (value <= 0) return;
    canvas.drawArc(rect, _start, _sweep * value, false, paint..color = color);
    canvas.drawCircle(
      centre + Offset.fromDirection(_start + _sweep * value, rect.width / 2),
      stroke * .22,
      Paint()..color = knob,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.value != value ||
      old.color != color ||
      old.track != track ||
      old.knob != knob;
}

/// Parts of a whole as a ring; [child] stands in the middle.
class RingChart extends StatelessWidget {
  const RingChart({
    super.key,
    required this.parts,
    required this.child,
    this.size = 168,
    this.stroke = 20,
  });

  final List<({Color color, double value})> parts;
  final double size;
  final double stroke;
  final Widget child;

  @override
  Widget build(BuildContext context) => ChartReveal(
    trigger: Object.hashAll([for (final part in parts) part.value]),
    builder: (context, t) => SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _RingPainter(
          parts: parts,
          empty: AppPalette.of(context).sunken,
          stroke: stroke,
          t: Curves.easeInOutCubic.transform(t),
        ),
        child: Center(
          child: Padding(padding: EdgeInsets.all(stroke + 8), child: child),
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.parts,
    required this.empty,
    required this.stroke,
    required this.t,
  });

  final List<({Color color, double value})> parts;
  final Color empty;
  final double stroke;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final shown = [
      for (final part in parts)
        if (part.value > 0) part,
    ];
    final sum = shown.fold<double>(0, (s, part) => s + part.value);
    if (sum <= 0) {
      canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = empty);
      return;
    }
    // Two pixels of the surface between neighbours.
    final gap = shown.length < 2 ? 0.0 : 2.5 / (rect.width / 2);
    var at = -math.pi / 2;
    for (final part in shown) {
      final sweep = math.pi * 2 * part.value / sum * t;
      canvas.drawArc(
        rect,
        at + gap / 2,
        math.max(.012, sweep - gap),
        false,
        paint..color = part.color,
      );
      at += sweep;
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.t != t || old.parts != parts || old.empty != empty;
}

/// A share of the longest value as a thin bar with a round end.
class ShareBar extends StatelessWidget {
  const ShareBar({
    super.key,
    required this.share,
    required this.color,
    this.height = 8,
  });

  /// 0..1.
  final double share;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => ChartReveal(
    trigger: share,
    builder: (context, t) => Container(
      height: height,
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: AppPalette.of(context).sunken,
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: FractionallySizedBox(
        widthFactor: share.clamp(0.0, 1.0) * Curves.easeOutCubic.transform(t),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(height / 2),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    ),
  );
}
