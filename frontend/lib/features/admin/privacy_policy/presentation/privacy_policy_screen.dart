import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/core/utils/form_validators.dart';
import 'package:smart_emission_tracker/features/admin/content/admin_content_page.dart';
import 'package:smart_emission_tracker/features/privacy_policy/domain/usecases/get_privacy_policy_usecase.dart';
import 'package:smart_emission_tracker/features/privacy_policy/domain/usecases/update_privacy_policy_usecase.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Halaman admin untuk teks Kebijakan Privasi yang dibaca pengguna lewat
/// PrivacyPolicyDialog.
class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key, this.embedded = false});

  /// Dibuka sebagai popup dari "Kelola Konten Aplikasi".
  final bool embedded;

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _content = TextEditingController();
  bool _isLoading = true;
  bool _hasError = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final result = await sl<GetPrivacyPolicyUseCase>().call(NoParams());
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _hasError = result.isLeft();
    });
    result.fold((_) {}, (policy) => _content.text = policy.content);
  }

  void _retry() {
    setState(() => _isLoading = true);
    _load();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final result = await sl<UpdatePrivacyPolicyUseCase>().call(
      UpdatePrivacyPolicyParams(content: _content.text.trim()),
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    result.fold(
      (failure) => CommonUtils.showSnackbar(
        context: context,
        content: failure.message,
        bgColor: colorDanger,
      ),
      (_) => CommonUtils.showSnackbar(
        context: context,
        content: AppLocalizations.of(context)!.adminDataUpdateSuccess,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdminContentPage(
      title: l10n.adminManagePrivacyTitle,
      embedded: widget.embedded,
      footer: [
        // Tanpa isi dari server, menyimpan akan menimpanya.
        if (!_isLoading && !_hasError)
          AppSubmitButton(
            label: l10n.adminSaveChanges,
            isLoading: _isSaving,
            onPressed: _save,
          ),
      ],
      child: AppListBody(
        isLoading: _isLoading,
        hasError: _hasError,
        isEmpty: false,
        onRetry: _retry,
        child: AdminContentForm(
          formKey: _formKey,
          intro: l10n.adminPrivacyBannerDesc,
          children: [
            AppTextField(
              label: l10n.adminPrivacyContentLabel,
              controller: _content,
              hint: l10n.adminPrivacyContentHint,
              maxLength: 20000,
              lines: 16,
              validator: FormValidators.requiredMinLength(
                l10n,
                50,
                label: l10n.adminValidatorPrivacyContent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
