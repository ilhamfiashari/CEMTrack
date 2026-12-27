import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/core/utils/form_validators.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/confirmation_dialog_widget.dart';

import 'admin_content_page.dart';

/// Satu entri konten; [id] null selama belum tersimpan.
typedef AdminContentItem = ({
  int? id,
  String title,
  String description,
  int sortOrder,
  bool isActive,
});

/// Teks yang berbeda antar-jenis konten.
typedef AdminContentLabels = ({
  String page,
  String add,
  String edit,
  String empty,
  String deleteTitle,
  String deleted,
  String titleField,
  String bodyField,
});

/// Daftar konten berurutan yang bisa ditambah, diubah, dihapus, dan
/// dinyalakan: tips ramah lingkungan dan insight emisi.
class AdminContentItemsPage extends StatefulWidget {
  const AdminContentItemsPage({
    super.key,
    required this.embedded,
    required this.labels,
    required this.load,
    required this.save,
    required this.delete,
  });

  final bool embedded;
  final AdminContentLabels labels;
  final Future<Either<Failure, List<AdminContentItem>>> Function() load;

  /// Membuat bila id-nya null, selain itu memperbarui.
  final Future<Either<Failure, Object?>> Function(AdminContentItem item) save;
  final Future<Either<Failure, Object?>> Function(int id) delete;

  @override
  State<AdminContentItemsPage> createState() => _AdminContentItemsPageState();
}

class _AdminContentItemsPageState extends State<AdminContentItemsPage> {
  bool _isLoading = true;
  bool _hasError = false;
  List<AdminContentItem> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await widget.load();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _hasError = result.isLeft();
      _items = result.getOrElse((_) => _items);
    });
  }

  void _retry() {
    setState(() => _isLoading = true);
    _load();
  }

  void _showFailure(Failure failure) => CommonUtils.showSnackbar(
    context: context,
    content: failure.message,
    bgColor: colorDanger,
  );

  Future<void> _openForm([AdminContentItem? item]) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) =>
          _ItemDialog(labels: widget.labels, item: item, save: widget.save),
    );
    if (saved == true && mounted) _load();
  }

  void _confirmDelete(AdminContentItem item) => showDialog<void>(
    context: context,
    builder: (dialogContext) => ConfirmationDialogWidget(
      title: widget.labels.deleteTitle,
      content: item.title,
      confirmLabel: AppLocalizations.of(context)!.vehiclesDeleteButton,
      danger: true,
      onConfirm: () {
        Navigator.of(dialogContext).pop();
        _delete(item);
      },
    ),
  );

  Future<void> _delete(AdminContentItem item) async {
    final result = await widget.delete(item.id!);
    if (!mounted) return;
    result.fold(_showFailure, (_) {
      CommonUtils.showSnackbar(
        context: context,
        content: widget.labels.deleted,
      );
      _load();
    });
  }

  Future<void> _setActive(AdminContentItem item, bool value) async {
    final result = await widget.save((
      id: item.id,
      title: item.title,
      description: item.description,
      sortOrder: item.sortOrder,
      isActive: value,
    ));
    if (!mounted) return;
    result.fold(_showFailure, (_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    final labels = widget.labels;
    return AdminContentPage(
      title: labels.page,
      embedded: widget.embedded,
      action: FilledButton.icon(
        onPressed: _openForm,
        icon: const Icon(Icons.add_rounded, size: 18),
        label: Text(labels.add),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: AppPanel(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: AppListBody(
            isLoading: _isLoading,
            hasError: _hasError,
            isEmpty: _items.isEmpty,
            emptyText: labels.empty,
            onRetry: _retry,
            child: Column(
              children: [
                for (final (i, item) in _items.indexed) ...[
                  if (i > 0) const Divider(),
                  _ItemRow(
                    item: item,
                    onEdit: () => _openForm(item),
                    onDelete: () => _confirmDelete(item),
                    onActive: (value) => _setActive(item, value),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.onEdit,
    required this.onDelete,
    required this.onActive,
  });

  final AdminContentItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onActive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: TextStyle(
                    color: item.isActive ? p.ink : p.inkFaint,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.description,
                  style: TextStyle(
                    color: item.isActive ? p.inkSoft : p.inkFaint,
                    fontSize: 13.5,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  l10n.adminSortOrderValue(item.sortOrder),
                  style: TextStyle(color: p.inkFaint, fontSize: 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Switch(value: item.isActive, onChanged: onActive),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: l10n.vehiclesEditButton,
                    icon: Icon(Icons.edit_outlined, size: 18, color: p.inkSoft),
                    onPressed: onEdit,
                  ),
                  IconButton(
                    tooltip: l10n.vehiclesDeleteButton,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: p.danger,
                    ),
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

class _ItemDialog extends StatefulWidget {
  const _ItemDialog({required this.labels, this.item, required this.save});

  final AdminContentLabels labels;
  final AdminContentItem? item;
  final Future<Either<Failure, Object?>> Function(AdminContentItem item) save;

  @override
  State<_ItemDialog> createState() => _ItemDialogState();
}

class _ItemDialogState extends State<_ItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.item?.title);
  late final _body = TextEditingController(text: widget.item?.description);
  late final _order = TextEditingController(
    text: '${widget.item?.sortOrder ?? 0}',
  );
  late bool _isActive = widget.item?.isActive ?? true;
  bool _isSaving = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _order.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final result = await widget.save((
      id: widget.item?.id,
      title: _title.text.trim(),
      description: _body.text.trim(),
      sortOrder: int.parse(_order.text.trim()),
      isActive: _isActive,
    ));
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
    final labels = widget.labels;
    return AppDialog(
      title: widget.item == null ? labels.add : labels.edit,
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.profileCancelButton),
        ),
        AppSubmitButton(
          label: l10n.profileSaveButton,
          isLoading: _isSaving,
          onPressed: _save,
        ),
      ],
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: labels.titleField,
              controller: _title,
              maxLength: 100,
              validator: FormValidators.requiredMinLength(
                l10n,
                3,
                label: labels.titleField,
              ),
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: labels.bodyField,
              controller: _body,
              maxLength: 500,
              lines: 4,
              validator: FormValidators.requiredMinLength(
                l10n,
                10,
                label: labels.bodyField,
              ),
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: l10n.adminSortOrderFieldLabel,
              controller: _order,
              keyboardType: TextInputType.number,
              validator: (value) => FormValidators.requiredInteger(
                l10n,
                value,
                label: l10n.adminValidatorOrder,
              ),
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.adminStatusActive),
              value: _isActive,
              onChanged: (value) => setState(() => _isActive = value),
            ),
          ],
        ),
      ),
    );
  }
}
