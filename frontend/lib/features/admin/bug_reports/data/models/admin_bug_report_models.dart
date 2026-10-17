/// Model mentah untuk halaman admin "Rekap Laporan Bug & Fitur" - diparse
/// langsung dari Map JSON (bukan freezed/json_serializable) supaya tidak
/// perlu build_runner, sama seperti pola LoginAttemptEntity di modul
/// security. Lihat AdminBugReportController di backend untuk bentuk
/// responsnya.
class AdminBugReportReporter {
  final int id;
  final String name;
  final String? email;

  const AdminBugReportReporter({required this.id, required this.name, this.email});

  factory AdminBugReportReporter.fromJson(Map<String, dynamic> json) =>
      AdminBugReportReporter(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String? ?? '-',
        email: json['email'] as String?,
      );
}

class AdminBugReportEntity {
  final int id;
  final String type;
  final String category;
  final String page;
  final String title;
  final String description;
  final String? screenshot;
  final bool allowContact;
  final String status;
  final String priority;
  final String? reportCode;
  final String? adminNote;
  final AdminBugReportReporter? reporter;
  final DateTime? createdAt;

  const AdminBugReportEntity({
    required this.id,
    required this.type,
    required this.category,
    required this.page,
    required this.title,
    required this.description,
    this.screenshot,
    required this.allowContact,
    required this.status,
    required this.priority,
    this.reportCode,
    this.adminNote,
    this.reporter,
    this.createdAt,
  });

  factory AdminBugReportEntity.fromJson(Map<String, dynamic> json) =>
      AdminBugReportEntity(
        id: (json['id'] as num).toInt(),
        type: json['type'] as String? ?? 'bug',
        category: json['category'] as String? ?? '-',
        page: json['page'] as String? ?? '-',
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        screenshot: json['screenshot'] as String?,
        allowContact: json['allow_contact'] as bool? ?? false,
        status: json['status'] as String? ?? 'new',
        priority: json['priority'] as String? ?? 'medium',
        reportCode: json['report_code'] as String?,
        adminNote: json['admin_note'] as String?,
        reporter: json['reporter'] is Map
            ? AdminBugReportReporter.fromJson(
                Map<String, dynamic>.from(json['reporter'] as Map))
            : null,
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      );
}

class AdminBugReportPageEntity {
  final List<AdminBugReportEntity> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const AdminBugReportPageEntity({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  factory AdminBugReportPageEntity.empty() => const AdminBugReportPageEntity(
        items: [],
        currentPage: 1,
        lastPage: 1,
        total: 0,
      );

  factory AdminBugReportPageEntity.fromJson(Map<String, dynamic> json) {
    final items = (json['data'] as List? ?? [])
        .map((e) =>
            AdminBugReportEntity.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final pagination = Map<String, dynamic>.from(
        json['pagination'] as Map? ?? const {});
    return AdminBugReportPageEntity(
      items: items,
      currentPage: (pagination['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (pagination['last_page'] as num?)?.toInt() ?? 1,
      total: (pagination['total'] as num?)?.toInt() ?? items.length,
    );
  }
}

class AdminBugReportKpi {
  final int count;
  final double changePct;

  const AdminBugReportKpi({required this.count, required this.changePct});

  factory AdminBugReportKpi.empty() =>
      const AdminBugReportKpi(count: 0, changePct: 0);

  factory AdminBugReportKpi.fromJson(Map<String, dynamic> json) =>
      AdminBugReportKpi(
        count: (json['count'] as num?)?.toInt() ?? 0,
        changePct: (json['change_pct'] as num?)?.toDouble() ?? 0,
      );
}

class AdminBugReportTypeSlice {
  final String type;
  final int count;
  final double pct;

  const AdminBugReportTypeSlice(
      {required this.type, required this.count, required this.pct});

  factory AdminBugReportTypeSlice.fromJson(Map<String, dynamic> json) =>
      AdminBugReportTypeSlice(
        type: json['type'] as String? ?? '',
        count: (json['count'] as num?)?.toInt() ?? 0,
        pct: (json['pct'] as num?)?.toDouble() ?? 0,
      );
}

class AdminBugReportStatusSlice {
  final String status;
  final int count;
  final double pct;

  const AdminBugReportStatusSlice(
      {required this.status, required this.count, required this.pct});

  factory AdminBugReportStatusSlice.fromJson(Map<String, dynamic> json) =>
      AdminBugReportStatusSlice(
        status: json['status'] as String? ?? '',
        count: (json['count'] as num?)?.toInt() ?? 0,
        pct: (json['pct'] as num?)?.toDouble() ?? 0,
      );
}

class AdminBugReportRecentItem {
  final int id;
  final String title;
  final String type;
  final String? reporterName;
  final DateTime? createdAt;

  const AdminBugReportRecentItem({
    required this.id,
    required this.title,
    required this.type,
    this.reporterName,
    this.createdAt,
  });

  factory AdminBugReportRecentItem.fromJson(Map<String, dynamic> json) =>
      AdminBugReportRecentItem(
        id: (json['id'] as num).toInt(),
        title: json['title'] as String? ?? '',
        type: json['type'] as String? ?? 'bug',
        reporterName: json['reporter_name'] as String?,
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      );
}

class AdminBugReportStatsEntity {
  final AdminBugReportKpi total;
  final AdminBugReportKpi bug;
  final AdminBugReportKpi feature;
  final AdminBugReportKpi completedThisWeek;
  final List<AdminBugReportTypeSlice> typeBreakdown;
  final List<AdminBugReportStatusSlice> statusBreakdown;
  final List<AdminBugReportRecentItem> recent;

  const AdminBugReportStatsEntity({
    required this.total,
    required this.bug,
    required this.feature,
    required this.completedThisWeek,
    required this.typeBreakdown,
    required this.statusBreakdown,
    required this.recent,
  });

  factory AdminBugReportStatsEntity.empty() => AdminBugReportStatsEntity(
        total: AdminBugReportKpi.empty(),
        bug: AdminBugReportKpi.empty(),
        feature: AdminBugReportKpi.empty(),
        completedThisWeek: AdminBugReportKpi.empty(),
        typeBreakdown: const [],
        statusBreakdown: const [],
        recent: const [],
      );

  factory AdminBugReportStatsEntity.fromJson(Map<String, dynamic> json) {
    final data = Map<String, dynamic>.from(json['data'] as Map? ?? const {});
    return AdminBugReportStatsEntity(
      total: AdminBugReportKpi.fromJson(
          Map<String, dynamic>.from(data['total'] as Map? ?? const {})),
      bug: AdminBugReportKpi.fromJson(
          Map<String, dynamic>.from(data['bug'] as Map? ?? const {})),
      feature: AdminBugReportKpi.fromJson(
          Map<String, dynamic>.from(data['feature'] as Map? ?? const {})),
      completedThisWeek: AdminBugReportKpi.fromJson(Map<String, dynamic>.from(
          data['completed_this_week'] as Map? ?? const {})),
      typeBreakdown: (data['type_breakdown'] as List? ?? [])
          .map((e) => AdminBugReportTypeSlice.fromJson(
              Map<String, dynamic>.from(e as Map)))
          .toList(),
      statusBreakdown: (data['status_breakdown'] as List? ?? [])
          .map((e) => AdminBugReportStatusSlice.fromJson(
              Map<String, dynamic>.from(e as Map)))
          .toList(),
      recent: (data['recent'] as List? ?? [])
          .map((e) => AdminBugReportRecentItem.fromJson(
              Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}
