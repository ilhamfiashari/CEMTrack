import 'dart:math' as math;

import '../../imports.dart';
import 'charts/small_charts.dart';
import 'mini_stat_card.dart';

/// One figure with its recent course: label, value, change, and a small line
/// of the days behind it.
class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    this.unit = '',
    this.trend,
    this.series = const [],
    this.color,
    this.icon,
  }) : _narrow = false;

  MetricTile._narrow(MetricTile tile)
    : label = tile.label,
      value = tile.value,
      unit = tile.unit,
      trend = tile.trend,
      series = tile.series,
      color = tile.color,
      icon = tile.icon,
      _narrow = true,
      super(key: tile.key);

  final String label;
  final String value;
  final String unit;
  final TrendNote? trend;

  /// Drawn when it has a shape to show (see [Sparkline.hasShape]).
  final List<double?> series;
  final Color? color;
  final DuotoneIconData? icon;
  final bool _narrow;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final narrow = _narrow;
    final side = narrow ? 14.0 : 20.0;
    final trend = this.trend;
    final icon = this.icon;
    final color = this.color ?? p.co2;
    return Container(
      decoration: AppPanel.decoration(p),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(side, narrow ? 14 : 18, side, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (icon != null) ...[
                  Row(
                    children: [
                      AppIconTile(icon, size: narrow ? 34 : 38, color: color),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: trend == null
                              ? null
                              : FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: TrendChip(trend),
                                ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: narrow ? 12 : 14),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: p.inkSoft,
                    fontSize: 13,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                AppCountUp(
                  value: value,
                  builder: (context, text) => Text.rich(
                    TextSpan(
                      text: text,
                      style: TextStyle(
                        color: p.ink,
                        fontSize: narrow ? 26 : 32,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.8,
                        fontFeatures: AppPalette.figures,
                      ),
                      children: [
                        if (unit.isNotEmpty)
                          TextSpan(
                            text: ' $unit',
                            style: TextStyle(
                              color: p.inkFaint,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (trend != null) ...[
                  const SizedBox(height: 4),
                  icon == null
                      ? trend
                      : Text(
                          trend.label,
                          style: TextStyle(
                            color: p.inkFaint,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                ],
              ],
            ),
          ),
          const Spacer(),
          if (Sparkline.hasShape(series))
            Sparkline(values: series, color: color, height: narrow ? 40 : 52)
          else
            const SizedBox(height: 6),
        ],
      ),
    );
  }
}

/// Tiles of equal size: four beside each other, or two on narrow screens.
class MetricTileGrid extends StatelessWidget {
  const MetricTileGrid({super.key, required this.tiles});

  final List<MetricTile> tiles;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final columns = constraints.maxWidth >= 860
          ? tiles.length
          : constraints.maxWidth >= 300 * math.min(scale, 1.4)
          ? 2
          : 1;
      final gap = columns > 2 ? 16.0 : 12.0;
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      final narrow = width < 200;
      // Room for the lines while they load, none when there are none to draw.
      final lines =
          tiles.any((tile) => Sparkline.hasShape(tile.series)) ||
          (Skeletonizer.maybeOf(context)?.enabled ?? false);
      // The highest tile sets the height of its row, so that a label or a
      // figure in large letters may take a second line.
      return Column(
        children: [
          for (var i = 0; i < tiles.length; i += columns) ...[
            if (i > 0) SizedBox(height: gap),
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: lines ? (narrow ? 134 : 150) + 78 * scale : 0,
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var j = i; j < i + columns; j++) ...[
                      if (j > i) SizedBox(width: gap),
                      Expanded(
                        child: j >= tiles.length
                            ? const SizedBox.shrink()
                            : narrow
                            ? MetricTile._narrow(tiles[j])
                            : tiles[j],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      );
    },
  );
}
