import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_page_header.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../data/models/admin_bug_report_models.dart';
import 'admin_bug_report_pdf_exporter.dart';

/// Halaman admin "Rekap Laporan Bug & Fitur" - dibuka dari Pengaturan >
/// Data Aplikasi (lihat AdminSettingsWidget). Membaca/mengubah baris yang
/// ditulis pengguna lewat BugReportDialog (lihat
/// backend/app/Http/Controllers/Api/AdminBugReportController.php).
class AdminBugReportsScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const AdminBugReportsScreen({super.key, this.onBack});

  @override
  State<AdminBugReportsScreen> createState() => _AdminBugReportsScreenState();
}

class _AdminBugReportsScreenState extends State<AdminBugReportsScreen> {
  static const double _wideBreakpoint = 1000;

  int _tabIndex = 0;
  AdminBugReportStatsEntity _stats = AdminBugReportStatsEntity.empty();
  bool _loadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _loadingStats = true);
    try {
      final response =
          await sl<DioClient>().get(endpoint: '/admin/bug-reports/stats');
      if (!mounted) return;
      setState(() {
        _stats = AdminBugReportStatsEntity.fromJson(
            Map<String, dynamic>.from(response as Map));
        _loadingStats = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingStats = false);
    }
  }

  String? _typeForTab(int index) => switch (index) {
        1 => 'bug',
        2 => 'feature',
        _ => null,
      };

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
                    title: l10n.adminBugReportsTitle,
                    subtitle: l10n.adminBugReportsSubtitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _KpiRow(stats: _stats, isLoading: _loadingStats),
            const SizedBox(height: 18),
            _SegmentedTabBar(
              index: _tabIndex,
              onChanged: (index) => setState(() => _tabIndex = index),
              labels: [
                l10n.adminBugReportsTabAll,
                l10n.adminBugReportsTabBug,
                l10n.adminBugReportsTabFeature,
                l10n.adminBugReportsTabStats,
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(builder: (context, constraints) {
              final content = _tabIndex == 3
                  ? _StatisticsPanel(stats: _stats, isLoading: _loadingStats)
                  : _ReportsSection(
                      key: ValueKey('reports-tab-$_tabIndex'),
                      typeFilter: _typeForTab(_tabIndex),
                      onChanged: _loadStats,
                    );
              final sidebar = Column(
                children: [
                  _DonutSidebarCard(stats: _stats, isLoading: _loadingStats),
                  const SizedBox(height: 16),
                  _StatusBreakdownCard(stats: _stats, isLoading: _loadingStats),
                  const SizedBox(height: 16),
                  _RecentReportsCard(stats: _stats, isLoading: _loadingStats),
                ],
              );

              if (constraints.maxWidth < _wideBreakpoint) {
                return Column(
                  children: [content, const SizedBox(height: 18), sidebar],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: content),
                  const SizedBox(width: 16),
                  SizedBox(width: 320, child: sidebar),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

String statusLabel(AppLocalizations l10n, String status) => switch (status) {
      'new' => l10n.adminBugReportsStatusNew,
      'in_review' => l10n.adminBugReportsStatusInReview,
      'in_progress' => l10n.adminBugReportsStatusInProgress,
      'done' => l10n.adminBugReportsStatusDone,
      'backlog' => l10n.adminBugReportsStatusBacklog,
      _ => status,
    };

Color statusColor(String status) => switch (status) {
      'new' => colorInfo,
      'in_review' => colorWarning,
      'in_progress' => kPrimaryColor,
      'done' => colorSuccess,
      'backlog' => kSecondaryColor,
      _ => colorInfo,
    };

String priorityLabel(AppLocalizations l10n, String priority) =>
    switch (priority) {
      'high' => l10n.adminBugReportsPriorityHigh,
      'medium' => l10n.adminBugReportsPriorityMedium,
      'low' => l10n.adminBugReportsPriorityLow,
      _ => priority,
    };

Color priorityColor(String priority) => switch (priority) {
      'high' => colorDanger,
      'medium' => colorWarning,
      'low' => colorSuccess,
      _ => colorWarning,
    };

class _KpiRow extends StatelessWidget {
  final AdminBugReportStatsEntity stats;
  final bool isLoading;

  const _KpiRow({required this.stats, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String fmt(int value) => isLoading ? '-' : value.toString();

    return MiniStatCardGrid(cards: [
      MiniStatCard(
        icon: Icons.description_outlined,
        iconColor: kPrimaryColor,
        label: l10n.adminBugReportsKpiTotal,
        value: fmt(stats.total.count),
        valueColor: kPrimaryColor,
        trendChangePct: isLoading ? null : stats.total.changePct,
        trendLabel: l10n.adminBugReportsTrendLabel,
      ),
      MiniStatCard(
        icon: Icons.bug_report_outlined,
        iconColor: colorDanger,
        label: l10n.adminBugReportsKpiBug,
        value: fmt(stats.bug.count),
        valueColor: colorDanger,
        trendChangePct: isLoading ? null : stats.bug.changePct,
        trendLabel: l10n.adminBugReportsTrendLabel,
      ),
      MiniStatCard(
        icon: Icons.lightbulb_outline,
        iconColor: colorInfo,
        label: l10n.adminBugReportsKpiFeature,
        value: fmt(stats.feature.count),
        valueColor: colorInfo,
        trendChangePct: isLoading ? null : stats.feature.changePct,
        trendLabel: l10n.adminBugReportsTrendLabel,
      ),
      MiniStatCard(
        icon: Icons.check_circle_outline,
        iconColor: colorSuccess,
        label: l10n.adminBugReportsKpiCompleted,
        value: fmt(stats.completedThisWeek.count),
        valueColor: colorSuccess,
        trendChangePct: isLoading ? null : stats.completedThisWeek.changePct,
        trendLabel: l10n.adminBugReportsTrendLabel,
      ),
    ]);
  }
}

/// Baris pill tab kustom, sama persis dengan _SegmentedTabBar milik
/// SecurityAccessScreen (private ke berkas itu, jadi diduplikasi di sini -
/// tidak ada TabBar/TabController di seluruh codebase ini).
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
                key: ValueKey('admin-bug-reports-tab-$i'),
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

/// Filter bar + tabel berpaginasi + ekspor - satu state machine mandiri per
/// tab (dibuat ulang dari nol saat tab type berganti lewat ValueKey di
/// pemanggil), sama seperti LoginAttemptsTab di modul security.
class _ReportsSection extends StatefulWidget {
  final String? typeFilter;
  final VoidCallback onChanged;

  const _ReportsSection({super.key, this.typeFilter, required this.onChanged});

  @override
  State<_ReportsSection> createState() => _ReportsSectionState();
}

class _ReportsSectionState extends State<_ReportsSection> {
  bool _isLoading = true;
  bool _hasError = false;
  bool _isExporting = false;
  AdminBugReportPageEntity _page = AdminBugReportPageEntity.empty();
  final _searchCtr = TextEditingController();
  Timer? _debounce;
  String? _status;
  String? _priority;
  int? _days;

  @override
  void initState() {
    super.initState();
    _load(1);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtr.dispose();
    super.dispose();
  }

  Future<void> _load(int page) async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final response = await sl<DioClient>().get(
        endpoint: '/admin/bug-reports',
        queryParameters: {
          if (widget.typeFilter != null) 'type': widget.typeFilter,
          if (_status != null) 'status': _status,
          if (_priority != null) 'priority': _priority,
          if (_days != null) 'days': _days,
          if (_searchCtr.text.trim().isNotEmpty) 'q': _searchCtr.text.trim(),
          'page': page,
        },
      );
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _page = AdminBugReportPageEntity.fromJson(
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

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => _load(1));
  }

  Future<void> _openDetail(AdminBugReportEntity report) async {
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => _ReportDetailDialog(report: report),
    );
    if (updated == true) {
      _load(_page.currentPage);
      widget.onChanged();
    }
  }

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isExporting = true);
    final success = await AdminBugReportPdfExporter.export(
      l10n: l10n,
      typeFilter: widget.typeFilter,
      status: _status,
      priority: _priority,
      days: _days,
      query: _searchCtr.text.trim().isEmpty ? null : _searchCtr.text.trim(),
    );
    if (!mounted) return;
    setState(() => _isExporting = false);
    if (!success) {
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.adminBugReportsExportFailed,
        bgColor: colorDanger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: l10n.adminBugReportsSearchHint,
                    prefixIcon: const Icon(Icons.search, size: 18),
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              _FilterDropdown<String?>(
                value: _status,
                hint: l10n.adminBugReportsFilterStatus,
                items: [
                  DropdownMenuItem(
                      value: null, child: Text(l10n.adminBugReportsFilterAll)),
                  for (final s in const [
                    'new',
                    'in_review',
                    'in_progress',
                    'done',
                    'backlog'
                  ])
                    DropdownMenuItem(value: s, child: Text(statusLabel(l10n, s))),
                ],
                onChanged: (v) {
                  setState(() => _status = v);
                  _load(1);
                },
              ),
              _FilterDropdown<String?>(
                value: _priority,
                hint: l10n.adminBugReportsFilterPriority,
                items: [
                  DropdownMenuItem(
                      value: null, child: Text(l10n.adminBugReportsFilterAll)),
                  for (final p in const ['high', 'medium', 'low'])
                    DropdownMenuItem(
                        value: p, child: Text(priorityLabel(l10n, p))),
                ],
                onChanged: (v) {
                  setState(() => _priority = v);
                  _load(1);
                },
              ),
              _FilterDropdown<int?>(
                value: _days,
                hint: l10n.adminBugReportsFilterPeriod,
                items: [
                  DropdownMenuItem(
                      value: null, child: Text(l10n.adminBugReportsFilterAll)),
                  DropdownMenuItem(
                      value: 7, child: Text(l10n.adminBugReportsPeriod7)),
                  DropdownMenuItem(
                      value: 30, child: Text(l10n.adminBugReportsPeriod30)),
                  DropdownMenuItem(
                      value: 90, child: Text(l10n.adminBugReportsPeriod90)),
                ],
                onChanged: (v) {
                  setState(() => _days = v);
                  _load(1);
                },
              ),
              FilledButton.icon(
                onPressed: _isExporting ? null : _export,
                style: FilledButton.styleFrom(backgroundColor: kPrimaryColor),
                icon: _isExporting
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.download_rounded, size: 16),
                label: Text(l10n.adminBugReportsExport),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(l10n.adminBugReportsListTitle(_page.total),
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w800, color: textColor)),
          const SizedBox(height: 12),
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
                TextButton(
                    onPressed: () => _load(_page.currentPage),
                    child: Text(l10n.activityHistoryRetry)),
              ]),
            )
          else if (_page.items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Center(
                  child: Text(l10n.activityHistoryEmpty,
                      style: TextStyle(color: mutedColor))),
            )
          else
            LayoutBuilder(builder: (context, constraints) {
              final table = _buildTable(context, l10n);
              if (constraints.maxWidth >= 720) return table;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: 720, child: table),
              );
            }),
          if (_page.lastPage > 1) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _page.currentPage > 1
                      ? () => _load(_page.currentPage - 1)
                      : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(l10n.adminPageOfShort(_page.currentPage, _page.lastPage),
                    style: TextStyle(fontSize: 12, color: mutedColor)),
                IconButton(
                  onPressed: _page.currentPage < _page.lastPage
                      ? () => _load(_page.currentPage + 1)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTable(BuildContext context, AppLocalizations l10n) {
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
        0: FlexColumnWidth(2.2),
        1: FlexColumnWidth(1.6),
        2: FlexColumnWidth(1.4),
        3: FlexColumnWidth(1.3),
        4: FlexColumnWidth(1.3),
        5: FlexColumnWidth(1.6),
      },
      children: [
        TableRow(
          decoration:
              BoxDecoration(border: Border(bottom: BorderSide(color: border))),
          children: [
            headerCell(l10n.adminBugReportsColumnTitle),
            headerCell(l10n.adminBugReportsColumnType),
            headerCell(l10n.adminBugReportsColumnStatus),
            headerCell(l10n.adminBugReportsColumnPriority),
            headerCell(l10n.adminBugReportsColumnReporter),
            headerCell(l10n.adminBugReportsColumnDate),
          ],
        ),
        for (final report in _page.items)
          TableRow(
            decoration:
                BoxDecoration(border: Border(bottom: BorderSide(color: border))),
            children: [
              cell(InkWell(
                onTap: () => _openDetail(report),
                child: Text(report.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: kPrimaryColor)),
              )),
              cell(_TypeBadge(type: report.type)),
              cell(_Badge(
                  label: statusLabel(l10n, report.status),
                  color: statusColor(report.status))),
              cell(_Badge(
                  label: priorityLabel(l10n, report.priority),
                  color: priorityColor(report.priority))),
              cell(Text(report.reporter?.name ?? '-',
                  style: TextStyle(fontSize: 13, color: textColor))),
              cell(Text(
                report.createdAt != null
                    ? DateFormat('d MMM yyyy').format(report.createdAt!.toLocal())
                    : '-',
                style: TextStyle(fontSize: 12.5, color: mutedColor),
              )),
            ],
          ),
      ],
    );
  }
}

class _FilterDropdown<T> extends StatelessWidget {
  final T value;
  final String hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T> onChanged;

  const _FilterDropdown({
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = DashboardColors.textPrimary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: DashboardColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          hint: Text(hint, style: TextStyle(fontSize: 13, color: textColor)),
          style: TextStyle(fontSize: 13, color: textColor),
          items: items,
          onChanged: (v) {
            if (v is T) onChanged(v);
          },
        ),
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  final String type;

  const _TypeBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isBug = type == 'bug';
    final color = isBug ? colorDanger : colorInfo;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(isBug ? Icons.bug_report_outlined : Icons.lightbulb_outline,
            size: 12, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
              isBug
                  ? l10n.adminBugReportsTypeBug
                  : l10n.adminBugReportsTypeFeature,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 11.5, fontWeight: FontWeight.w700, color: color)),
        ),
      ]),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
    );
  }
}

/// Dialog detail + edit (status/prioritas) - dibuka dengan menekan judul
/// laporan di tabel. Pengirim laporan tidak pernah mengatur status/prioritas
/// sendiri (lihat BugReportController::store()), jadi ini satu-satunya
/// jalur untuk menulis kedua kolom itu.
class _ReportDetailDialog extends StatefulWidget {
  final AdminBugReportEntity report;

  const _ReportDetailDialog({required this.report});

  @override
  State<_ReportDetailDialog> createState() => _ReportDetailDialogState();
}

class _ReportDetailDialogState extends State<_ReportDetailDialog> {
  late String _status = widget.report.status;
  late String _priority = widget.report.priority;
  late final _noteCtr =
      TextEditingController(text: widget.report.adminNote ?? '');
  bool _isSaving = false;

  @override
  void dispose() {
    _noteCtr.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isSaving = true);
    try {
      await sl<DioClient>().patch(
        endpoint: '/admin/bug-reports/${widget.report.id}',
        body: {
          'status': _status,
          'priority': _priority,
          'admin_note': _noteCtr.text.trim(),
        },
      );
      if (!mounted) return;
      CommonUtils.showSnackbar(
          context: context, content: l10n.adminBugReportsUpdateSuccess);
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.adminBugReportsUpdateFailed,
        bgColor: colorDanger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF102044);
    final mutedColor = isDark ? Colors.white60 : const Color(0xFF71809D);
    final report = widget.report;
    final screenshotUrl = NetworkConsts.resolveStorageUrl(report.screenshot);

    return Dialog(
      backgroundColor: isDark ? const Color(0xFF14162A) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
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
                  child: Text(report.title,
                      style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.w800)),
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
                    Row(children: [
                      _TypeBadge(type: report.type),
                      const SizedBox(width: 8),
                      Text(report.category,
                          style: TextStyle(color: mutedColor, fontSize: 12.5)),
                      const Text(' · '),
                      Text(report.page,
                          style: TextStyle(color: mutedColor, fontSize: 12.5)),
                    ]),
                    const SizedBox(height: 12),
                    Text(report.description,
                        style: TextStyle(color: textColor, fontSize: 14, height: 1.5)),
                    if (screenshotUrl != null) ...[
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: WidgetNetworkImage(
                            imageUrl: report.screenshot, height: 160),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Text(
                      l10n.adminBugReportsReporterLine(
                        report.reporter?.name ?? '-',
                        report.createdAt != null
                            ? DateFormat('d MMM yyyy, HH:mm')
                                .format(report.createdAt!.toLocal())
                            : '-',
                      ),
                      style: TextStyle(color: mutedColor, fontSize: 12.5),
                    ),
                    const SizedBox(height: 18),
                    Text(l10n.adminBugReportsFilterStatus,
                        style: TextStyle(
                            color: textColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    _FilterDropdown<String>(
                      value: _status,
                      hint: l10n.adminBugReportsFilterStatus,
                      items: [
                        for (final s in const [
                          'new',
                          'in_review',
                          'in_progress',
                          'done',
                          'backlog'
                        ])
                          DropdownMenuItem(
                              value: s, child: Text(statusLabel(l10n, s))),
                      ],
                      onChanged: (v) => setState(() => _status = v),
                    ),
                    const SizedBox(height: 14),
                    Text(l10n.adminBugReportsFilterPriority,
                        style: TextStyle(
                            color: textColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    _FilterDropdown<String>(
                      value: _priority,
                      hint: l10n.adminBugReportsFilterPriority,
                      items: [
                        for (final p in const ['high', 'medium', 'low'])
                          DropdownMenuItem(
                              value: p, child: Text(priorityLabel(l10n, p))),
                      ],
                      onChanged: (v) => setState(() => _priority = v),
                    ),
                    const SizedBox(height: 14),
                    Text(l10n.adminBugReportsNoteLabel,
                        style: TextStyle(
                            color: textColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(l10n.adminBugReportsNoteHint,
                        style: TextStyle(color: mutedColor, fontSize: 12)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _noteCtr,
                      maxLines: 3,
                      maxLength: 2000,
                      style: TextStyle(color: textColor, fontSize: 13.5),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: l10n.adminBugReportsNotePlaceholder,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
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
                    onPressed: _isSaving
                        ? null
                        : () => Navigator.of(context).pop(false),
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

class _DonutSidebarCard extends StatefulWidget {
  final AdminBugReportStatsEntity stats;
  final bool isLoading;

  const _DonutSidebarCard({required this.stats, required this.isLoading});

  @override
  State<_DonutSidebarCard> createState() => _DonutSidebarCardState();
}

class _DonutSidebarCardState extends State<_DonutSidebarCard> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor = DashboardColors.textPrimary;
    final total = widget.stats.total.count;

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
          Text(l10n.adminBugReportsStatsSummary,
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w800, color: textColor)),
          const SizedBox(height: 12),
          if (widget.isLoading || total == 0)
            SizedBox(
                height: 140,
                child: Center(
                    child: widget.isLoading
                        ? const CircularProgressIndicator()
                        : Text(l10n.activityHistoryEmpty,
                            style: TextStyle(color: DashboardColors.textSecondary))))
          else
            AspectRatio(
              aspectRatio: 1.6,
              child: Stack(alignment: Alignment.center, children: [
                PieChart(PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 42,
                  pieTouchData: PieTouchData(touchCallback: (event, response) {
                    setState(() {
                      if (!event.isInterestedForInteractions ||
                          response == null ||
                          response.touchedSection == null) {
                        _touchedIndex = -1;
                        return;
                      }
                      _touchedIndex = response.touchedSection!.touchedSectionIndex;
                    });
                  }),
                  sections: [
                    for (var i = 0; i < widget.stats.typeBreakdown.length; i++)
                      PieChartSectionData(
                        value: widget.stats.typeBreakdown[i].count.toDouble(),
                        color: widget.stats.typeBreakdown[i].type == 'bug'
                            ? colorDanger
                            : colorInfo,
                        radius: i == _touchedIndex ? 30 : 26,
                        showTitle: false,
                      ),
                  ],
                )),
                Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('$total',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: textColor)),
                  Text(l10n.adminBugReportsKpiTotal,
                      style: TextStyle(
                          fontSize: 11, color: DashboardColors.textSecondary)),
                ]),
              ]),
            ),
          const SizedBox(height: 8),
          for (final slice in widget.stats.typeBreakdown)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                        color: slice.type == 'bug' ? colorDanger : colorInfo,
                        borderRadius: BorderRadius.circular(3))),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(
                        slice.type == 'bug'
                            ? l10n.adminBugReportsTypeBug
                            : l10n.adminBugReportsTypeFeature,
                        style: TextStyle(fontSize: 12.5, color: textColor))),
                Text('${slice.count} (${slice.pct.toStringAsFixed(0)}%)',
                    style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w700, color: textColor)),
              ]),
            ),
        ],
      ),
    );
  }
}

class _StatusBreakdownCard extends StatelessWidget {
  final AdminBugReportStatsEntity stats;
  final bool isLoading;

  const _StatusBreakdownCard({required this.stats, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor = DashboardColors.textPrimary;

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
          Text(l10n.adminBugReportsStatusBreakdown,
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w800, color: textColor)),
          const SizedBox(height: 12),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            for (final slice in stats.statusBreakdown)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(statusLabel(l10n, slice.status),
                            style: TextStyle(fontSize: 12.5, color: textColor)),
                        Text('${slice.count} (${slice.pct.toStringAsFixed(0)}%)',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: statusColor(slice.status))),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: slice.pct / 100,
                        minHeight: 6,
                        backgroundColor: DashboardColors.gridLine,
                        color: statusColor(slice.status),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class _RecentReportsCard extends StatelessWidget {
  final AdminBugReportStatsEntity stats;
  final bool isLoading;

  const _RecentReportsCard({required this.stats, required this.isLoading});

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
          Text(l10n.adminBugReportsRecent,
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w800, color: textColor)),
          const SizedBox(height: 8),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (stats.recent.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(l10n.activityHistoryEmpty,
                  style: TextStyle(color: mutedColor, fontSize: 13)),
            )
          else
            for (final item in stats.recent)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: (item.type == 'bug' ? colorDanger : colorInfo)
                            .withAlpha(30),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                          item.type == 'bug'
                              ? Icons.bug_report_outlined
                              : Icons.lightbulb_outline,
                          size: 14,
                          color: item.type == 'bug' ? colorDanger : colorInfo),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: textColor)),
                          if (item.reporterName != null)
                            Text(item.reporterName!,
                                style: TextStyle(fontSize: 12, color: mutedColor)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

/// Tab "Statistik" - versi diperbesar dari kartu donut + breakdown status
/// yang sama (ditaruh di sidebar untuk tab lain), untuk dilihat tanpa perlu
/// scroll ke kolom samping.
class _StatisticsPanel extends StatelessWidget {
  final AdminBugReportStatsEntity stats;
  final bool isLoading;

  const _StatisticsPanel({required this.stats, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final donut = _DonutSidebarCard(stats: stats, isLoading: isLoading);
      final breakdown = _StatusBreakdownCard(stats: stats, isLoading: isLoading);

      if (constraints.maxWidth < 640) {
        return Column(
            children: [donut, const SizedBox(height: 16), breakdown]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: donut),
          const SizedBox(width: 16),
          Expanded(child: breakdown),
        ],
      );
    });
  }
}
