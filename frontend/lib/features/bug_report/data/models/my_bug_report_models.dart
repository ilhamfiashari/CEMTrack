/// Model untuk tab "Tracking Laporan" (laporan milik pengguna sendiri) -
/// diparse langsung dari Map JSON, sama seperti pola di modul
/// admin/bug_reports. Lihat BugReportController::myReports() di backend.
class MyBugReportEntity {
  final int id;
  final String? reportCode;
  final String type;
  final String category;
  final String page;
  final String title;
  final String description;
  final String? screenshot;
  final String status;
  final String? adminNote;
  final DateTime? adminNoteAt;
  final DateTime? createdAt;

  const MyBugReportEntity({
    required this.id,
    this.reportCode,
    required this.type,
    required this.category,
    required this.page,
    required this.title,
    required this.description,
    this.screenshot,
    required this.status,
    this.adminNote,
    this.adminNoteAt,
    this.createdAt,
  });

  factory MyBugReportEntity.fromJson(Map<String, dynamic> json) =>
      MyBugReportEntity(
        id: (json['id'] as num).toInt(),
        reportCode: json['report_code'] as String?,
        type: json['type'] as String? ?? 'bug',
        category: json['category'] as String? ?? '-',
        page: json['page'] as String? ?? '-',
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        screenshot: json['screenshot'] as String?,
        status: json['status'] as String? ?? 'new',
        adminNote: json['admin_note'] as String?,
        adminNoteAt: json['admin_note_at'] != null
            ? DateTime.tryParse(json['admin_note_at'] as String)
            : null,
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'] as String)
            : null,
      );
}

class MyBugReportSummary {
  final int total;
  final int inProgress;
  final int done;

  const MyBugReportSummary(
      {required this.total, required this.inProgress, required this.done});

  factory MyBugReportSummary.empty() =>
      const MyBugReportSummary(total: 0, inProgress: 0, done: 0);

  factory MyBugReportSummary.fromJson(Map<String, dynamic> json) =>
      MyBugReportSummary(
        total: (json['total'] as num?)?.toInt() ?? 0,
        inProgress: (json['in_progress'] as num?)?.toInt() ?? 0,
        done: (json['done'] as num?)?.toInt() ?? 0,
      );
}

class MyBugReportPageEntity {
  final List<MyBugReportEntity> items;
  final int currentPage;
  final int lastPage;
  final MyBugReportSummary summary;

  const MyBugReportPageEntity({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.summary,
  });

  factory MyBugReportPageEntity.empty() => MyBugReportPageEntity(
        items: const [],
        currentPage: 1,
        lastPage: 1,
        summary: MyBugReportSummary.empty(),
      );

  factory MyBugReportPageEntity.fromJson(Map<String, dynamic> json) {
    final items = (json['data'] as List? ?? [])
        .map((e) =>
            MyBugReportEntity.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final pagination =
        Map<String, dynamic>.from(json['pagination'] as Map? ?? const {});
    return MyBugReportPageEntity(
      items: items,
      currentPage: (pagination['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (pagination['last_page'] as num?)?.toInt() ?? 1,
      summary: MyBugReportSummary.fromJson(
          Map<String, dynamic>.from(json['summary'] as Map? ?? const {})),
    );
  }
}
