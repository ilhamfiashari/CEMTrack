import 'package:url_launcher/url_launcher.dart';

import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_sub_page.dart';
import 'package:smart_emission_tracker/features/admin/upload_settings/presentation/admin_upload_settings_screen.dart'
    show formatBytesShort;
import 'package:smart_emission_tracker/imports.dart';

import '../data/models/data_backup_models.dart';

/// Halaman admin "Backup Data" (Pengaturan > Data Aplikasi). Seluruh
/// endpoint yang dipanggil di sini dibatasi superadmin di backend (lihat
/// AdminBackupController) - isi backup mencakup seluruh data pengguna.
///
/// BEDA PENTING dari mockup awal: "Pulihkan Data" bukan drag&drop upload
/// file bebas. Restore hanya bisa dipilih dari baris Riwayat Backup di
/// bawah (backup yang sistem sendiri buat) - upload file bebas untuk
/// restore berarti memberi siapa pun yang pegang akun superadmin jalan
/// menjalankan SQL apa saja ke database produksi. Lihat
/// App\Services\BackupService (backend) untuk penjelasan lengkap.
class AdminBackupScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const AdminBackupScreen({super.key, this.onBack});

  @override
  State<AdminBackupScreen> createState() => _AdminBackupScreenState();
}

class _AdminBackupScreenState extends State<AdminBackupScreen> {
  bool _isLoading = true;
  bool _hasError = false;
  DataBackupListEntity _data = DataBackupListEntity.empty();
  final _searchCtr = TextEditingController();
  bool? _successFilter;

  @override
  void initState() {
    super.initState();
    _load();
    _searchCtr.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchCtr.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final response = await sl<DioClient>().get(endpoint: '/admin/backups');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _data = DataBackupListEntity.fromJson(
          Map<String, dynamic>.from(response as Map),
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  List<DataBackupEntity> get _filteredItems {
    final query = _searchCtr.text.trim().toLowerCase();
    return _data.items.where((item) {
      final matchesStatus =
          _successFilter == null || item.isSuccess == _successFilter;
      final matchesQuery =
          query.isEmpty || item.filename.toLowerCase().contains(query);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  Future<void> _createBackup(Set<String> includes) async {
    final l10n = AppLocalizations.of(context)!;
    if (includes.isEmpty) {
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.adminBackupValidationNoIncludes,
        bgColor: colorDanger,
      );
      return;
    }
    try {
      await sl<DioClient>().post(
        endpoint: '/admin/backups',
        body: {'includes': includes.toList()},
      );
      if (!mounted) return;
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.adminBackupCreateSuccess,
      );
      _load();
    } catch (_) {
      if (!mounted) return;
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.adminBackupCreateFailed,
        bgColor: colorDanger,
      );
    }
  }

  Future<void> _download(DataBackupEntity item) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final response = await sl<DioClient>().post(
        endpoint: '/admin/backups/${item.id}/download/token',
        body: const {},
      );
      final url =
          Map<String, dynamic>.from(response as Map)['download_url'] as String?;
      if (url == null) throw Exception('no url');
      final launched = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!launched) throw Exception('launch failed');
    } catch (_) {
      if (!mounted) return;
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.adminBackupDownloadFailed,
        bgColor: colorDanger,
      );
    }
  }

  Future<void> _delete(DataBackupEntity item) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AppDialog(
        title: l10n.adminBackupDeleteConfirmTitle,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.bugReportCancelButton),
          ),
          FilledButton(
            key: const ValueKey('backup-delete-confirm-button'),
            style: appDangerButtonStyle(AppPalette.of(context)),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.adminBackupDelete),
          ),
        ],
        child: Text(l10n.adminBackupDeleteConfirmBody(item.filename)),
      ),
    );
    if (confirmed != true) return;

    try {
      await sl<DioClient>().delete(endpoint: '/admin/backups/${item.id}');
      if (!mounted) return;
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.adminBackupDeleteSuccess,
      );
      _load();
    } catch (_) {
      if (!mounted) return;
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.adminBackupDeleteFailed,
        bgColor: colorDanger,
      );
    }
  }

  Future<void> _restore(DataBackupEntity item) async {
    final l10n = AppLocalizations.of(context)!;
    String? code;
    try {
      final response = await sl<DioClient>().post(
        endpoint: '/admin/backups/${item.id}/restore/prepare',
        body: const {},
      );
      code =
          Map<String, dynamic>.from(response as Map)['confirmation_code']
              as String?;
    } catch (_) {
      code = null;
    }
    if (code == null) {
      if (!mounted) return;
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.adminBackupRestoreFailed,
        bgColor: colorDanger,
      );
      return;
    }

    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) =>
          _RestoreConfirmDialog(filename: item.filename, expectedCode: code!),
    );
    if (confirmed != true) return;

    try {
      await sl<DioClient>().post(
        endpoint: '/admin/backups/${item.id}/restore',
        body: {'confirmation_code': code},
      );
      if (!mounted) return;
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.adminBackupRestoreSuccess,
      );
      _load();
    } catch (_) {
      if (!mounted) return;
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.adminBackupRestoreFailed,
        bgColor: colorDanger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final summary = _data.summary;
    final unknown = _isLoading || _hasError;

    return AdminSubPage(
      title: l10n.adminBackupTitle,
      subtitle: l10n.adminBackupSubtitle,
      onBack: widget.onBack,
      children: [
        MiniStatCardGrid(
          cards: [
            MiniStatCard(
              icon: AppDuotone.database,
              label: l10n.adminBackupKpiTotal,
              value: unknown ? '-' : '${summary.total}',
            ),
            MiniStatCard(
              icon: AppDuotone.clockCounterClockwise,
              label: l10n.adminBackupKpiLast,
              value: unknown
                  ? '-'
                  : summary.lastBackupAt == null
                  ? l10n.adminBackupKpiLastEmpty
                  : DateFormat(
                      'd MMM yyyy, HH:mm',
                    ).format(summary.lastBackupAt!.toLocal()),
            ),
            MiniStatCard(
              icon: AppDuotone.hardDrives,
              label: l10n.adminBackupKpiLastSize,
              value: unknown || summary.lastBackupSizeBytes == null
                  ? l10n.adminBackupKpiLastSizeEmpty
                  : formatBytesShort(summary.lastBackupSizeBytes!),
            ),
          ],
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final create = _CreateBackupPanel(onCreate: _createBackup);
            final history = _history(l10n);
            if (constraints.maxWidth < 1080) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [create, const SizedBox(height: 18), history],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: history),
                const SizedBox(width: 18),
                SizedBox(width: 340, child: create),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _history(AppLocalizations l10n) {
    final p = AppPalette.of(context);
    final items = _filteredItems;
    return AppPanel(
      icon: AppDuotone.database,
      title: l10n.adminBackupHistoryTitle,
      subtitle: l10n.adminBackupHistorySubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              SizedBox(
                width: 240,
                child: AppSearchField(
                  controller: _searchCtr,
                  hint: l10n.adminBackupSearchHint,
                ),
              ),
              AppSelect<bool?>(
                options: {
                  null:
                      '${l10n.adminBackupFilterStatus}: ${l10n.adminBugReportsFilterAll}',
                  true: l10n.adminBackupStatusSuccess,
                  false: l10n.adminBackupStatusFailed,
                },
                selected: _successFilter,
                onChanged: (value) => setState(() => _successFilter = value),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppListBody(
            isLoading: _isLoading,
            hasError: _hasError,
            isEmpty: items.isEmpty,
            emptyText: _data.items.isEmpty ? l10n.adminBackupEmpty : null,
            onRetry: _load,
            child: AppTable(
              minWidth: 700,
              columns: [
                AppColumn(l10n.adminBackupColumnFilename, flex: 4),
                AppColumn(l10n.adminBackupColumnDate, width: 132),
                AppColumn(l10n.adminBackupColumnIncludes),
                AppColumn(l10n.adminBackupColumnSize, width: 64, numeric: true),
                AppColumn(l10n.adminBackupColumnStatus, width: 82),
                const AppColumn('', width: 40),
              ],
              rows: [
                for (final item in items)
                  AppTableRow([
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.filename,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.ink,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          item.isAutoBeforeRestore
                              ? l10n.adminBackupTypeAuto
                              : l10n.adminBackupTypeManual,
                          style: TextStyle(color: p.inkFaint, fontSize: 12.5),
                        ),
                      ],
                    ),
                    DateFormat(
                      'd MMM yyyy, HH:mm',
                    ).format(item.createdAt.toLocal()),
                    [
                      for (final include in item.includes)
                        switch (include) {
                          'database' => l10n.adminBackupIncludeDatabase,
                          'uploads' => l10n.adminBackupIncludeUploads,
                          _ => include,
                        },
                    ].join(', '),
                    formatBytesShort(item.sizeBytes),
                    AppStatus(
                      label: item.isSuccess
                          ? l10n.adminBackupStatusSuccess
                          : l10n.adminBackupStatusFailed,
                      color: item.isSuccess ? p.co2 : p.danger,
                    ),
                    _actions(l10n, p, item),
                  ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actions(AppLocalizations l10n, AppPalette p, DataBackupEntity item) {
    PopupMenuItem<VoidCallback> action(
      String name,
      IconData icon,
      String label,
      VoidCallback onSelected, {
      bool enabled = true,
      Color? color,
    }) => PopupMenuItem(
      key: ValueKey('backup-$name-${item.id}'),
      value: onSelected,
      enabled: enabled,
      child: Row(
        children: [
          Icon(icon, size: 19, color: color ?? p.inkSoft),
          const SizedBox(width: 12),
          Text(label, style: color == null ? null : TextStyle(color: color)),
        ],
      ),
    );
    return PopupMenuButton<VoidCallback>(
      key: ValueKey('backup-actions-${item.id}'),
      tooltip: l10n.adminBackupColumnActions,
      icon: const Icon(AppIcons.dotsThreeVertical),
      iconSize: 20,
      iconColor: p.inkSoft,
      onSelected: (run) => run(),
      itemBuilder: (_) => [
        action(
          'download',
          AppIcons.downloadSimple,
          l10n.adminBackupDownload,
          () => _download(item),
          enabled: item.isSuccess,
        ),
        action(
          'restore',
          AppIcons.arrowCounterClockwise,
          l10n.adminBackupRestoreAction,
          () => _restore(item),
          enabled: item.isSuccess,
        ),
        action(
          'delete',
          AppIcons.trash,
          l10n.adminBackupDelete,
          () => _delete(item),
          color: p.danger,
        ),
      ],
    );
  }
}

class _CreateBackupPanel extends StatefulWidget {
  const _CreateBackupPanel({required this.onCreate});

  final Future<void> Function(Set<String> includes) onCreate;

  @override
  State<_CreateBackupPanel> createState() => _CreateBackupPanelState();
}

class _CreateBackupPanelState extends State<_CreateBackupPanel> {
  final Set<String> _includes = {'database', 'uploads'};
  bool _isCreating = false;

  Future<void> _submit() async {
    setState(() => _isCreating = true);
    await widget.onCreate(_includes);
    if (!mounted) return;
    setState(() => _isCreating = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);

    Widget choice(String key, String label, String description) =>
        CheckboxListTile(
          key: ValueKey('backup-include-$key'),
          value: _includes.contains(key),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: Text(
            label,
            style: TextStyle(
              color: p.ink,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            description,
            style: TextStyle(color: p.inkSoft, fontSize: 13, height: 1.4),
          ),
          onChanged: (value) => setState(() {
            value == true ? _includes.add(key) : _includes.remove(key);
          }),
        );

    return AppPanel(
      icon: AppDuotone.hardDrives,
      title: l10n.adminBackupCreateTitle,
      subtitle: l10n.adminBackupCreateSubtitle,
      // Efek tekan CheckboxListTile butuh Material di atas warna panel.
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            choice(
              'database',
              l10n.adminBackupIncludeDatabase,
              l10n.adminBackupIncludeDatabaseDesc,
            ),
            choice(
              'uploads',
              l10n.adminBackupIncludeUploads,
              l10n.adminBackupIncludeUploadsDesc,
            ),
            const SizedBox(height: 14),
            AppSubmitButton(
              key: const ValueKey('backup-create-button'),
              label: l10n.adminBackupCreateButton,
              isLoading: _isCreating,
              onPressed: _submit,
            ),
            const SizedBox(height: 18),
            const Divider(),
            const SizedBox(height: 16),
            Text(
              l10n.adminBackupRestoreTitle,
              style: TextStyle(
                color: p.ink,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.adminBackupRestoreNotice,
              style: TextStyle(color: p.inkSoft, fontSize: 13, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _RestoreConfirmDialog extends StatefulWidget {
  const _RestoreConfirmDialog({
    required this.filename,
    required this.expectedCode,
  });

  final String filename;
  final String expectedCode;

  @override
  State<_RestoreConfirmDialog> createState() => _RestoreConfirmDialogState();
}

class _RestoreConfirmDialogState extends State<_RestoreConfirmDialog> {
  final _inputCtr = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _inputCtr.dispose();
    super.dispose();
  }

  void _confirm() {
    if (_inputCtr.text.trim() != widget.expectedCode) {
      setState(
        () =>
            _error = AppLocalizations.of(context)!.adminBackupRestoreWrongCode,
      );
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    return AppDialog(
      title: l10n.adminBackupRestoreConfirmTitle(widget.filename),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.bugReportCancelButton),
        ),
        FilledButton(
          key: const ValueKey('backup-restore-confirm-button'),
          style: appDangerButtonStyle(p),
          onPressed: _confirm,
          child: Text(l10n.adminBackupRestoreConfirmButton),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.adminBackupRestoreConfirmBody,
            style: TextStyle(color: p.inkSoft, fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 18),
          Text(
            l10n.adminBackupRestoreConfirmCodeLabel,
            style: TextStyle(color: p.inkSoft, fontSize: 13.5),
          ),
          const SizedBox(height: 2),
          SelectableText(
            widget.expectedCode,
            key: const ValueKey('backup-restore-expected-code'),
            style: TextStyle(
              color: p.ink,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: 4,
              fontFeatures: AppPalette.figures,
            ),
          ),
          const SizedBox(height: 16),
          AppField(
            label: l10n.adminBackupRestoreConfirmInputLabel,
            child: TextField(
              key: const ValueKey('backup-restore-code-input'),
              controller: _inputCtr,
              style: TextStyle(color: p.ink, fontSize: 14),
              decoration: appInputDecoration(
                context,
              ).copyWith(errorText: _error),
              onSubmitted: (_) => _confirm(),
            ),
          ),
        ],
      ),
    );
  }
}
