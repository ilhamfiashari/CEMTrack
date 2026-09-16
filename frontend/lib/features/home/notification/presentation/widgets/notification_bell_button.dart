import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/core/widgets/header_dropdown.dart';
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
    final mutedColor =
        ThemeCubit.isDarkActive ? Colors.white60 : const Color(0xFF71809D);

    return ValueListenableBuilder<int>(
      valueListenable: sl<NotificationBadgeController>(),
      builder: (context, unreadCount, _) {
        return HeaderDropdownTrigger(
          panelWidth: 340,
          childBuilder: (context) => SizedBox(
            width: 42,
            height: 42,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Center(
                  child: Icon(Icons.notifications_none_rounded,
                      color: mutedColor, size: 23),
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: 2,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      constraints:
                          const BoxConstraints(minWidth: 16, minHeight: 16),
                      decoration: const BoxDecoration(
                        color: colorDanger,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        unreadCount > 9 ? '9+' : '$unreadCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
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
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF102044);
    final mutedColor = isDark ? Colors.white60 : const Color(0xFF71809D);
    final hasUnread = _notifications.any((n) => !n.isRead);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.adminNotificationsTitle,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                onPressed: hasUnread ? _markAllRead : null,
                child: Text(l10n.adminMarkAllRead,
                    style: const TextStyle(fontSize: 11)),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: mutedColor.withAlpha(40)),
        Flexible(
          child: _isLoading
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              : _notifications.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          l10n.notificationEmptyState,
                          style: TextStyle(color: mutedColor, fontSize: 12),
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      itemCount: _notifications.take(5).length,
                      itemBuilder: (context, index) {
                        final item = _notifications[index];
                        return InkWell(
                          onTap: () => _markRead(item, index),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (!item.isRead)
                                  Container(
                                    width: 7,
                                    height: 7,
                                    margin:
                                        const EdgeInsets.only(top: 5, right: 8),
                                    decoration: const BoxDecoration(
                                      color: colorDanger,
                                      shape: BoxShape.circle,
                                    ),
                                  )
                                else
                                  const SizedBox(width: 15),
                                // Ikon di kiri - sebelumnya cuma dot
                                // unread+teks tanpa ikon sama sekali, beda
                                // dengan panel notifikasi Admin yang selalu
                                // punya lingkaran ikon (lihat
                                // admin_header_controls.dart). Setiap
                                // notifikasi user sejauh ini SATU jenis saja
                                // (trip pengukuran emisi selesai - lihat
                                // NotificationEntity), jadi ikon & warnanya
                                // static, sama seperti yang dipakai
                                // NotificationScreen (halaman penuh).
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: kSecondaryColor.withAlpha(24),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.directions_car_filled_rounded,
                                    size: 15,
                                    color: kSecondaryColor,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _describe(l10n, item),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: textColor,
                                          fontSize: 12,
                                          fontWeight: item.isRead
                                              ? FontWeight.w500
                                              : FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        DateFormat('d MMM, HH:mm')
                                            .format(item.createdAt),
                                        style: TextStyle(
                                            color: mutedColor, fontSize: 10),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
        Divider(height: 1, color: mutedColor.withAlpha(40)),
        TextButton(
          onPressed: widget.onOpenAll,
          child: Text(l10n.adminViewAllNotifications),
        ),
      ],
    );
  }
}
