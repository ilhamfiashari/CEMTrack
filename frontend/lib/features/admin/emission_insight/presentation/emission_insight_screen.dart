import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/core/utils/form_validators.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/entities/emission_insight_entity.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/create_emission_insight_usecase.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/delete_emission_insight_usecase.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/get_admin_emission_insights_usecase.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/update_emission_insight_usecase.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Halaman admin untuk mengelola daftar insight yang tampil bergantian di
/// kartu "Tahukah Anda?" pada halaman Pengukuran Emisi sisi pengguna.
///
/// Sebelumnya cuma form SATU insight tetap (title+description, selalu
/// overwrite baris "terbaru" di server) - diubah jadi daftar multi-entri
/// (tambah/ubah/hapus/aktif-nonaktif per item), sama seperti pola
/// [EcoTipsScreen] mengelola "Tips Ramah Lingkungan".
class EmissionInsightScreen extends StatefulWidget {
  /// True kalau dibuka sebagai popup dari kartu "Kelola Konten Aplikasi" -
  /// menyembunyikan bottomNavigationBar bawaan layar ini (yang percuma/
  /// terlihat aneh dobel di dalam dialog, lihat AdminSettingsWidget).
  final bool embedded;

  const EmissionInsightScreen({super.key, this.embedded = false});

  @override
  State<EmissionInsightScreen> createState() => _EmissionInsightScreenState();
}

class _EmissionInsightScreenState extends State<EmissionInsightScreen> {
  bool _isLoading = true;
  List<EmissionInsightEntity> _insights = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final result = await sl<GetAdminEmissionInsightsUseCase>().call(NoParams());
    if (!mounted) return;
    result.fold(
      (failure) {
        setState(() => _isLoading = false);
        CommonUtils.showSnackbar(
          context: context,
          content: failure.message,
          bgColor: colorDanger,
        );
      },
      (insights) => setState(() {
        _isLoading = false;
        _insights = insights;
      }),
    );
  }

  Future<void> _openForm({EmissionInsightEntity? insight}) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => _EmissionInsightFormDialog(insight: insight),
    );
    if (result == true) _load();
  }

  Future<void> _delete(EmissionInsightEntity insight) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.adminDeleteInsightConfirmTitle),
        content: Text(insight.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.profileCancelButton),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.vehiclesDeleteButton,
                style: const TextStyle(color: colorDanger)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final result = await sl<DeleteEmissionInsightUseCase>().call(insight.id);
    if (!mounted) return;
    result.fold(
      (failure) => CommonUtils.showSnackbar(
        context: context,
        content: failure.message,
        bgColor: colorDanger,
      ),
      (_) {
        CommonUtils.showSnackbar(
            context: context, content: l10n.adminInsightDeleted);
        _load();
      },
    );
  }

  Future<void> _toggleActive(EmissionInsightEntity insight, bool value) async {
    final result = await sl<UpdateEmissionInsightUseCase>().call(
      UpdateEmissionInsightParams(
        id: insight.id,
        title: insight.title,
        description: insight.description,
        sortOrder: insight.sortOrder,
        isActive: value,
      ),
    );
    if (!mounted) return;
    result.fold(
      (failure) => CommonUtils.showSnackbar(
        context: context,
        content: failure.message,
        bgColor: colorDanger,
      ),
      (_) => _load(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n.adminManageInsightTitle,
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: const Color(0xFF4C35F5),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(l10n.adminAddInsight,
            style: const TextStyle(color: Colors.white)),
      ),
      bottomNavigationBar: widget.embedded
          ? null
          : BottomNavigationBar(
              currentIndex: 4,
              selectedItemColor: kPrimaryColor,
              unselectedItemColor: Colors.grey,
              type: BottomNavigationBarType.fixed,
              selectedFontSize: 10,
              unselectedFontSize: 10,
              iconSize: 22,
              onTap: (index) {
                if (index == 4) {
                  context.pop();
                  return;
                }
                context.go(Routes.adminHome, extra: index);
              },
              items: [
                const BottomNavigationBarItem(
                    icon: Icon(Icons.grid_view), label: 'Dashboard'),
                const BottomNavigationBarItem(
                    icon: Icon(Icons.person_outline), label: 'User'),
                BottomNavigationBarItem(
                    icon: const Icon(Icons.directions_car_outlined),
                    label: l10n.navKendaraanShort),
                BottomNavigationBarItem(
                    icon: const Icon(Icons.assignment_outlined),
                    label: l10n.adminBottomNavLaporan),
                BottomNavigationBarItem(
                    icon: const Icon(Icons.account_circle_outlined),
                    label: l10n.navProfileShort),
              ],
            ),
      body: SafeArea(
        child: Skeletonizer(
          enabled: _isLoading,
          child: _insights.isEmpty && !_isLoading
              ? Center(
                  child: Text(
                    l10n.adminNoInsightsYet,
                    style: TextStyle(color: textColor.withAlpha(160)),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: _isLoading ? 3 : _insights.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    if (_isLoading) {
                      return Container(
                        height: 84,
                        decoration: BoxDecoration(
                          color:
                              isDark ? const Color(0xFF14162A) : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      );
                    }
                    final insight = _insights[i];
                    return _InsightTile(
                      insight: insight,
                      textColor: textColor,
                      onEdit: () => _openForm(insight: insight),
                      onDelete: () => _delete(insight),
                      onToggleActive: (value) => _toggleActive(insight, value),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _InsightTile extends StatelessWidget {
  final EmissionInsightEntity insight;
  final Color textColor;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggleActive;

  const _InsightTile({
    required this.insight,
    required this.textColor,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleActive,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14162A) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE8ECF4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insight.title,
                  style: TextStyle(
                      color: textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  insight.description,
                  style:
                      TextStyle(color: textColor.withAlpha(160), fontSize: 12),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.adminSortOrderValue(insight.sortOrder),
                  style:
                      TextStyle(color: textColor.withAlpha(120), fontSize: 11),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Switch(value: insight.isActive, onChanged: onToggleActive),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: onEdit,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline,
                        size: 20, color: colorDanger),
                    onPressed: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmissionInsightFormDialog extends StatefulWidget {
  final EmissionInsightEntity? insight;

  const _EmissionInsightFormDialog({this.insight});

  @override
  State<_EmissionInsightFormDialog> createState() =>
      _EmissionInsightFormDialogState();
}

class _EmissionInsightFormDialogState
    extends State<_EmissionInsightFormDialog> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final TextEditingController _sortController;
  late bool _isActive;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final insight = widget.insight;
    _titleController = TextEditingController(text: insight?.title ?? '');
    _descController = TextEditingController(text: insight?.description ?? '');
    _sortController =
        TextEditingController(text: (insight?.sortOrder ?? 0).toString());
    _isActive = insight?.isActive ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _sortController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_key.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);

    final sortOrder = int.tryParse(_sortController.text.trim()) ?? 0;
    final insight = widget.insight;
    final result = insight == null
        ? await sl<CreateEmissionInsightUseCase>().call(
            CreateEmissionInsightParams(
              title: _titleController.text.trim(),
              description: _descController.text.trim(),
              sortOrder: sortOrder,
              isActive: _isActive,
            ),
          )
        : await sl<UpdateEmissionInsightUseCase>().call(
            UpdateEmissionInsightParams(
              id: insight.id,
              title: _titleController.text.trim(),
              description: _descController.text.trim(),
              sortOrder: sortOrder,
              isActive: _isActive,
            ),
          );

    if (!mounted) return;
    setState(() => _isSaving = false);

    result.fold(
      (failure) => CommonUtils.showSnackbar(
        context: context,
        content: failure.message,
        bgColor: colorDanger,
      ),
      (_) => Navigator.of(context).pop(true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(widget.insight == null
          ? l10n.adminAddInsight
          : l10n.adminEditInsight),
      content: Form(
        key: _key,
        child: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                maxLength: 100,
                decoration:
                    InputDecoration(labelText: l10n.adminInsightTitleLabel),
                validator: FormValidators.requiredMinLength(l10n, 3,
                    label: l10n.adminValidatorInsightTitle),
              ),
              TextFormField(
                controller: _descController,
                maxLength: 500,
                maxLines: 3,
                decoration:
                    InputDecoration(labelText: l10n.adminInsightContentLabel),
                validator: FormValidators.requiredMinLength(l10n, 10,
                    label: l10n.adminValidatorInsightContent),
              ),
              TextFormField(
                controller: _sortController,
                keyboardType: TextInputType.number,
                decoration:
                    InputDecoration(labelText: l10n.adminSortOrderFieldLabel),
                validator: (v) => FormValidators.requiredInteger(l10n, v,
                    label: l10n.adminValidatorOrder),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.adminStatusActive),
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.profileCancelButton),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : Text(l10n.profileSaveButton),
        ),
      ],
    );
  }
}
