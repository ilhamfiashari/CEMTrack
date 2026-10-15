import 'package:smart_emission_tracker/features/admin/security/domain/usecases/get_security_activity_usecase.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/domain/entities/activity_log_entity.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/activity_history_view.dart'
    show activityTypeLabel;

import 'user_colors.dart';

/// Panel "Aktivitas User Terbaru" di sisi kanan halaman Manajemen User.
/// Memakai endpoint dan use case yang sama dengan feed aktivitas di
/// Keamanan & Akses (GET /admin/security/activity) - endpoint itu sudah
/// difilter ke tipe yang relevan untuk user (login, logout, ubah
/// password/MFA, update/hapus user, alert keamanan) dan sudah menghormati
/// visibilitas admin/superadmin yang sama dengan halaman ini, jadi tidak
/// perlu endpoint baru.
class RecentUserActivityPanel extends StatefulWidget {
  const RecentUserActivityPanel({super.key});

  @override
  State<RecentUserActivityPanel> createState() =>
      _RecentUserActivityPanelState();
}

class _RecentUserActivityPanelState extends State<RecentUserActivityPanel> {
  bool _isLoading = true;
  bool _hasError = false;
  List<ActivityLogEntryEntity> _items = const [];
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    final result = await sl<GetSecurityActivityUseCase>().call();
    if (!mounted) return;
    result.fold(
      (_) => setState(() {
        _isLoading = false;
        _hasError = true;
      }),
      (page) => setState(() {
        _isLoading = false;
        _items = page.items;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor = UserColors.textPrimary;
    final mutedColor = UserColors.textSecondary;
    final visibleItems = _expanded ? _items : _items.take(5).toList();

    return Container(
      decoration: BoxDecoration(
        color: UserColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: UserColors.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(l10n.adminUsersRecentActivity,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: textColor)),
              ),
              if (_items.length > 5)
                TextButton(
                  onPressed: () => setState(() => _expanded = !_expanded),
                  child: Text(_expanded
                      ? l10n.securityAccessShowLess
                      : l10n.securityAccessShowAll),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_hasError)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.activityHistoryLoadError,
                      style: TextStyle(color: mutedColor, fontSize: 13)),
                  TextButton(
                      onPressed: _load, child: Text(l10n.activityHistoryRetry)),
                ],
              ),
            )
          else if (_items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(l10n.activityHistoryEmpty,
                  style: TextStyle(color: mutedColor, fontSize: 13)),
            )
          else
            for (final item in visibleItems)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color:
                            ActivityTypeMeta.of(item.type).color.withAlpha(30),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(ActivityTypeMeta.of(item.type).icon,
                          size: 14,
                          color: ActivityTypeMeta.of(item.type).color),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(activityTypeLabel(l10n, item.type),
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: textColor)),
                          if (item.userEmail != null)
                            Text(
                              item.createdAt != null
                                  ? '${item.userEmail} · ${DateFormat('d MMM yyyy, HH:mm').format(item.createdAt!.toLocal())}'
                                  : item.userEmail!,
                              style: TextStyle(fontSize: 12, color: mutedColor),
                            ),
                          Text(item.description,
                              style:
                                  TextStyle(fontSize: 12, color: mutedColor)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
