import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../domain/entities/security_policy_entity.dart';
import '../../domain/usecases/get_security_policy_usecase.dart';
import '../../domain/usecases/update_security_policy_usecase.dart';

/// Tab "Kebijakan Keamanan" - [readOnly] saat pemanggil bukan superadmin
/// (sama seperti backend: POST /admin/security/policy dibatasi middleware
/// 'superadmin'). Field "Wajib 2FA untuk admin" sengaja diberi keterangan
/// bahwa ini CUMA penanda (mfa_setup_required di respons login), BUKAN
/// pemblokir login - lihat catatan di AuthController::completeLogin()
/// backend soal kenapa diblokir keras berisiko mengunci admin yang belum
/// sempat menyiapkan 2FA.
class SecurityPolicyTab extends StatefulWidget {
  final bool readOnly;

  const SecurityPolicyTab({super.key, required this.readOnly});

  @override
  State<SecurityPolicyTab> createState() => _SecurityPolicyTabState();
}

class _SecurityPolicyTabState extends State<SecurityPolicyTab> {
  bool _isLoading = true;
  bool _isSaving = false;
  bool _hasError = false;
  SecurityPolicyEntity _policy = SecurityPolicyEntity.defaults();

  late final _minPasswordLengthController = TextEditingController();
  late final _maxLoginAttemptsController = TextEditingController();
  late final _lockoutMinutesController = TextEditingController();
  late final _idleTimeoutController = TextEditingController();
  bool _require2fa = false;
  bool _useDefaultIdleTimeout = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _minPasswordLengthController.dispose();
    _maxLoginAttemptsController.dispose();
    _lockoutMinutesController.dispose();
    _idleTimeoutController.dispose();
    super.dispose();
  }

  void _applyPolicyToFields(SecurityPolicyEntity policy) {
    _policy = policy;
    _minPasswordLengthController.text = policy.minPasswordLength.toString();
    _maxLoginAttemptsController.text = policy.maxLoginAttempts.toString();
    _lockoutMinutesController.text = policy.loginLockoutMinutes.toString();
    _useDefaultIdleTimeout = policy.sessionIdleTimeoutMinutes == null;
    _idleTimeoutController.text =
        policy.sessionIdleTimeoutMinutes?.toString() ?? '';
    _require2fa = policy.require2faForAdmin;
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    final result = await sl<GetSecurityPolicyUseCase>().call();
    if (!mounted) return;
    result.fold(
      (_) => setState(() {
        _isLoading = false;
        _hasError = true;
      }),
      (policy) => setState(() {
        _isLoading = false;
        _applyPolicyToFields(policy);
      }),
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final minPasswordLength = int.tryParse(_minPasswordLengthController.text);
    final maxLoginAttempts = int.tryParse(_maxLoginAttemptsController.text);
    final lockoutMinutes = int.tryParse(_lockoutMinutesController.text);
    final idleTimeout = _useDefaultIdleTimeout
        ? null
        : int.tryParse(_idleTimeoutController.text);

    if (minPasswordLength == null || maxLoginAttempts == null || lockoutMinutes == null) {
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.securityAccessPolicySaveFailed,
        bgColor: colorDanger,
      );
      return;
    }

    setState(() => _isSaving = true);
    final result = await sl<UpdateSecurityPolicyUseCase>().call(
      _policy.copyWith(
        minPasswordLength: minPasswordLength,
        maxLoginAttempts: maxLoginAttempts,
        loginLockoutMinutes: lockoutMinutes,
        sessionIdleTimeoutMinutes: idleTimeout,
        clearSessionIdleTimeoutMinutes: idleTimeout == null,
        require2faForAdmin: _require2fa,
      ),
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    result.fold(
      (_) => CommonUtils.showSnackbar(
        context: context,
        content: l10n.securityAccessPolicySaveFailed,
        bgColor: colorDanger,
      ),
      (policy) {
        setState(() => _applyPolicyToFields(policy));
        CommonUtils.showSnackbar(
          context: context,
          content: l10n.securityAccessPolicySaved,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor = DashboardColors.textPrimary;
    final mutedColor = DashboardColors.textSecondary;

    return Container(
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashboardColors.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.securityAccessPolicyTitle,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textColor)),
          const SizedBox(height: 4),
          Text(l10n.securityAccessPolicySubtitle,
              style: TextStyle(fontSize: 12.5, color: mutedColor)),
          if (widget.readOnly) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colorWarning.withAlpha(25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(l10n.securityAccessPolicyReadOnlyNotice,
                  style: const TextStyle(fontSize: 12.5, color: colorWarning)),
            ),
          ],
          const SizedBox(height: 18),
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
                TextButton(onPressed: _load, child: Text(l10n.activityHistoryRetry)),
              ]),
            )
          else ...[
            _NumberField(
              label: l10n.securityAccessPolicyMinPasswordLength,
              controller: _minPasswordLengthController,
              enabled: !widget.readOnly,
            ),
            const SizedBox(height: 14),
            _NumberField(
              label: l10n.securityAccessPolicyMaxLoginAttempts,
              controller: _maxLoginAttemptsController,
              enabled: !widget.readOnly,
            ),
            const SizedBox(height: 14),
            _NumberField(
              label: l10n.securityAccessPolicyLockoutMinutes,
              controller: _lockoutMinutesController,
              enabled: !widget.readOnly,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(l10n.securityAccessPolicyIdleTimeout,
                      style: TextStyle(fontWeight: FontWeight.w600, color: textColor)),
                ),
                Text(l10n.securityAccessPolicyUseDefault,
                    style: TextStyle(fontSize: 12.5, color: mutedColor)),
                Switch(
                  value: _useDefaultIdleTimeout,
                  activeThumbColor: kPrimaryColor,
                  onChanged: widget.readOnly
                      ? null
                      : (value) => setState(() => _useDefaultIdleTimeout = value),
                ),
              ],
            ),
            Text(l10n.securityAccessPolicyIdleTimeoutDesc,
                style: TextStyle(fontSize: 11.5, color: mutedColor)),
            if (!_useDefaultIdleTimeout) ...[
              const SizedBox(height: 8),
              _NumberField(
                label: l10n.securityAccessPolicyIdleTimeout,
                controller: _idleTimeoutController,
                enabled: !widget.readOnly,
                hideLabel: true,
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.securityAccessPolicyRequire2fa,
                          style: TextStyle(fontWeight: FontWeight.w600, color: textColor)),
                      Text(l10n.securityAccessPolicyRequire2faDesc,
                          style: TextStyle(fontSize: 11.5, color: mutedColor)),
                    ],
                  ),
                ),
                Switch(
                  value: _require2fa,
                  activeThumbColor: kPrimaryColor,
                  onChanged: widget.readOnly
                      ? null
                      : (value) => setState(() => _require2fa = value),
                ),
              ],
            ),
            if (!widget.readOnly) ...[
              const SizedBox(height: 18),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: _isSaving ? null : _save,
                  style: FilledButton.styleFrom(backgroundColor: kPrimaryColor),
                  child: _isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : Text(l10n.securityAccessPolicySave),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool enabled;
  final bool hideLabel;

  const _NumberField({
    required this.label,
    required this.controller,
    required this.enabled,
    this.hideLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = DashboardColors.textPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!hideLabel)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(label,
                style: TextStyle(fontWeight: FontWeight.w600, color: textColor)),
          ),
        TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: TextInputType.number,
          style: TextStyle(color: textColor),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: DashboardColors.border),
            ),
          ),
        ),
      ],
    );
  }
}
