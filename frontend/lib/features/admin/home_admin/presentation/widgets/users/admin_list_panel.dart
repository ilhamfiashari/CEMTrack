import '../../../../../../imports.dart';

/// Kolom pencarian dan filter di atas daftar admin.
class AdminListToolbar extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;
  final List<Widget> filters;

  const AdminListToolbar({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    required this.onSubmit,
    required this.filters,
  });

  @override
  Widget build(BuildContext context) {
    final search = AppSearchField(
      controller: controller,
      hint: hint,
      onChanged: onChanged,
      onSubmitted: (_) => onSubmit(),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 860) {
          return Row(
            children: [
              Expanded(child: search),
              for (final filter in filters) ...[
                const SizedBox(width: 10),
                filter,
              ],
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            search,
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: filters),
          ],
        );
      },
    );
  }
}

/// Satu panel berisi seluruh baris daftar, kepala kolom, dan halaman.
class AdminListPanel extends StatelessWidget {
  /// Judul kolom pertama, lalu judul tiap angka (sejajar dengan
  /// [AdminListRow.metrics]).
  final String nameHeader;
  final List<String> metricHeaders;
  final String statusHeader;
  final int itemCount;

  /// Menerima apakah baris disusun sebagai kolom tabel (layar lebar).
  final Widget Function(BuildContext context, int index, bool wide) rowBuilder;
  final String emptyText;
  final bool loading;
  final int page;
  final int totalPages;
  final ValueChanged<int> onPageChanged;

  const AdminListPanel({
    super.key,
    required this.nameHeader,
    required this.metricHeaders,
    required this.statusHeader,
    required this.itemCount,
    required this.rowBuilder,
    required this.emptyText,
    required this.loading,
    required this.page,
    required this.totalPages,
    required this.onPageChanged,
  });

  static const _wideBreakpoint = 1000.0;
  static const metricWidth = 82.0;
  static const statusWidth = 124.0;
  static const actionsWidth = 88.0;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final head = TextStyle(
      color: p.inkFaint,
      fontSize: 12.5,
      fontWeight: FontWeight.w500,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _wideBreakpoint;
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: AppPanel.decoration(p),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 12, 11),
                  child: Row(
                    children: [
                      Expanded(child: Text(nameHeader, style: head)),
                      for (final header in metricHeaders)
                        SizedBox(
                          width: metricWidth,
                          child: Text(
                            header,
                            textAlign: TextAlign.right,
                            style: head,
                          ),
                        ),
                      SizedBox(
                        width: statusWidth,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 34),
                          child: Text(statusHeader, style: head),
                        ),
                      ),
                      const SizedBox(width: actionsWidth),
                    ],
                  ),
                ),
              if (itemCount == 0)
                loading
                    ? const Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(
                          child: SizedBox.square(
                            dimension: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.4),
                          ),
                        ),
                      )
                    : AppMessage(
                        text: emptyText,
                        padding: const EdgeInsets.symmetric(vertical: 44),
                      )
              else
                // Hanya baris yang berkedip saat dimuat ulang; pencarian dan
                // filter di atasnya tetap bisa dipakai.
                Skeletonizer(
                  enabled: loading,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < itemCount; i++) ...[
                        if (wide || i > 0) const Divider(),
                        rowBuilder(context, i, wide),
                      ],
                    ],
                  ),
                ),
              if (totalPages > 1) ...[
                const Divider(),
                AdminPager(
                  page: page,
                  totalPages: totalPages,
                  onChanged: onPageChanged,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// "Halaman 1 dari 4" dengan tombol sebelum dan sesudahnya.
class AdminPager extends StatelessWidget {
  final int page;
  final int totalPages;
  final ValueChanged<int> onChanged;

  const AdminPager({
    super.key,
    required this.page,
    required this.totalPages,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppPager(
      page: page + 1,
      lastPage: totalPages,
      padding: const EdgeInsets.fromLTRB(20, 6, 12, 6),
      onChanged: (value) => onChanged(value - 1),
    );
  }
}

/// Aksi di menu "⋮" sebuah baris.
@immutable
class AdminRowAction {
  final IconData icon;
  final String label;
  final VoidCallback onSelected;
  final bool danger;

  const AdminRowAction({
    required this.icon,
    required this.label,
    required this.onSelected,
    this.danger = false,
  });
}

/// Satu pengguna atau kendaraan: identitas, angka, status, aksi.
class AdminListRow extends StatelessWidget {
  final bool wide;
  final String? photo;

  /// Pengganti foto; tanpa ini dipakai huruf pertama judul.
  final IconData? placeholderIcon;
  final String title;

  /// Keterangan kecil di samping judul (mis. "Admin"); kosong untuk yang
  /// biasa saja.
  final String? tag;
  final List<String> details;
  final List<(String label, String value)> metrics;
  final bool isActive;
  final ValueChanged<bool> onStatusChanged;
  final List<AdminRowAction> actions;

  /// Detail di bawah baris; tombolnya hanya ada kalau [onToggle] diisi.
  final bool expanded;
  final VoidCallback? onToggle;
  final WidgetBuilder? detailBuilder;

  const AdminListRow({
    super.key,
    required this.wide,
    required this.photo,
    this.placeholderIcon,
    required this.title,
    this.tag,
    required this.details,
    required this.metrics,
    required this.isActive,
    required this.onStatusChanged,
    required this.actions,
    this.expanded = false,
    this.onToggle,
    this.detailBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final identity = Row(
      children: [
        AppThumbnail(imageUrl: photo, name: title, icon: placeholderIcon),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  text: title,
                  children: [
                    if (tag != null)
                      TextSpan(
                        text: '  $tag',
                        style: TextStyle(
                          color: p.accent,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.ink,
                  fontSize: 14.5,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                ),
              ),
              for (final detail in details)
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.inkFaint,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
            ],
          ),
        ),
      ],
    );

    final buttons = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (onToggle != null)
          IconButton(
            tooltip: expanded
                ? AppLocalizations.of(context)!.adminHideDetail
                : AppLocalizations.of(context)!.adminShowDetail,
            onPressed: onToggle,
            icon: AnimatedRotation(
              turns: expanded ? .5 : 0,
              duration: const Duration(milliseconds: 160),
              child: const Icon(Icons.expand_more_rounded),
            ),
            iconSize: 22,
            color: p.inkSoft,
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            padding: EdgeInsets.zero,
          ),
        _actionsMenu(context, p),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: onToggle,
          hoverColor: p.ink.withAlpha(6),
          child: wide
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
                  child: Row(
                    children: [
                      Expanded(child: identity),
                      for (final (_, value) in metrics)
                        SizedBox(
                          width: AdminListPanel.metricWidth,
                          child: Text(
                            value,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: p.ink,
                              fontSize: 14,
                              fontFeatures: AppPalette.figures,
                            ),
                          ),
                        ),
                      SizedBox(
                        width: AdminListPanel.statusWidth,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 20),
                            child: _statusMenu(context, p),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: AdminListPanel.actionsWidth,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: buttons,
                        ),
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: identity),
                          const SizedBox(width: 4),
                          buttons,
                        ],
                      ),
                      const SizedBox(height: 12),
                      _compactMetrics(p),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: _statusMenu(context, p),
                      ),
                    ],
                  ),
                ),
        ),
        if (expanded && detailBuilder != null)
          Container(
            padding: EdgeInsets.fromLTRB(wide ? 20 : 12, 0, wide ? 20 : 12, 16),
            child: detailBuilder!(context),
          ),
      ],
    );
  }

  /// Angka berlabel, tiga sampai empat per baris.
  Widget _compactMetrics(AppPalette p) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = (constraints.maxWidth / 104).floor().clamp(2, 7);
      final width = constraints.maxWidth / columns;
      return Wrap(
        runSpacing: 10,
        children: [
          for (final (label, value) in metrics)
            SizedBox(
              width: width,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.inkFaint, fontSize: 12),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFeatures: AppPalette.figures,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );

  Widget _statusMenu(BuildContext context, AppPalette p) {
    final l10n = AppLocalizations.of(context)!;
    Widget dot(bool active) => Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: active ? p.co2 : p.danger,
        shape: BoxShape.circle,
      ),
    );
    String label(bool active) =>
        active ? l10n.adminStatusActive : l10n.adminStatusInactive;
    return PopupMenuButton<bool>(
      initialValue: isActive,
      tooltip: l10n.adminChangeStatus,
      onSelected: onStatusChanged,
      itemBuilder: (context) => [
        for (final value in const [true, false])
          PopupMenuItem(
            value: value,
            child: Row(
              children: [
                dot(value),
                const SizedBox(width: 10),
                Expanded(child: Text(label(value))),
                if (value == isActive)
                  Icon(Icons.check_rounded, size: 18, color: p.inkSoft),
              ],
            ),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            dot(isActive),
            const SizedBox(width: 7),
            Text(
              label(isActive),
              style: TextStyle(
                color: p.ink,
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            Icon(Icons.arrow_drop_down_rounded, size: 18, color: p.inkFaint),
          ],
        ),
      ),
    );
  }

  Widget _actionsMenu(BuildContext context, AppPalette p) =>
      PopupMenuButton<AdminRowAction>(
        icon: const Icon(Icons.more_vert_rounded),
        iconSize: 20,
        iconColor: p.inkSoft,
        constraints: const BoxConstraints(minWidth: 200),
        onSelected: (action) => action.onSelected(),
        itemBuilder: (context) => [
          for (final action in actions)
            PopupMenuItem(
              value: action,
              child: Row(
                children: [
                  Icon(
                    action.icon,
                    size: 19,
                    color: action.danger ? p.danger : p.inkSoft,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    action.label,
                    style: TextStyle(color: action.danger ? p.danger : p.ink),
                  ),
                ],
              ),
            ),
        ],
      );
}
