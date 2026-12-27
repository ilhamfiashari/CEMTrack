import 'dart:async';

import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../data/models/my_bug_report_models.dart';
import 'bug_report_labels.dart';

/// Tab "Tracking Laporan" di [BugReportDialog]: daftar dan detail laporan
/// milik pengguna sendiri (lihat BugReportController::myReports()).
class BugReportTrackingPanel extends StatefulWidget {
  const BugReportTrackingPanel({super.key});

  @override
  State<BugReportTrackingPanel> createState() => _BugReportTrackingPanelState();
}

class _BugReportTrackingPanelState extends State<BugReportTrackingPanel> {
  final _search = TextEditingController();
  Timer? _debounce;
  bool _isLoading = true;
  bool _hasError = false;
  MyBugReportPageEntity _page = MyBugReportPageEntity.empty();
  String? _status;
  MyBugReportEntity? _selected;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    final query = _search.text.trim();
    try {
      final response = await sl<DioClient>().get(
        endpoint: '/bug-reports/me',
        queryParameters: {
          if (_status != null) 'status': _status,
          if (query.isNotEmpty) 'q': query,
        },
      );
      if (!mounted) return;
      final page = MyBugReportPageEntity.fromJson(
        Map<String, dynamic>.from(response as Map),
      );
      setState(() {
        _isLoading = false;
        _page = page;
        // Laporan yang sedang dibuka ikut diperbarui; bila tersaring keluar,
        // detailnya tetap terbuka.
        _selected =
            page.items.where((r) => r.id == _selected?.id).firstOrNull ??
            _selected;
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
    _debounce = Timer(const Duration(milliseconds: 400), _load);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final summary = _page.summary;
    String count(int value) => _isLoading ? '–' : '$value';

    return LayoutBuilder(
      builder: (context, constraints) {
        final selected = _selected;
        final wide = constraints.maxWidth >= 640;
        if (!wide && selected != null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton.icon(
                onPressed: () => setState(() => _selected = null),
                icon: const Icon(Icons.arrow_back_rounded, size: 16),
                label: Text(l10n.bugReportTrackingBackToList),
              ),
              const SizedBox(height: 8),
              _TrackingDetail(report: selected),
            ],
          );
        }

        final search = AppSearchField(
          controller: _search,
          hint: l10n.bugReportTrackingSearchHint,
          onChanged: _onSearchChanged,
        );
        final filter = AppSelect<String?>(
          options: {
            null: l10n.bugReportTrackingFilterAllStatus,
            for (final status in bugReportStatuses)
              status: statusLabel(l10n, status),
          },
          selected: _status,
          onChanged: (value) {
            _status = value;
            _load();
          },
        );
        final list = AppListBody(
          isLoading: _isLoading,
          hasError: _hasError,
          isEmpty: _page.items.isEmpty,
          onRetry: _load,
          emptyText: l10n.bugReportTrackingEmpty,
          child: Column(
            children: [
              for (final (i, report) in _page.items.indexed) ...[
                if (i > 0) const Divider(),
                _TrackingRow(
                  report: report,
                  selected: wide && report.id == selected?.id,
                  onTap: () => setState(() => _selected = report),
                ),
              ],
            ],
          ),
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppFigures(
              minCellWidth: 90,
              items: [
                (
                  label: l10n.bugReportTrackingStatTotal,
                  value: count(summary.total),
                  color: null,
                ),
                (
                  label: l10n.bugReportTrackingStatInProgress,
                  value: count(summary.inProgress),
                  color: null,
                ),
                (
                  label: l10n.bugReportTrackingStatDone,
                  value: count(summary.done),
                  color: null,
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (wide)
              Row(
                children: [
                  Expanded(child: search),
                  const SizedBox(width: 10),
                  filter,
                ],
              )
            else ...[
              search,
              const SizedBox(height: 10),
              Align(alignment: Alignment.centerLeft, child: filter),
            ],
            const SizedBox(height: 10),
            if (wide)
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 280),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: list,
                        ),
                      ),
                      VerticalDivider(width: 41, color: p.line),
                      Expanded(
                        child: selected == null
                            ? AppMessage(
                                text: l10n.bugReportTrackingSelectPrompt,
                              )
                            : Align(
                                alignment: Alignment.topCenter,
                                child: _TrackingDetail(report: selected),
                              ),
                      ),
                    ],
                  ),
                ),
              )
            else
              list,
          ],
        );
      },
    );
  }
}

String _dateTime(DateTime? value) => value == null
    ? '-'
    : DateFormat('d MMM yyyy, HH:mm').format(value.toLocal());

class _TrackingRow extends StatelessWidget {
  const _TrackingRow({
    required this.report,
    required this.selected,
    required this.onTap,
  });

  final MyBugReportEntity report;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final small = TextStyle(color: p.inkSoft, fontSize: 13);
    return Material(
      color: selected ? p.accentTint : p.surface,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    if (report.reportCode != null)
                      Text(report.reportCode!, style: small),
                    Text(
                      '${bugReportTypeLabel(l10n, report.type)} · '
                      '${_dateTime(report.createdAt)}',
                      style: small,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AppStatus(
                label: statusLabel(l10n, report.status),
                color: statusColor(p, report.status),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dikirim, Ditinjau, Diproses, Selesai. "Baru" dan "Backlog" setara tahap
/// pertama: terkirim, belum ditinjau.
class _Progress extends StatelessWidget {
  const _Progress({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final reached = switch (status) {
      'in_review' => 1,
      'in_progress' => 2,
      'done' => 3,
      _ => 0,
    };
    final steps = [
      l10n.bugReportTrackingStepSubmitted,
      for (final step in ['in_review', 'in_progress', 'done'])
        statusLabel(l10n, step),
    ];
    return Row(
      children: [
        for (final (i, step) in steps.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: i <= reached ? p.accent : p.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  step,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: i <= reached ? p.ink : p.inkFaint,
                    fontSize: 12.5,
                    fontWeight: i == reached
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _TrackingDetail extends StatelessWidget {
  const _TrackingDetail({required this.report});

  final MyBugReportEntity report;

  void _copyId(BuildContext context) {
    Clipboard.setData(ClipboardData(text: report.reportCode!));
    CommonUtils.showSnackbar(
      context: context,
      content: AppLocalizations.of(context)!.bugReportTrackingIdCopied,
    );
  }

  void _showScreenshot(BuildContext context) => showDialog<void>(
    context: context,
    builder: (_) => AppDialog(
      title: report.title,
      maxWidth: 860,
      scrollable: false,
      child: InteractiveViewer(
        child: WidgetNetworkImage(
          imageUrl: report.screenshot,
          fit: BoxFit.contain,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final note = report.adminNote ?? '';
    final body = TextStyle(color: p.ink, fontSize: 14, height: 1.5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.bugReportTrackingDetailTitle,
                style: appPanelTitleStyle(p),
              ),
            ),
            if (report.reportCode != null)
              IconButton(
                onPressed: () => _copyId(context),
                tooltip: MaterialLocalizations.of(context).copyButtonLabel,
                icon: Icon(Icons.copy_rounded, size: 17, color: p.inkSoft),
              ),
          ],
        ),
        const SizedBox(height: 10),
        _Progress(status: report.status),
        const SizedBox(height: 10),
        AppDetailList(
          items: {
            l10n.bugReportTrackingReportId: report.reportCode ?? '-',
            l10n.adminBugReportsFilterStatus: statusLabel(l10n, report.status),
            l10n.adminBugReportsColumnType: bugReportTypeLabel(
              l10n,
              report.type,
            ),
            l10n.bugReportPageLabel:
                bugReportPages(l10n)[report.page] ?? report.page,
            l10n.bugReportTrackingDateSubmitted: _dateTime(report.createdAt),
          },
        ),
        const Divider(),
        const SizedBox(height: 12),
        Text(report.title, style: body.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(report.description, style: body),
        if (note.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.sunken,
              borderRadius: BorderRadius.circular(AppPalette.controlRadius),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.bugReportTrackingNoteTitle,
                  style: body.copyWith(fontWeight: FontWeight.w600),
                ),
                if (report.adminNoteAt != null)
                  Text(
                    _dateTime(report.adminNoteAt),
                    style: TextStyle(color: p.inkSoft, fontSize: 12.5),
                  ),
                const SizedBox(height: 6),
                Text(note, style: body),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        if (report.screenshot == null)
          Text(
            l10n.bugReportTrackingNoAttachment,
            style: TextStyle(color: p.inkFaint, fontSize: 13),
          )
        else
          OutlinedButton(
            onPressed: () => _showScreenshot(context),
            child: Text(l10n.bugReportViewScreenshot),
          ),
      ],
    );
  }
}
