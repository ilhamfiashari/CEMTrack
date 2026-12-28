import '../../imports.dart';

/// The one container of the app screens: a flat surface with a 1px line.
///
/// Rows inside it are split by [AppPalette.line]; a panel never holds another
/// panel.
class AppPanel extends StatelessWidget {
  const AppPanel({
    super.key,
    this.icon,
    this.title,
    this.subtitle,
    this.trailing,
    this.padding = const EdgeInsets.all(20),
    required this.child,
  });

  /// Before the title, for the panels that open a part of the screen.
  final DuotoneIconData? icon;
  final String? title;
  final String? subtitle;

  /// Controls that act on this panel, beside the title or, when there is no
  /// room, under it.
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  final Widget child;

  /// Space around the panels of a screen: 28 px, less on phones. The last
  /// panel ends above the dock or the system bar that lies over the page.
  static EdgeInsets pagePadding(BuildContext context) {
    final foot = MediaQuery.paddingOf(context).bottom;
    return MediaQuery.sizeOf(context).width >= 600
        ? EdgeInsets.fromLTRB(28, 22, 28, 32 + foot)
        : EdgeInsets.fromLTRB(16, 16, 16, 20 + foot);
  }

  static BoxDecoration decoration(AppPalette p) => BoxDecoration(
    color: p.surface,
    borderRadius: BorderRadius.circular(AppPalette.panelRadius),
    border: Border.all(color: p.line),
    // A breath of depth on the light ground; the dark one has none to give.
    boxShadow: identical(p, AppPalette.light)
        ? const [
            BoxShadow(
              color: Color(0x0D15301F),
              blurRadius: 22,
              offset: Offset(0, 8),
            ),
          ]
        : null,
  );

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      padding: padding,
      decoration: decoration(p),
      child: title == null && trailing == null
          ? child
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppPanelHeader(
                  icon: icon,
                  title: title ?? '',
                  subtitle: subtitle,
                  trailing: trailing,
                ),
                const SizedBox(height: 16),
                child,
              ],
            ),
    );
  }
}

/// Title row of a panel.
class AppPanelHeader extends StatelessWidget {
  const AppPanelHeader({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final DuotoneIconData? icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: appPanelTitleStyle(p)),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: TextStyle(color: p.inkFaint, fontSize: 13, height: 1.4),
          ),
        ],
      ],
    );
    final icon = this.icon;
    final heading = icon == null
        ? words
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIconTile(icon),
              const SizedBox(width: 12),
              Flexible(child: words),
            ],
          );
    if (trailing == null) return heading;
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 12,
        children: [heading, trailing!],
      ),
    );
  }
}

/// Title of a panel; one size everywhere.
TextStyle appPanelTitleStyle(AppPalette p) => TextStyle(
  color: p.ink,
  fontSize: 16,
  height: 1.3,
  fontWeight: FontWeight.w700,
  letterSpacing: -.1,
);

/// Choice between a few views of the same data. The chosen one is raised, not
/// coloured: colour is left to the data below it.
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.expand = false,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onChanged;

  /// Fills the width with parts of equal size.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final parts = [
      for (final entry in options.entries)
        _AppSegment(
          label: entry.value,
          selected: entry.key == selected,
          onTap: () => onChanged(entry.key),
        ),
    ];
    final track = Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.sunken,
        borderRadius: BorderRadius.circular(AppPalette.controlRadius),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          for (final part in parts) expand ? Expanded(child: part) : part,
        ],
      ),
    );
    // Labels are never cut short: on a narrow screen the choices scroll.
    return expand
        ? track
        : SingleChildScrollView(scrollDirection: Axis.horizontal, child: track);
  }
}

class _AppSegment extends StatelessWidget {
  const _AppSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final raised = isDark ? p.lineStrong : p.surface;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? raised : raised.withAlpha(0),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected && !isDark ? p.line : p.line.withAlpha(0),
            ),
          ),
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? p.ink : p.inkSoft,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact choice from a list, for the header of a panel.
class AppSelect<T> extends StatelessWidget {
  const AppSelect({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      height: 36,
      padding: const EdgeInsets.only(left: 12, right: 6),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(AppPalette.controlRadius),
        border: Border.all(color: p.lineStrong),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: selected,
          isDense: true,
          borderRadius: BorderRadius.circular(AppPalette.controlRadius),
          dropdownColor: p.surface,
          icon: Icon(AppIcons.caretDown, size: 18, color: p.inkSoft),
          style: TextStyle(
            fontFamily: kAppFontFamily,
            color: p.ink,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          items: [
            for (final entry in options.entries)
              DropdownMenuItem(value: entry.key, child: Text(entry.value)),
          ],
          // T may be nullable, for a choice such as "all".
          onChanged: (value) => onChanged(value as T),
        ),
      ),
    );
  }
}

/// Search in a list; one look for every screen.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppPalette.controlRadius),
      borderSide: BorderSide(color: color),
    );
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      style: TextStyle(color: p.ink, fontSize: 14),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: p.surface,
        hintText: hint,
        prefixIcon: Icon(AppIcons.magnifyingGlass, size: 18, color: p.inkFaint),
        prefixIconConstraints: const BoxConstraints(minWidth: 38, minHeight: 0),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),
        enabledBorder: border(p.lineStrong),
        focusedBorder: border(p.accent),
      ),
    );
  }
}

/// Date filter: opens the picker, and clears once a range is chosen.
class AppDateRangeButton extends StatelessWidget {
  const AppDateRangeButton({
    super.key,
    required this.range,
    required this.emptyLabel,
    required this.onPick,
    required this.onClear,
  });

  final DateTimeRange? range;
  final String emptyLabel;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final format = DateFormat('d MMM yyyy');
    final range = this.range;
    return Material(
      color: p.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppPalette.controlRadius),
        side: BorderSide(color: p.lineStrong),
      ),
      child: SizedBox(
        height: 36,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: InkWell(
                onTap: onPick,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        AppIcons.calendarBlank,
                        size: 15,
                        color: p.inkSoft,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          range == null
                              ? emptyLabel
                              : '${format.format(range.start)} – ${format.format(range.end)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.ink,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (range != null)
              IconButton(
                onPressed: onClear,
                tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 34,
                  height: 34,
                ),
                icon: Icon(AppIcons.x, size: 16, color: p.inkSoft),
              ),
          ],
        ),
      ),
    );
  }
}

/// What stands in the place of data that is missing: what happened, and the
/// way on if there is one.
class AppMessage extends StatelessWidget {
  const AppMessage({
    super.key,
    required this.text,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
  });

  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Center(
      child: Padding(
        padding: padding,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(color: p.inkSoft, fontSize: 14, height: 1.5),
              ),
              if (onAction != null && actionLabel != null) ...[
                const SizedBox(height: 14),
                OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A remark inside a form or panel: what to know before going on.
class AppNotice extends StatelessWidget {
  const AppNotice({super.key, required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: p.sunken,
        borderRadius: BorderRadius.circular(AppPalette.controlRadius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2, right: 10),
            child: Icon(
              icon ?? AppIcons.info,
              size: 17,
              color: p.inkSoft,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: p.inkSoft, fontSize: 13.5, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

/// Name of a series in a chart, with its colour.
class AppLegend extends StatelessWidget {
  const AppLegend({super.key, required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 7),
        Text(label, style: TextStyle(color: p.inkSoft, fontSize: 13)),
      ],
    );
  }
}

/// For the one button of a view that ends or deletes something.
ButtonStyle appDangerButtonStyle(AppPalette p) => FilledButton.styleFrom(
  backgroundColor: p.danger,
  foregroundColor: p.surface,
);

/// Tabs of a page: words on a line, the open one underlined.
class AppTabs extends StatelessWidget {
  const AppTabs({
    super.key,
    required this.index,
    required this.onChanged,
    required this.labels,
    this.keyPrefix = 'tab',
  });

  final int index;
  final ValueChanged<int> onChanged;
  final List<String> labels;

  /// Each tab gets the key `<prefix>-<index>`.
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.line)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final (i, label) in labels.indexed)
              Semantics(
                container: true,
                button: true,
                selected: i == index,
                child: InkWell(
                  key: ValueKey('$keyPrefix-$i'),
                  onTap: () => onChanged(i),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(2, 10, 2, 10),
                    margin: const EdgeInsets.only(right: 22),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          width: 2,
                          color: i == index ? p.accent : p.accent.withAlpha(0),
                        ),
                      ),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        color: i == index ? p.ink : p.inkSoft,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Body of a list: loading, failed, empty, or [child].
class AppListBody extends StatelessWidget {
  const AppListBody({
    super.key,
    required this.isLoading,
    required this.hasError,
    required this.isEmpty,
    required this.onRetry,
    this.emptyText,
    required this.child,
  });

  final bool isLoading;
  final bool hasError;
  final bool isEmpty;
  final VoidCallback onRetry;
  final String? emptyText;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 2.4),
          ),
        ),
      );
    }
    if (hasError) {
      return AppLoadFailed(onRetry: onRetry);
    }
    return isEmpty
        ? AppMessage(text: emptyText ?? l10n.activityHistoryEmpty)
        : child;
  }
}

/// Shown in place of data that could not be loaded, so that a failure never
/// looks like "nothing here yet" or a total of zero.
class AppLoadFailed extends StatelessWidget {
  const AppLoadFailed({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppMessage(
      text: l10n.listLoadFailed,
      actionLabel: l10n.activityHistoryRetry,
      onAction: onRetry,
    );
  }
}
