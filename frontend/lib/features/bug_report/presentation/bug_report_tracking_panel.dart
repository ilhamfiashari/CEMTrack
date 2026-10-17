import 'dart:async';

import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/features/admin/bug_reports/presentation/admin_bug_reports_screen.dart'
    show statusLabel, statusColor;
import 'package:smart_emission_tracker/imports.dart';

import '../data/models/my_bug_report_models.dart';

/// Tab "Tracking Laporan" di dalam BugReportDialog - daftar + detail laporan
/// MILIK PENGGUNA SENDIRI (lihat BugReportController::myReports()).
///
/// Label/warna status (statusLabel/statusColor) diimpor langsung dari layar
/// admin (admin_bug_reports_screen.dart) - BUKAN diduplikasi di sini -
/// supaya status yang dilihat pengguna selalu sama persis dengan yang
/// dilihat admin, tidak mungkin tertinggal kalau salah satunya diubah.
class BugReportTrackingPanel extends StatefulWidget {
  const BugReportTrackingPanel({super.key});

  @override
  State<BugReportTrackingPanel> createState() =>
      _BugReportTrackingPanelState();
}

class _BugReportTrackingPanelState extends State<BugReportTrackingPanel> {
  bool _isLoading = true;
  bool _hasError = false;
  MyBugReportPageEntity _page = MyBugReportPageEntity.empty();
  String? _status;
  final _searchCtr = TextEditingController();
  Timer? _debounce;
  MyBugReportEntity? _selected;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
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
        endpoint: '/bug-reports/me',
        queryParameters: {
          if (_status != null) 'status': _status,
          if (_searchCtr.text.trim().isNotEmpty) 'q': _searchCtr.text.trim(),
        },
      );
      if (!mounted) return;
      final page = MyBugReportPageEntity.fromJson(
          Map<String, dynamic>.from(response as Map));
      setState(() {
        _isLoading = false;
        _page = page;
        // Kalau laporan yang sedang dibuka terpilih masih ada di hasil
        // terbaru, sinkronkan datanya (mis. status berubah) - selain itu
        // biarkan seleksi lama supaya tidak tiba-tiba balik ke daftar kalau
        // laporannya hilang dari filter saat ini.
        if (_selected != null) {
          final match =
              page.items.where((r) => r.id == _selected!.id).firstOrNull;
          if (match != null) _selected = match;
        }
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
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF102044);
    final mutedColor = isDark ? Colors.white60 : const Color(0xFF71809D);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Expanded(
            child: _StatChip(
              icon: Icons.description_outlined,
              color: kPrimaryColor,
              label: l10n.bugReportTrackingStatTotal,
              value: _isLoading ? '-' : '${_page.summary.total}',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatChip(
              icon: Icons.autorenew_rounded,
              color: colorInfo,
              label: l10n.bugReportTrackingStatInProgress,
              value: _isLoading ? '-' : '${_page.summary.inProgress}',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatChip(
              icon: Icons.check_circle_outline,
              color: colorSuccess,
              label: l10n.bugReportTrackingStatDone,
              value: _isLoading ? '-' : '${_page.summary.done}',
            ),
          ),
        ]),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            SizedBox(
              width: 220,
              child: TextField(
                controller: _searchCtr,
                onChanged: _onSearchChanged,
                style: TextStyle(color: textColor, fontSize: 13.5),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: l10n.bugReportTrackingSearchHint,
                  hintStyle: TextStyle(color: mutedColor, fontSize: 13),
                  prefixIcon: Icon(Icons.search, size: 18, color: mutedColor),
                  contentPadding: const EdgeInsets.symmetric(
                      vertical: 12, horizontal: 10),
                  border:
                      OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(
                    color: isDark ? Colors.white24 : const Color(0xFFE4EAF3)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String?>(
                  value: _status,
                  isDense: true,
                  hint: Text(l10n.bugReportTrackingFilterAllStatus,
                      style: TextStyle(fontSize: 13, color: textColor)),
                  style: TextStyle(fontSize: 13, color: textColor),
                  items: [
                    DropdownMenuItem(
                        value: null,
                        child: Text(l10n.bugReportTrackingFilterAllStatus)),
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
                  onChanged: (v) {
                    setState(() => _status = v);
                    _load();
                  },
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_hasError)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n.activityHistoryLoadError,
                  style: TextStyle(color: mutedColor)),
              TextButton(onPressed: _load, child: Text(l10n.activityHistoryRetry)),
            ]),
          )
        else if (_page.items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text(l10n.bugReportTrackingEmpty,
                  style: TextStyle(color: mutedColor)),
            ),
          )
        else
          LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth >= 640;
            final list = _TrackingList(
              items: _page.items,
              selectedId: _selected?.id,
              onTap: (r) => setState(() => _selected = r),
            );

            if (!wide) {
              if (_selected != null) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextButton.icon(
                      onPressed: () => setState(() => _selected = null),
                      icon: const Icon(Icons.arrow_back, size: 16),
                      label: Text(l10n.bugReportTrackingBackToList),
                    ),
                    _TrackingDetail(report: _selected!),
                  ],
                );
              }
              return list;
            }

            return SizedBox(
              height: 420,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: SingleChildScrollView(child: list),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 4,
                    child: SingleChildScrollView(
                      child: _selected != null
                          ? _TrackingDetail(report: _selected!)
                          : _EmptyDetailHint(l10n: l10n),
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _StatChip({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF102044);
    final mutedColor = isDark ? Colors.white60 : const Color(0xFF71809D);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A2942) : const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark ? Colors.white12 : const Color(0xFFE4EAF3)),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: color.withAlpha(30), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: mutedColor)),
              Text(value,
                  style: TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800, color: textColor)),
            ],
          ),
        ),
      ]),
    );
  }
}

class _TrackingList extends StatelessWidget {
  final List<MyBugReportEntity> items;
  final int? selectedId;
  final ValueChanged<MyBugReportEntity> onTap;

  const _TrackingList(
      {required this.items, required this.selectedId, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final report in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _TrackingCard(
              report: report,
              selected: report.id == selectedId,
              onTap: () => onTap(report),
            ),
          ),
      ],
    );
  }
}

class _TrackingCard extends StatelessWidget {
  final MyBugReportEntity report;
  final bool selected;
  final VoidCallback onTap;

  const _TrackingCard(
      {required this.report, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF102044);
    final mutedColor = isDark ? Colors.white60 : const Color(0xFF71809D);
    final isBug = report.type == 'bug';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: selected
              ? kPrimaryColor.withAlpha(isDark ? 30 : 14)
              : (isDark ? const Color(0xFF1A2942) : Colors.white),
          border: Border.all(
            color: selected
                ? kPrimaryColor
                : (isDark ? Colors.white12 : const Color(0xFFE4EAF3)),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Wrap (bukan Row+Spacer) - di dialog sempit (mobile) kode
            // laporan + kedua badge tidak selalu cukup dalam satu baris;
            // Spacer juga tidak didukung di dalam Wrap jadi badge status
            // mengikuti alur alih-alih dipaksa rata kanan.
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (report.reportCode != null)
                  Text(report.reportCode!,
                      style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: mutedColor)),
                _MiniBadge(
                    label: isBug
                        ? l10n.adminBugReportsTypeBug
                        : l10n.adminBugReportsTypeFeature,
                    color: isBug ? colorDanger : colorInfo),
                _MiniBadge(
                    label: statusLabel(l10n, report.status),
                    color: statusColor(report.status)),
              ],
            ),
            const SizedBox(height: 8),
            Text(report.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
            const SizedBox(height: 2),
            Text(
              report.createdAt != null
                  ? l10n.bugReportTrackingSubmittedOn(
                      DateFormat('d MMM yyyy, HH:mm')
                          .format(report.createdAt!.toLocal()))
                  : '-',
              style: TextStyle(fontSize: 12, color: mutedColor),
            ),
            const SizedBox(height: 10),
            _ProgressStepper(status: report.status),
          ],
        ),
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _MiniBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }
}

/// Dikirim -> Ditinjau -> Diproses -> Selesai. "Baru"/"Backlog" dianggap
/// setara tahap 0 (baru terkirim, belum ditinjau aktif) - lihat
/// _activeIndex.
class _ProgressStepper extends StatelessWidget {
  final String status;

  const _ProgressStepper({required this.status});

  int get _activeIndex => switch (status) {
        'in_review' => 1,
        'in_progress' => 2,
        'done' => 3,
        _ => 0,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF102044);
    final mutedColor = isDark ? Colors.white60 : const Color(0xFF71809D);
    final labels = [
      l10n.bugReportTrackingStepSubmitted,
      statusLabel(l10n, 'in_review'),
      statusLabel(l10n, 'in_progress'),
      statusLabel(l10n, 'done'),
    ];
    final lineColor = isDark ? Colors.white24 : const Color(0xFFE4EAF3);

    return Column(
      children: [
        SizedBox(
          height: 18,
          child: Stack(alignment: Alignment.center, children: [
            Positioned(
              left: 9,
              right: 9,
              child: Container(height: 2, color: lineColor),
            ),
            Positioned(
              left: 9,
              right: 9,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: _activeIndex / 3,
                child: Container(height: 2, color: kPrimaryColor),
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < 4; i++)
                  Expanded(
                    child: Center(
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              i <= _activeIndex ? kPrimaryColor : lineColor,
                        ),
                        child: i < _activeIndex
                            ? const Icon(Icons.check, size: 10, color: Colors.white)
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ]),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var i = 0; i < 4; i++)
              Expanded(
                child: Center(
                  child: Text(labels[i],
                      style: TextStyle(
                          fontSize: 9.5,
                          color: i <= _activeIndex ? textColor : mutedColor)),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _EmptyDetailHint extends StatelessWidget {
  final AppLocalizations l10n;

  const _EmptyDetailHint({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final mutedColor = ThemeCubit.isDarkActive ? Colors.white60 : const Color(0xFF71809D);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Center(
        child: Text(l10n.bugReportTrackingSelectPrompt,
            textAlign: TextAlign.center,
            style: TextStyle(color: mutedColor, fontSize: 13)),
      ),
    );
  }
}

class _TrackingDetail extends StatelessWidget {
  final MyBugReportEntity report;

  const _TrackingDetail({required this.report});

  void _copyId(BuildContext context, AppLocalizations l10n) {
    if (report.reportCode == null) return;
    Clipboard.setData(ClipboardData(text: report.reportCode!));
    CommonUtils.showSnackbar(
        context: context, content: l10n.bugReportTrackingIdCopied);
  }

  void _showScreenshot(BuildContext context, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: report.screenshot != null
            ? InteractiveViewer(
                child: WidgetNetworkImage(imageUrl: report.screenshot))
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.bugReportTrackingNoAttachment),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF102044);
    final mutedColor = isDark ? Colors.white60 : const Color(0xFF71809D);
    final isBug = report.type == 'bug';

    Widget row(String label, Widget value) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(fontSize: 11.5, color: mutedColor)),
              const SizedBox(height: 3),
              value,
            ],
          ),
        );
    Widget text(String value) => Text(value,
        style: TextStyle(fontSize: 13.5, color: textColor, height: 1.4));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A2942) : const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: isDark ? Colors.white12 : const Color(0xFFE4EAF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.bugReportTrackingDetailTitle,
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w800, color: textColor)),
          const SizedBox(height: 14),
          row(
            l10n.bugReportTrackingReportId,
            Row(children: [
              text(report.reportCode ?? '-'),
              if (report.reportCode != null) ...[
                const SizedBox(width: 6),
                InkWell(
                  onTap: () => _copyId(context, l10n),
                  child: Icon(Icons.copy_rounded, size: 15, color: mutedColor),
                ),
              ],
            ]),
          ),
          row(
            l10n.bugReportCategoryLabel,
            _MiniBadge(
                label: isBug
                    ? l10n.adminBugReportsTypeBug
                    : l10n.adminBugReportsTypeFeature,
                color: isBug ? colorDanger : colorInfo),
          ),
          row(
            l10n.adminBugReportsFilterStatus,
            _MiniBadge(
                label: statusLabel(l10n, report.status),
                color: statusColor(report.status)),
          ),
          row(
              l10n.bugReportTrackingDateSubmitted,
              text(report.createdAt != null
                  ? DateFormat('d MMM yyyy, HH:mm')
                      .format(report.createdAt!.toLocal())
                  : '-')),
          row(l10n.bugReportPageLabel, text(report.page)),
          row(l10n.bugReportTitleLabel, text(report.title)),
          row(l10n.bugReportDescLabel, text(report.description)),
          if (report.adminNote != null && report.adminNote!.isNotEmpty) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorInfo.withAlpha(isDark ? 30 : 18),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colorInfo.withAlpha(60)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.info_outline, color: colorInfo, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(l10n.bugReportTrackingNoteTitle,
                          style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: textColor)),
                    ),
                  ]),
                  if (report.adminNoteAt != null) ...[
                    const SizedBox(height: 2),
                    Text(
                        DateFormat('d MMM yyyy, HH:mm')
                            .format(report.adminNoteAt!.toLocal()),
                        style: TextStyle(fontSize: 10.5, color: mutedColor)),
                  ],
                  const SizedBox(height: 6),
                  Text(report.adminNote!,
                      style: TextStyle(fontSize: 13, color: textColor, height: 1.4)),
                ],
              ),
            ),
          ],
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showScreenshot(context, l10n),
              icon: const Icon(Icons.open_in_new, size: 16),
              label: Text(l10n.bugReportTrackingViewFull),
            ),
          ),
        ],
      ),
    );
  }
}
