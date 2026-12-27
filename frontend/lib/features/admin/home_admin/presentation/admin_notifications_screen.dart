import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_state.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/dashboard/recent_activity_widget.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_notification_dismiss_controller.dart';
import 'package:smart_emission_tracker/features/home/notification/presentation/notification_list.dart';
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
    return BlocBuilder<HomeAdminBloc, HomeAdminState>(
      builder: (context, state) {
        final items = buildAdminActivityItems(l10n, state.dashboardData);
        return ValueListenableBuilder<Set<String>>(
          valueListenable: sl<AdminNotificationDismissController>(),
          builder: (context, dismissed, _) {
            bool unread(AdminActivityItem item) =>
                !dismissed.contains(item.dismissSignature);
            return NotificationListPage(
              onBack: () => context.go(Routes.adminHome, extra: 0),
              isLoading: state.isLoading && state.dashboardData == null,
              hasError: !state.isLoading && state.dashboardData == null,
              emptyText: l10n.adminNoSignificantChanges,
              onRefresh: () async => context.read<HomeAdminBloc>().add(
                const HomeAdminEvent.getDashboardData(),
              ),
              onMarkAllRead: items.any(unread)
                  ? () => _markAllRead(items)
                  : null,
              rows: [
                for (final item in items)
                  NotificationRowData(
                    title: item.title,
                    detail: item.subtitle,
                    note: item.trailing,
                    unread: unread(item),
                    opens: true,
                    onTap: () => _openItem(context, item),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
