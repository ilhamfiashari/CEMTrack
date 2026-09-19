import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_state.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/dashboard/recent_activity_widget.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_notification_dismiss_controller.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Halaman penuh untuk seluruh ringkasan aktivitas admin yang ditampilkan
/// pada lonceng notifikasi. Berbeda dengan dropdown yang ringkas, halaman ini
/// tidak membatasi jumlah item dan setiap item bisa membuka bagian terkait.
class AdminNotificationsScreen extends StatelessWidget {
  const AdminNotificationsScreen({super.key});

  void _openItem(BuildContext context, AdminActivityItem item) {
    sl<AdminNotificationDismissController>()
        .markAllRead([item.dismissSignature]);
    context.go(Routes.adminHome, extra: item.destinationTab);
  }

  void _markAllRead(Iterable<AdminActivityItem> items) {
    sl<AdminNotificationDismissController>()
        .markAllRead(items.map((item) => item.dismissSignature));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF102044);
    final mutedColor = isDark ? Colors.white60 : const Color(0xFF71809D);

    return Scaffold(
      backgroundColor: isDark ? colorBlackSolid : const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: textColor),
          onPressed: () => context.go(Routes.adminHome, extra: 0),
        ),
        title: Text(
          l10n.adminNotificationsTitle,
          style: TextStyle(
              color: textColor, fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
      body: BlocBuilder<HomeAdminBloc, HomeAdminState>(
        builder: (context, state) {
          final items = buildAdminActivityItems(l10n, state.dashboardData);
          if (state.isLoading && state.dashboardData == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return ValueListenableBuilder<Set<String>>(
            valueListenable: sl<AdminNotificationDismissController>(),
            builder: (context, dismissed, _) {
              final hasUnread = items.any(
                (item) => !dismissed.contains(item.dismissSignature),
              );
              return RefreshIndicator(
                onRefresh: () async => context
                    .read<HomeAdminBloc>()
                    .add(const HomeAdminEvent.getDashboardData()),
                child: items.isEmpty
                    ? ListView(
                        children: [
                          const SizedBox(height: 120),
                          Icon(Icons.notifications_none_rounded,
                              size: 48, color: mutedColor),
                          const SizedBox(height: 12),
                          Center(
                            child: Text(l10n.adminNoSignificantChanges,
                                style: TextStyle(color: mutedColor)),
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        itemCount: items.length + 1,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: hasUnread
                                    ? () => _markAllRead(items)
                                    : null,
                                icon: const Icon(Icons.done_all_rounded,
                                    size: 18),
                                label: Text(l10n.adminMarkAllRead),
                              ),
                            );
                          }
                          final item = items[index - 1];
                          final unread =
                              !dismissed.contains(item.dismissSignature);
                          return InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => _openItem(context, item),
                            child: Ink(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF14162A)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: item.color.withAlpha(24),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(item.icon, color: item.color),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(item.title,
                                            style: TextStyle(
                                                color: textColor,
                                                fontWeight: FontWeight.w700)),
                                        const SizedBox(height: 3),
                                        Text(item.subtitle,
                                            style:
                                                TextStyle(color: mutedColor)),
                                        const SizedBox(height: 3),
                                        Text(item.trailing,
                                            style: TextStyle(
                                                color: mutedColor,
                                                fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (unread)
                                        const Padding(
                                          padding: EdgeInsets.only(bottom: 6),
                                          child: Icon(Icons.circle,
                                              size: 8, color: colorDanger),
                                        ),
                                      Icon(Icons.chevron_right_rounded,
                                          color: mutedColor),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              );
            },
          );
        },
      ),
    );
  }
}
