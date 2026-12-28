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

  String _reasonLabel(AppLocalizations l10n, String? reason) =>
      switch (reason) {
        'wrong_password' => l10n.securityAccessReasonWrongPassword,
        'account_locked' => l10n.securityAccessReasonAccountLocked,
        'wrong_mfa_code' => l10n.securityAccessReasonWrongMfaCode,
        'mfa_locked' => l10n.securityAccessReasonMfaLocked,
        _ => l10n.securityAccessFilterFailed,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);

    return AppPanel(
      icon: AppDuotone.warning,
      title: l10n.securityAccessLoginAttemptsTitle,
      subtitle: l10n.securityAccessLoginAttemptsSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: AppSegmented<bool?>(
              options: {
                null: l10n.securityAccessFilterAll,
                true: l10n.securityAccessFilterSuccessful,
                false: l10n.securityAccessFilterFailed,
              },
              selected: _successfulFilter,
              onChanged: (value) {
                setState(() => _successfulFilter = value);
                _load(1);
              },
            ),
          ),
          const SizedBox(height: 18),
          AppListBody(
            isLoading: _isLoading,
            hasError: _hasError,
            isEmpty: _page.items.isEmpty,
            onRetry: () => _load(_page.currentPage),
            child: AppTable(
              columns: [
                AppColumn(l10n.activityHistoryColumnTime, flex: 8),
                AppColumn(l10n.securityAccessColumnEmail, flex: 11),
                AppColumn(l10n.activityHistoryColumnDevice, flex: 8),
                AppColumn(l10n.activityHistoryDetailIp, flex: 7),
                AppColumn(l10n.activityHistoryDetailStatus, width: 150),
              ],
              rows: [
                for (final attempt in _page.items)
                  AppTableRow([
                    attempt.createdAt != null
                        ? DateFormat(
                            'd MMM yyyy, HH:mm',
                          ).format(attempt.createdAt!.toLocal())
                        : '-',
                    attempt.email,
                    attempt.deviceLabel,
                    attempt.ipAddress ?? '-',
                    AppStatus(
                      label: attempt.successful
                          ? l10n.activityHistoryStatusSuccess
                          : _reasonLabel(l10n, attempt.reason),
                      color: attempt.successful ? p.accent : p.danger,
                    ),
                  ]),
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
