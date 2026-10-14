import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../domain/entities/active_session_entity.dart';
import '../../domain/usecases/get_active_sessions_usecase.dart';
import '../../domain/usecases/revoke_session_usecase.dart';

/// Tab "Sesi Aktif" - baris login_logs yang token Sanctum-nya masih hidup
/// (lihat AdminSecurityController::sessions()). "Cabut" benar-benar
/// menghapus token tersebut di server (logout paksa), bukan sekadar
/// menyembunyikan baris di UI.
class ActiveSessionsTab extends StatefulWidget {
  const ActiveSessionsTab({super.key});

  @override
  State<ActiveSessionsTab> createState() => _ActiveSessionsTabState();
}

class _ActiveSessionsTabState extends State<ActiveSessionsTab> {
  bool _isLoading = true;
  bool _hasError = false;
  ActiveSessionPageEntity _page = ActiveSessionPageEntity.empty();
  int? _revokingId;

  @override
  void initState() {
    super.initState();
    _load(1);
  }

  Future<void> _load(int page) async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    final result = await sl<GetActiveSessionsUseCase>().call(page: page);
    if (!mounted) return;
    result.fold(
      (_) => setState(() {
        _isLoading = false;
        _hasError = true;
      }),
      (loaded) => setState(() {
        _isLoading = false;
        _page = loaded;
      }),
    );
  }

  Future<void> _confirmRevoke(ActiveSessionEntity session) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.securityAccessRevokeConfirmTitle),
        content: Text(l10n.securityAccessRevokeConfirmBody(
            session.user?.name ?? session.user?.email ?? '-')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: colorDanger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.securityAccessRevoke),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _revokingId = session.id);
    final result = await sl<RevokeSessionUseCase>().call(session.id);
    if (!mounted) return;
    setState(() => _revokingId = null);
    result.fold(
      (_) => CommonUtils.showSnackbar(
        context: context,
        content: l10n.securityAccessRevokeFailed,
        bgColor: colorDanger,
      ),
      (_) {
        CommonUtils.showSnackbar(
          context: context,
          content: l10n.securityAccessRevokeSuccess,
        );
        _load(_page.currentPage);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor = DashboardColors.textPrimary;
    final mutedColor = DashboardColors.textSecondary;
    final border = DashboardColors.border;

    return Container(
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.securityAccessSessionsTitle,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textColor)),
          const SizedBox(height: 4),
          Text(l10n.securityAccessSessionsSubtitle,
              style: TextStyle(fontSize: 12.5, color: mutedColor)),
          const SizedBox(height: 14),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_hasError)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.activityHistoryLoadError, style: TextStyle(color: mutedColor)),
                TextButton(
                    onPressed: () => _load(_page.currentPage),
                    child: Text(l10n.activityHistoryRetry)),
              ]),
            )
          else if (_page.items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Center(
                  child: Text(l10n.activityHistoryEmpty,
                      style: TextStyle(color: mutedColor))),
            )
          else
            for (final session in _page.items)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: border),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.devices_outlined, color: colorInfo),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            session.user?.name ?? session.user?.email ?? '-',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, color: textColor),
                          ),
                          Text(session.user?.email ?? '-',
                              style: TextStyle(fontSize: 12, color: mutedColor)),
                          const SizedBox(height: 4),
                          Text(
                            '${session.deviceLabel} · ${session.location ?? l10n.activityHistoryUnknownLocation} · ${session.ipAddress ?? '-'}',
                            style: TextStyle(fontSize: 12, color: mutedColor),
                          ),
                          if (session.lastUsedAt != null)
                            Text(
                              l10n.securityAccessLastActive(DateFormat(
                                      'd MMM yyyy, HH:mm')
                                  .format(session.lastUsedAt!.toLocal())),
                              style: TextStyle(fontSize: 11.5, color: mutedColor),
                            ),
                        ],
                      ),
                    ),
                    _revokingId == session.id
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : TextButton(
                            onPressed: () => _confirmRevoke(session),
                            style: TextButton.styleFrom(foregroundColor: colorDanger),
                            child: Text(l10n.securityAccessRevoke),
                          ),
                  ],
                ),
              ),
          if (_page.lastPage > 1) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed:
                      _page.currentPage > 1 ? () => _load(_page.currentPage - 1) : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(l10n.adminPageOfShort(_page.currentPage, _page.lastPage),
                    style: TextStyle(fontSize: 12, color: mutedColor)),
                IconButton(
                  onPressed: _page.currentPage < _page.lastPage
                      ? () => _load(_page.currentPage + 1)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
