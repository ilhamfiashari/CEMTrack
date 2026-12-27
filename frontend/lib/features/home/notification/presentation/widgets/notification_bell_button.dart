import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/core/widgets/header_dropdown.dart';
import 'package:smart_emission_tracker/core/widgets/header_panels.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/entities/notification_entity.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/usecases/get_notifications_usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/usecases/mark_all_notifications_read_usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/usecases/mark_notification_read_usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/presentation/notification_badge_controller.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Lonceng notifikasi dengan badge jumlah belum dibaca + panel dropdown
/// (desktop) / bottom sheet (mobile) berisi notifikasi terbaru, aksi
/// "Tandai semua sudah dibaca", dan pintasan ke [NotificationScreen] penuh.
/// Dipakai di semua header yang sebelumnya punya lonceng dekoratif terpisah
/// (beranda, dashboard pengukuran, riwayat desktop) supaya perilakunya
/// konsisten di satu tempat.
class NotificationBellButton extends StatefulWidget {
  final VoidCallback onOpenAll;

  /// Ubah nilai ini (mis. counter yang di-increment) dari pemanggil untuk
  /// memaksa badge menarik ulang jumlah belum dibaca - dipakai layar
  /// Pengukuran Emisi setelah sebuah trip selesai (notifikasi baru otomatis
  /// dibuat) supaya badge tidak basi selama widget ini tidak pernah di-mount
  /// ulang.
  final Object? refreshToken;

  const NotificationBellButton({
    super.key,
    required this.onOpenAll,
    this.refreshToken,
  });

  @override
  State<NotificationBellButton> createState() => _NotificationBellButtonState();
}

class _NotificationBellButtonState extends State<NotificationBellButton> {
  @override
  void initState() {
    super.initState();
    sl<NotificationBadgeController>().refresh();
  }

  @override
  void didUpdateWidget(covariant NotificationBellButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) {
      sl<NotificationBadgeController>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: sl<NotificationBadgeController>(),
      builder: (context, unreadCount, _) {
        return HeaderDropdownTrigger(
          panelWidth: 360,
          childBuilder: (context) => HeaderBell(unread: unreadCount),
          panelBuilder: (context, close) => HeaderDropdownPanel(
            child: _NotificationPanelBody(
              onOpenAll: () {
                close();
                widget.onOpenAll();
              },
            ),
          ),
        );
      },
    );
  }
}

class _NotificationPanelBody extends StatefulWidget {
  final VoidCallback onOpenAll;

  const _NotificationPanelBody({required this.onOpenAll});

  @override
  State<_NotificationPanelBody> createState() => _NotificationPanelBodyState();
}

class _NotificationPanelBodyState extends State<_NotificationPanelBody> {
  bool _isLoading = true;
  List<NotificationEntity> _notifications = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await sl<GetNotificationsUseCase>().call(NoParams());
    if (!mounted) return;
    result.fold(
      (_) => setState(() => _isLoading = false),
      (notifications) => setState(() {
        _isLoading = false;
        _notifications = notifications;
      }),
    );
    sl<NotificationBadgeController>().set(
      _notifications.where((n) => !n.isRead).length,
    );
  }

  Future<void> _markAllRead() async {
    final result = await sl<MarkAllNotificationsReadUseCase>().call(NoParams());
    if (!mounted) return;
    result.fold((_) {}, (_) {
      setState(() {
        _notifications =
            _notifications.map((n) => n.copyWith(isRead: true)).toList();
      });
      sl<NotificationBadgeController>().set(0);
    });
  }

  Future<void> _markRead(NotificationEntity item, int index) async {
    if (item.isRead) return;
    setState(() => _notifications[index] = item.copyWith(isRead: true));
    sl<NotificationBadgeController>().set(
      _notifications.where((n) => !n.isRead).length,
    );
    final result = await sl<MarkNotificationReadUseCase>().call(item.id);
    if (!mounted) return;

    // Jangan biarkan UI menampilkan status lokal yang berbeda dengan server.
    // Tanpa rollback ini, request yang gagal (mis. koneksi terputus) membuat
    // notifikasi tampak sudah dibaca, lalu muncul lagi ketika login ulang.
    result.fold((failure) {
      setState(() => _notifications[index] = item);
      sl<NotificationBadgeController>().set(
        _notifications.where((n) => !n.isRead).length,
      );
      CommonUtils.showSnackbar(
        context: context,
        content: failure.message,
        bgColor: colorDanger,
      );
    }, (_) {});
  }

  String _describe(AppLocalizations l10n, NotificationEntity item) {
    final start =
        item.startLocationName ?? l10n.notificationStartLocationUnknown;
    final end = item.endLocationName ?? l10n.notificationEndLocationUnknown;
    return '${item.distance.toStringAsFixed(1)} km • $start → $end';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return HeaderNotificationPanel(
      loading: _isLoading,
      emptyText: l10n.notificationEmptyState,
      onMarkAllRead: _notifications.any((n) => !n.isRead) ? _markAllRead : null,
      onOpenAll: widget.onOpenAll,
      rows: [
        for (final (index, item) in _notifications.take(5).indexed)
          HeaderNotificationRow(
            title: _describe(l10n, item),
            detail: DateFormat('d MMM, HH:mm').format(item.createdAt),
            unread: !item.isRead,
            onTap: () => _markRead(item, index),
          ),
      ],
    );
  }
}
