import 'package:smart_emission_tracker/imports.dart';

/// Kode laporan yang dipakai backend beserta labelnya; satu sumber untuk
/// formulir, daftar milik pengguna, dan rekap admin.
const bugReportStatuses = [
  'new',
  'in_review',
  'in_progress',
  'done',
  'backlog',
];
const bugReportPriorities = ['high', 'medium', 'low'];

String bugReportTypeLabel(AppLocalizations l10n, String type) => type == 'bug'
    ? l10n.adminBugReportsTypeBug
    : l10n.adminBugReportsTypeFeature;

String statusLabel(AppLocalizations l10n, String status) => switch (status) {
  'new' => l10n.adminBugReportsStatusNew,
  'in_review' => l10n.adminBugReportsStatusInReview,
  'in_progress' => l10n.adminBugReportsStatusInProgress,
  'done' => l10n.adminBugReportsStatusDone,
  'backlog' => l10n.adminBugReportsStatusBacklog,
  _ => status,
};

Color statusColor(AppPalette p, String status) => switch (status) {
  'in_review' || 'in_progress' => p.warning,
  'done' => p.accent,
  'backlog' => p.inkFaint,
  _ => p.info,
};

String priorityLabel(AppLocalizations l10n, String priority) =>
    switch (priority) {
      'high' => l10n.adminBugReportsPriorityHigh,
      'medium' => l10n.adminBugReportsPriorityMedium,
      'low' => l10n.adminBugReportsPriorityLow,
      _ => priority,
    };

Color priorityColor(AppPalette p, String priority) => switch (priority) {
  'high' => p.danger,
  'low' => p.inkFaint,
  _ => p.warning,
};

Map<String, String> bugReportCategories(AppLocalizations l10n, String type) =>
    type == 'bug'
    ? {
        'display': l10n.bugReportCategoryDisplay,
        'performance': l10n.bugReportCategoryPerformance,
        'data': l10n.bugReportCategoryData,
        'auth': l10n.bugReportCategoryAuth,
        'notification': l10n.bugReportCategoryNotification,
        'other': l10n.bugReportCategoryOther,
      }
    : {
        'new_feature': l10n.bugReportFeatureCategoryNew,
        'improvement': l10n.bugReportFeatureCategoryImprovement,
        'integration': l10n.bugReportFeatureCategoryIntegration,
        'other': l10n.bugReportCategoryOther,
      };

Map<String, String> bugReportPages(AppLocalizations l10n) => {
  'home': l10n.navBeranda,
  'emission_tracking': l10n.navPengukuranEmisi,
  'trip_history': l10n.navRiwayatPerjalanan,
  'statistics': l10n.navStatistik,
  'my_vehicles': l10n.navKendaraanSaya,
  'profile': l10n.navProfile,
  'settings': l10n.navPengaturan,
  'other': l10n.bugReportPageOther,
};
