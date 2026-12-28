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
        content: Text(
          l10n.securityAccessRevokeConfirmBody(
            session.user?.name ?? session.user?.email ?? '-',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            style: appDangerButtonStyle(AppPalette.of(dialogContext)),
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

    return AppPanel(
      icon: AppDuotone.pulse,
      title: l10n.securityAccessSessionsTitle,
      subtitle: l10n.securityAccessSessionsSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppListBody(
            isLoading: _isLoading,
            hasError: _hasError,
            isEmpty: _page.items.isEmpty,
            onRetry: () => _load(_page.currentPage),
            child: Column(
              children: [
                for (final session in _page.items) ...[
                  const Divider(),
                  _SessionRow(
                    session: session,
                    isRevoking: _revokingId == session.id,
                    onRevoke: () => _confirmRevoke(session),
                  ),
                ],
              ],
            ),
          ),
          if (!_isLoading && !_hasError && _page.lastPage > 1)
            AppPager(
              page: _page.currentPage,
              lastPage: _page.lastPage,
              onChanged: _load,
            ),
        ],
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({
    required this.session,
    required this.isRevoking,
    required this.onRevoke,
  });

  final ActiveSessionEntity session;
  final bool isRevoking;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final email = session.user?.email;
    final name = session.user?.name ?? email ?? '-';
    final note = TextStyle(color: p.inkSoft, fontSize: 13, height: 1.45);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: name,
                        style: TextStyle(
                          color: p.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (email != null && email != name)
                        TextSpan(text: '  $email', style: note),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    session.deviceLabel,
                    session.location ?? l10n.activityHistoryUnknownLocation,
                    ?session.ipAddress,
                  ].join(', '),
                  style: note,
                ),
                if (session.lastUsedAt != null)
                  Text(
                    l10n.securityAccessLastActive(
                      DateFormat(
                        'd MMM yyyy, HH:mm',
                      ).format(session.lastUsedAt!.toLocal()),
                    ),
                    style: note.copyWith(color: p.inkFaint),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (isRevoking)
            const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            TextButton(
              onPressed: onRevoke,
              style: TextButton.styleFrom(foregroundColor: p.danger),
              child: Text(l10n.securityAccessRevoke),
            ),
        ],
      ),
    );
  }
}
