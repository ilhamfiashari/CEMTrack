import 'package:smart_emission_tracker/imports.dart';

/// Satu baris di halaman notifikasi.
class NotificationRowData {
  const NotificationRowData({
    required this.title,
    required this.detail,
    required this.note,
    required this.unread,
    required this.onTap,
    this.opens = false,
  });

  final String title;
  final String detail;

  /// Kapan, atau untuk periode apa.
  final String note;
  final bool unread;
  final VoidCallback onTap;

  /// Membuka halaman lain, jadi diberi tanda panah.
  final bool opens;
}

/// Halaman notifikasi, sama untuk pengguna dan admin.
class NotificationListPage extends StatelessWidget {
  const NotificationListPage({
    super.key,
    required this.rows,
    required this.isLoading,
    required this.hasError,
    required this.emptyText,
    required this.onRefresh,
    this.onMarkAllRead,
    this.onBack,
  });

  final List<NotificationRowData> rows;
  final bool isLoading;
  final bool hasError;
  final String emptyText;
  final Future<void> Function() onRefresh;

  /// Null kalau tidak ada yang belum dibaca.
  final VoidCallback? onMarkAllRead;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppPage(
      title: l10n.adminNotificationsTitle,
      onBack: onBack,
      actions: [
        if (onMarkAllRead != null)
          TextButton(
            onPressed: onMarkAllRead,
            child: Text(l10n.adminMarkAllRead),
          ),
      ],
      child: RefreshIndicator(
        onRefresh: onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: AppPanel.decoration(AppPalette.of(context)),
            child: AppListBody(
              isLoading: isLoading,
              hasError: hasError,
              isEmpty: rows.isEmpty,
              emptyText: emptyText,
              onRetry: onRefresh,
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  children: [
                    for (final (i, row) in rows.indexed) ...[
                      if (i > 0) const Divider(),
                      _NotificationRow(row: row),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({required this.row});

  final NotificationRowData row;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return InkWell(
      onTap: row.onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(top: 6, right: 12),
              decoration: BoxDecoration(
                color: row.unread ? p.accent : p.accent.withAlpha(0),
                shape: BoxShape.circle,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.title,
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 14.5,
                      fontWeight: row.unread
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    row.detail,
                    style: TextStyle(
                      color: p.inkSoft,
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    row.note,
                    style: TextStyle(
                      color: p.inkFaint,
                      fontSize: 12.5,
                      fontFeatures: AppPalette.figures,
                    ),
                  ),
                ],
              ),
            ),
            if (row.opens)
              Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: p.inkFaint,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
