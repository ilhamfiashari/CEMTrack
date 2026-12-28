import 'dart:async';

import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_sub_page.dart';
import 'package:smart_emission_tracker/features/bug_report/presentation/bug_report_labels.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../data/models/admin_bug_report_models.dart';
import 'admin_bug_report_pdf_exporter.dart';

/// Halaman admin "Rekap Laporan Bug & Fitur", dibuka dari Pengaturan >
/// Data Aplikasi. Isinya ditulis pengguna lewat BugReportDialog (lihat
/// backend/app/Http/Controllers/Api/AdminBugReportController.php).
class AdminBugReportsScreen extends StatefulWidget {
  const AdminBugReportsScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<AdminBugReportsScreen> createState() => _AdminBugReportsScreenState();
}

class _AdminBugReportsScreenState extends State<AdminBugReportsScreen> {
  static const _wideBreakpoint = 1000.0;
  static const _types = [null, 'bug', 'feature'];

  int _tab = 0;
  AdminBugReportStatsEntity _stats = AdminBugReportStatsEntity.empty();
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final response = await sl<DioClient>().get(
        endpoint: '/admin/bug-reports/stats',
      );
      if (!mounted) return;
      setState(() {
        _stats = AdminBugReportStatsEntity.fromJson(
          Map<String, dynamic>.from(response as Map),
        );
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdminSubPage(
      title: l10n.adminBugReportsTitle,
      subtitle: l10n.adminBugReportsSubtitle,
      onBack: widget.onBack,
      children: [
        _kpis(l10n),
        const SizedBox(height: 18),
        AppTabs(
          keyPrefix: 'admin-bug-reports-tab',
          index: _tab,
          onChanged: (index) => setState(() => _tab = index),
          labels: [
            l10n.adminBugReportsTabAll,
            l10n.adminBugReportsTabBug,
            l10n.adminBugReportsTabFeature,
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final reports = _ReportsPanel(
              key: ValueKey('reports-tab-$_tab'),
              type: _types[_tab],
              onChanged: _loadStats,
            );
            final aside = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _statusBreakdown(l10n),
                const SizedBox(height: 16),
                _recentReports(l10n),
              ],
            );
            if (constraints.maxWidth < _wideBreakpoint) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [reports, const SizedBox(height: 16), aside],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: reports),
                const SizedBox(width: 16),
                SizedBox(width: 320, child: aside),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _kpis(AppLocalizations l10n) {
    final known = !_isLoading && !_hasError;
    MiniStatCard card(
      DuotoneIconData icon,
      String label,
      AdminBugReportKpi kpi, {
      bool goodWhenUp = true,
    }) => MiniStatCard(
      icon: icon,
      label: label,
      value: known ? '${kpi.count}' : '–',
      trendChangePct: known ? kpi.changePct : null,
      trendGoodWhenUp: goodWhenUp,
      trendLabel: l10n.adminBugReportsTrendLabel,
    );
    return MiniStatCardGrid(
      cards: [
        card(
          AppDuotone.chatCircleDots,
          l10n.adminBugReportsKpiTotal,
          _stats.total,
          goodWhenUp: false,
        ),
        card(
          AppDuotone.bugBeetle,
          l10n.adminBugReportsKpiBug,
          _stats.bug,
          goodWhenUp: false,
        ),
        card(
          AppDuotone.lightbulbFilament,
          l10n.adminBugReportsKpiFeature,
          _stats.feature,
        ),
        card(
          AppDuotone.checkCircle,
          l10n.adminBugReportsKpiCompleted,
          _stats.completedThisWeek,
        ),
      ],
    );
  }

  Widget _statusBreakdown(AppLocalizations l10n) {
    final p = AppPalette.of(context);
    return AppPanel(
      icon: AppDuotone.listChecks,
      title: l10n.adminBugReportsStatusBreakdown,
      child: AppListBody(
        isLoading: _isLoading,
        hasError: _hasError,
        isEmpty: _stats.total.count == 0,
        onRetry: _loadStats,
        child: Column(
          children: [
            for (final (i, slice) in _stats.statusBreakdown.indexed) ...[
              if (i > 0) const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: AppStatus(
                      label: statusLabel(l10n, slice.status),
                      color: statusColor(p, slice.status),
                    ),
                  ),
                  Text(
                    '${slice.count}',
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      fontFeatures: AppPalette.figures,
                    ),
                  ),
                  SizedBox(
                    width: 48,
                    child: Text(
                      '${slice.pct.toStringAsFixed(0)}%',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: p.inkSoft,
                        fontSize: 13,
                        fontFeatures: AppPalette.figures,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: slice.pct / 100,
                  minHeight: 4,
                  backgroundColor: p.sunken,
                  color: p.accent,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _recentReports(AppLocalizations l10n) {
    final p = AppPalette.of(context);
    return AppPanel(
      icon: AppDuotone.clockCounterClockwise,
      title: l10n.adminBugReportsRecent,
      child: AppListBody(
        isLoading: _isLoading,
        hasError: _hasError,
        isEmpty: _stats.recent.isEmpty,
        onRetry: _loadStats,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, item) in _stats.recent.indexed) ...[
              if (i > 0) const Divider(height: 21),
              Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                [
                  bugReportTypeLabel(l10n, item.type),
                  ?item.reporterName,
                ].join(' · '),
                style: TextStyle(color: p.inkSoft, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Saringan, tabel berhalaman, dan ekspor untuk satu jenis laporan; dibuat
/// ulang saat tab berganti lewat ValueKey di pemanggil.
class _ReportsPanel extends StatefulWidget {
  const _ReportsPanel({super.key, this.type, required this.onChanged});

  final String? type;
  final VoidCallback onChanged;

  @override
  State<_ReportsPanel> createState() => _ReportsPanelState();
}

class _ReportsPanelState extends State<_ReportsPanel> {
  final _search = TextEditingController();
  Timer? _debounce;
  bool _isLoading = true;
  bool _hasError = false;
  bool _isExporting = false;
  AdminBugReportPageEntity _page = AdminBugReportPageEntity.empty();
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
    _search.dispose();
    super.dispose();
  }

  String? get _query =>
      _search.text.trim().isEmpty ? null : _search.text.trim();

  Future<void> _load(int page) async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final response = await sl<DioClient>().get(
        endpoint: '/admin/bug-reports',
        queryParameters: {
          'type': ?widget.type,
          'status': ?_status,
          'priority': ?_priority,
          'days': ?_days,
          'q': ?_query,
          'page': page,
        },
      );
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _page = AdminBugReportPageEntity.fromJson(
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

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => _load(1));
  }

  Future<void> _openDetail(AdminBugReportEntity report) async {
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => _ReportDetailDialog(report: report),
    );
    if (updated != true || !mounted) return;
    _load(_page.currentPage);
    widget.onChanged();
  }

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isExporting = true);
    final success = await AdminBugReportPdfExporter.export(
      l10n: l10n,
      typeFilter: widget.type,
      status: _status,
      priority: _priority,
      days: _days,
      query: _query,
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
    final p = AppPalette.of(context);

    AppSelect<T?> filter<T>(
      String name,
      T? selected,
      Map<T, String> options,
      ValueChanged<T?> onChanged,
    ) => AppSelect<T?>(
      options: {null: '$name: ${l10n.adminBugReportsFilterAll}', ...options},
      selected: selected,
      onChanged: (value) {
        onChanged(value);
        _load(1);
      },
    );

    return AppPanel(
      title: l10n.adminBugReportsListTitle(_page.total),
      trailing: OutlinedButton.icon(
        onPressed: _isExporting ? null : _export,
        icon: _isExporting
            ? const SizedBox.square(
                dimension: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(AppIcons.downloadSimple, size: 16),
        label: Text(l10n.adminBugReportsExport),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSearchField(
            controller: _search,
            hint: l10n.adminBugReportsSearchHint,
            onChanged: _onSearchChanged,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              filter(l10n.adminBugReportsFilterStatus, _status, {
                for (final status in bugReportStatuses)
                  status: statusLabel(l10n, status),
              }, (value) => _status = value),
              filter(l10n.adminBugReportsFilterPriority, _priority, {
                for (final priority in bugReportPriorities)
                  priority: priorityLabel(l10n, priority),
              }, (value) => _priority = value),
              filter(l10n.adminBugReportsFilterPeriod, _days, {
                7: l10n.adminBugReportsPeriod7,
                30: l10n.adminBugReportsPeriod30,
                90: l10n.adminBugReportsPeriod90,
              }, (value) => _days = value),
            ],
          ),
          const SizedBox(height: 14),
          AppListBody(
            isLoading: _isLoading,
            hasError: _hasError,
            isEmpty: _page.items.isEmpty,
            onRetry: () => _load(_page.currentPage),
            child: AppTable(
              minWidth: 760,
              columns: [
                AppColumn(l10n.adminBugReportsColumnTitle, flex: 5),
                AppColumn(l10n.adminBugReportsColumnType, width: 92),
                AppColumn(l10n.adminBugReportsColumnStatus, width: 92),
                AppColumn(l10n.adminBugReportsColumnPriority, width: 84),
                AppColumn(l10n.adminBugReportsColumnReporter, flex: 3),
                AppColumn(l10n.adminBugReportsColumnDate, width: 96),
              ],
              rows: [
                for (final report in _page.items)
                  AppTableRow([
                    report.title,
                    bugReportTypeLabel(l10n, report.type),
                    AppStatus(
                      label: statusLabel(l10n, report.status),
                      color: statusColor(p, report.status),
                    ),
                    AppStatus(
                      label: priorityLabel(l10n, report.priority),
                      color: priorityColor(p, report.priority),
                    ),
                    report.reporter?.name ?? '-',
                    report.createdAt == null
                        ? '-'
                        : DateFormat(
                            'd MMM yyyy',
                          ).format(report.createdAt!.toLocal()),
                  ], onTap: () => _openDetail(report)),
              ],
            ),
          ),
          if (_page.lastPage > 1)
            AppPager(
              page: _page.currentPage,
              lastPage: _page.lastPage,
              onChanged: _load,
            ),
        ],
      ),
    );
  }
}

/// Detail laporan beserta status, prioritas, dan catatan untuk pelapornya;
/// ketiganya hanya bisa ditulis admin.
class _ReportDetailDialog extends StatefulWidget {
  const _ReportDetailDialog({required this.report});

  final AdminBugReportEntity report;

  @override
  State<_ReportDetailDialog> createState() => _ReportDetailDialogState();
}

class _ReportDetailDialogState extends State<_ReportDetailDialog> {
  late String _status = widget.report.status;
  late String _priority = widget.report.priority;
  late final _note = TextEditingController(text: widget.report.adminNote);
  bool _isSaving = false;

  @override
  void dispose() {
    _note.dispose();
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
          'admin_note': _note.text.trim(),
        },
      );
      if (!mounted) return;
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.adminBugReportsUpdateSuccess,
      );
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
    final p = AppPalette.of(context);
    final report = widget.report;
    final sentAt = report.createdAt;

    return AppDialog(
      title: report.title,
      subtitle: l10n.adminBugReportsReporterLine(
        report.reporter?.name ?? '-',
        sentAt == null
            ? '-'
            : DateFormat('d MMM yyyy, HH:mm').format(sentAt.toLocal()),
      ),
      maxWidth: 560,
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
          Text(
            report.description,
            style: TextStyle(color: p.ink, fontSize: 14, height: 1.55),
          ),
          if (NetworkConsts.resolveStorageUrl(report.screenshot) != null) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppPalette.controlRadius),
              child: WidgetNetworkImage(
                imageUrl: report.screenshot,
                height: 180,
              ),
            ),
          ],
          const SizedBox(height: 12),
          AppDetailList(
            items: {
              l10n.adminBugReportsColumnType: bugReportTypeLabel(
                l10n,
                report.type,
              ),
              l10n.bugReportCategoryLabel:
                  bugReportCategories(l10n, report.type)[report.category] ??
                  report.category,
              l10n.bugReportPageLabel:
                  bugReportPages(l10n)[report.page] ?? report.page,
            },
          ),
          const Divider(),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: AppField(
                  label: l10n.adminBugReportsFilterStatus,
                  child: AppSelectField<String>(
                    options: {
                      for (final status in bugReportStatuses)
                        status: statusLabel(l10n, status),
                    },
                    selected: _status,
                    onChanged: (value) =>
                        setState(() => _status = value ?? _status),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: AppField(
                  label: l10n.adminBugReportsFilterPriority,
                  child: AppSelectField<String>(
                    options: {
                      for (final priority in bugReportPriorities)
                        priority: priorityLabel(l10n, priority),
                    },
                    selected: _priority,
                    onChanged: (value) =>
                        setState(() => _priority = value ?? _priority),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          AppField(
            label: l10n.adminBugReportsNoteLabel,
            note: l10n.adminBugReportsNoteHint,
            child: TextField(
              controller: _note,
              minLines: 3,
              maxLines: 6,
              maxLength: 2000,
              style: TextStyle(color: p.ink, fontSize: 14),
              decoration: appInputDecoration(
                context,
                hint: l10n.adminBugReportsNotePlaceholder,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
