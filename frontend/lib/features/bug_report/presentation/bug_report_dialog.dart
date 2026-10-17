import 'package:dotted_border/dotted_border.dart';

import '../../../imports.dart';
import '../../../core/utils/image_file_validator.dart';
import '../../add_vehicle/presentation/widgets/vehicle_form_field_widgets.dart';
import 'bug_report_cubit.dart';
import 'bug_report_tracking_panel.dart';

/// Popup "Lapor Bug & Saran Fitur" - dibuka dari Pengaturan > Bantuan &
/// Informasi. Satu form dipakai untuk dua jenis kiriman (bug/saran fitur,
/// dipilih lewat toggle di atas) karena strukturnya sama persis (kategori,
/// halaman terkait, judul, deskripsi, screenshot opsional) - cuma daftar
/// kategori dan teks bantuannya yang beda per jenis.
class BugReportDialog {
  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider<BugReportCubit>(
        create: (context) => sl(),
        child: const _BugReportDialogBody(),
      ),
    );
  }
}

class _BugReportDialogBody extends StatefulWidget {
  const _BugReportDialogBody();

  @override
  State<_BugReportDialogBody> createState() => _BugReportDialogBodyState();
}

class _BugReportDialogBodyState extends State<_BugReportDialogBody> {
  static const _maxDescriptionLength = 1000;

  final _titleCtr = TextEditingController();
  final _descCtr = TextEditingController();

  /// 0 = Lapor Bug, 1 = Saran Fitur, 2 = Tracking Laporan.
  int _tabIndex = 0;
  String get _type => _tabIndex == 1 ? 'feature' : 'bug';
  bool get _isTracking => _tabIndex == 2;
  String? _category;
  String? _page;
  XFile? _screenshot;
  bool _allowContact = true;

  @override
  void initState() {
    super.initState();
    // Dengarkan supaya penghitung "0/1000" di bawah deskripsi ikut update
    // tanpa perlu setState manual di setiap tempat teks berubah.
    _descCtr.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _titleCtr.dispose();
    _descCtr.dispose();
    super.dispose();
  }

  List<MapEntry<String, String>> _categoryOptions(AppLocalizations l10n) {
    if (_type == 'bug') {
      return [
        MapEntry('display', l10n.bugReportCategoryDisplay),
        MapEntry('performance', l10n.bugReportCategoryPerformance),
        MapEntry('data', l10n.bugReportCategoryData),
        MapEntry('auth', l10n.bugReportCategoryAuth),
        MapEntry('notification', l10n.bugReportCategoryNotification),
        MapEntry('other', l10n.bugReportCategoryOther),
      ];
    }
    return [
      MapEntry('new_feature', l10n.bugReportFeatureCategoryNew),
      MapEntry('improvement', l10n.bugReportFeatureCategoryImprovement),
      MapEntry('integration', l10n.bugReportFeatureCategoryIntegration),
      MapEntry('other', l10n.bugReportCategoryOther),
    ];
  }

  List<MapEntry<String, String>> _pageOptions(AppLocalizations l10n) => [
        MapEntry('home', l10n.navBeranda),
        MapEntry('emission_tracking', l10n.navPengukuranEmisi),
        MapEntry('trip_history', l10n.navRiwayatPerjalanan),
        MapEntry('statistics', l10n.navStatistik),
        MapEntry('my_vehicles', l10n.navKendaraanSaya),
        MapEntry('profile', l10n.navProfile),
        MapEntry('settings', l10n.navPengaturan),
        MapEntry('other', l10n.bugReportPageOther),
      ];

  void _switchTab(int index) {
    if (_tabIndex == index) return;
    setState(() {
      _tabIndex = index;
      // Daftar kategori berbeda per jenis - pilihan lama (mis. "Integrasi"
      // saat beralih ke Lapor Bug) tidak relevan lagi.
      _category = null;
    });
  }

  Future<void> _pickScreenshot() async {
    final image = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (image == null) return;

    final error = await ImageFileValidator.validate(
      image,
      maxSizeInBytes: 5 * 1024 * 1024,
      allowedExtensions: ImageFileValidator.allowedExtensionsWithWebp,
    );
    if (error != null) {
      if (mounted) {
        CommonUtils.showSnackbar(
            context: context, content: error, bgColor: colorDanger);
      }
      return;
    }
    setState(() => _screenshot = image);
  }

  void _submit(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = _titleCtr.text.trim();
    final description = _descCtr.text.trim();

    if (_category == null || _page == null || title.isEmpty || description.isEmpty) {
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.bugReportValidationError,
        bgColor: colorDanger,
      );
      return;
    }

    context.read<BugReportCubit>().submit(
          type: _type,
          category: _category!,
          page: _page!,
          title: title,
          description: description,
          allowContact: _allowContact,
          screenshot: _screenshot,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF102044);
    final mutedColor = isDark ? Colors.white60 : const Color(0xFF71809D);
    final isBug = _tabIndex == 0;

    return Dialog(
      backgroundColor: isDark ? const Color(0xFF14162A) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          // Tab Tracking Laporan butuh ruang lebih untuk tata letak
          // daftar+detail berdampingan di layar lebar.
          maxWidth: _isTracking ? 920 : 560,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: BlocConsumer<BugReportCubit, BugReportState>(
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
          builder: (context, state) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 12, 0),
                  child: Row(children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: kPrimaryColor.withAlpha(20),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.chat_bubble_outline_rounded,
                          color: kPrimaryColor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.bugReportDialogTitle,
                              style: TextStyle(
                                  color: textColor,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800)),
                          Text(l10n.bugReportDialogSubtitle,
                              style: TextStyle(color: mutedColor, fontSize: 13)),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close, color: textColor),
                    ),
                  ]),
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Expanded(
                            child: VehicleSegmentOption(
                              icon: Icons.bug_report_outlined,
                              label: l10n.bugReportTabBug,
                              selected: _tabIndex == 0,
                              onTap: () => _switchTab(0),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: VehicleSegmentOption(
                              icon: Icons.lightbulb_outline,
                              label: l10n.bugReportTabFeature,
                              selected: _tabIndex == 1,
                              onTap: () => _switchTab(1),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: VehicleSegmentOption(
                              icon: Icons.list_alt_outlined,
                              label: l10n.bugReportTabTracking,
                              selected: _tabIndex == 2,
                              onTap: () => _switchTab(2),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 18),
                        if (_isTracking)
                          const BugReportTrackingPanel()
                        else ...[
                        LayoutBuilder(builder: (context, constraints) {
                          final category = _LabeledField(
                            label: l10n.bugReportCategoryLabel,
                            child: _OptionDropdown(
                              value: _category,
                              hint: isBug
                                  ? l10n.bugReportCategoryHintBug
                                  : l10n.bugReportCategoryHintFeature,
                              options: _categoryOptions(l10n),
                              onChanged: (v) => setState(() => _category = v),
                            ),
                          );
                          final page = _LabeledField(
                            label: l10n.bugReportPageLabel,
                            child: _OptionDropdown(
                              value: _page,
                              hint: l10n.bugReportPageHint,
                              options: _pageOptions(l10n),
                              onChanged: (v) => setState(() => _page = v),
                            ),
                          );

                          if (constraints.maxWidth < 440) {
                            return Column(children: [
                              category,
                              const SizedBox(height: 14),
                              page,
                            ]);
                          }
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: category),
                              const SizedBox(width: 14),
                              Expanded(child: page),
                            ],
                          );
                        }),
                        const SizedBox(height: 14),
                        _LabeledField(
                          label: l10n.bugReportTitleLabel,
                          child: TextField(
                            controller: _titleCtr,
                            style: TextStyle(color: textColor),
                            decoration: _inputDecoration(isBug
                                ? l10n.bugReportTitleHintBug
                                : l10n.bugReportTitleHintFeature),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _LabeledField(
                          label: l10n.bugReportDescLabel,
                          child: Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              TextField(
                                controller: _descCtr,
                                maxLines: 4,
                                maxLength: _maxDescriptionLength,
                                style: TextStyle(color: textColor),
                                decoration: _inputDecoration(isBug
                                        ? l10n.bugReportDescHintBug
                                        : l10n.bugReportDescHintFeature)
                                    .copyWith(
                                  counterText: '',
                                  contentPadding: const EdgeInsets.fromLTRB(
                                      14, 14, 14, 26),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(0, 0, 10, 8),
                                child: Text(
                                  '${_descCtr.text.length}/$_maxDescriptionLength',
                                  style:
                                      TextStyle(color: mutedColor, fontSize: 11.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        _LabeledField(
                          label: l10n.bugReportAttachmentLabel,
                          child: _ScreenshotPicker(
                            selectedImage: _screenshot,
                            onPick: _pickScreenshot,
                            onClear: () => setState(() => _screenshot = null),
                          ),
                        ),
                        const SizedBox(height: 14),
                        InkWell(
                          onTap: () =>
                              setState(() => _allowContact = !_allowContact),
                          borderRadius: BorderRadius.circular(10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Checkbox(
                                value: _allowContact,
                                activeColor: kPrimaryColor,
                                onChanged: (v) =>
                                    setState(() => _allowContact = v ?? true),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(l10n.bugReportAllowContactLabel,
                                          style: TextStyle(
                                              color: textColor,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700)),
                                      Text(l10n.bugReportAllowContactDesc,
                                          style: TextStyle(
                                              color: mutedColor,
                                              fontSize: 12.5)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colorInfo.withAlpha(isDark ? 30 : 18),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: colorInfo.withAlpha(60)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.info_outline,
                                  color: colorInfo, size: 18),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l10n.bugReportInfoBanner,
                                  style: TextStyle(
                                      color: textColor, fontSize: 12.5, height: 1.4),
                                ),
                              ),
                            ],
                          ),
                        ),
                        ],
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: _isTracking
                      ? SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(l10n.bugReportTrackingCloseButton),
                          ),
                        )
                      : Row(children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: state.isSubmitting
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              child: Text(l10n.bugReportCancelButton),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: FilledButton.icon(
                              onPressed: state.isSubmitting
                                  ? null
                                  : () => _submit(context),
                              style: FilledButton.styleFrom(
                                  backgroundColor: kPrimaryColor,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14)),
                              icon: state.isSubmitting
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Icon(Icons.send_rounded, size: 18),
                              label: Text(l10n.bugReportSubmitButton),
                            ),
                          ),
                        ]),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        hintText: hint,
        hintStyle: TextStyle(
            color: (ThemeCubit.isDarkActive ? Colors.white : Colors.black)
                .withAlpha(100),
            fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _borderColor()),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _borderColor()),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kPrimaryColor),
        ),
      );

  Color _borderColor() =>
      ThemeCubit.isDarkActive ? Colors.white24 : const Color(0xFFE4EAF3);
}

class _LabeledField extends StatelessWidget {
  final String label;
  final Widget child;

  const _LabeledField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF102044);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text.rich (bukan Row berisi dua Text) supaya label panjang (mis.
        // "Halaman / Fitur Terkait") bisa membungkus ke baris berikutnya di
        // kolom sempit (dua field berdampingan di layar HP) alih-alih
        // overflow - Row tidak membungkus anak-anaknya sendiri.
        Text.rich(
          TextSpan(
            style: TextStyle(
                color: textColor, fontSize: 13.5, fontWeight: FontWeight.w700),
            children: [
              TextSpan(text: label),
              const TextSpan(text: ' *', style: TextStyle(color: colorDanger)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _OptionDropdown extends StatelessWidget {
  final String? value;
  final String hint;
  final List<MapEntry<String, String>> options;
  final ValueChanged<String?> onChanged;

  const _OptionDropdown({
    required this.value,
    required this.hint,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF102044);
    final borderColor = isDark ? Colors.white24 : const Color(0xFFE4EAF3);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: value,
          hint: Text(hint,
              style: TextStyle(color: textColor.withAlpha(140), fontSize: 14),
              overflow: TextOverflow.ellipsis),
          style: TextStyle(color: textColor, fontSize: 14),
          items: options
              .map((e) => DropdownMenuItem(
                    value: e.key,
                    child: Text(e.value, overflow: TextOverflow.ellipsis),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

/// Dropzone screenshot - gaya sama persis dengan VehiclePhotoPicker (dashed
/// border saat kosong, kartu ringkas + tombol hapus saat sudah ada file)
/// supaya unggahan gambar terasa satu bahasa visual di seluruh app.
class _ScreenshotPicker extends StatelessWidget {
  final XFile? selectedImage;
  final VoidCallback onPick;
  final VoidCallback onClear;

  const _ScreenshotPicker({
    required this.selectedImage,
    required this.onPick,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF102044);
    final mutedColor = isDark ? Colors.white60 : const Color(0xFF71809D);

    if (selectedImage != null) {
      return InkWell(
        onTap: onPick,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isDark ? Colors.white12 : Colors.grey.shade300),
          ),
          child: Row(children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: kIsWeb
                        ? Image.network(selectedImage!.path, fit: BoxFit.cover)
                        : Image.file(File(selectedImage!.path), fit: BoxFit.cover),
                  ),
                ),
                Positioned(
                  top: -6,
                  right: -6,
                  child: InkWell(
                    onTap: onClear,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                          color: Colors.black54, shape: BoxShape.circle),
                      child: const Icon(Icons.close, size: 14, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.bugReportAttachmentSelected,
                      style: TextStyle(
                          color: textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(l10n.bugReportAttachmentTapToChange,
                      style: TextStyle(color: mutedColor, fontSize: 12.5)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: mutedColor),
          ]),
        ),
      );
    }

    return DottedBorder(
      options: RoundedRectDottedBorderOptions(
        radius: const Radius.circular(12),
        color: kPrimaryColor.withAlpha(90),
        dashPattern: const [8, 4],
      ),
      child: InkWell(
        onTap: onPick,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  shape: BoxShape.circle, color: kPrimaryColor.withAlpha(20)),
              child: const Icon(Icons.image_outlined, color: kPrimaryColor),
            ),
            const SizedBox(height: 8),
            Text(l10n.bugReportAttachmentCta,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: textColor, fontSize: 13.5, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(l10n.bugReportAttachmentHint,
                textAlign: TextAlign.center,
                style: TextStyle(color: mutedColor, fontSize: 12)),
          ]),
        ),
      ),
    );
  }
}
