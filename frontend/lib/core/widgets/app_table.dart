import '../../imports.dart';

/// A column of an [AppTable].
@immutable
class AppColumn {
  const AppColumn(
    this.label, {
    this.flex = 2,
    this.width,
    this.numeric = false,
  });

  final String label;
  final int flex;

  /// Fixed width instead of a share of what is left.
  final double? width;

  /// Aligned right, so that the digits stand under each other.
  final bool numeric;
}

/// A line of an [AppTable]; a cell is a text or a widget.
@immutable
class AppTableRow {
  const AppTableRow(
    this.cells, {
    this.onTap,
    this.strong = false,
    this.selected = false,
  });

  final List<Object> cells;
  final VoidCallback? onTap;

  /// For the total.
  final bool strong;

  /// Shown in detail beside the table.
  final bool selected;
}

/// Plain table: quiet column heads, hairlines between the rows, figures on
/// the right. Scrolls sideways when narrower than [minWidth].
class AppTable extends StatelessWidget {
  const AppTable({
    super.key,
    required this.columns,
    required this.rows,
    this.minWidth = 640,
    this.selectable = false,
  });

  final List<AppColumn> columns;
  final List<AppTableRow> rows;
  final double minWidth;

  /// One row is open beside the table: leaves room at the ends of a row for
  /// its background.
  final bool selectable;

  static const _gap = 14.0;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final inset = selectable ? 10.0 : 0.0;
    final head = TextStyle(
      color: p.inkFaint,
      fontSize: 12.5,
      height: 1.3,
      fontWeight: FontWeight.w500,
    );

    Widget line(List<Widget> cells) => Row(
      children: [
        for (final (i, column) in columns.indexed) ...[
          if (i > 0) const SizedBox(width: _gap),
          if (column.width != null)
            SizedBox(width: column.width, child: cells[i])
          else
            Expanded(flex: column.flex, child: cells[i]),
        ],
      ],
    );

    Widget cell(AppColumn column, Object content, bool strong) {
      if (content is Widget) {
        return Align(
          alignment: column.numeric
              ? Alignment.centerRight
              : Alignment.centerLeft,
          child: content,
        );
      }
      return Text(
        content as String,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: column.numeric ? TextAlign.right : TextAlign.left,
        style: TextStyle(
          color: p.ink,
          fontSize: 13.5,
          height: 1.35,
          fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
          fontFeatures: AppPalette.figures,
        ),
      );
    }

    final table = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(inset, 0, inset, 9),
          child: line([
            for (final column in columns)
              Text(
                column.label,
                textAlign: column.numeric ? TextAlign.right : TextAlign.left,
                style: head,
              ),
          ]),
        ),
        for (final row in rows) ...[
          const Divider(),
          InkWell(
            onTap: row.onTap,
            hoverColor: p.ink.withAlpha(6),
            child: Container(
              color: row.selected ? p.accentTint : null,
              constraints: const BoxConstraints(minHeight: 46),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: inset, vertical: 6),
                child: line([
                  for (final (i, column) in columns.indexed)
                    cell(column, row.cells[i], row.strong),
                ]),
              ),
            ),
          ),
        ],
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= minWidth
          ? table
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(width: minWidth, child: table),
            ),
    );
  }
}

/// A labelled value of [AppFigures]; [color] marks the series it belongs to.
typedef AppFigure = ({String label, String value, Color? color});

/// A few labelled values side by side, split by hairlines, in as many columns
/// as fit.
class AppFigures extends StatelessWidget {
  const AppFigures({
    super.key,
    required this.items,
    this.minCellWidth = 130,
    this.large = false,
  });

  final List<AppFigure> items;
  final double minCellWidth;

  /// For figures that are the point of their panel.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    Widget cell(AppFigure item) {
      final value = Text(
        item.value,
        style: TextStyle(
          color: p.ink,
          fontSize: large ? 18 : 14,
          height: 1.35,
          fontWeight: large ? FontWeight.w700 : FontWeight.w600,
          letterSpacing: large ? -.2 : 0,
          fontFeatures: AppPalette.figures,
        ),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.color != null)
            AppLegend(color: item.color!, label: item.label)
          else
            Text(item.label, style: TextStyle(color: p.inkFaint, fontSize: 13)),
          const SizedBox(height: 3),
          if (large)
            // One figure with its unit stays on one line.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: value,
            )
          else
            value,
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final fit = (constraints.maxWidth / minCellWidth).floor();
        final columns = fit.clamp(1, items.length);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var row = 0; row < items.length; row += columns) ...[
              if (row > 0) const SizedBox(height: 16),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = row; i < row + columns; i++) ...[
                      if (i > row) ...[
                        VerticalDivider(width: 1, color: p.line),
                        const SizedBox(width: 14),
                      ],
                      Expanded(
                        child: i < items.length
                            ? Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: cell(items[i]),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Photo in a list, or the first letter of the name when there is none.
class AppThumbnail extends StatelessWidget {
  const AppThumbnail({
    super.key,
    required this.imageUrl,
    required this.name,
    this.size = 40,
    this.radius,
    this.icon,
  });

  final String? imageUrl;
  final String name;
  final double size;

  /// Round when null.
  final double? radius;

  /// Instead of the letter, for things that are not people.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final trimmed = name.trim();
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius ?? size / 2),
      child: SizedBox.square(
        dimension: size,
        child: NetworkConsts.resolveStorageUrl(imageUrl) != null
            ? WidgetNetworkImage(imageUrl: imageUrl, width: size, height: size)
            : ColoredBox(
                color: icon != null ? p.accentTint : p.sunken,
                child: Center(
                  child: icon != null
                      ? Icon(icon, size: size * .54, color: p.accent)
                      : Text(
                          trimmed.isEmpty
                              ? '-'
                              : trimmed.characters.first.toUpperCase(),
                          style: TextStyle(
                            color: p.inkSoft,
                            fontSize: size * .4,
                            height: 1,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
      ),
    );
  }
}

/// State of a thing: a dot in its colour and the word in ink.
class AppStatus extends StatelessWidget {
  const AppStatus({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              color: p.inkSoft,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

/// Label on the left, value on the right, one per line.
class AppDetailList extends StatelessWidget {
  const AppDetailList({super.key, required this.items});

  final Map<String, String> items;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Column(
      children: [
        for (final (i, item) in items.entries.indexed) ...[
          if (i > 0) const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item.key,
                    style: TextStyle(color: p.inkSoft, fontSize: 13.5),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    item.value,
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      fontFeatures: AppPalette.figures,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// "Page 1 of 4" with a button before and after; pages count from 1.
class AppPager extends StatelessWidget {
  const AppPager({
    super.key,
    required this.page,
    required this.lastPage,
    required this.onChanged,
    this.padding = const EdgeInsets.only(top: 10),
  });

  final int page;
  final int lastPage;
  final ValueChanged<int> onChanged;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final material = MaterialLocalizations.of(context);
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.adminPageOf(page, lastPage),
              style: TextStyle(
                color: p.inkSoft,
                fontSize: 13,
                fontFeatures: AppPalette.figures,
              ),
            ),
          ),
          IconButton(
            tooltip: material.previousPageTooltip,
            onPressed: page > 1 ? () => onChanged(page - 1) : null,
            icon: const Icon(AppIcons.caretLeft),
            color: p.ink,
            disabledColor: p.lineStrong,
          ),
          IconButton(
            tooltip: material.nextPageTooltip,
            onPressed: page < lastPage ? () => onChanged(page + 1) : null,
            icon: const Icon(AppIcons.caretRight),
            color: p.ink,
            disabledColor: p.lineStrong,
          ),
        ],
      ),
    );
  }
}
