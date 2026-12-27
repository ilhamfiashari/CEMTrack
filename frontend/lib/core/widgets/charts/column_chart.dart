import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;

import '../../../imports.dart';
import 'chart_parts.dart';

/// Amounts per period as columns that rise from the baseline.
///
/// [stacked] for amounts that add up (distance, emission); otherwise the
/// series stand side by side, as averages and scores must.
class ColumnChart extends StatefulWidget {
  const ColumnChart({
    super.key,
    required this.id,
    required this.labels,
    required this.series,
    this.totals,
    this.stacked = true,
    this.height = 170,
    this.format = chartNumber,
    this.averageLabel,
    this.pinDetails = true,
  });

  /// Told apart from other charts on the screen by this.
  final String id;
  final List<String> labels;
  final List<ChartSeries> series;

  /// Figures above stacked columns, when the sum of the parts is not the
  /// figure to show.
  final List<String>? totals;
  final bool stacked;
  final double height;
  final String Function(double value) format;

  /// Adds a dashed line at the average of the periods, with this name.
  final String? averageLabel;

  /// A touch opens the values of a period below the chart.
  final bool pinDetails;

  @override
  State<ColumnChart> createState() => _ColumnChartState();
}

class _ColumnChartState extends State<ColumnChart> {
  int? _hover;
  int? _pinned;

  @override
  void didUpdateWidget(ColumnChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.labels, widget.labels)) {
      _hover = null;
      _pinned = null;
    }
  }

  double _value(ChartSeries s, int i) => s.values.elementAtOrNull(i) ?? 0;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final count = widget.labels.length;
    final tops = [
      for (var i = 0; i < count; i++)
        widget.stacked
            ? widget.series.fold<double>(0, (sum, s) => sum + _value(s, i))
            : widget.series.fold<double>(
                0,
                (m, s) => math.max(m, _value(s, i)),
              ),
    ];
    final highest = tops.fold<double>(0, math.max);
    final scale = ChartScale.of(highest, about: 3);
    final style = chartAxisStyle(p);
    final average = widget.averageLabel != null && tops.length > 1
        ? tops.reduce((a, b) => a + b) / tops.length
        : null;
    final shown = _hover ?? _pinned;
    final scaler = MediaQuery.textScalerOf(context);
    final axis = [for (var i = 0; i <= scale.lines; i++) scale.label(i)];
    final axisWidth =
        scaler.scale(7.2) * axis.fold<int>(1, (n, t) => math.max(n, t.length)) +
        10;
    final headroom = scaler.scale(12) * 1.2 + 10;
    final plotHeight = widget.height;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MouseRegion(
          onExit: (_) => setState(() => _hover = null),
          child: SizedBox(
            height: plotHeight + headroom,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final slot = count == 0
                    ? 0.0
                    : (constraints.maxWidth - axisWidth) / count;
                return Stack(
                  // The 0 stands on the baseline, half of it below the edge.
                  clipBehavior: Clip.none,
                  children: [
                    for (final (i, label) in axis.indexed)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: plotHeight * i / scale.lines - 8,
                        height: 16,
                        child: Row(
                          children: [
                            SizedBox(
                              width: axisWidth,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(label, style: style),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: i == 0 ? p.lineStrong : p.line,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (average != null)
                      Positioned(
                        left: axisWidth,
                        right: 0,
                        bottom: average / scale.max * plotHeight,
                        child: IgnorePointer(
                          child: CustomPaint(
                            size: const Size(double.infinity, 1),
                            painter: _DashPainter(p.inkFaint),
                          ),
                        ),
                      ),
                    Positioned.fill(
                      left: axisWidth,
                      child: ChartReveal(
                        trigger: Object.hashAll([
                          ...widget.series,
                          ...widget.labels,
                        ]),
                        builder: (context, t) => Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < count; i++)
                              Expanded(
                                child: _Column(
                                  key: ValueKey('${widget.id}-$i'),
                                  values: [
                                    for (final s in widget.series)
                                      (color: s.color, value: _value(s, i)),
                                  ],
                                  total: !widget.stacked
                                      ? null
                                      : widget.totals?.elementAtOrNull(i) ??
                                            chartNumber(tops[i]),
                                  strong: tops[i] == highest,
                                  stacked: widget.stacked,
                                  scale: plotHeight / scale.max,
                                  grown: _grown(t, i, count),
                                  chosen: shown == i,
                                  faded: shown != null && shown != i,
                                  semanticLabel: [
                                    widget.labels[i],
                                    for (final s in widget.series)
                                      '${s.label} ${widget.format(_value(s, i))}',
                                  ].join(', '),
                                  onHover: () => setState(() => _hover = i),
                                  onTap: () => setState(() {
                                    _pinned = _pinned == i ? null : i;
                                  }),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (_hover case final at? when at < count)
                      Positioned.fill(
                        child: CustomSingleChildLayout(
                          delegate: ChartTooltipLayout(
                            Offset(
                              axisWidth + slot * (at + .5) + 12,
                              headroom +
                                  plotHeight * (1 - tops[at] / scale.max) +
                                  12,
                            ),
                          ),
                          child: ChartTooltip(
                            title: widget.labels[at],
                            rows: [
                              for (final s in widget.series)
                                (
                                  color: s.color,
                                  label: widget.series.length > 1
                                      ? s.label
                                      : '',
                                  value: widget.format(_value(s, at)),
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: EdgeInsets.only(left: axisWidth),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, text) in widget.labels.indexed)
                Expanded(
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: shown == i
                        ? style.copyWith(
                            color: p.ink,
                            fontWeight: FontWeight.w700,
                          )
                        : style,
                  ),
                ),
            ],
          ),
        ),
        if (average != null) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              CustomPaint(
                size: const Size(18, 1),
                painter: _DashPainter(p.inkFaint),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '${widget.averageLabel} ${widget.format(average)}',
                  style: style.copyWith(color: p.inkSoft, fontSize: 12.5),
                ),
              ),
            ],
          ),
        ],
        if (_pinned case final at? when widget.pinDetails && at < count)
          _details(p, at),
      ],
    );
  }

  /// Columns rise one after the other, from the left.
  static double _grown(double t, int i, int count) {
    final start = count < 2 ? 0.0 : .4 * i / (count - 1);
    return Curves.easeOutCubic.transform(((t - start) / .6).clamp(0.0, 1.0));
  }

  Widget _details(AppPalette p, int at) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 14),
      const Divider(),
      const SizedBox(height: 12),
      Text(
        widget.labels[at],
        style: TextStyle(
          color: p.ink,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      for (final s in widget.series)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AppLegend(color: s.color, label: s.label),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                widget.format(_value(s, at)),
                style: TextStyle(
                  color: p.ink,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  fontFeatures: AppPalette.figures,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

/// The columns of one period; the whole height answers to the pointer.
class _Column extends StatelessWidget {
  const _Column({
    super.key,
    required this.values,
    required this.total,
    required this.strong,
    required this.stacked,
    required this.scale,
    required this.grown,
    required this.chosen,
    required this.faded,
    required this.semanticLabel,
    required this.onHover,
    required this.onTap,
  });

  final List<({Color color, double value})> values;
  final String? total;
  final bool strong;
  final bool stacked;
  final double scale;
  final double grown;
  final bool chosen;
  final bool faded;
  final String semanticLabel;
  final VoidCallback onHover;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final shown = [
      for (final part in values)
        if (part.value > 0)
          (
            color: part.color,
            height: math.max(2.0, part.value * scale) * grown,
          ),
    ];

    Widget bar(({Color color, double height}) part, {bool rounded = true}) =>
        AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          height: math.max(0, part.height),
          decoration: BoxDecoration(
            color: faded ? part.color.withValues(alpha: .35) : part.color,
            borderRadius: rounded
                ? const BorderRadius.vertical(top: Radius.circular(4))
                : null,
          ),
        );

    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: MouseRegion(
        // A finger also reports a hover; it uses the details below instead.
        onEnter: (e) {
          if (e.kind == PointerDeviceKind.mouse) onHover();
        },
        child: InkWell(
          onTap: onTap,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            decoration: BoxDecoration(
              color: p.sunken.withValues(alpha: chosen ? .8 : 0),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(8),
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final parts = math.max(1, shown.length);
                final width = stacked
                    ? (constraints.maxWidth * .5).clamp(4.0, 28.0)
                    : math.min(
                        constraints.maxWidth * .72,
                        24.0 * parts + 2.0 * (parts - 1),
                      );
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (total != null) ...[
                      Container(
                        // Lifts the figure off the lines behind it.
                        color: chosen ? null : p.surface,
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Text(
                          total!,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.visible,
                          style: TextStyle(
                            color: (strong || chosen ? p.ink : p.inkSoft)
                                .withValues(alpha: grown),
                            fontSize: 12,
                            height: 1.2,
                            fontWeight: strong || chosen
                                ? FontWeight.w700
                                : FontWeight.w500,
                            fontFeatures: AppPalette.figures,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                    ],
                    SizedBox(
                      width: width,
                      child: stacked
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final (i, part)
                                    in shown.reversed.indexed) ...[
                                  if (i > 0 && part.height > 4)
                                    const SizedBox(height: 2),
                                  bar(
                                    // The gap is taken from the part under it,
                                    // so the column keeps its true height.
                                    i > 0 && part.height > 4
                                        ? (
                                            color: part.color,
                                            height: part.height - 2,
                                          )
                                        : part,
                                    rounded: i == 0,
                                  ),
                                ],
                              ],
                            )
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                for (final (i, part) in shown.indexed) ...[
                                  if (i > 0) const SizedBox(width: 2),
                                  Expanded(child: bar(part)),
                                ],
                              ],
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => drawDashedLine(
    canvas,
    Offset(0, size.height / 2),
    Offset(size.width, size.height / 2),
    Paint()
      ..color = color
      ..strokeWidth = 1.25,
  );

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
