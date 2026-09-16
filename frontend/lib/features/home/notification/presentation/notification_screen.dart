import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/entities/notification_entity.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/usecases/get_notifications_usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/usecases/mark_notification_read_usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/presentation/notification_badge_controller.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);

    return Scaffold(
      backgroundColor: isDark ? colorBlackSolid : const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n.adminNotificationsTitle,
          style: TextStyle(
              fontWeight: FontWeight.w700, fontSize: 20, color: textColor),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _buildBody(l10n),
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return ListView(
        children: [
          const SizedBox(height: 120),
          Icon(Icons.error_outline, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Center(
            child: Text(_errorMessage!, style: styleTextGrey(fontSize: 13)),
          ),
        ],
      );
    }

    if (_notifications.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 120),
          Icon(Icons.notifications_none_rounded,
              size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Center(
            child: Text(
              l10n.notificationEmptyStateEmission,
              style: styleTextGrey(fontSize: 13),
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _notifications.length,
      itemBuilder: (context, index) {
        final item = _notifications[index];
        final isDark = ThemeCubit.isDarkActive;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _markRead(item, index),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF14162A) : colorWhite,
                borderRadius: BorderRadius.circular(16),
                boxShadow: isDark
                    ? null
                    : [
                        BoxShadow(
                          color: Colors.black.withAlpha(10),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: kSecondaryColor.withAlpha(30),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.directions_car_filled_rounded,
                      color: kSecondaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.notificationEmissionCompletedTitle,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF1E232C),
                                ),
                              ),
                            ),
                            if (!item.isRead)
                              Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.only(left: 8, top: 4),
                                decoration: const BoxDecoration(
                                  color: colorDanger,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _describe(l10n, item),
                          style: styleTextGrey(fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            DateFormat('d MMMM yyyy, HH:mm').format(
                              item.createdAt,
                            ),
                            style: styleTextGrey(fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
