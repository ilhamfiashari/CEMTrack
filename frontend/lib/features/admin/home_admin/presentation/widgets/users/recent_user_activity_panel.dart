import 'package:smart_emission_tracker/features/admin/security/domain/usecases/get_security_activity_usecase.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/domain/entities/activity_log_entity.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/activity_history_view.dart'
    show activityTypeLabel;

/// Panel "Aktivitas User Terbaru" di sisi kanan halaman Manajemen User.
/// Memakai endpoint dan use case yang sama dengan feed aktivitas di
/// Keamanan & Akses (GET /admin/security/activity) - endpoint itu sudah
/// difilter ke tipe yang relevan untuk user (login, logout, ubah
/// password/MFA, update/hapus user, alert keamanan) dan sudah menghormati
/// visibilitas admin/superadmin yang sama dengan halaman ini, jadi tidak
/// perlu endpoint baru.
class RecentUserActivityPanel extends StatefulWidget {
  const RecentUserActivityPanel({super.key, this.title});

  /// Judul lain untuk halaman lain; bawaannya milik Manajemen User.
  final String? title;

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
    final p = AppPalette.of(context);
    final visibleItems = _expanded ? _items : _items.take(5).toList();

    return AppPanel(
      title: widget.title ?? l10n.adminUsersRecentActivity,
      child: _isLoading
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
              ),
            )
          : _hasError
          ? AppMessage(
              text: l10n.activityHistoryLoadError,
              actionLabel: l10n.activityHistoryRetry,
              onAction: _load,
            )
          : _items.isEmpty
          ? AppMessage(text: l10n.activityHistoryEmpty)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, item) in visibleItems.indexed) ...[
                  if (index > 0) const Divider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          ActivityTypeMeta.of(item.type).icon,
                          size: 18,
                          color: p.inkFaint,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                activityTypeLabel(l10n, item.type),
                                style: TextStyle(
                                  color: p.ink,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 1),
                              for (final line in [
                                item.description,
                                ?item.userEmail,
                              ])
                                Text(
                                  line,
                                  style: TextStyle(
                                    color: p.inkSoft,
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (item.createdAt != null) ...[
                          const SizedBox(width: 12),
                          Text(
                            DateFormat(
                              'd MMM, HH:mm',
                            ).format(item.createdAt!.toLocal()),
                            style: TextStyle(
                              color: p.inkFaint,
                              fontSize: 12.5,
                              fontFeatures: AppPalette.figures,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                if (_items.length > 5) ...[
                  const Divider(),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                      onPressed: () => setState(() => _expanded = !_expanded),
                      child: Text(
                        _expanded
                            ? l10n.securityAccessShowLess
                            : l10n.securityAccessShowAll,
                      ),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
