import 'package:smart_emission_tracker/core/widgets/fit_title.dart';
import 'package:smart_emission_tracker/core/widgets/header_dropdown.dart';
import 'package:smart_emission_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Title of a screen, the same in the user app and the admin console.
class AppPageTitle extends StatelessWidget {
  const AppPageTitle({
    super.key,
    required this.title,
    required this.subtitle,
    required this.wide,
  });

  final String title;
  final String subtitle;

  /// On phones the subtitle is left out; it only repeats the tab's name.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FitTitle(
          title,
          style: TextStyle(
            color: p.ink,
            fontSize: wide ? 24 : 20,
            height: 1.2,
            fontWeight: FontWeight.w700,
            letterSpacing: -.4,
          ),
        ),
        if (wide) ...[
          const SizedBox(height: 3),
          Text(subtitle, style: TextStyle(color: p.inkFaint, fontSize: 14)),
        ],
      ],
    );
  }
}

/// Bell with the number of unread notifications.
class HeaderBell extends StatelessWidget {
  const HeaderBell({super.key, required this.unread});

  final int unread;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Semantics(
      button: true,
      label: AppLocalizations.of(context)!.adminNotificationsTitle,
      child: SizedBox(
        width: 42,
        height: 42,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Center(
              child: Icon(
                Icons.notifications_none_rounded,
                color: p.inkSoft,
                size: 22,
              ),
            ),
            if (unread > 0)
              Positioned(
                right: 3,
                top: 3,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  constraints: const BoxConstraints(
                    minWidth: 17,
                    minHeight: 17,
                  ),
                  decoration: BoxDecoration(
                    color: AppPalette.light.danger,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: p.ground, width: 1.5),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    unread > 9 ? '9+' : '$unread',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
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

/// One line of the notification panel.
class HeaderNotificationRow extends StatelessWidget {
  const HeaderNotificationRow({
    super.key,
    required this.title,
    required this.detail,
    required this.unread,
    required this.onTap,
    this.trailing,
  });

  final String title;
  final String detail;
  final bool unread;
  final VoidCallback onTap;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 7,
              height: 7,
              margin: const EdgeInsets.only(top: 6, right: 10),
              decoration: BoxDecoration(
                color: unread ? p.accent : p.accent.withAlpha(0),
                shape: BoxShape.circle,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 13.5,
                      height: 1.35,
                      fontWeight: unread ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    style: TextStyle(
                      color: p.inkFaint,
                      fontSize: 12.5,
                      fontFeatures: AppPalette.figures,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 10),
              Text(
                trailing!,
                style: TextStyle(color: p.inkFaint, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Body of the notification panel: title, rows, and the way to all of them.
class HeaderNotificationPanel extends StatelessWidget {
  const HeaderNotificationPanel({
    super.key,
    required this.rows,
    required this.emptyText,
    required this.onMarkAllRead,
    required this.onOpenAll,
    this.loading = false,
  });

  final List<HeaderNotificationRow> rows;
  final String emptyText;

  /// Null when nothing is unread.
  final VoidCallback? onMarkAllRead;
  final VoidCallback onOpenAll;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    const small = TextStyle(fontSize: 13, fontWeight: FontWeight.w600);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.adminNotificationsTitle,
                  style: appPanelTitleStyle(p),
                ),
              ),
              if (onMarkAllRead != null)
                TextButton(
                  onPressed: onMarkAllRead,
                  child: Text(l10n.adminMarkAllRead, style: small),
                )
              else
                const SizedBox(height: 40),
            ],
          ),
        ),
        const Divider(),
        Flexible(
          child: loading
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.4),
                    ),
                  ),
                )
              : rows.isEmpty
              ? AppMessage(text: emptyText)
              : ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  children: rows,
                ),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.all(4),
          child: TextButton(
            onPressed: onOpenAll,
            child: Text(l10n.adminViewAllNotifications, style: small),
          ),
        ),
      ],
    );
  }
}

/// Photo of the account, or a plain figure when there is none.
class AccountAvatar extends StatelessWidget {
  const AccountAvatar({super.key, required this.user, this.radius = 18});

  final UserEntity? user;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final photo = NetworkConsts.resolveStorageUrl(user?.imageUrl);
    return CircleAvatar(
      radius: radius,
      backgroundColor: p.sunken,
      child: photo != null
          ? ClipOval(
              child: WidgetNetworkImage(
                imageUrl: photo,
                width: radius * 2,
                height: radius * 2,
              ),
            )
          : Icon(Icons.person_rounded, color: p.inkSoft, size: radius + 2),
    );
  }
}

/// A line of [AccountMenu].
@immutable
class AccountMenuEntry {
  const AccountMenuEntry(this.icon, this.label, this.onTap);

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

/// The account at the top right of every screen, with its menu.
class AccountButton extends StatelessWidget {
  const AccountButton({
    super.key,
    required this.user,
    required this.fallbackName,
    required this.role,
    required this.compact,
    required this.entries,
    required this.onLogout,
  });

  final UserEntity? user;
  final String fallbackName;
  final String role;

  /// Photo only, for narrow screens.
  final bool compact;

  /// Built with the menu's own context and the call that closes the menu.
  final List<AccountMenuEntry> Function(
    BuildContext context,
    VoidCallback close,
  )
  entries;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final name = user?.name ?? fallbackName;
    return HeaderDropdownTrigger(
      panelWidth: 280,
      childBuilder: (context) => Semantics(
        button: true,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: compact
              ? AccountAvatar(user: user)
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AccountAvatar(user: user),
                    const SizedBox(width: 10),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 170),
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.ink,
                              fontSize: 14,
                              height: 1.3,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          role,
                          style: TextStyle(
                            color: p.inkFaint,
                            fontSize: 12.5,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.expand_more_rounded,
                      size: 18,
                      color: p.inkFaint,
                    ),
                  ],
                ),
        ),
      ),
      panelBuilder: (context, close) => HeaderDropdownPanel(
        maxHeight: 640,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    AccountAvatar(user: user, radius: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: appPanelTitleStyle(p),
                          ),
                          Text(
                            user?.email ?? role,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: p.inkFaint, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.all(6),
                child: Column(
                  children: [
                    for (final entry in entries(context, close))
                      _AccountMenuTile(entry: entry),
                  ],
                ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.all(6),
                child: _AccountMenuTile(
                  color: p.danger,
                  entry: AccountMenuEntry(
                    Icons.logout_rounded,
                    l10n.settingsLogout,
                    () {
                      close();
                      onLogout();
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountMenuTile extends StatelessWidget {
  const _AccountMenuTile({required this.entry, this.color});

  final AccountMenuEntry entry;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return InkWell(
      onTap: entry.onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          children: [
            Icon(entry.icon, size: 19, color: color ?? p.inkSoft),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                entry.label,
                style: TextStyle(
                  color: color ?? p.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
