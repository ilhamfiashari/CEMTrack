import 'package:flutter/services.dart';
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

    if (minPasswordLength == null ||
        maxLoginAttempts == null ||
        lockoutMinutes == null) {
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.securityAccessPolicySaveFailed,
        bgColor: colorDanger,
      );
      return;
    }
    if (minPasswordLength < 8) {
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.authPasswordMinLength,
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
    final p = AppPalette.of(context);
    final locked = widget.readOnly;

    return AppPanel(
      icon: AppDuotone.shieldCheck,
      title: l10n.securityAccessPolicyTitle,
      subtitle: l10n.securityAccessPolicySubtitle,
      child: AppListBody(
        isLoading: _isLoading,
        hasError: _hasError,
        isEmpty: false,
        onRetry: _load,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (locked) ...[
              Text(
                l10n.securityAccessPolicyReadOnlyNotice,
                style: TextStyle(
                  color: p.warning,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
            ],
            const Divider(),
            _PolicyRow(
              label: l10n.securityAccessPolicyMinPasswordLength,
              control: _NumberField(
                controller: _minPasswordLengthController,
                enabled: !locked,
              ),
            ),
            const Divider(),
            _PolicyRow(
              label: l10n.securityAccessPolicyMaxLoginAttempts,
              control: _NumberField(
                controller: _maxLoginAttemptsController,
                enabled: !locked,
              ),
            ),
            const Divider(),
            _PolicyRow(
              label: l10n.securityAccessPolicyLockoutMinutes,
              control: _NumberField(
                controller: _lockoutMinutesController,
                enabled: !locked,
              ),
            ),
            const Divider(),
            _PolicyRow(
              label: l10n.securityAccessPolicyIdleTimeout,
              note: l10n.securityAccessPolicyIdleTimeoutDesc,
              control: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (!_useDefaultIdleTimeout)
                    _NumberField(
                      controller: _idleTimeoutController,
                      enabled: !locked,
                    ),
                  Text(
                    l10n.securityAccessPolicyUseDefault,
                    style: TextStyle(color: p.inkSoft, fontSize: 13),
                  ),
                  Switch(
                    value: _useDefaultIdleTimeout,
                    onChanged: locked
                        ? null
                        : (value) =>
                              setState(() => _useDefaultIdleTimeout = value),
                  ),
                ],
              ),
            ),
            const Divider(),
            _PolicyRow(
              label: l10n.securityAccessPolicyRequire2fa,
              note: l10n.securityAccessPolicyRequire2faDesc,
              control: Switch(
                value: _require2fa,
                onChanged: locked
                    ? null
                    : (value) => setState(() => _require2fa = value),
              ),
            ),
            if (!locked) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.securityAccessPolicySave),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Satu aturan: nama dan keterangan di kiri, kendali di kanan; bertumpuk
/// bila tidak muat.
class _PolicyRow extends StatelessWidget {
  const _PolicyRow({required this.label, this.note, required this.control});

  final String label;
  final String? note;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: p.ink,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              note!,
              style: TextStyle(color: p.inkSoft, fontSize: 13, height: 1.45),
            ),
          ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth >= 480
            ? Row(
                children: [
                  Expanded(child: text),
                  const SizedBox(width: 24),
                  control,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [text, const SizedBox(height: 10), control],
              ),
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({required this.controller, required this.enabled});

  final TextEditingController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return SizedBox(
      width: 88,
      child: TextField(
        controller: controller,
        enabled: enabled,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        textAlign: TextAlign.right,
        style: TextStyle(
          color: p.ink,
          fontSize: 14,
          fontFeatures: AppPalette.figures,
        ),
        decoration: const InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        ),
      ),
    );
  }
}
