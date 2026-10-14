import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../domain/entities/login_attempt_entity.dart';
import '../../domain/usecases/get_login_attempts_usecase.dart';

/// Tab "Login Attempt" - SEMUA percobaan login (berhasil & gagal, termasuk
/// ke email yang tidak terdaftar), dipakai memantau pola brute force. Lihat
/// AdminSecurityController::loginAttempts() - gagal berisi 'reason'
/// (wrong_password/account_locked) dari hook di AuthController::login().
class LoginAttemptsTab extends StatefulWidget {
  const LoginAttemptsTab({super.key});

  @override
  State<LoginAttemptsTab> createState() => _LoginAttemptsTabState();
}

class _LoginAttemptsTabState extends State<LoginAttemptsTab> {
  bool _isLoading = true;
  bool _hasError = false;
  LoginAttemptPageEntity _page = LoginAttemptPageEntity.empty();
  bool? _successfulFilter;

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
    final result = await sl<GetLoginAttemptsUseCase>().call(
      page: page,
      successful: _successfulFilter,
    );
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

  String _reasonLabel(AppLocalizations l10n, String? reason) => switch (reason) {
        'wrong_password' => l10n.securityAccessReasonWrongPassword,
        'account_locked' => l10n.securityAccessReasonAccountLocked,
        _ => '-',
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor = DashboardColors.textPrimary;
    final mutedColor = DashboardColors.textSecondary;
    final border = DashboardColors.border;
    final cardBg = DashboardColors.cardBackground;

    Widget filterChip(String label, bool? value) {
      final selected = _successfulFilter == value;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) {
            setState(() => _successfulFilter = value);
            _load(1);
          },
          selectedColor: kPrimaryColor.withAlpha(40),
          labelStyle: TextStyle(
            color: selected ? kPrimaryColor : textColor,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.securityAccessLoginAttemptsTitle,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textColor)),
          const SizedBox(height: 4),
          Text(l10n.securityAccessLoginAttemptsSubtitle,
              style: TextStyle(fontSize: 12.5, color: mutedColor)),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              filterChip(l10n.securityAccessFilterAll, null),
              filterChip(l10n.securityAccessFilterSuccessful, true),
              filterChip(l10n.securityAccessFilterFailed, false),
            ]),
          ),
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
            LayoutBuilder(builder: (context, constraints) {
              final table = _buildTable(context, l10n);
              if (constraints.maxWidth >= 620) return table;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: 620, child: table),
              );
            }),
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

  Widget _buildTable(BuildContext context, AppLocalizations l10n) {
    final border = DashboardColors.border;
    final textColor = DashboardColors.textPrimary;
    final mutedColor = DashboardColors.textSecondary;

    Widget headerCell(String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Text(text,
              style: TextStyle(
                  fontSize: 12.5, fontWeight: FontWeight.w700, color: mutedColor)),
        );
    Widget cell(Widget child) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: child,
        );

    return Table(
      columnWidths: const {
        0: FlexColumnWidth(1.5),
        1: FlexColumnWidth(2),
        2: FlexColumnWidth(1.5),
        3: FlexColumnWidth(1.6),
        4: FlexColumnWidth(1.6),
      },
      children: [
        TableRow(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: border))),
          children: [
            headerCell(l10n.activityHistoryColumnTime),
            headerCell(l10n.securityAccessColumnEmail),
            headerCell(l10n.activityHistoryColumnDevice),
            headerCell(l10n.activityHistoryColumnLocation),
            headerCell(l10n.activityHistoryDetailStatus),
          ],
        ),
        for (final attempt in _page.items)
          TableRow(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: border))),
            children: [
              cell(Text(
                attempt.createdAt != null
                    ? DateFormat('d MMM yyyy\nHH:mm').format(attempt.createdAt!.toLocal())
                    : '-',
                style: TextStyle(fontSize: 12.5, color: mutedColor),
              )),
              cell(Text(attempt.email,
                  style: TextStyle(fontSize: 13, color: textColor))),
              cell(Text(attempt.deviceLabel,
                  style: TextStyle(fontSize: 13, color: textColor))),
              cell(Text(attempt.ipAddress ?? '-',
                  style: TextStyle(fontSize: 12.5, color: mutedColor))),
              cell(attempt.successful
                  ? _StatusBadge(
                      label: l10n.activityHistoryStatusSuccess, color: colorSuccess)
                  : _StatusBadge(
                      label: _reasonLabel(l10n, attempt.reason), color: colorDanger)),
            ],
          ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
    );
  }
}
