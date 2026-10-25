import 'package:url_launcher/url_launcher.dart';

import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_page_header.dart';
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
            Map<String, dynamic>.from(response as Map));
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
          context: context, content: l10n.adminBackupValidationNoIncludes);
      return;
    }
    try {
      await sl<DioClient>().post(
        endpoint: '/admin/backups',
        body: {'includes': includes.toList()},
      );
      if (!mounted) return;
      CommonUtils.showSnackbar(
          context: context, content: l10n.adminBackupCreateSuccess);
      _load();
    } catch (_) {
      if (!mounted) return;
      CommonUtils.showSnackbar(
          context: context, content: l10n.adminBackupCreateFailed);
    }
  }

  Future<void> _download(DataBackupEntity item) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final response = await sl<DioClient>().post(
        endpoint: '/admin/backups/${item.id}/download/token',
        body: const {},
      );
      final url = Map<String, dynamic>.from(response as Map)['download_url']
          as String?;
      if (url == null) throw Exception('no url');
      final launched = await launchUrl(Uri.parse(url),
          mode: LaunchMode.externalApplication);
      if (!launched) throw Exception('launch failed');
    } catch (_) {
      if (!mounted) return;
      CommonUtils.showSnackbar(
          context: context, content: l10n.adminBackupDownloadFailed);
    }
  }

  Future<void> _delete(DataBackupEntity item) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.adminBackupDeleteConfirmTitle),
        content: Text(l10n.adminBackupDeleteConfirmBody(item.filename)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.bugReportCancelButton),
          ),
          FilledButton(
            key: const ValueKey('backup-delete-confirm-button'),
            style: FilledButton.styleFrom(backgroundColor: colorDanger),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.adminBackupDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await sl<DioClient>().delete(endpoint: '/admin/backups/${item.id}');
      if (!mounted) return;
      CommonUtils.showSnackbar(
          context: context, content: l10n.adminBackupDeleteSuccess);
      _load();
    } catch (_) {
      if (!mounted) return;
      CommonUtils.showSnackbar(
          context: context, content: l10n.adminBackupDeleteFailed);
    }
  }

  Future<void> _restore(DataBackupEntity item) async {
    final l10n = AppLocalizations.of(context)!;
    String? code;
    try {
      final response = await sl<DioClient>()
          .post(endpoint: '/admin/backups/${item.id}/restore/prepare', body: const {});
      code = Map<String, dynamic>.from(response as Map)['confirmation_code']
          as String?;
    } catch (_) {
      code = null;
    }
    if (code == null) {
      if (!mounted) return;
      CommonUtils.showSnackbar(
          context: context, content: l10n.adminBackupRestoreFailed);
      return;
    }

    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _RestoreConfirmDialog(
        filename: item.filename,
        expectedCode: code!,
      ),
    );
    if (confirmed != true) return;

    try {
      await sl<DioClient>().post(
        endpoint: '/admin/backups/${item.id}/restore',
        body: {'confirmation_code': code},
      );
      if (!mounted) return;
      CommonUtils.showSnackbar(
          context: context, content: l10n.adminBackupRestoreSuccess);
      _load();
    } catch (_) {
      if (!mounted) return;
      CommonUtils.showSnackbar(
          context: context, content: l10n.adminBackupRestoreFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isMobile = MediaQuery.sizeOf(context).width < 1024;

    return ColoredBox(
      color: DashboardColors.background,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
            28, 22, 28, 28 + MediaQuery.paddingOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (isMobile && widget.onBack != null) ...[
                  IconButton(
                    tooltip:
                        MaterialLocalizations.of(context).backButtonTooltip,
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: AdminPageHeader(
                    title: l10n.adminBackupTitle,
                    subtitle: l10n.adminBackupSubtitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _KpiRow(summary: _data.summary, isLoading: _isLoading),
            const SizedBox(height: 18),
            _AdaptiveRow(
              left: _CreateBackupCard(onCreate: _createBackup),
              right: const _RestoreNoticeCard(),
            ),
            const SizedBox(height: 18),
            _HistoryPanel(
              l10n: l10n,
              isLoading: _isLoading,
              hasError: _hasError,
              items: _filteredItems,
              searchCtr: _searchCtr,
              successFilter: _successFilter,
              onFilterChanged: (v) => setState(() => _successFilter = v),
              onRetry: _load,
              onDownload: _download,
              onRestore: _restore,
              onDelete: _delete,
            ),
          ],
        ),
      ),
    );
  }
}

class _AdaptiveRow extends StatelessWidget {
  final Widget left;
  final Widget right;

  const _AdaptiveRow({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth >= 760) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: left),
            const SizedBox(width: 18),
            Expanded(child: right),
          ],
        );
      }
      return Column(children: [left, const SizedBox(height: 18), right]);
    });
  }
}

class _KpiRow extends StatelessWidget {
  final DataBackupSummary summary;
  final bool isLoading;

  const _KpiRow({required this.summary, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MiniStatCardGrid(cards: [
      MiniStatCard(
        icon: Icons.inventory_2_outlined,
        iconColor: kPrimaryColor,
        label: l10n.adminBackupKpiTotal,
        value: isLoading ? '-' : summary.total.toString(),
        valueColor: kPrimaryColor,
        subtitle: l10n.adminBackupKpiTotalSubtitle,
      ),
      MiniStatCard(
        icon: Icons.schedule_outlined,
        iconColor: colorSuccess,
        label: l10n.adminBackupKpiLast,
        value: isLoading
            ? '-'
            : (summary.lastBackupAt != null
                ? DateFormat('d MMM yyyy, HH:mm')
                    .format(summary.lastBackupAt!.toLocal())
                : l10n.adminBackupKpiLastEmpty),
        valueColor: colorSuccess,
      ),
      MiniStatCard(
        icon: Icons.sd_storage_outlined,
        iconColor: colorInfo,
        label: l10n.adminBackupKpiLastSize,
        value: isLoading
            ? '-'
            : (summary.lastBackupSizeBytes != null
                ? formatBytesShort(summary.lastBackupSizeBytes!)
                : l10n.adminBackupKpiLastSizeEmpty),
        valueColor: colorInfo,
      ),
    ]);
  }
}

class _CreateBackupCard extends StatefulWidget {
  final Future<void> Function(Set<String> includes) onCreate;

  const _CreateBackupCard({required this.onCreate});

  @override
  State<_CreateBackupCard> createState() => _CreateBackupCardState();
}

class _CreateBackupCardState extends State<_CreateBackupCard> {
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
    final textColor = DashboardColors.textPrimary;
    final mutedColor = DashboardColors.textSecondary;

    Widget checkboxTile(String key, String label, String desc) {
      return CheckboxListTile(
        key: ValueKey('backup-include-$key'),
        value: _includes.contains(key),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
        dense: true,
        activeColor: kPrimaryColor,
        title: Text(label,
            style: TextStyle(
                fontSize: 13.5, fontWeight: FontWeight.w700, color: textColor)),
        subtitle: Text(desc, style: TextStyle(fontSize: 12, color: mutedColor)),
        onChanged: (v) => setState(() {
          if (v == true) {
            _includes.add(key);
          } else {
            _includes.remove(key);
          }
        }),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashboardColors.border),
      ),
      // Material transparan agar ripple CheckboxListTile terlihat di atas warna kartu
      // (Flutter 3.47 menolak ListTile di bawah DecoratedBox berwarna tanpa ini).
      child: Material(
        type: MaterialType.transparency,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.adminBackupCreateTitle,
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, color: textColor)),
          const SizedBox(height: 4),
          Text(l10n.adminBackupCreateSubtitle,
              style: TextStyle(fontSize: 12.5, color: mutedColor)),
          const SizedBox(height: 8),
          checkboxTile('database', l10n.adminBackupIncludeDatabase,
              l10n.adminBackupIncludeDatabaseDesc),
          checkboxTile('uploads', l10n.adminBackupIncludeUploads,
              l10n.adminBackupIncludeUploadsDesc),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const ValueKey('backup-create-button'),
              onPressed: _isCreating ? null : _submit,
              style: FilledButton.styleFrom(backgroundColor: kPrimaryColor),
              icon: _isCreating
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.cloud_upload_outlined, size: 18),
              label: Text(l10n.adminBackupCreateButton),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _RestoreNoticeCard extends StatelessWidget {
  const _RestoreNoticeCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor = DashboardColors.textPrimary;
    final mutedColor = DashboardColors.textSecondary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashboardColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.restore_outlined, color: colorWarning, size: 20),
              const SizedBox(width: 8),
              Text(l10n.adminBackupRestoreTitle,
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800, color: textColor)),
            ],
          ),
          const SizedBox(height: 10),
          Text(l10n.adminBackupRestoreNotice,
              style: TextStyle(fontSize: 12.5, color: mutedColor, height: 1.5)),
        ],
      ),
    );
  }
}

class _HistoryPanel extends StatelessWidget {
  final AppLocalizations l10n;
  final bool isLoading;
  final bool hasError;
  final List<DataBackupEntity> items;
  final TextEditingController searchCtr;
  final bool? successFilter;
  final ValueChanged<bool?> onFilterChanged;
  final VoidCallback onRetry;
  final void Function(DataBackupEntity) onDownload;
  final void Function(DataBackupEntity) onRestore;
  final void Function(DataBackupEntity) onDelete;

  const _HistoryPanel({
    required this.l10n,
    required this.isLoading,
    required this.hasError,
    required this.items,
    required this.searchCtr,
    required this.successFilter,
    required this.onFilterChanged,
    required this.onRetry,
    required this.onDownload,
    required this.onRestore,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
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
          Text(l10n.adminBackupHistoryTitle,
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, color: textColor)),
          const SizedBox(height: 2),
          Text(l10n.adminBackupHistorySubtitle,
              style: TextStyle(fontSize: 12.5, color: mutedColor)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 220,
                child: TextField(
                  controller: searchCtr,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: l10n.adminBackupSearchHint,
                    prefixIcon: const Icon(Icons.search, size: 18),
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: DashboardColors.border),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<bool?>(
                    value: successFilter,
                    isDense: true,
                    hint: Text(l10n.adminBackupFilterStatus,
                        style: TextStyle(fontSize: 13, color: textColor)),
                    style: TextStyle(fontSize: 13, color: textColor),
                    items: [
                      DropdownMenuItem(
                          value: null, child: Text(l10n.adminBugReportsFilterAll)),
                      DropdownMenuItem(
                          value: true, child: Text(l10n.adminBackupStatusSuccess)),
                      DropdownMenuItem(
                          value: false, child: Text(l10n.adminBackupStatusFailed)),
                    ],
                    onChanged: onFilterChanged,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (hasError)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.activityHistoryLoadError,
                    style: TextStyle(color: mutedColor)),
                TextButton(onPressed: onRetry, child: Text(l10n.activityHistoryRetry)),
              ]),
            )
          else if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Center(
                  child:
                      Text(l10n.adminBackupEmpty, style: TextStyle(color: mutedColor))),
            )
          else
            LayoutBuilder(builder: (context, constraints) {
              final table = _buildTable(context);
              if (constraints.maxWidth >= 700) return table;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: 700, child: table),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildTable(BuildContext context) {
    final border = DashboardColors.border;
    final textColor = DashboardColors.textPrimary;
    final mutedColor = DashboardColors.textSecondary;

    Widget headerCell(String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Text(text,
              style: TextStyle(
                  fontSize: 12.5, fontWeight: FontWeight.w700, color: mutedColor)),
        );
    Widget cell(Widget child) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: child,
        );

    return Table(
      columnWidths: const {
        0: FlexColumnWidth(1.4),
        1: FlexColumnWidth(1.8),
        2: FlexColumnWidth(1.4),
        3: FlexColumnWidth(0.9),
        4: FlexColumnWidth(1),
        5: FlexColumnWidth(0.6),
      },
      children: [
        TableRow(
          decoration:
              BoxDecoration(border: Border(bottom: BorderSide(color: border))),
          children: [
            headerCell(l10n.adminBackupColumnDate),
            headerCell(l10n.adminBackupColumnFilename),
            headerCell(l10n.adminBackupColumnIncludes),
            headerCell(l10n.adminBackupColumnSize),
            headerCell(l10n.adminBackupColumnStatus),
            headerCell(l10n.adminBackupColumnActions),
          ],
        ),
        for (final item in items)
          TableRow(
            decoration:
                BoxDecoration(border: Border(bottom: BorderSide(color: border))),
            children: [
              cell(Text(
                  DateFormat('d MMM yyyy, HH:mm').format(item.createdAt.toLocal()),
                  style: TextStyle(fontSize: 12.5, color: textColor))),
              cell(Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.filename,
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: textColor),
                      overflow: TextOverflow.ellipsis),
                  Text(
                      item.isAutoBeforeRestore
                          ? l10n.adminBackupTypeAuto
                          : l10n.adminBackupTypeManual,
                      style: TextStyle(fontSize: 11, color: mutedColor)),
                ],
              )),
              cell(Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final inc in item.includes) _IncludeChip(include: inc),
                ],
              )),
              cell(Text(formatBytesShort(item.sizeBytes),
                  style: TextStyle(fontSize: 12.5, color: textColor))),
              cell(_StatusBadge(isSuccess: item.isSuccess, l10n: l10n)),
              cell(PopupMenuButton<String>(
                key: ValueKey('backup-actions-${item.id}'),
                tooltip: l10n.adminBackupColumnActions,
                icon: const Icon(Icons.more_vert, size: 18),
                padding: EdgeInsets.zero,
                onSelected: (action) {
                  switch (action) {
                    case 'download':
                      onDownload(item);
                    case 'restore':
                      onRestore(item);
                    case 'delete':
                      onDelete(item);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    key: ValueKey('backup-download-${item.id}'),
                    value: 'download',
                    enabled: item.isSuccess,
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.download_outlined, size: 18),
                      const SizedBox(width: 10),
                      Text(l10n.adminBackupDownload),
                    ]),
                  ),
                  PopupMenuItem(
                    key: ValueKey('backup-restore-${item.id}'),
                    value: 'restore',
                    enabled: item.isSuccess,
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.restore_outlined,
                          size: 18, color: colorWarning),
                      const SizedBox(width: 10),
                      Text(l10n.adminBackupRestoreAction),
                    ]),
                  ),
                  PopupMenuItem(
                    key: ValueKey('backup-delete-${item.id}'),
                    value: 'delete',
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.delete_outline,
                          size: 18, color: colorDanger),
                      const SizedBox(width: 10),
                      Text(l10n.adminBackupDelete),
                    ]),
                  ),
                ],
              )),
            ],
          ),
      ],
    );
  }
}

class _IncludeChip extends StatelessWidget {
  final String include;

  const _IncludeChip({required this.include});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = switch (include) {
      'database' => l10n.adminBackupIncludeDatabase,
      'uploads' => l10n.adminBackupIncludeUploads,
      _ => include,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: kSecondaryColor.withAlpha(25),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: const TextStyle(
              fontSize: 10.5, fontWeight: FontWeight.w700, color: kSecondaryColor)),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isSuccess;
  final AppLocalizations l10n;

  const _StatusBadge({required this.isSuccess, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final color = isSuccess ? colorSuccess : colorDanger;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
          isSuccess ? l10n.adminBackupStatusSuccess : l10n.adminBackupStatusFailed,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
    );
  }
}

class _RestoreConfirmDialog extends StatefulWidget {
  final String filename;
  final String expectedCode;

  const _RestoreConfirmDialog(
      {required this.filename, required this.expectedCode});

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.adminBackupRestoreConfirmTitle(widget.filename)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.adminBackupRestoreConfirmBody),
          const SizedBox(height: 16),
          Text(l10n.adminBackupRestoreConfirmCodeLabel,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          SelectableText(
            widget.expectedCode,
            key: const ValueKey('backup-restore-expected-code'),
            style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 4,
                color: colorWarning),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('backup-restore-code-input'),
            controller: _inputCtr,
            decoration: InputDecoration(
              isDense: true,
              labelText: l10n.adminBackupRestoreConfirmInputLabel,
              errorText: _error,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.bugReportCancelButton),
        ),
        FilledButton(
          key: const ValueKey('backup-restore-confirm-button'),
          style: FilledButton.styleFrom(backgroundColor: colorDanger),
          onPressed: () {
            if (_inputCtr.text.trim() != widget.expectedCode) {
              setState(() => _error = l10n.adminBackupRestoreWrongCode);
              return;
            }
            Navigator.of(context).pop(true);
          },
          child: Text(l10n.adminBackupRestoreConfirmButton),
        ),
      ],
    );
  }
}
