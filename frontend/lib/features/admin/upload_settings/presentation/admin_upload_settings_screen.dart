import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_page_header.dart';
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

class _AdminUploadSettingsScreenState
    extends State<AdminUploadSettingsScreen> {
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
      final response =
          await sl<DioClient>().get(endpoint: '/admin/upload-settings');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _data = UploadEndpointListEntity.fromJson(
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

  List<UploadEndpointSettingEntity> get _filteredItems {
    final query = _searchCtr.text.trim().toLowerCase();
    return _data.items.where((item) {
      final matchesTab = switch (_tabIndex) {
        1 => item.roleAccess == 'admin' || item.roleAccess == 'admin_user',
        2 => item.roleAccess == 'user' || item.roleAccess == 'admin_user',
        _ => true,
      };
      final matchesStatus = _activeFilter == null || item.isActive == _activeFilter;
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
                    title: l10n.adminUploadSettingsTitle,
                    subtitle: l10n.adminUploadSettingsSubtitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _KpiRow(summary: _data.summary, isLoading: _isLoading),
            const SizedBox(height: 18),
            _SegmentedTabBar(
              index: _tabIndex,
              onChanged: (i) => setState(() => _tabIndex = i),
              labels: [
                l10n.adminUploadSettingsTabAll,
                l10n.adminUploadSettingsTabAdmin,
                l10n.adminUploadSettingsTabUser,
                l10n.adminUploadSettingsTabGeneral,
              ],
            ),
            const SizedBox(height: 16),
            if (_tabIndex == 3)
              _GeneralRulesPanel(constraints: _data.constraints)
            else
              _buildListPanel(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildListPanel(AppLocalizations l10n) {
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
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 220,
                child: TextField(
                  controller: _searchCtr,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: l10n.adminUploadSettingsSearchHint,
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
                    value: _activeFilter,
                    isDense: true,
                    hint: Text(l10n.adminUploadSettingsFilterStatus,
                        style: TextStyle(fontSize: 13, color: textColor)),
                    style: TextStyle(fontSize: 13, color: textColor),
                    items: [
                      DropdownMenuItem(
                          value: null, child: Text(l10n.adminBugReportsFilterAll)),
                      DropdownMenuItem(
                          value: true, child: Text(l10n.adminUploadSettingsActive)),
                      DropdownMenuItem(
                          value: false,
                          child: Text(l10n.adminUploadSettingsInactive)),
                    ],
                    onChanged: (v) => setState(() => _activeFilter = v),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_hasError)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.activityHistoryLoadError,
                    style: TextStyle(color: mutedColor)),
                TextButton(onPressed: _load, child: Text(l10n.activityHistoryRetry)),
              ]),
            )
          else if (_filteredItems.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Center(
                  child: Text(l10n.activityHistoryEmpty,
                      style: TextStyle(color: mutedColor))),
            )
          else
            LayoutBuilder(builder: (context, constraints) {
              final table = _buildTable(l10n);
              if (constraints.maxWidth >= 640) return table;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: 640, child: table),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildTable(AppLocalizations l10n) {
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
        0: FlexColumnWidth(1.8),
        1: FlexColumnWidth(1.3),
        2: FlexColumnWidth(1.8),
        3: FlexColumnWidth(1),
        4: FlexColumnWidth(1),
        5: FlexColumnWidth(0.7),
      },
      children: [
        TableRow(
          decoration:
              BoxDecoration(border: Border(bottom: BorderSide(color: border))),
          children: [
            headerCell(l10n.adminUploadSettingsColumnEndpoint),
            headerCell(l10n.adminUploadSettingsColumnRole),
            headerCell(l10n.adminUploadSettingsColumnTypes),
            headerCell(l10n.adminUploadSettingsColumnMaxSize),
            headerCell(l10n.adminUploadSettingsColumnStatus),
            headerCell(''),
          ],
        ),
        for (final item in _filteredItems)
          TableRow(
            decoration:
                BoxDecoration(border: Border(bottom: BorderSide(color: border))),
            children: [
              cell(InkWell(
                onTap: () => _openEdit(item),
                child: Text(item.label,
                    style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: kPrimaryColor)),
              )),
              cell(Text(roleAccessLabel(l10n, item.roleAccess),
                  style: TextStyle(fontSize: 12.5, color: textColor))),
              cell(Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final ext in item.allowedExtensions)
                    _ExtensionChip(extension: ext),
                ],
              )),
              cell(Text(formatBytesShort(item.maxBytes),
                  style: TextStyle(fontSize: 12.5, color: textColor))),
              cell(_StatusBadge(isActive: item.isActive)),
              cell(IconButton(
                tooltip: l10n.adminUploadSettingsEdit,
                onPressed: () => _openEdit(item),
                icon: const Icon(Icons.edit_outlined, size: 18),
              )),
            ],
          ),
      ],
    );
  }
}

String roleAccessLabel(AppLocalizations l10n, String roleAccess) => switch (roleAccess) {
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

class _KpiRow extends StatelessWidget {
  final UploadEndpointSummary summary;
  final bool isLoading;

  const _KpiRow({required this.summary, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String fmt(int value) => isLoading ? '-' : value.toString();

    return MiniStatCardGrid(cards: [
      MiniStatCard(
        icon: Icons.folder_outlined,
        iconColor: kPrimaryColor,
        label: l10n.adminUploadSettingsKpiTotal,
        value: fmt(summary.total),
        valueColor: kPrimaryColor,
        subtitle: l10n.adminUploadSettingsKpiTotalSubtitle,
      ),
      MiniStatCard(
        icon: Icons.shield_outlined,
        iconColor: colorInfo,
        label: l10n.adminUploadSettingsKpiAdmin,
        value: fmt(summary.admin),
        valueColor: colorInfo,
        subtitle: l10n.adminUploadSettingsKpiAdminSubtitle,
      ),
      MiniStatCard(
        icon: Icons.group_outlined,
        iconColor: colorSuccess,
        label: l10n.adminUploadSettingsKpiUser,
        value: fmt(summary.user),
        valueColor: colorSuccess,
        subtitle: l10n.adminUploadSettingsKpiUserSubtitle,
      ),
      MiniStatCard(
        icon: Icons.rule_outlined,
        iconColor: colorWarning,
        label: l10n.adminUploadSettingsKpiActive,
        value: fmt(summary.activeRules),
        valueColor: colorWarning,
        subtitle: l10n.adminUploadSettingsKpiActiveSubtitle,
      ),
    ]);
  }
}

class _SegmentedTabBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  final List<String> labels;

  const _SegmentedTabBar({
    required this.index,
    required this.onChanged,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: DashboardColors.cardBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: DashboardColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < labels.length; i++)
              _SegmentButton(
                key: ValueKey('upload-settings-tab-$i'),
                label: labels[i],
                selected: i == index,
                onTap: () => onChanged(i),
              ),
          ],
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = selected ? Colors.white : DashboardColors.textSecondary;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? kPrimaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w700, color: textColor)),
      ),
    );
  }
}

class _ExtensionChip extends StatelessWidget {
  final String extension;

  const _ExtensionChip({required this.extension});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: kSecondaryColor.withAlpha(25),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(extension.toUpperCase(),
          style: const TextStyle(
              fontSize: 10.5, fontWeight: FontWeight.w700, color: kSecondaryColor)),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isActive;

  const _StatusBadge({required this.isActive});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = isActive ? colorSuccess : colorDanger;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
          isActive
              ? l10n.adminUploadSettingsActive
              : l10n.adminUploadSettingsInactive,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
    );
  }
}

class _GeneralRulesPanel extends StatelessWidget {
  final UploadEndpointConstraints constraints;

  const _GeneralRulesPanel({required this.constraints});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor = DashboardColors.textPrimary;
    final mutedColor = DashboardColors.textSecondary;

    Widget item(IconData icon, String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: colorSuccess),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(text,
                      style: TextStyle(fontSize: 13.5, color: textColor, height: 1.4))),
            ],
          ),
        );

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
          Text(l10n.adminUploadSettingsGeneralTitle,
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, color: textColor)),
          const SizedBox(height: 4),
          Text(l10n.adminUploadSettingsGeneralSubtitle,
              style: TextStyle(fontSize: 12.5, color: mutedColor)),
          const SizedBox(height: 12),
          item(Icons.straighten_outlined,
              l10n.adminUploadSettingsGeneralCeiling(
                  formatBytesShort(constraints.globalMaxBytes))),
          item(Icons.verified_user_outlined,
              l10n.adminUploadSettingsGeneralFormats(
                  constraints.supportedExtensions.map((e) => e.toUpperCase()).join('/'))),
          item(Icons.shuffle_outlined, l10n.adminUploadSettingsGeneralRandomName),
          item(Icons.fact_check_outlined, l10n.adminUploadSettingsGeneralMagicNumber),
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
  late final Set<String> _selectedExtensions = widget.item.allowedExtensions.toSet();
  late bool _isActive = widget.item.isActive;
  late final _maxMbCtr = TextEditingController(
      text: (widget.item.maxBytes / (1024 * 1024)).toStringAsFixed(2));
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
          context: context, content: l10n.adminUploadSettingsSaveSuccess);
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
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF102044);
    final mutedColor = isDark ? Colors.white60 : const Color(0xFF71809D);
    final maxMb = widget.constraints.globalMaxBytes / (1024 * 1024);
    final minMb = widget.constraints.globalMinBytes / (1024 * 1024);

    return Dialog(
      backgroundColor: isDark ? const Color(0xFF14162A) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 480,
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 0),
              child: Row(children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.item.label,
                          style: TextStyle(
                              color: textColor,
                              fontSize: 18,
                              fontWeight: FontWeight.w800)),
                      if (widget.item.description != null)
                        Text(widget.item.description!,
                            style: TextStyle(color: mutedColor, fontSize: 12.5)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  icon: Icon(Icons.close, color: textColor),
                ),
              ]),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.adminUploadSettingsRoleUsedBy(
                        roleAccessLabel(l10n, widget.item.roleAccess))),
                    const SizedBox(height: 16),
                    Text(l10n.adminUploadSettingsColumnTypes,
                        style: TextStyle(
                            color: textColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final ext in widget.constraints.supportedExtensions)
                          FilterChip(
                            key: ValueKey('ext-chip-$ext'),
                            label: Text(ext.toUpperCase()),
                            selected: _selectedExtensions.contains(ext),
                            onSelected: (selected) => setState(() {
                              if (selected) {
                                _selectedExtensions.add(ext);
                              } else {
                                _selectedExtensions.remove(ext);
                              }
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(l10n.adminUploadSettingsColumnMaxSize,
                        style: TextStyle(
                            color: textColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _maxMbCtr,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        isDense: true,
                        suffixText: 'MB',
                        helperText: l10n.adminUploadSettingsMaxSizeHint(
                            minMb.toStringAsFixed(2), maxMb.toStringAsFixed(0)),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _isActive,
                      activeThumbColor: kPrimaryColor,
                      title: Text(l10n.adminUploadSettingsActiveLabel,
                          style: TextStyle(color: textColor, fontSize: 13.5)),
                      subtitle: Text(l10n.adminUploadSettingsActiveHint,
                          style: TextStyle(color: mutedColor, fontSize: 12)),
                      onChanged: (v) => setState(() => _isActive = v),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(_error!, style: const TextStyle(color: colorDanger, fontSize: 12.5)),
                    ],
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                        _isSaving ? null : () => Navigator.of(context).pop(false),
                    child: Text(l10n.bugReportCancelButton),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _isSaving ? null : _save,
                    style: FilledButton.styleFrom(backgroundColor: kPrimaryColor),
                    child: _isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : Text(l10n.adminBugReportsSave),
                  ),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
