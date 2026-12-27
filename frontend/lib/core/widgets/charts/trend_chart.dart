import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';

import '../../../imports.dart';
import 'chart_parts.dart';

/// Change over time: a smooth line per series over a light wash of its colour.
///
/// The highest point carries its value; every other value is read by moving
/// the pointer over the chart, touching it, or with the arrow keys.
class TrendChart extends StatefulWidget {
  const TrendChart({
    super.key,
    required this.labels,
    required this.series,
    this.titles,
    this.height = 240,
    this.format = chartNumber,
    this.average,
    this.averageLabel,
    this.forecastFrom,
    this.wholeNumbers = false,
    this.axisUnit,
    this.axisFactor = 1,
    this.semanticLabel,
  });

  /// Names on the axis, and the fuller ones ([titles]) for the tooltip.
  final List<String> labels;
  final List<String>? titles;
  final List<ChartSeries> series;
  final double height;

  /// Value with its unit, for the tooltip and the highest point.
  final String Function(double value) format;

  /// A dashed line at this height, named [averageLabel].
  final double? average;
  final String? averageLabel;

  /// Index of the last measured value; what follows is drawn as a forecast.
  final int? forecastFrom;

  /// The axis counts things, so it has no half steps.
  final bool wholeNumbers;

  /// The axis counts in units of [axisFactor] values, named [axisUnit]: 1000
  /// and "kg" for values in grams.
  final String? axisUnit;
  final double axisFactor;
  final String? semanticLabel;

  @override
  State<TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends State<TrendChart>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  int? _at;
  bool _started = false;

  /// The values the present ones grow out of; null for the first drawing,
  /// which runs from left to right instead.
  List<ChartSeries>? _from;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _run();
  }

  @override
  void didUpdateWidget(TrendChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (listEquals(oldWidget.series, widget.series) &&
        listEquals(oldWidget.labels, widget.labels)) {
      return;
    }
    if (_at != null && _at! >= widget.labels.length) _at = null;
    final same =
        oldWidget.labels.length == widget.labels.length &&
        oldWidget.series.length == widget.series.length;
    _from = same ? oldWidget.series : null;
    _run();
  }

  void _run() {
    _controller.duration = Duration(milliseconds: _from == null ? 1100 : 450);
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

  void _select(int? index) {
    if (index != _at) setState(() => _at = index);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || widget.labels.isEmpty) {
      return KeyEventResult.ignored;
    }
    final last = widget.labels.length - 1;
    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      _select(math.min(last, (_at ?? -1) + 1));
    } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _select(math.max(0, (_at ?? last + 1) - 1));
    } else if (event.logicalKey == LogicalKeyboardKey.escape && _at != null) {
      _select(null);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final count = widget.labels.length;
    final highest = [
      for (final s in widget.series)
        for (final v in s.values) v ?? 0,
      widget.average ?? 0,
    ].fold<double>(0, math.max);
    // Room for the value above the highest point.
    final scale = ChartScale.of(
      highest * 1.06 / widget.axisFactor,
      whole: widget.wholeNumbers,
    );

    return Semantics(
      label:
          widget.semanticLabel ??
          [
            for (final (i, label) in widget.labels.indexed)
              '$label: ${[for (final s in widget.series)
                if (i < s.values.length && s.values[i] != null) '${s.label} ${widget.format(s.values[i]!)}'].join(', ')}',
          ].join('; '),
      child: ExcludeSemantics(
        child: SizedBox(
          height: widget.height,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final plot = _TrendPlot(
                size: Size(constraints.maxWidth, widget.height),
                count: count,
                scale: scale,
                factor: widget.axisFactor,
                unit: widget.axisUnit,
                style: chartAxisStyle(p),
                scaler: MediaQuery.textScalerOf(context),
              );
              final at = _at;
              return Focus(
                onKeyEvent: _onKey,
                onFocusChange: (has) {
                  if (!has) _select(null);
                },
                child: MouseRegion(
                  onHover: (e) => _select(plot.nearest(e.localPosition.dx)),
                  onExit: (_) => _select(null),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (e) {
                      final index = plot.nearest(e.localPosition.dx);
                      // With a mouse the pointer has chosen it already.
                      if (e.kind == PointerDeviceKind.mouse) return;
                      _select(index == _at ? null : index);
                    },
                    onHorizontalDragStart: (e) =>
                        _select(plot.nearest(e.localPosition.dx)),
                    onHorizontalDragUpdate: (e) =>
                        _select(plot.nearest(e.localPosition.dx)),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: RepaintBoundary(
                            child: CustomPaint(
                              painter: _TrendPainter(
                                animation: _controller,
                                plot: plot,
                                labels: widget.labels,
                                series: widget.series,
                                from: _from,
                                palette: p,
                                format: widget.format,
                                average: widget.average,
                                averageLabel: widget.averageLabel,
                                forecastFrom: widget.forecastFrom,
                                at: at,
                              ),
                            ),
                          ),
                        ),
                        if (at != null && at < count)
                          Positioned.fill(
                            child: CustomSingleChildLayout(
                              delegate: ChartTooltipLayout(
                                Offset(
                                  plot.x(at),
                                  plot.y(
                                    widget.series
                                        .map(
                                          (s) =>
                                              s.values.elementAtOrNull(at) ?? 0,
                                        )
                                        .fold(0, math.max),
                                  ),
                                ),
                              ),
                              child: ChartTooltip(
                                title:
                                    widget.titles?.elementAtOrNull(at) ??
                                    widget.labels[at],
                                rows: [
                                  for (final s in widget.series)
                                    (
                                      color: s.color,
                                      label: widget.series.length > 1
                                          ? s.label
                                          : '',
                                      value: switch (s.values.elementAtOrNull(
                                        at,
                                      )) {
                                        final double v => widget.format(v),
                                        null => '-',
                                      },
                                    ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Where values and labels stand in a chart of [size].
class _TrendPlot {
  _TrendPlot({
    required this.size,
    required this.count,
    required this.scale,
    required this.factor,
    required this.unit,
    required this.style,
    required this.scaler,
  }) {
    var widest = 0.0;
    for (var i = 0; i <= scale.lines; i++) {
      widest = math.max(widest, text(scale.label(i)).width);
    }
    final line = text('0').height;
    left = widest + 12;
    area = Rect.fromLTRB(
      left + 10,
      line / 2 + (unit == null ? 12 : 26),
      math.max(left + 20, size.width - 14),
      size.height - line - 12,
    );
  }

  final Size size;
  final int count;
  final ChartScale scale;
  final double factor;
  final String? unit;
  final TextStyle style;
  final TextScaler scaler;
  late final double left;

  /// The points; the grid runs a little wider.
  late final Rect area;

  double x(int i) =>
      count < 2 ? area.center.dx : area.left + area.width * i / (count - 1);
  double y(double value) =>
      area.bottom - area.height * (value / factor / scale.max).clamp(0.0, 1.0);

  int? nearest(double dx) {
    if (count == 0) return null;
    if (count == 1) return 0;
    return ((dx - area.left) / area.width * (count - 1)).round().clamp(
      0,
      count - 1,
    );
  }

  TextPainter text(String value, {TextStyle? as}) => TextPainter(
    text: TextSpan(text: value, style: as ?? style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
    maxLines: 1,
  )..layout();
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.animation,
    required this.plot,
    required this.labels,
    required this.series,
    required this.from,
    required this.palette,
    required this.format,
    required this.average,
    required this.averageLabel,
    required this.forecastFrom,
    required this.at,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final _TrendPlot plot;
  final List<String> labels;
  final List<ChartSeries> series;
  final List<ChartSeries>? from;
  final AppPalette palette;
  final String Function(double) format;
  final double? average;
  final String? averageLabel;
  final int? forecastFrom;
  final int? at;

  @override
  void paint(Canvas canvas, Size size) {
    final p = palette;
    final area = plot.area;
    final t = Curves.easeInOutCubic.transform(animation.value);
    _grid(canvas, size);
    _labels(canvas);

    // First drawing: the lines run in from the left.
    final growing = from == null && animation.value < 1;
    if (growing) {
      canvas
        ..save()
        ..clipRect(
          Rect.fromLTRB(
            0,
            0,
            area.left - 12 + (area.width + 24) * t,
            size.height,
          ),
        );
    }

    if (average case final average? when average > 0) {
      final y = plot.y(average);
      drawDashedLine(
        canvas,
        Offset(plot.left, y),
        Offset(size.width, y),
        Paint()
          ..color = p.inkFaint
          ..strokeWidth = 1.25,
      );
    }

    final lines = <List<Offset?>>[
      for (final (s, one) in series.indexed)
        [
          for (var i = 0; i < labels.length; i++)
            if (one.values.elementAtOrNull(i) case final value?)
              Offset(
                plot.x(i),
                plot.y(_between(from?[s].values.elementAtOrNull(i), value, t)),
              )
            else
              null,
        ],
    ];

    for (final (s, points) in lines.indexed.toList().reversed) {
      _wash(canvas, points, series[s].color, series.length == 1 ? .26 : .13);
    }
    if (at case final at?) {
      canvas.drawLine(
        Offset(plot.x(at), area.top - 6),
        Offset(plot.x(at), area.bottom),
        Paint()
          ..color = p.lineStrong
          ..strokeWidth = 1,
      );
    }
    for (final (s, points) in lines.indexed.toList().reversed) {
      _line(canvas, points, series[s].color);
      _markers(canvas, points, series[s].color);
    }
    if (growing) canvas.restore();

    if (average case final average? when average > 0 && averageLabel != null) {
      _averageName(canvas, size, average, lines, t);
    }
    if (at == null) _peak(canvas, lines, ((t - .7) / .3).clamp(0.0, 1.0));
  }

  static double _between(double? a, double b, double t) =>
      a == null ? b : a + (b - a) * t;

  void _grid(Canvas canvas, Size size) {
    if (plot.unit case final unit?) plot.text(unit).paint(canvas, Offset.zero);
    final paint = Paint()..strokeWidth = 1;
    for (var i = 0; i <= plot.scale.lines; i++) {
      final y = plot.y(plot.scale.step * plot.factor * i).roundToDouble() + .5;
      canvas.drawLine(
        Offset(plot.left, y),
        Offset(size.width, y),
        paint..color = i == 0 ? palette.lineStrong : palette.line,
      );
      final text = plot.text(plot.scale.label(i));
      text.paint(
        canvas,
        Offset(plot.left - 12 - text.width, y - text.height / 2),
      );
    }
  }

  /// As many names as fit; the last one always, for it is the present.
  void _labels(Canvas canvas) {
    if (labels.isEmpty) return;
    final painters = [for (final label in labels) plot.text(label)];
    final widest = painters.fold<double>(0, (w, t) => math.max(w, t.width));
    final gap = labels.length < 2
        ? double.infinity
        : plot.area.width / (labels.length - 1);
    final every = math.max(1, ((widest + 14) / gap).ceil());
    for (var i = 0; i < labels.length; i++) {
      if ((labels.length - 1 - i) % every != 0) continue;
      final chosen = at == i;
      final text = chosen
          ? plot.text(
              labels[i],
              as: plot.style.copyWith(
                color: palette.ink,
                fontWeight: FontWeight.w700,
              ),
            )
          : painters[i];
      text.paint(
        canvas,
        Offset(
          (plot.x(i) - text.width / 2).clamp(
            0.0,
            math.max(0.0, plot.size.width - text.width),
          ),
          plot.area.bottom + 12,
        ),
      );
    }
  }

  /// The runs of known values in [points].
  static List<List<Offset>> _runs(List<Offset?> points) {
    final runs = <List<Offset>>[[]];
    for (final point in points) {
      if (point != null) {
        runs.last.add(point);
      } else if (runs.last.isNotEmpty) {
        runs.add([]);
      }
    }
    return [
      for (final run in runs)
        if (run.isNotEmpty) run,
    ];
  }

  void _wash(Canvas canvas, List<Offset?> points, Color color, double alpha) {
    final area = plot.area;
    for (final run in _runs(points)) {
      if (run.length < 2) continue;
      final path = monotonePath(run)
        ..lineTo(run.last.dx, area.bottom)
        ..lineTo(run.first.dx, area.bottom)
        ..close();
      final top = run.fold<double>(area.bottom, (y, o) => math.min(y, o.dy));
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: alpha),
              color.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromLTRB(0, top, 1, area.bottom + 1)),
      );
    }
  }

  void _line(Canvas canvas, List<Offset?> points, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final split = forecastFrom == null ? null : plot.x(forecastFrom!);
    for (final run in _runs(points)) {
      final path = monotonePath(run);
      if (split == null) {
        canvas.drawPath(path, paint);
        continue;
      }
      for (final metric in path.computeMetrics()) {
        // Solid as far as it was measured, dashes from there on.
        var measured = 0.0;
        while (measured < metric.length &&
            (metric.getTangentForOffset(measured)?.position.dx ?? 0) < split) {
          measured += 2;
        }
        canvas.drawPath(metric.extractPath(0, measured), paint);
        for (var d = measured + 5; d < metric.length; d += 11) {
          canvas.drawPath(
            metric.extractPath(d, math.min(metric.length, d + 5)),
            paint,
          );
        }
      }
    }
  }

  void _markers(Canvas canvas, List<Offset?> points, Color color) {
    // Every point while they are few; else only the last and the chosen one.
    final all = points.length <= 8;
    final last = points.lastIndexWhere((o) => o != null);
    for (final (i, point) in points.indexed) {
      if (point == null || !(all || i == last || i == at)) continue;
      final guessed = forecastFrom != null && i > forecastFrom!;
      final radius = i == at ? 6.0 : 4.0;
      canvas
        ..drawCircle(point, radius + 2, Paint()..color = palette.surface)
        ..drawCircle(point, radius, Paint()..color = color);
      if (guessed) {
        canvas.drawCircle(point, radius - 2, Paint()..color = palette.surface);
      }
    }
  }

  int _peakOf(List<double?> values) {
    var best = -1;
    for (final (i, value) in values.indexed) {
      if (value != null &&
          value > 0 &&
          (best < 0 || value > (values[best] ?? 0))) {
        best = i;
      }
    }
    return best;
  }

  /// The highest value of the first series, above its point.
  void _peak(Canvas canvas, List<List<Offset?>> lines, double opacity) {
    if (series.isEmpty || opacity <= 0) return;
    final index = _peakOf(series.first.values);
    final point = index < 0 ? null : lines.first.elementAtOrNull(index);
    if (point == null) return;
    final text = plot.text(
      format(series.first.values[index]!),
      as: plot.style.copyWith(
        color: palette.ink.withValues(alpha: opacity),
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    );
    text.paint(
      canvas,
      Offset(
        (point.dx - text.width / 2).clamp(
          plot.left,
          math.max(plot.left, plot.size.width - text.width),
        ),
        math.max(0, point.dy - text.height - 9),
      ),
    );
  }

  /// The name of the dashed line, at the end where the data leaves room.
  void _averageName(
    Canvas canvas,
    Size size,
    double average,
    List<List<Offset?>> lines,
    double opacity,
  ) {
    final y = plot.y(average);
    final text = plot.text(
      '$averageLabel ${format(average)}',
      as: plot.style.copyWith(color: palette.inkSoft),
    );
    double clear(double from, double to) {
      var nearest = double.infinity;
      for (final line in lines) {
        for (final o in line) {
          if (o != null && o.dx > from - 24 && o.dx < to + 24) {
            nearest = math.min(nearest, (o.dy - (y - 9)).abs());
          }
        }
      }
      return nearest;
    }

    final right = size.width - text.width - 2;
    final left = plot.left + 6;
    final x = clear(right, size.width) >= clear(left, left + text.width)
        ? right
        : left;
    final box = Rect.fromLTWH(
      x - 4,
      y - text.height - 5,
      text.width + 8,
      text.height + 2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(4)),
      Paint()..color = palette.surface.withValues(alpha: .86 * opacity),
    );
    if (opacity > .5) text.paint(canvas, box.topLeft + const Offset(4, 1));
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.at != at ||
      old.palette != palette ||
      old.plot.size != plot.size ||
      old.plot.scaler != plot.scaler ||
      old.plot.unit != plot.unit ||
      old.plot.factor != plot.factor ||
      old.average != average ||
      old.averageLabel != averageLabel ||
      old.forecastFrom != forecastFrom ||
      !listEquals(old.labels, labels) ||
      !listEquals(old.series, series);
}
