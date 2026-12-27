import 'package:smart_emission_tracker/core/utils/form_validators.dart';
import 'package:smart_emission_tracker/features/admin/content/admin_content_page.dart';

import '../../../../imports.dart';
import 'bloc/about_bloc.dart';
import 'bloc/about_event.dart';
import 'bloc/about_state.dart';

/// Halaman admin untuk isi popup "Tentang Aplikasi".
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key, this.embedded = false});

  /// Dibuka sebagai popup dari "Kelola Konten Aplikasi".
  final bool embedded;

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _version = TextEditingController();
  final _description = TextEditingController();

  /// Isi dari server sudah masuk ke formulir. Hanya sekali, supaya ketikan
  /// admin tidak tertimpa saat menyimpan.
  bool _filled = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _version.dispose();
    _description.dispose();
    super.dispose();
  }

  void _load() => context.read<AboutBloc>().add(const AboutEvent.initial());

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AboutBloc>().add(
      AboutEvent.updateData(
        appName: _name.text,
        version: _version.text,
        description: _description.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<AboutBloc, AboutState>(
      listener: (context, state) {
        final data = state.data;
        if (data != null && !_filled) {
          _name.text = data.appName;
          _version.text = data.version;
          _description.text = data.description;
          _filled = true;
        }
        if (state.isLoading) return;
        if (state.errorMessage != null) {
          CommonUtils.showSnackbar(
            context: context,
            content: state.errorMessage!,
            bgColor: colorDanger,
          );
        } else if (state.isUpdateSuccess) {
          CommonUtils.showSnackbar(
            context: context,
            content: l10n.adminDataUpdateSuccess,
          );
        }
      },
      builder: (context, state) {
        final loaded = state.data != null;
        return AdminContentPage(
          title: l10n.adminEditAboutTitle,
          embedded: widget.embedded,
          footer: [
            if (loaded)
              AppSubmitButton(
                label: l10n.adminSaveChanges,
                isLoading: state.isLoading,
                onPressed: _save,
              ),
          ],
          child: AppListBody(
            isLoading: !loaded && state.isLoading,
            hasError: !loaded,
            isEmpty: false,
            onRetry: _load,
            child: AdminContentForm(
              formKey: _formKey,
              intro: l10n.adminAboutBannerDesc,
              children: [
                AppTextField(
                  label: l10n.adminAppNameLabel,
                  controller: _name,
                  maxLength: 30,
                  validator: FormValidators.requiredMinLength(
                    l10n,
                    2,
                    label: l10n.adminValidatorAppName,
                  ),
                ),
                AppTextField(
                  label: l10n.adminAppVersionLabel,
                  controller: _version,
                  maxLength: 20,
                  validator: (value) => FormValidators.version(
                    l10n,
                    value,
                    label: l10n.adminValidatorAppVersion,
                  ),
                ),
                AppTextField(
                  label: l10n.adminAppDescLabel,
                  controller: _description,
                  maxLength: 500,
                  lines: 4,
                  validator: FormValidators.requiredMinLength(
                    l10n,
                    10,
                    label: l10n.adminValidatorAppDesc,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
