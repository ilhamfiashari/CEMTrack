import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_sub_page.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../data/models/upload_endpoint_models.dart';

/// Halaman admin "Pengaturan Upload File" - daftar endpoint upload NYATA
/// di aplikasi (lihat AdminUploadSettingsController di backend; HANYA 4
/// endpoint yang benar-benar ada, bukan daftar contoh). Mengubah tipe
/// file/ukuran maksimum/status aktif di sini LANGSUNG berlaku ke validasi
/// server lewat PhotoUpload::rulesForEndpoint() - bukan cuma tampilan.
class AdminUploadSettingsScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const AdminUploadSettingsScreen({super.key, this.onBack});

  @override
  State<AdminUploadSettingsScreen> createState() =>
      _AdminUploadSettingsScreenState();
}

class _AdminUploadSettingsScreenState extends State<AdminUploadSettingsScreen> {
  bool _isLoading = true;
  bool _hasError = false;
  UploadEndpointListEntity _data = UploadEndpointListEntity.empty();
  int _tabIndex = 0;
  bool? _activeFilter;
  final _searchCtr = TextEditingController();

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
      final response = await sl<DioClient>().get(
        endpoint: '/admin/upload-settings',
      );
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _data = UploadEndpointListEntity.fromJson(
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

  List<UploadEndpointSettingEntity> get _filteredItems {
    final query = _searchCtr.text.trim().toLowerCase();
    return _data.items.where((item) {
      final matchesTab = switch (_tabIndex) {
        1 => item.roleAccess == 'admin' || item.roleAccess == 'admin_user',
        2 => item.roleAccess == 'user' || item.roleAccess == 'admin_user',
        _ => true,
      };
      final matchesStatus =
          _activeFilter == null || item.isActive == _activeFilter;
      final matchesQuery =
          query.isEmpty || item.label.toLowerCase().contains(query);
      return matchesTab && matchesStatus && matchesQuery;
    }).toList();
  }

  Future<void> _openEdit(UploadEndpointSettingEntity item) async {
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) =>
          _EditEndpointDialog(item: item, constraints: _data.constraints),
    );
    if (updated == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final summary = _data.summary;
    String count(int value) => _isLoading || _hasError ? '-' : '$value';

    return AdminSubPage(
      title: l10n.adminUploadSettingsTitle,
      subtitle: l10n.adminUploadSettingsSubtitle,
      onBack: widget.onBack,
      children: [
        MiniStatCardGrid(
          cards: [
            MiniStatCard(
              icon: AppDuotone.uploadSimple,
              label: l10n.adminUploadSettingsKpiTotal,
              value: count(summary.total),
            ),
            MiniStatCard(
              icon: AppDuotone.shieldCheck,
              label: l10n.adminUploadSettingsKpiAdmin,
              value: count(summary.admin),
            ),
            MiniStatCard(
              icon: AppDuotone.user,
              label: l10n.adminUploadSettingsKpiUser,
              value: count(summary.user),
            ),
            MiniStatCard(
              icon: AppDuotone.checkCircle,
              label: l10n.adminUploadSettingsKpiActive,
              value: count(summary.activeRules),
            ),
          ],
        ),
        const SizedBox(height: 18),
        AppTabs(
          keyPrefix: 'upload-settings-tab',
          index: _tabIndex,
          onChanged: (index) => setState(() => _tabIndex = index),
          labels: [
            l10n.adminUploadSettingsTabAll,
            l10n.adminUploadSettingsTabAdmin,
            l10n.adminUploadSettingsTabUser,
            l10n.adminUploadSettingsTabGeneral,
          ],
        ),
        const SizedBox(height: 16),
        if (_tabIndex == 3)
          _GeneralRules(constraints: _data.constraints)
        else
          _list(l10n),
      ],
    );
  }

  Widget _list(AppLocalizations l10n) {
    final p = AppPalette.of(context);
    final items = _filteredItems;
    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              SizedBox(
                width: 260,
                child: AppSearchField(
                  controller: _searchCtr,
                  hint: l10n.adminUploadSettingsSearchHint,
                ),
              ),
              AppSelect<bool?>(
                options: {
                  null:
                      '${l10n.adminUploadSettingsFilterStatus}: ${l10n.adminBugReportsFilterAll}',
                  true: l10n.adminUploadSettingsActive,
                  false: l10n.adminUploadSettingsInactive,
                },
                selected: _activeFilter,
                onChanged: (value) => setState(() => _activeFilter = value),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppListBody(
            isLoading: _isLoading,
            hasError: _hasError,
            isEmpty: items.isEmpty,
            onRetry: _load,
            child: AppTable(
              columns: [
                AppColumn(l10n.adminUploadSettingsColumnEndpoint, flex: 3),
                AppColumn(l10n.adminUploadSettingsColumnRole),
                AppColumn(l10n.adminUploadSettingsColumnTypes),
                AppColumn(
                  l10n.adminUploadSettingsColumnMaxSize,
                  width: 96,
                  numeric: true,
                ),
                AppColumn(l10n.adminUploadSettingsColumnStatus, width: 96),
                const AppColumn('', width: 40),
              ],
              rows: [
                for (final item in items)
                  AppTableRow([
                    Text(
                      item.label,
                      style: TextStyle(
                        color: p.ink,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    roleAccessLabel(l10n, item.roleAccess),
                    item.allowedExtensions
                        .map((e) => e.toUpperCase())
                        .join(', '),
                    formatBytesShort(item.maxBytes),
                    AppStatus(
                      label: item.isActive
                          ? l10n.adminUploadSettingsActive
                          : l10n.adminUploadSettingsInactive,
                      color: item.isActive ? p.co2 : p.danger,
                    ),
                    IconButton(
                      tooltip: l10n.adminUploadSettingsEdit,
                      onPressed: () => _openEdit(item),
                      color: p.inkSoft,
                      icon: const Icon(AppIcons.pencilSimple, size: 18),
                    ),
                  ], onTap: () => _openEdit(item)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String roleAccessLabel(AppLocalizations l10n, String roleAccess) =>
    switch (roleAccess) {
      'admin' => l10n.adminUploadSettingsRoleAdmin,
      'user' => l10n.adminUploadSettingsRoleUser,
      _ => l10n.adminUploadSettingsRoleBoth,
    };

String formatBytesShort(int bytes) {
  final mb = bytes / (1024 * 1024);
  if (mb >= 1) {
    return '${mb == mb.roundToDouble() ? mb.toInt() : mb.toStringAsFixed(1)} MB';
  }
  final kb = bytes / 1024;
  return '${kb.round()} KB';
}

class _GeneralRules extends StatelessWidget {
  const _GeneralRules({required this.constraints});

  final UploadEndpointConstraints constraints;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final rules = [
      l10n.adminUploadSettingsGeneralCeiling(
        formatBytesShort(constraints.globalMaxBytes),
      ),
      l10n.adminUploadSettingsGeneralFormats(
        constraints.supportedExtensions.map((e) => e.toUpperCase()).join(', '),
      ),
      l10n.adminUploadSettingsGeneralRandomName,
      l10n.adminUploadSettingsGeneralMagicNumber,
    ];
    return AppPanel(
      icon: AppDuotone.uploadSimple,
      title: l10n.adminUploadSettingsGeneralTitle,
      subtitle: l10n.adminUploadSettingsGeneralSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final rule in rules) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 13),
              child: Text(
                rule,
                style: TextStyle(color: p.ink, fontSize: 14, height: 1.5),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EditEndpointDialog extends StatefulWidget {
  final UploadEndpointSettingEntity item;
  final UploadEndpointConstraints constraints;

  const _EditEndpointDialog({required this.item, required this.constraints});

  @override
  State<_EditEndpointDialog> createState() => _EditEndpointDialogState();
}

class _EditEndpointDialogState extends State<_EditEndpointDialog> {
  late final Set<String> _selectedExtensions = widget.item.allowedExtensions
      .toSet();
  late bool _isActive = widget.item.isActive;
  late final _maxMbCtr = TextEditingController(
    text: (widget.item.maxBytes / (1024 * 1024)).toStringAsFixed(2),
  );
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _maxMbCtr.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final mb = double.tryParse(_maxMbCtr.text.replaceAll(',', '.'));
    if (_selectedExtensions.isEmpty || mb == null || mb <= 0) {
      setState(() => _error = l10n.adminUploadSettingsValidationError);
      return;
    }
    final maxBytes = (mb * 1024 * 1024).round();

    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      await sl<DioClient>().patch(
        endpoint: '/admin/upload-settings/${widget.item.key}',
        body: {
          'allowed_extensions': _selectedExtensions.toList(),
          'max_bytes': maxBytes,
          'is_active': _isActive,
        },
      );
      if (!mounted) return;
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.adminUploadSettingsSaveSuccess,
      );
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _error = l10n.adminUploadSettingsSaveFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final maxMb = widget.constraints.globalMaxBytes / (1024 * 1024);
    final minMb = widget.constraints.globalMinBytes / (1024 * 1024);
    final role = l10n.adminUploadSettingsRoleUsedBy(
      roleAccessLabel(l10n, widget.item.roleAccess),
    );

    return AppDialog(
      title: widget.item.label,
      subtitle: [?widget.item.description, role].join('\n'),
      actions: [
        OutlinedButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.bugReportCancelButton),
        ),
        AppSubmitButton(
          label: l10n.adminBugReportsSave,
          isLoading: _isSaving,
          onPressed: _save,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppField(
            label: l10n.adminUploadSettingsColumnTypes,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final ext in widget.constraints.supportedExtensions)
                  FilterChip(
                    key: ValueKey('ext-chip-$ext'),
                    label: Text(ext.toUpperCase()),
                    selected: _selectedExtensions.contains(ext),
                    onSelected: (selected) => setState(() {
                      selected
                          ? _selectedExtensions.add(ext)
                          : _selectedExtensions.remove(ext);
                    }),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AppField(
            label: l10n.adminUploadSettingsColumnMaxSize,
            note: l10n.adminUploadSettingsMaxSizeHint(
              minMb.toStringAsFixed(2),
              maxMb.toStringAsFixed(0),
            ),
            child: TextField(
              controller: _maxMbCtr,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: TextStyle(color: p.ink, fontSize: 14),
              decoration: appInputDecoration(context, suffixText: 'MB'),
            ),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _isActive,
            title: Text(
              l10n.adminUploadSettingsActiveLabel,
              style: TextStyle(
                color: p.ink,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              l10n.adminUploadSettingsActiveHint,
              style: TextStyle(color: p.inkSoft, fontSize: 13),
            ),
            onChanged: (value) => setState(() => _isActive = value),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: TextStyle(color: p.danger, fontSize: 13)),
          ],
        ],
      ),
    );
  }
}
