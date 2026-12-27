import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/entities/notification_entity.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/usecases/get_notifications_usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/usecases/mark_all_notifications_read_usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/usecases/mark_notification_read_usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/presentation/notification_badge_controller.dart';
import 'package:smart_emission_tracker/features/home/notification/presentation/notification_list.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Daftar notifikasi hasil pengukuran emisi (kapan mulai, kapan selesai,
/// berapa km yang ditempuh) - setiap sesi tracking yang berhasil disimpan
/// otomatis muncul di sini, terbaru di paling atas.
class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<NotificationEntity> _notifications = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await sl<GetNotificationsUseCase>().call(NoParams());
    if (!mounted) return;

    result.fold(
      (failure) => setState(() {
        _isLoading = false;
        _errorMessage = failure.message;
      }),
      (notifications) => setState(() {
        _isLoading = false;
        _notifications = notifications;
      }),
    );
  }

  /// Menandai satu notifikasi sebagai sudah dibaca - dot merah langsung
  /// dihilangkan secara optimis di UI, baru diikuti permintaan ke backend
  /// di belakang layar. Notifikasi yang sudah dibaca tidak perlu diproses
  /// ulang (idempotent di backend, tapi dicegah di sini juga supaya tidak
  /// ada request percuma tiap kali kartunya ditekan lagi).
  Future<void> _markRead(NotificationEntity item, int index) async {
    if (item.isRead) return;

    setState(() {
      _notifications[index] = item.copyWith(isRead: true);
    });
    // Update optimis ke badge bersama - dilihat SEMUA tab (Beranda,
    // Pengukuran Emisi, dst.), bukan cuma layar ini, karena semuanya
    // membaca satu NotificationBadgeController yang sama.
    sl<NotificationBadgeController>().set(
      _notifications.where((n) => !n.isRead).length,
    );

    final result = await sl<MarkNotificationReadUseCase>().call(item.id);
    if (!mounted) return;

    // Jika server tidak menerima penandaan, pulihkan item dan badge. Ini
    // mencegah status optimistis palsu yang akan terlihat muncul kembali
    // setelah pengguna logout lalu login ulang.
    result.fold((failure) {
      setState(() {
        _notifications[index] = item;
      });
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
    final distance = item.distance.toStringAsFixed(1);
    final startClock = item.startTime != null
        ? DateFormat('HH:mm').format(item.startTime!)
        : '--:--';
    final endClock = item.endTime != null
        ? DateFormat('HH:mm').format(item.endTime!)
        : '--:--';

    return l10n.notificationTripDescription(
        start, end, distance, startClock, endClock);
  }

  Future<void> _markAllRead() async {
    final before = _notifications;
    setState(() {
      _notifications = [
        for (final item in before) item.copyWith(isRead: true),
      ];
    });
    sl<NotificationBadgeController>().set(0);

    final result = await sl<MarkAllNotificationsReadUseCase>().call(NoParams());
    if (!mounted) return;
    result.fold((failure) {
      setState(() => _notifications = before);
      sl<NotificationBadgeController>().set(
        before.where((n) => !n.isRead).length,
      );
      CommonUtils.showSnackbar(
        context: context,
        content: failure.message,
        bgColor: colorDanger,
      );
    }, (_) {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return NotificationListPage(
      isLoading: _isLoading,
      hasError: _errorMessage != null,
      emptyText: l10n.notificationEmptyStateEmission,
      onRefresh: _load,
      onMarkAllRead: _notifications.any((n) => !n.isRead) ? _markAllRead : null,
      rows: [
        for (final (index, item) in _notifications.indexed)
          NotificationRowData(
            title: l10n.notificationEmissionCompletedTitle,
            detail: _describe(l10n, item),
            note: DateFormat('d MMMM yyyy, HH:mm').format(item.createdAt),
            unread: !item.isRead,
            onTap: () => _markRead(item, index),
          ),
      ],
    );
  }
}
