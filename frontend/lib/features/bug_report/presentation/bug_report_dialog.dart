import '../../../core/utils/image_file_validator.dart';
import '../../../imports.dart';
import 'bug_report_cubit.dart';
import 'bug_report_labels.dart';
import 'bug_report_tracking_panel.dart';

/// Popup "Lapor Bug & Saran Fitur", dibuka dari Pengaturan. Satu formulir
/// untuk kedua jenis kiriman: isinya sama, hanya daftar kategori dan teks
/// bantuannya yang berbeda.
class BugReportDialog {
  static void show(BuildContext context) => showDialog<void>(
    context: context,
    builder: (_) => BlocProvider<BugReportCubit>(
      create: (_) => sl(),
      child: const _BugReportDialogBody(),
    ),
  );
}

class _BugReportDialogBody extends StatefulWidget {
  const _BugReportDialogBody();

  @override
  State<_BugReportDialogBody> createState() => _BugReportDialogBodyState();
}

class _BugReportDialogBodyState extends State<_BugReportDialogBody> {
  static const _maxDescriptionLength = 1000;

  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();

  /// 0 = Lapor Bug, 1 = Saran Fitur, 2 = Tracking Laporan.
  int _tab = 0;
  String? _category;
  String? _page;
  XFile? _screenshot;
  bool _allowContact = true;

  String get _type => _tab == 1 ? 'feature' : 'bug';

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _switchTab(int index) {
    if (_tab == index) return;
    setState(() {
      _tab = index;
      // Daftar kategorinya berbeda per jenis.
      _category = null;
    });
  }

  Future<void> _pickScreenshot() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (image == null) return;
    final error = await ImageFileValidator.validate(
      image,
      maxSizeInBytes: 5 * 1024 * 1024,
      allowedExtensions: ImageFileValidator.allowedExtensionsWithWebp,
    );
    if (!mounted) return;
    if (error != null) {
      CommonUtils.showSnackbar(
        context: context,
        content: error,
        bgColor: colorDanger,
      );
      return;
    }
    setState(() => _screenshot = image);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      CommonUtils.showSnackbar(
        context: context,
        content: AppLocalizations.of(context)!.bugReportValidationError,
        bgColor: colorDanger,
      );
      return;
    }
    context.read<BugReportCubit>().submit(
      type: _type,
      category: _category!,
      page: _page!,
      title: _title.text.trim(),
      description: _description.text.trim(),
      allowContact: _allowContact,
      screenshot: _screenshot,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isTracking = _tab == 2;
    return BlocConsumer<BugReportCubit, BugReportState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          CommonUtils.showSnackbar(
            context: context,
            content: l10n.bugReportErrorGeneric,
            bgColor: colorDanger,
          );
        }
        if (state.isSuccess) {
          CommonUtils.showSnackbar(
            context: context,
            content: l10n.bugReportSuccessMessage,
          );
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) => AppDialog(
        title: l10n.bugReportDialogTitle,
        subtitle: l10n.bugReportDialogSubtitle,
        // Daftar dan detail laporan berdampingan di layar lebar.
        maxWidth: isTracking ? 920 : 560,
        actions: [
          OutlinedButton(
            onPressed: state.isSubmitting
                ? null
                : () => Navigator.of(context).pop(),
            child: Text(
              isTracking
                  ? l10n.bugReportTrackingCloseButton
                  : l10n.bugReportCancelButton,
            ),
          ),
          if (!isTracking)
            AppSubmitButton(
              label: l10n.bugReportSubmitButton,
              isLoading: state.isSubmitting,
              onPressed: _submit,
            ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTabs(
              keyPrefix: 'bug-report-tab',
              index: _tab,
              onChanged: _switchTab,
              labels: [
                l10n.bugReportTabBug,
                l10n.bugReportTabFeature,
                l10n.bugReportTabTracking,
              ],
            ),
            const SizedBox(height: 20),
            if (isTracking) const BugReportTrackingPanel() else _form(l10n),
          ],
        ),
      ),
    );
  }

  Widget _form(AppLocalizations l10n) {
    final p = AppPalette.of(context);
    final isBug = _type == 'bug';
    final input = TextStyle(color: p.ink, fontSize: 14);

    String? Function(String?) required(String label) =>
        (value) => value == null || value.trim().isEmpty
        ? l10n.validatorRequiredField(label)
        : null;

    final category = AppField(
      label: l10n.bugReportCategoryLabel,
      child: AppSelectField<String>(
        options: bugReportCategories(l10n, _type),
        selected: _category,
        hint: isBug
            ? l10n.bugReportCategoryHintBug
            : l10n.bugReportCategoryHintFeature,
        validator: required(l10n.bugReportCategoryLabel),
        onChanged: (value) => setState(() => _category = value),
      ),
    );
    final page = AppField(
      label: l10n.bugReportPageLabel,
      child: AppSelectField<String>(
        options: bugReportPages(l10n),
        selected: _page,
        hint: l10n.bugReportPageHint,
        validator: required(l10n.bugReportPageLabel),
        onChanged: (value) => setState(() => _page = value),
      ),
    );

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) => constraints.maxWidth < 440
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [category, const SizedBox(height: 18), page],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: category),
                      const SizedBox(width: 14),
                      Expanded(child: page),
                    ],
                  ),
          ),
          const SizedBox(height: 18),
          AppField(
            label: l10n.bugReportTitleLabel,
            child: TextFormField(
              controller: _title,
              style: input,
              decoration: appInputDecoration(
                context,
                hint: isBug
                    ? l10n.bugReportTitleHintBug
                    : l10n.bugReportTitleHintFeature,
              ),
              validator: required(l10n.bugReportTitleLabel),
            ),
          ),
          const SizedBox(height: 18),
          AppField(
            label: l10n.bugReportDescLabel,
            child: TextFormField(
              controller: _description,
              style: input,
              minLines: 4,
              maxLines: 8,
              maxLength: _maxDescriptionLength,
              decoration: appInputDecoration(
                context,
                hint: isBug
                    ? l10n.bugReportDescHintBug
                    : l10n.bugReportDescHintFeature,
              ).copyWith(hintMaxLines: 4),
              validator: required(l10n.bugReportDescLabel),
            ),
          ),
          const SizedBox(height: 10),
          AppField(
            label: l10n.bugReportAttachmentLabel,
            child: AppPhotoPicker(
              selectedImage: _screenshot,
              emptyTitle: l10n.bugReportAttachmentCta,
              emptyHint: l10n.bugReportAttachmentHint,
              selectedTitle: l10n.bugReportAttachmentSelected,
              selectedHint: l10n.bugReportAttachmentTapToChange,
              onPick: _pickScreenshot,
              onClear: () => setState(() => _screenshot = null),
            ),
          ),
          const SizedBox(height: 10),
          CheckboxListTile(
            value: _allowContact,
            onChanged: (value) =>
                setState(() => _allowContact = value ?? _allowContact),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            horizontalTitleGap: 6,
            title: Text(
              l10n.bugReportAllowContactLabel,
              style: TextStyle(
                color: p.ink,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              l10n.bugReportAllowContactDesc,
              style: TextStyle(color: p.inkSoft, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
