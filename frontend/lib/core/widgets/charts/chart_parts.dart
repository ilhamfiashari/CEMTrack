import 'dart:math' as math;

import '../../../imports.dart';

/// One line, or one part of every column, in the colour that belongs to it.
@immutable
class ChartSeries {
  const ChartSeries({
    required this.label,
    required this.values,
    required this.color,
  });

  final String label;

  /// One value per label of the chart; null where nothing is known (a day that
  /// is still to come), which is not the same as zero.
  final List<double?> values;
  final Color color;

  @override
  bool operator ==(Object other) =>
      other is ChartSeries &&
      other.label == label &&
      other.color == color &&
      listEquals(other.values, values);

  @override
  int get hashCode => Object.hash(label, color, Object.hashAll(values));
}

/// A value axis from zero to a round number just above the highest value.
@immutable
class ChartScale {
  const ChartScale._(this.step, this.lines);

  factory ChartScale.of(double highest, {int about = 4, bool whole = false}) {
    if (highest <= 0 || !highest.isFinite) return const ChartScale._(1, 1);
    final raw = highest / about;
    final base = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    var step = base * 10;
    for (final factor in const [1.0, 2.0, 2.5, 5.0]) {
      if (base * factor >= raw * .999) {
        step = base * factor;
        break;
      }
    }
    if (whole) step = math.max(1, step.ceilToDouble());
    return ChartScale._(step, math.max(1, (highest / step - 1e-9).ceil()));
  }

  final double step;
  final int lines;

  double get max => step * lines;

  /// Value of line [i] with only the decimals that [step] needs.
  String label(int i) {
    final value = step * i;
    if (value == 0) return '0';
    var decimals = 0;
    while (decimals < 6 &&
        (step * math.pow(10, decimals) % 1).abs() > 1e-6 &&
        (1 - step * math.pow(10, decimals) % 1).abs() > 1e-6) {
      decimals++;
    }
    return value.toStringAsFixed(decimals);
  }
}

/// More decimals the smaller the value: methane and nitrous oxide are often
/// below a hundredth of a gram, and none of them may read as zero.
String chartNumber(double value) {
  final size = value.abs();
  if (size == 0) return '0';
  if (size >= 100) return value.toStringAsFixed(0);
  if (size >= 1) return value.toStringAsFixed(1);
  if (size >= .1) return value.toStringAsFixed(2);
  if (size >= .01) return value.toStringAsFixed(3);
  return value.toStringAsFixed(4);
}

TextStyle chartAxisStyle(AppPalette p) => TextStyle(
  fontFamily: kAppFontFamily,
  color: p.inkFaint,
  fontSize: 12,
  height: 1.2,
  fontFeatures: AppPalette.figures,
);

/// Runs from 0 to 1 when a chart appears and again whenever [trigger] changes.
/// Stands at 1 from the start for people who asked for less motion.
class ChartReveal extends StatefulWidget {
  const ChartReveal({
    super.key,
    required this.builder,
    this.trigger,
    this.duration = const Duration(milliseconds: 900),
  });

  final Widget Function(BuildContext context, double t) builder;
  final Object? trigger;
  final Duration duration;

  @override
  State<ChartReveal> createState() => _ChartRevealState();
}

class _ChartRevealState extends State<ChartReveal>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _run();
    }
  }

  @override
  void didUpdateWidget(ChartReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger) _run();
  }

  void _run() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) => widget.builder(context, _controller.value),
  );
}

/// The card that names the values under the pointer.
class ChartTooltip extends StatelessWidget {
  const ChartTooltip({super.key, required this.title, required this.rows});

  final String title;
  final List<({Color? color, String label, String value})> rows;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return IgnorePointer(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 260),
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: p.lineStrong),
          boxShadow: const [
            BoxShadow(
              color: Color(0x24101C15),
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: p.inkFaint,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            for (final row in rows)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (row.color != null) ...[
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: row.color,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 7),
                    ],
                    if (row.label.isNotEmpty) ...[
                      Flexible(
                        child: Text(
                          row.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.inkSoft, fontSize: 13),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Text(
                      row.value,
                      style: TextStyle(
                        color: p.ink,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        fontFeatures: AppPalette.figures,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Keeps a [ChartTooltip] beside [anchor] and inside the chart.
class ChartTooltipLayout extends SingleChildLayoutDelegate {
  const ChartTooltipLayout(this.anchor);

  final Offset anchor;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    const gap = 14.0;
    final right = anchor.dx + gap + childSize.width <= size.width;
    final x = right ? anchor.dx + gap : anchor.dx - gap - childSize.width;
    return Offset(
      x.clamp(0.0, math.max(0.0, size.width - childSize.width)),
      (anchor.dy - childSize.height / 2).clamp(
        0.0,
        math.max(0.0, size.height - childSize.height),
      ),
    );
  }

  @override
  bool shouldRelayout(ChartTooltipLayout oldDelegate) =>
      anchor != oldDelegate.anchor;
}

/// Draws a line of dashes from [a] to [b].
void drawDashedLine(
  Canvas canvas,
  Offset a,
  Offset b,
  Paint paint, {
  double dash = 5,
  double gap = 4,
}) {
  final length = (b - a).distance;
  if (length <= 0) return;
  final unit = (b - a) / length;
  for (var at = 0.0; at < length; at += dash + gap) {
    canvas.drawLine(
      a + unit * at,
      a + unit * math.min(length, at + dash),
      paint,
    );
  }
}

/// A smooth line through [points] that never rises above or falls below its
/// neighbours: a dip that is not in the data would be a false reading.
Path monotonePath(List<Offset> points) {
  final path = Path();
  if (points.isEmpty) return path;
  path.moveTo(points.first.dx, points.first.dy);
  final n = points.length;
  if (n == 1) return path;
  final slope = [
    for (var i = 0; i < n - 1; i++)
      (points[i + 1].dy - points[i].dy) / (points[i + 1].dx - points[i].dx),
  ];
  final tangent = [
    for (var i = 0; i < n; i++)
      if (i == 0)
        slope.first
      else if (i == n - 1)
        slope.last
      else if (slope[i - 1] * slope[i] <= 0)
        0.0
      else
        2 * slope[i - 1] * slope[i] / (slope[i - 1] + slope[i]),
  ];
  for (var i = 0; i < n - 1; i++) {
    final third = (points[i + 1].dx - points[i].dx) / 3;
    path.cubicTo(
      points[i].dx + third,
      points[i].dy + tangent[i] * third,
      points[i + 1].dx - third,
      points[i + 1].dy - tangent[i + 1] * third,
      points[i + 1].dx,
      points[i + 1].dy,
    );
  }
  return path;
}
