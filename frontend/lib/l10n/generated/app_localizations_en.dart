// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navBeranda => 'Home';

  @override
  String get navPengukuranEmisi => 'Emission Tracking';

  @override
  String get navRiwayatPerjalanan => 'Trip History';

  @override
  String get navStatistik => 'Statistics';

  @override
  String get navKendaraanSaya => 'My Vehicles';

  @override
  String get navProfile => 'Profile';

  @override
  String get navPengaturan => 'Settings';

  @override
  String get navBerandaShort => 'Home';

  @override
  String get navUkurEmisi => 'Track';

  @override
  String get navRiwayatShort => 'History';

  @override
  String get navStatistikShort => 'Stats';

  @override
  String get navKendaraanShort => 'Vehicles';

  @override
  String get navProfileShort => 'Profile';

  @override
  String get homeTitle => 'User Dashboard';

  @override
  String get homeSubtitle =>
      'Track your trips and contribution to a cleaner environment.';

  @override
  String get measurementTitle => 'Emission Tracking';

  @override
  String get measurementSubtitle =>
      'Monitor your trip, route, and vehicle emission estimate in real time.';

  @override
  String get measurementSubtitleMobile => 'Ready to start your trip';

  @override
  String get historyTitle => 'Trip History';

  @override
  String get historySubtitle =>
      'View your trip list, route details, and vehicle emission summary.';

  @override
  String get statisticsTitle => 'Statistics';

  @override
  String get statisticsSubtitle =>
      'Analyze your trip patterns, distance, speed, and vehicle emissions.';

  @override
  String get vehiclesTitle => 'My Vehicles';

  @override
  String get vehiclesSubtitle =>
      'Manage the vehicles you use to calculate trip emissions.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileSubtitle =>
      'Manage your account information and preferences.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle => 'Manage your account and app preferences.';

  @override
  String get settingsSecurityLabel => 'Account Security';

  @override
  String get settingsSecurityValue => 'Safe';

  @override
  String get settingsSecuritySubtitle => 'Your account is well protected';

  @override
  String get settingsNotifLabel => 'Notifications';

  @override
  String get settingsNotifActive => 'Active';

  @override
  String get settingsNotifInactive => 'Off';

  @override
  String get settingsNotifSubtitleOn => 'Trip notifications are on';

  @override
  String get settingsNotifSubtitleOff => 'Trip notifications are off';

  @override
  String get settingsSyncLabel => 'Data Sync';

  @override
  String get settingsSyncValue => 'Synced';

  @override
  String get settingsSyncSubtitle => 'Updated automatically while online';

  @override
  String get settingsSyncAutomatic => 'Updated Automatically';

  @override
  String get settingsLanguageModeLabel => 'Language / Mode';

  @override
  String get settingsLanguageModeSubtitle => 'Based on your preference';

  @override
  String get settingsAccountSecurity => 'Account & Security';

  @override
  String get settingsChangePassword => 'Change Password';

  @override
  String get settingsChangePasswordDesc =>
      'Update your account password regularly';

  @override
  String get settingsEmailVerif => 'Email Verification';

  @override
  String get settingsEmailVerifDesc => 'Keep your account secure';

  @override
  String get settingsVerified => 'Verified';

  @override
  String get settings2fa => 'Two-Factor Authentication';

  @override
  String get settings2faDesc => 'Add an extra layer of security';

  @override
  String get settings2faSnackbar => 'Two-factor authentication is coming soon.';

  @override
  String get settingsComingSoon => 'Coming soon';

  @override
  String get settingsActivityHistory => 'Activity History';

  @override
  String get settingsActivityHistoryDesc =>
      'View your login history and important account changes';

  @override
  String get activityHistoryTitle => 'Activity History';

  @override
  String get activityHistorySubtitle =>
      'View and monitor all important activity on your account.';

  @override
  String activityHistoryBreadcrumb(
    String home,
    String settings,
    String current,
  ) {
    return '$home / $settings / $current';
  }

  @override
  String get activityHistorySearchHint =>
      'Search activity (e.g. login, change, delete ...)';

  @override
  String get activityHistoryFilterAllTypes => 'All Activity';

  @override
  String get activityHistoryFilterAllDevices => 'All Devices';

  @override
  String get activityHistoryFilterRange7 => 'Last 7 Days';

  @override
  String get activityHistoryFilterRange30 => 'Last 30 Days';

  @override
  String get activityHistoryFilterRange90 => 'Last 90 Days';

  @override
  String get activityHistoryFilterRangeAll => 'All Time';

  @override
  String get activityHistoryColumnTime => 'Time';

  @override
  String get activityHistoryColumnActivity => 'Activity';

  @override
  String get activityHistoryColumnDetail => 'Detail';

  @override
  String get activityHistoryColumnDevice => 'Device';

  @override
  String get activityHistoryColumnLocation => 'Location / IP';

  @override
  String get activityHistoryEmpty => 'No activity for this filter yet.';

  @override
  String get activityHistoryLoadError => 'Failed to load activity history.';

  @override
  String get activityHistoryRetry => 'Retry';

  @override
  String activityHistoryShowingRange(int from, int to, int total) {
    return 'Showing $from - $to of $total activities';
  }

  @override
  String get activityHistoryDetailTitle => 'Activity Detail';

  @override
  String get activityHistoryDetailTime => 'Time';

  @override
  String get activityHistoryDetailAccount => 'Account';

  @override
  String get activityHistoryDetailDevice => 'Device';

  @override
  String get activityHistoryDetailIp => 'IP Address';

  @override
  String get activityHistoryDetailLocation => 'Location';

  @override
  String get activityHistoryDetailStatus => 'Status';

  @override
  String get activityHistoryDetailExtra => 'Additional Detail';

  @override
  String get activityHistoryDetailUserAgent => 'User Agent';

  @override
  String get activityHistoryDetailMethod => 'Login Method';

  @override
  String get activityHistoryStatusSuccess => 'Success';

  @override
  String get activityHistoryStatusFailed => 'Failed';

  @override
  String get activityHistorySelectRowHint =>
      'Select an activity from the table to see its detail here.';

  @override
  String get activityHistoryUnknownLocation => 'Unknown';

  @override
  String get activityTypeLogin => 'Login Successful';

  @override
  String get activityTypeLogout => 'Logout';

  @override
  String get activityTypeRegister => 'Account Created';

  @override
  String get activityTypePasswordChange => 'Password Changed';

  @override
  String get activityTypeMfaChange => 'Account Security Changed';

  @override
  String get activityTypeProfileUpdate => 'Profile Updated';

  @override
  String get activityTypeVehicleCreate => 'Vehicle Added';

  @override
  String get activityTypeVehicleUpdate => 'Vehicle Updated';

  @override
  String get activityTypeVehicleDelete => 'Vehicle Deleted';

  @override
  String get activityTypeUserUpdate => 'User Managed';

  @override
  String get activityTypeUserDelete => 'User Deleted';

  @override
  String get activityTypeSettingsChange => 'Settings Changed';

  @override
  String get activityTypeExportReport => 'Report Exported';

  @override
  String get activityTypeCacheClear => 'Cache Cleared';

  @override
  String get activityTypeUploadSettingsChange => 'Upload Settings Changed';

  @override
  String get navKeamananAkses => 'Security & Access';

  @override
  String get securityAccessTitle => 'Security & Access';

  @override
  String get securityAccessSubtitle =>
      'Manage user access, roles, and security settings to keep the system safe.';

  @override
  String get securityAccessStatTotalUsers => 'Total Users';

  @override
  String get securityAccessStatSuperadmin => 'Superadmin';

  @override
  String get securityAccessStatAdmin => 'Admin';

  @override
  String get securityAccessStatUser => 'User';

  @override
  String securityAccessNewInDays(int count) {
    return '$count new in the last 30 days';
  }

  @override
  String get securityAccessTabUsers => 'System Users';

  @override
  String get securityAccessTabRoles => 'Roles & Permissions';

  @override
  String get securityAccessTabPolicy => 'Security Policy';

  @override
  String get securityAccessTabSessions => 'Active Sessions';

  @override
  String get securityAccessTabLoginAttempts => 'Login Attempts';

  @override
  String get securityAccessQuickSettings => 'Quick Settings';

  @override
  String get securityAccessChangeAdminPassword => 'Change Admin Password';

  @override
  String get securityAccessChangeAdminPasswordDesc =>
      'Update the admin account password';

  @override
  String get securityAccessTwoFactorDesc => 'Enable 2FA for extra security';

  @override
  String get securityAccessActiveSessionsDesc =>
      'See which devices are signed in';

  @override
  String get securityAccessIpRestriction => 'IP Access Restriction (Optional)';

  @override
  String get securityAccessIpRestrictionDesc =>
      'Manage the list of allowed IP addresses';

  @override
  String get securityAccessRecentActivity => 'Recent Security Activity';

  @override
  String get securityAccessShowAll => 'View All';

  @override
  String get securityAccessShowLess => 'Show Less';

  @override
  String get securityAccessUserListTitle => 'User List';

  @override
  String get securityAccessUserListSubtitle =>
      'Users who can access CEMTrack, along with their role, status, and last login.';

  @override
  String get securityAccessColumnName => 'Name';

  @override
  String get securityAccessColumnEmail => 'Email';

  @override
  String get securityAccessColumnRole => 'Role';

  @override
  String get securityAccessColumnStatus => 'Status';

  @override
  String get securityAccessColumnLastLogin => 'Last Login';

  @override
  String get securityAccessRolesTitle => 'Roles & Permissions';

  @override
  String get securityAccessRolesSubtitle =>
      'A read-only summary of access per role. Per-user granular permissions are not available yet.';

  @override
  String get securityAccessCapDashboard => 'View Dashboard & AI Reports';

  @override
  String get securityAccessCapManageUsers =>
      'Manage users (view, activate/deactivate, delete)';

  @override
  String get securityAccessCapManageUsersCaption =>
      'Admin is limited to the User role, Superadmin covers User & Admin';

  @override
  String get securityAccessCapManageVehicles => 'Manage vehicle data';

  @override
  String get securityAccessCapRevokeSessions =>
      'Revoke other users\' login sessions';

  @override
  String get securityAccessCapViewPolicy => 'View the Security Policy';

  @override
  String get securityAccessCapEditPolicy => 'Change the Security Policy';

  @override
  String get securityAccessCapChangeRole =>
      'Promote/demote role (user ↔ admin)';

  @override
  String get securityAccessCapSeeAdmins => 'See other admin accounts';

  @override
  String get securityAccessPolicyTitle => 'Security Policy';

  @override
  String get securityAccessPolicySubtitle =>
      'Security rules that apply to every account in the system.';

  @override
  String get securityAccessPolicyReadOnlyNotice =>
      'Only a superadmin can change this policy.';

  @override
  String get securityAccessPolicyMinPasswordLength => 'Minimum Password Length';

  @override
  String get securityAccessPolicyMaxLoginAttempts => 'Login Attempt Limit';

  @override
  String get securityAccessPolicyLockoutMinutes =>
      'Account Lockout Duration (minutes)';

  @override
  String get securityAccessPolicyIdleTimeout =>
      'Session Idle Timeout (minutes)';

  @override
  String get securityAccessPolicyIdleTimeoutDesc =>
      'Sessions idle beyond this limit are signed out automatically. Leave empty to use the server default.';

  @override
  String get securityAccessPolicyUseDefault => 'Use default';

  @override
  String get securityAccessPolicyRequire2fa => 'Require 2FA for Admins';

  @override
  String get securityAccessPolicyRequire2faDesc =>
      'Admins/superadmins without 2FA are notified at login - it does not block login, so they\'re never locked out of setting 2FA up.';

  @override
  String get securityAccessPolicySave => 'Save Policy';

  @override
  String get securityAccessPolicySaved => 'Security policy saved successfully.';

  @override
  String get securityAccessPolicySaveFailed =>
      'Failed to save the policy. Check the values and try again.';

  @override
  String get securityAccessSessionsTitle => 'Active Sessions';

  @override
  String get securityAccessSessionsSubtitle =>
      'Login sessions currently active across the users you can manage.';

  @override
  String get securityAccessRevoke => 'Revoke';

  @override
  String get securityAccessRevokeConfirmTitle => 'Revoke this session?';

  @override
  String securityAccessRevokeConfirmBody(String name) {
    return '$name will be signed out of this session immediately.';
  }

  @override
  String get securityAccessRevokeSuccess => 'Session revoked successfully.';

  @override
  String get securityAccessRevokeFailed =>
      'Failed to revoke the session. Please try again.';

  @override
  String securityAccessLastActive(String time) {
    return 'Last active $time';
  }

  @override
  String get securityAccessLoginAttemptsTitle => 'Login Attempts';

  @override
  String get securityAccessLoginAttemptsSubtitle =>
      'Every login attempt (successful and failed) to monitor suspicious patterns.';

  @override
  String get securityAccessFilterAll => 'All';

  @override
  String get securityAccessFilterSuccessful => 'Successful';

  @override
  String get securityAccessFilterFailed => 'Failed';

  @override
  String get securityAccessReasonWrongPassword => 'Wrong password';

  @override
  String get securityAccessReasonAccountLocked => 'Account temporarily locked';

  @override
  String get settingsAppPreferences => 'App Preferences';

  @override
  String get settingsTripNotif => 'Trip Notifications';

  @override
  String get settingsTripNotifDesc =>
      'Important updates about your trips and emissions';

  @override
  String get settingsLanguage => 'Language';

  @override
  String settingsLanguageCurrent(String lang) {
    return 'Current: $lang';
  }

  @override
  String get settingsDisplayMode => 'Display Mode';

  @override
  String settingsDisplayModeCurrent(String mode) {
    return 'Current: $mode';
  }

  @override
  String get settingsUnit => 'Distance & Emission Units';

  @override
  String get settingsUnitCurrentMetric => 'Current: km & kg CO2e';

  @override
  String get settingsUnitCurrentImperial => 'Current: mi & lb CO2e';

  @override
  String get settingsUnitSheetSubtitle =>
      'Choose the display units saved for this device.';

  @override
  String get settingsUnitMetricLabel => 'Metric';

  @override
  String get settingsUnitMetricDesc =>
      'Kilometres (km) and kilograms CO2e (kg)';

  @override
  String get settingsUnitImperialLabel => 'Imperial';

  @override
  String get settingsUnitImperialDesc => 'Miles (mi) and pounds CO2e (lb)';

  @override
  String get settingsHistoryData => 'History & Data';

  @override
  String get settingsCheckHistory => 'Check Vehicle Emission History';

  @override
  String get settingsCheckHistoryDesc =>
      'View the emission history of every trip';

  @override
  String get settingsExport => 'Export Trip Data';

  @override
  String get settingsExportDesc =>
      'Download your trip and emission history as PDF';

  @override
  String get settingsClearCache => 'Clear Cache';

  @override
  String get settingsClearCacheDesc =>
      'Clean up cached data for better performance';

  @override
  String get settingsHelpInfo => 'Help & Information';

  @override
  String get settingsAbout => 'About the App';

  @override
  String get settingsAboutDesc => 'Information about the CEMTrack app';

  @override
  String get settingsFaq => 'Help & FAQ';

  @override
  String get settingsFaqDesc => 'Support and information about CEMTrack';

  @override
  String get settingsPrivacy => 'Privacy Policy';

  @override
  String get settingsPrivacyDesc => 'Data handling and privacy terms';

  @override
  String get settingsBugReport => 'Report Bug & Suggest Feature';

  @override
  String get settingsBugReportDesc =>
      'Report an issue or suggest a feature improvement';

  @override
  String get bugReportDialogTitle => 'Report Bug & Suggest Feature';

  @override
  String get bugReportDialogSubtitle =>
      'Report an issue or suggest a feature improvement for CEMTrack.';

  @override
  String get bugReportTabBug => 'Report Bug';

  @override
  String get bugReportTabFeature => 'Suggest Feature';

  @override
  String get bugReportCategoryLabel => 'Category';

  @override
  String get bugReportCategoryHintBug => 'Select a bug category';

  @override
  String get bugReportCategoryHintFeature => 'Select a suggestion category';

  @override
  String get bugReportCategoryDisplay => 'Display/UI';

  @override
  String get bugReportCategoryPerformance => 'Performance/Slow';

  @override
  String get bugReportCategoryData => 'Data/Sync';

  @override
  String get bugReportCategoryAuth => 'Login/Account';

  @override
  String get bugReportCategoryNotification => 'Notification';

  @override
  String get bugReportCategoryOther => 'Other';

  @override
  String get bugReportFeatureCategoryNew => 'New Feature';

  @override
  String get bugReportFeatureCategoryImprovement => 'Feature Improvement';

  @override
  String get bugReportFeatureCategoryIntegration => 'Integration';

  @override
  String get bugReportPageLabel => 'Related Page / Feature';

  @override
  String get bugReportPageHint => 'Select a page or feature';

  @override
  String get bugReportPageOther => 'Other';

  @override
  String get bugReportTitleLabel => 'Report Title';

  @override
  String get bugReportTitleHintBug => 'Example: Save button not working';

  @override
  String get bugReportTitleHintFeature => 'Example: Add offline mode';

  @override
  String get bugReportDescLabel => 'Description';

  @override
  String get bugReportDescHintBug =>
      'Describe the issue in detail, including steps to reproduce it, the error message (if any), and the expected result.';

  @override
  String get bugReportDescHintFeature =>
      'Describe the feature you\'re suggesting, the problem it solves, and its benefit to users.';

  @override
  String get bugReportDescMaxLength => 'Max. 1000 characters';

  @override
  String get bugReportAttachmentLabel => 'Screenshot Attachment (Optional)';

  @override
  String get bugReportAttachmentCta => 'Click to upload a screenshot';

  @override
  String get bugReportAttachmentHint => 'PNG, JPG, or WEBP (Max. 5 MB)';

  @override
  String get bugReportAttachmentSelected => 'Screenshot attached';

  @override
  String get bugReportAttachmentTapToChange => 'Tap to change';

  @override
  String get bugReportAllowContactLabel =>
      'Allow the team to contact me for follow-up';

  @override
  String get bugReportAllowContactDesc =>
      'We may contact you by email about this report.';

  @override
  String get bugReportInfoBanner =>
      'Your input helps us improve CEMTrack\'s service quality. Every report and suggestion matters for building a better system.';

  @override
  String get bugReportCancelButton => 'Cancel';

  @override
  String get bugReportSubmitButton => 'Send Report';

  @override
  String get bugReportValidationError => 'Please fill in all required fields.';

  @override
  String get bugReportSuccessMessage =>
      'Report sent successfully. Thank you for your feedback!';

  @override
  String get bugReportErrorGeneric =>
      'Failed to send the report. Please try again.';

  @override
  String get adminBugReportsMenuTitle => 'Bug & Feature Report Recap';

  @override
  String get adminBugReportsMenuDesc =>
      'View a summary of user bug reports and feature suggestions';

  @override
  String get adminBugReportsTitle => 'Bug & Feature Report Recap';

  @override
  String get adminBugReportsSubtitle =>
      'Monitor, filter, and review bug reports and feature suggestions from users for CEMTrack\'s development.';

  @override
  String get adminBugReportsTabAll => 'All Reports';

  @override
  String get adminBugReportsTabBug => 'Bugs';

  @override
  String get adminBugReportsTabFeature => 'Feature Suggestions';

  @override
  String get adminBugReportsTabStats => 'Statistics';

  @override
  String get adminBugReportsStatusNew => 'New';

  @override
  String get adminBugReportsStatusInReview => 'In Review';

  @override
  String get adminBugReportsStatusInProgress => 'In Progress';

  @override
  String get adminBugReportsStatusDone => 'Done';

  @override
  String get adminBugReportsStatusBacklog => 'Backlog';

  @override
  String get adminBugReportsPriorityHigh => 'High';

  @override
  String get adminBugReportsPriorityMedium => 'Medium';

  @override
  String get adminBugReportsPriorityLow => 'Low';

  @override
  String get adminBugReportsKpiTotal => 'Total Reports';

  @override
  String get adminBugReportsKpiBug => 'Bugs Reported';

  @override
  String get adminBugReportsKpiFeature => 'Feature Suggestions';

  @override
  String get adminBugReportsKpiCompleted => 'Completed This Week';

  @override
  String get adminBugReportsTrendLabel => 'from last week';

  @override
  String get adminBugReportsSearchHint =>
      'Search title, reporter, or feature...';

  @override
  String get adminBugReportsFilterStatus => 'Status';

  @override
  String get adminBugReportsFilterPriority => 'Priority';

  @override
  String get adminBugReportsFilterPeriod => 'Period';

  @override
  String get adminBugReportsFilterAll => 'All';

  @override
  String get adminBugReportsPeriod7 => 'Last 7 Days';

  @override
  String get adminBugReportsPeriod30 => 'Last 30 Days';

  @override
  String get adminBugReportsPeriod90 => 'Last 90 Days';

  @override
  String get adminBugReportsExport => 'Export Recap';

  @override
  String get adminBugReportsExportFailed =>
      'Failed to export the recap. Please try again.';

  @override
  String adminBugReportsListTitle(int count) {
    return 'Report List ($count)';
  }

  @override
  String get adminBugReportsColumnTitle => 'Title';

  @override
  String get adminBugReportsColumnType => 'Type';

  @override
  String get adminBugReportsColumnStatus => 'Status';

  @override
  String get adminBugReportsColumnPriority => 'Priority';

  @override
  String get adminBugReportsColumnReporter => 'Reporter';

  @override
  String get adminBugReportsColumnDate => 'Date';

  @override
  String get adminBugReportsTypeBug => 'Bug';

  @override
  String get adminBugReportsTypeFeature => 'Feature';

  @override
  String adminBugReportsReporterLine(String name, String date) {
    return 'Reported by $name · $date';
  }

  @override
  String get adminBugReportsSave => 'Save';

  @override
  String get adminBugReportsStatsSummary => 'Summary Statistics';

  @override
  String get adminBugReportsStatusBreakdown => 'Report Status';

  @override
  String get adminBugReportsRecent => 'Recent Reports';

  @override
  String get adminBugReportsUpdateSuccess => 'Report updated successfully.';

  @override
  String get adminBugReportsUpdateFailed =>
      'Failed to update the report. Please try again.';

  @override
  String get adminUploadSettingsMenuTitle => 'File Upload Settings';

  @override
  String get adminUploadSettingsMenuDesc =>
      'Configure upload endpoints, file types, max size, and access';

  @override
  String get adminUploadSettingsTitle => 'File Upload Settings';

  @override
  String get adminUploadSettingsSubtitle =>
      'Configure access, file types, max size, and validation for upload endpoints across admin and users.';

  @override
  String get adminUploadSettingsTabAll => 'All Endpoints';

  @override
  String get adminUploadSettingsTabAdmin => 'Admin';

  @override
  String get adminUploadSettingsTabUser => 'User';

  @override
  String get adminUploadSettingsTabGeneral => 'General Rules';

  @override
  String get adminUploadSettingsSearchHint => 'Search upload endpoints...';

  @override
  String get adminUploadSettingsFilterStatus => 'Status';

  @override
  String get adminUploadSettingsActive => 'Active';

  @override
  String get adminUploadSettingsInactive => 'Inactive';

  @override
  String get adminUploadSettingsColumnEndpoint => 'Endpoint';

  @override
  String get adminUploadSettingsColumnRole => 'Used By';

  @override
  String get adminUploadSettingsColumnTypes => 'File Types';

  @override
  String get adminUploadSettingsColumnMaxSize => 'Max Size';

  @override
  String get adminUploadSettingsColumnStatus => 'Status';

  @override
  String get adminUploadSettingsEdit => 'Edit';

  @override
  String get adminUploadSettingsRoleAdmin => 'Admin';

  @override
  String get adminUploadSettingsRoleUser => 'User';

  @override
  String get adminUploadSettingsRoleBoth => 'Admin & User';

  @override
  String get adminUploadSettingsKpiTotal => 'Total Endpoints';

  @override
  String get adminUploadSettingsKpiTotalSubtitle => 'All upload endpoints';

  @override
  String get adminUploadSettingsKpiAdmin => 'Admin Endpoints';

  @override
  String get adminUploadSettingsKpiAdminSubtitle => 'Used on the admin side';

  @override
  String get adminUploadSettingsKpiUser => 'User Endpoints';

  @override
  String get adminUploadSettingsKpiUserSubtitle => 'Used on the user side';

  @override
  String get adminUploadSettingsKpiActive => 'Active Rules';

  @override
  String get adminUploadSettingsKpiActiveSubtitle =>
      'Endpoints currently active';

  @override
  String get adminUploadSettingsGeneralTitle => 'General Upload Rules';

  @override
  String get adminUploadSettingsGeneralSubtitle =>
      'Limits that apply across every upload endpoint.';

  @override
  String adminUploadSettingsGeneralCeiling(String size) {
    return 'Absolute per-file ceiling: $size - no endpoint can be set above this.';
  }

  @override
  String adminUploadSettingsGeneralFormats(String formats) {
    return 'Formats the system can verify: $formats - only these are offered when editing an endpoint.';
  }

  @override
  String get adminUploadSettingsGeneralRandomName =>
      'Filenames are always auto-randomized on save - the original name from the user is never used.';

  @override
  String get adminUploadSettingsGeneralMagicNumber =>
      'Every file is verified against its real byte content (magic number), not just the extension or Content-Type the client sent.';

  @override
  String get adminUploadSettingsValidationError =>
      'Select at least one file type and enter a valid maximum size.';

  @override
  String get adminUploadSettingsSaveSuccess =>
      'Endpoint settings saved successfully.';

  @override
  String get adminUploadSettingsSaveFailed =>
      'Failed to save the settings. Please try again.';

  @override
  String adminUploadSettingsRoleUsedBy(String role) {
    return 'Used by: $role';
  }

  @override
  String adminUploadSettingsMaxSizeHint(String min, String max) {
    return 'Between $min MB and $max MB.';
  }

  @override
  String get adminUploadSettingsActiveLabel => 'Endpoint Active';

  @override
  String get adminUploadSettingsActiveHint =>
      'When off, uploads to this endpoint will be rejected.';

  @override
  String get adminBugReportsNoteLabel => 'Note to Reporter';

  @override
  String get adminBugReportsNoteHint =>
      'This note will be visible to the user in their Report Tracking tab.';

  @override
  String get adminBugReportsNotePlaceholder =>
      'Write a short note for the reporter (optional)...';

  @override
  String get bugReportTabTracking => 'Report Tracking';

  @override
  String get bugReportTrackingCloseButton => 'Close';

  @override
  String get bugReportTrackingStatTotal => 'Total Reports';

  @override
  String get bugReportTrackingStatInProgress => 'In Progress';

  @override
  String get bugReportTrackingStatDone => 'Done';

  @override
  String get bugReportTrackingSearchHint => 'Search reports by title or ID...';

  @override
  String get bugReportTrackingFilterAllStatus => 'All Statuses';

  @override
  String get bugReportTrackingEmpty => 'No reports submitted yet.';

  @override
  String bugReportTrackingSubmittedOn(String date) {
    return 'Submitted $date';
  }

  @override
  String get bugReportTrackingBackToList => 'Back to List';

  @override
  String get bugReportTrackingSelectPrompt =>
      'Select a report to see its details.';

  @override
  String get bugReportTrackingStepSubmitted => 'Submitted';

  @override
  String get bugReportTrackingDetailTitle => 'Report Detail';

  @override
  String get bugReportTrackingReportId => 'Report ID';

  @override
  String get bugReportTrackingIdCopied => 'Report ID copied.';

  @override
  String get bugReportTrackingDateSubmitted => 'Submitted On';

  @override
  String get bugReportTrackingNoteTitle => 'Note from the CEMTrack Team';

  @override
  String get bugReportTrackingViewFull => 'View Full Details';

  @override
  String get bugReportTrackingNoAttachment => 'No screenshot attached.';

  @override
  String get settingsDangerZone => 'Danger Zone';

  @override
  String get settingsDangerZoneWarning => 'This action cannot be undone.';

  @override
  String get settingsLogout => 'Log Out';

  @override
  String get settingsDeleteAccount => 'Delete Account';

  @override
  String get languagePickerTitle => 'Choose Language';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get languageEnglish => 'English';

  @override
  String get overviewTripsLabel => 'Total Trips';

  @override
  String get overviewTripsUnit => 'trips';

  @override
  String get overviewDistanceLabel => 'Total Distance';

  @override
  String get overviewEmissionLabel => 'Total CO₂e Emission';

  @override
  String get overviewGramUnit => 'grams';

  @override
  String get overviewSpeedLabel => 'Average Speed';

  @override
  String get overviewSpeedUnit => 'km/h';

  @override
  String get overviewMapTitle => 'Today\'s Journey Map';

  @override
  String get overviewMapSubtitleEmpty =>
      'Monitor your vehicle\'s route and location in real time';

  @override
  String get overviewMapSubtitleTrip => 'Showing your latest trip route';

  @override
  String get overviewViewRoute => 'View Route';

  @override
  String get overviewStartMeasurement => 'Start Measurement';

  @override
  String get overviewMyLocation => 'My Location';

  @override
  String get overviewCurrentLocation => 'Current Location';

  @override
  String get overviewZoomIn => 'Zoom in map';

  @override
  String get overviewZoomOut => 'Zoom out map';

  @override
  String get overviewStartLocation => 'Start Location';

  @override
  String get overviewEndLocation => 'End Location';

  @override
  String get overviewGpsStatus => 'GPS Status';

  @override
  String get overviewLocationUnknown => 'Location unknown';

  @override
  String get overviewNotStarted => 'Not started yet';

  @override
  String get overviewNotFinished => 'Not finished yet';

  @override
  String get overviewRouteSaved => 'Route saved';

  @override
  String get overviewReadyToUse => 'Ready to use';

  @override
  String get overviewWeeklyEmissionTitle => 'This Week\'s Emission';

  @override
  String get overviewWeeklyEmissionSubtitle =>
      'Emission summary across all your trips';

  @override
  String get overviewVehicleCardTitle => 'My Vehicles';

  @override
  String get overviewManage => 'Manage';

  @override
  String get overviewNoVehicleText =>
      'No vehicle yet. Add a vehicle to get started.';

  @override
  String get overviewActive => 'Active';

  @override
  String get overviewInactive => 'Inactive';

  @override
  String get overviewEmissionTargetTitle => 'Emission Reduction Target';

  @override
  String get overviewWeeklyTarget => 'Weekly Target';

  @override
  String get overviewTargetGoodMessage =>
      'Great! You\'re on track to reach your target.';

  @override
  String get overviewTargetAlmostMessage =>
      'Almost at your target. Choose more efficient trips.';

  @override
  String get overviewEcoTipsTitle => 'Eco-Friendly Tips';

  @override
  String get overviewLatestTripsTitle => 'Latest Trips';

  @override
  String get overviewViewAll => 'View All';

  @override
  String get overviewNoTripsText => 'No trips recorded yet.';

  @override
  String get overviewRecentTripsTitle => 'Recent Trips';

  @override
  String get overviewTableNo => 'No';

  @override
  String get overviewTableRoute => 'Route';

  @override
  String get overviewTableDate => 'Date';

  @override
  String get overviewTableDistance => 'Distance';

  @override
  String get overviewTableDuration => 'Duration';

  @override
  String get overviewTableEmission => 'Emission';

  @override
  String get overviewTableAvgSpeed => 'Avg. Speed';

  @override
  String get overviewTableAction => 'Action';

  @override
  String get overviewMinuteUnit => 'min';

  @override
  String get overviewViewTripDetail => 'View trip detail';

  @override
  String get adminUsersTitle => 'User Management';

  @override
  String get adminUsersSubtitleSuperadmin => 'Manage all admin & user accounts';

  @override
  String get adminUsersSubtitle => 'Manage all app users';

  @override
  String get adminTotalUsers => 'Total Users';

  @override
  String get adminActiveUsers => 'Active Users';

  @override
  String get adminInactiveUsers => 'Inactive Users';

  @override
  String get adminUsersSearchHint => 'Search user...';

  @override
  String get adminTrendThisWeek => 'this week';

  @override
  String get adminPctOfTotalUsers => 'of total users';

  @override
  String get adminUsersRecentActivity => 'Recent User Activity';

  @override
  String get adminVehiclesTitle => 'Vehicle Management';

  @override
  String get adminVehiclesSubtitle => 'Manage all registered vehicles';

  @override
  String get adminTotalVehicles => 'Total Vehicles';

  @override
  String get adminActiveVehicles => 'Active Vehicles';

  @override
  String get adminInactiveVehicles => 'Inactive Vehicles';

  @override
  String get adminVehiclesSearchHint => 'Search vehicle...';

  @override
  String get adminPctOfTotalVehicles => 'of total vehicles';

  @override
  String get adminTrendVsLastWeek => 'vs. last 7 days';

  @override
  String get adminFilterStatusLabel => 'Status ';

  @override
  String get adminFilterRoleLabel => 'Role ';

  @override
  String get adminFilterFuelLabel => 'Fuel ';

  @override
  String get adminFilterSortLabel => 'Sort ';

  @override
  String get adminStatusAll => 'All Status';

  @override
  String get adminStatusActive => 'Active';

  @override
  String get adminStatusInactive => 'Inactive';

  @override
  String get adminRoleAll => 'All Roles';

  @override
  String get adminRoleAdmin => 'Admin';

  @override
  String get adminRoleUser => 'User';

  @override
  String get adminRoleSuperadmin => 'Superadmin';

  @override
  String get adminFuelAll => 'All Fuel Types';

  @override
  String get adminFuelGasoline => 'Gasoline';

  @override
  String get adminFuelDiesel => 'Diesel';

  @override
  String get adminSortNone => 'Unsorted';

  @override
  String get adminSortNewestUser => 'Newest User';

  @override
  String get adminSortNewestVehicle => 'Newest Vehicle';

  @override
  String get adminSortLatestLogin => 'Latest Login';

  @override
  String get adminSortOldestLogin => 'Oldest Login';

  @override
  String get adminSortVehicleCount => 'Vehicle Count';

  @override
  String get adminSortEcoScore => 'Eco Score';

  @override
  String get adminSortDistance => 'Distance Traveled';

  @override
  String get adminSortTripCount => 'Trip Count';

  @override
  String get adminSortTotalEmission => 'Total Emission';

  @override
  String adminPageOf(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get adminMetricCo2 => 'CO₂ (g)';

  @override
  String get adminMetricCh4 => 'CH₄ (g)';

  @override
  String get adminMetricN2o => 'N₂O (g)';

  @override
  String get adminMetricDistanceKm => 'Distance (Km)';

  @override
  String get adminMetricEcoScore => 'Eco Score';

  @override
  String get adminMetricVehicleCount => 'Vehicles';

  @override
  String get adminMetricTripCount => 'Trips';

  @override
  String get adminLoginHistory => 'Login History';

  @override
  String get adminMakeUser => 'Make User';

  @override
  String get adminMakeAdmin => 'Make Admin';

  @override
  String adminConfirmDemoteToUser(String name) {
    return 'Turn \"$name\" back into a regular user?';
  }

  @override
  String adminConfirmPromoteToAdmin(String name) {
    return 'Make \"$name\" an admin?';
  }

  @override
  String get adminConfirmDeleteAdmin =>
      'Are you sure you want to delete this admin?';

  @override
  String get adminConfirmDeleteUser =>
      'Are you sure you want to delete this user?';

  @override
  String get adminConfirmDeleteVehicle =>
      'Are you sure you want to delete this vehicle?';

  @override
  String get adminOwnerLabel => 'Owner: ';

  @override
  String get adminMetricDistanceLabel => 'Distance';

  @override
  String get adminFuelTypeLabel => 'Fuel Type';

  @override
  String adminLoginHistoryFor(String name) {
    return 'Login History - $name';
  }

  @override
  String get adminNoLoginHistory => 'No login history yet.';

  @override
  String adminPageOfShort(int current, int total) {
    return 'Page $current/$total';
  }

  @override
  String get adminTripHistoryTitle => 'Trip Emission History';

  @override
  String get adminEmissionDistribution => 'Emission Distribution';

  @override
  String get adminUserRouteDetailTitle => 'User Route Detail';

  @override
  String get adminSelectTripHint =>
      'Select a trip in the table to see its route.';

  @override
  String get adminVehicleLabel => 'Vehicle';

  @override
  String get adminEmissionGasBreakdownLabel => 'Emission\nCO₂ | CH₄ | N₂O';

  @override
  String get adminNoTripHistory => 'No trip history yet.';

  @override
  String get adminNoMatchingTrips => 'No trips match your search/filter.';

  @override
  String get adminSearchRouteOrVehicleHint => 'Search route or vehicle...';

  @override
  String get adminAllVehicles => 'All Vehicles';

  @override
  String get adminAllDates => 'All Dates';

  @override
  String get adminTotalLabel => 'TOTAL';

  @override
  String get adminRouteLabel => 'Route';

  @override
  String adminShowingRange(int start, int end, int total) {
    return 'Showing $start-$end of $total entries';
  }

  @override
  String get adminVehicleRouteDetailTitle => 'Vehicle Route Detail';

  @override
  String get adminNoMatchingTripsSearch => 'No trips match your search.';

  @override
  String get adminSearchRouteHint => 'Search route...';

  @override
  String get measurementDistanceUpdatedFromGps => 'Updated from GPS';

  @override
  String get measurementDurationLabel => 'Duration';

  @override
  String get measurementSinceStarted => 'Since the measurement started';

  @override
  String get measurementAvgSpeedLabel => 'Average Speed';

  @override
  String get measurementGpsSampleSubtitle =>
      'GPS sample from the last 15 seconds';

  @override
  String get measurementTotalEmissionEstimate => 'Total Emission Estimate';

  @override
  String get measurementEmissionFromVehicle => 'CO₂e from the selected vehicle';

  @override
  String get measurementMapTitle => 'Trip Map';

  @override
  String get measurementMapSubtitle =>
      'Monitor your vehicle\'s route and position in real time';

  @override
  String get measurementUseLocationHint =>
      'Use the My Location button to load GPS';

  @override
  String get measurementSavingEllipsis => 'Saving...';

  @override
  String get measurementEndTrip => 'End Trip';

  @override
  String get measurementTracking => 'Tracking...';

  @override
  String get measurementStartTime => 'Start Time';

  @override
  String get measurementEndTime => 'End Time';

  @override
  String get measurementGpsConnectedRecording => 'Connected\nRecording trip';

  @override
  String get measurementConnectedVehicle => 'Connected Vehicle';

  @override
  String get measurementSelectAtStart => 'Select when starting';

  @override
  String get measurementCurrentEmissionTitle => 'Current Emission';

  @override
  String get measurementEmissionSubtitleTracking =>
      'Updated live as your trip progresses';

  @override
  String get measurementEmissionSubtitleIdle =>
      'Start a measurement to calculate actual emissions';

  @override
  String get measurementEcoTipsTitle => 'Eco-Friendly Driving Tips';

  @override
  String get measurementSavingDataEllipsis => 'Saving Data...';

  @override
  String get measurementRecorded => 'Recorded';

  @override
  String get measurementSearchingLocation => 'Searching location...';

  @override
  String get measurementEmissionTodayTitle => 'Today\'s Emission';

  @override
  String get measurementWaitGpsMessage =>
      'Please wait for the GPS location and map to be ready.';

  @override
  String get measurementStopMeasurement => 'Stop Measurement';

  @override
  String get measurementSavingDataPlain => 'Saving data';

  @override
  String get measurementHourUnit => 'hr';

  @override
  String get measurementGramPerDayUnit => 'g/day';

  @override
  String get measurementGpsActive => 'GPS Active';

  @override
  String get measurementSearchingGps => 'Searching GPS';

  @override
  String get measurementHighAccuracy => 'High accuracy';

  @override
  String get measurementWaitingSignal => 'Waiting for signal...';

  @override
  String get measurementReadyToMonitor => 'Ready to monitor emissions';

  @override
  String get measurementTrafficNone => 'No Traffic';

  @override
  String get measurementTrafficLow => 'Light Traffic';

  @override
  String get measurementTrafficMedium => 'Moderate Traffic';

  @override
  String get measurementTrafficHeavy => 'Heavy Traffic';

  @override
  String get historyDeleteVehicleSuccess => 'Vehicle deleted successfully';

  @override
  String get historyAllPeriods => 'All periods';

  @override
  String get historySearchRouteHint =>
      'Search route, location, or destination...';

  @override
  String get historyStatusAll => 'All Status';

  @override
  String get historyStatusDone => 'Completed';

  @override
  String get historyTotalDuration => 'Total Duration';

  @override
  String get historyListTitle => 'Trip History List';

  @override
  String get historyListSubtitle =>
      'Click a trip to see its route details and full information.';

  @override
  String get historySortNewest => 'Newest';

  @override
  String get historySortOldest => 'Oldest';

  @override
  String historyShowingRange(int start, int end, int total) {
    return 'Showing $start-$end of $total trips';
  }

  @override
  String get historyViewDetailTooltip => 'View detail';

  @override
  String get historyDetailTitle => 'Trip Detail';

  @override
  String get historyRouteNotAvailable => 'Route not available for this trip.';

  @override
  String get historyViewInMaps => 'View in Maps';

  @override
  String get historyGasBreakdownTitle => 'Greenhouse Gas Emission Breakdown';

  @override
  String get historyTableEmissionCo2e => 'CO₂e Emission';

  @override
  String get historyNoMatchingTrips => 'No matching trips yet.';

  @override
  String get historyNoMatchingTripsShort => 'No matching trips.';

  @override
  String get historyStartLocationFallback => 'Start location';

  @override
  String get historyEndLocationFallback => 'End location';

  @override
  String historyDurationHoursMinutes(int h, int m) {
    return '${h}h ${m}m';
  }

  @override
  String historyDurationMinutesOnly(int m) {
    return '$m min';
  }

  @override
  String get historyStatTrips => 'Trips';

  @override
  String get historyMinutesWord => 'min';

  @override
  String get statisticsPeriodWeekly => 'Weekly';

  @override
  String get statisticsPeriodMonthly => 'Monthly';

  @override
  String get statisticsPeriodYearly => 'Yearly';

  @override
  String get statisticsEmissionSummaryTitle => 'Vehicle Emission Summary';

  @override
  String get statisticsNoEmissionData => 'No vehicle emission data yet.';

  @override
  String statisticsTotalEmissionText(String value) {
    return 'Total emission $value kg CO₂e. ';
  }

  @override
  String statisticsTreeEquivalentText(String trees) {
    return 'Equivalent to the carbon absorbed by $trees trees in 1 year.';
  }

  @override
  String statisticsTripsCount(int trips) {
    return '$trips trips';
  }

  @override
  String get statisticsSummaryTableTitle => 'Trip Statistics Summary';

  @override
  String get statisticsSearchHint => 'Search route, location, or date...';

  @override
  String get statisticsExportButton => 'Export';

  @override
  String get statisticsNoTripData => 'No trip data yet.';

  @override
  String get statisticsNoMatchingVehicles => 'No vehicles match your search.';

  @override
  String get statisticsColDistanceKm => 'Total Distance (km)';

  @override
  String get statisticsColAvgSpeed => 'Average Speed (km/h)';

  @override
  String get statisticsTotalRowLabel => 'Total';

  @override
  String get statisticsTravelStatsTitle => 'Travel Statistics';

  @override
  String get statisticsTabSummary => 'Summary';

  @override
  String get statisticsTabDistance => 'Distance';

  @override
  String get statisticsTabSpeed => 'Speed';

  @override
  String get statisticsTabEmission => 'Emission';

  @override
  String get statisticsChartDistanceKm => 'Distance (km)';

  @override
  String get statisticsChartAvgSpeed => 'Average Speed (km/h)';

  @override
  String get statisticsChartEfficiency => 'Vehicle Efficiency (score 1-5)';

  @override
  String get statisticsNoData => 'No data';

  @override
  String statisticsVehicleFallback(int index) {
    return 'Vehicle $index';
  }

  @override
  String get profileAccountStatus => 'Account Status';

  @override
  String get profileAccountGoodCondition => 'Account is in good condition';

  @override
  String get profileContactAdmin => 'Contact admin';

  @override
  String get profileAllTime => 'All time';

  @override
  String get profileRegisteredVehicles => 'Registered Vehicles';

  @override
  String get profileYourActiveVehicles => 'Your active vehicles';

  @override
  String get profileJoinedSince => 'Joined Since';

  @override
  String get profileJoinedSubtitle => 'Part of CEMTrack';

  @override
  String get profileRoleAdmin => 'Admin';

  @override
  String get profileRoleUser => 'User';

  @override
  String get profileQuote =>
      'Every kilometer matters more for a cleaner environment.';

  @override
  String get profilePersonalInfoTitle => 'Personal Information';

  @override
  String get profileEditProfileButton => 'Edit Profile';

  @override
  String get profileFullName => 'Full Name';

  @override
  String get profileEmail => 'Email';

  @override
  String get profilePhoneNumber => 'Phone Number';

  @override
  String get profileDateOfBirth => 'Date of Birth';

  @override
  String get profileGender => 'Gender';

  @override
  String get profileAddress => 'Address';

  @override
  String get profileActivityTitle => 'Account Activity';

  @override
  String get profileLastLogin => 'Last Login';

  @override
  String get profileNoHistory => 'No history yet';

  @override
  String get profileDevice => 'Device';

  @override
  String get profileEstimatedLocation => 'Estimated Location';

  @override
  String get profileUnknown => 'Unknown';

  @override
  String get profileIpAddress => 'IP Address';

  @override
  String get profileSessionStatus => 'Session Status';

  @override
  String get profileLoginMethod => 'Login Method';

  @override
  String get profileLastActive => 'Last Active';

  @override
  String get profileColumnTime => 'Time';

  @override
  String get profileColumnDevice => 'Device';

  @override
  String get profileColumnLocation => 'Location';

  @override
  String get profileColumnIp => 'IP Address';

  @override
  String get profileColumnStatus => 'Status';

  @override
  String get profileSessionActiveBadge => 'Active now';

  @override
  String get profileHistoryLoadError => 'Failed to load login history.';

  @override
  String get profileRetryButton => 'Try again';

  @override
  String get profileNotFilled => 'Not filled in';

  @override
  String get profileAccountSectionLabel => 'Account';

  @override
  String get profileAddVehicle => 'Add Vehicle';

  @override
  String get profileAddVehicleDesc => 'Register a new vehicle';

  @override
  String get profileChangePasswordDesc => 'Change your account password';

  @override
  String get profileOtherSectionLabel => 'Other';

  @override
  String get profileAboutDesc => 'Information about the app';

  @override
  String get profileFaqDesc => 'Help center and FAQs';

  @override
  String get profileDisplayModeDesc => 'Light, dark, or follow system';

  @override
  String get profileLogoutButton => 'Logout';

  @override
  String get profileLogoutSubtitle => 'Sign out of your account';

  @override
  String get profileDefaultName => 'CEMTrack User';

  @override
  String get profileAccountActive => 'Account Active';

  @override
  String get profileViewProfile => 'View Profile';

  @override
  String get profileMyProfile => 'My Profile';

  @override
  String get profilePhotoLabel => 'Profile Photo';

  @override
  String get profilePhotoHint => 'JPG or PNG, max. 1MB';

  @override
  String get profileNameMinLength => 'Name must be at least 2 characters';

  @override
  String get profileNameMaxLength => 'Name must be at most 50 characters';

  @override
  String get profilePhoneHint => 'e.g. 0812xxxxxxx';

  @override
  String get profileSelectDateOfBirth => 'Select date of birth';

  @override
  String get profileGenderMale => 'Male';

  @override
  String get profileGenderFemale => 'Female';

  @override
  String get profileAddressHint => 'Home address';

  @override
  String get profileAddressMaxLength =>
      'Address must be at most 200 characters';

  @override
  String get profileCancelButton => 'Cancel';

  @override
  String get profileSaveButton => 'Save';

  @override
  String get profilePhoneDigitsError => 'Phone number must be 8-15 digits.';

  @override
  String get profileUpdateSuccess => 'Profile updated successfully';

  @override
  String get profileVersionPrefix => 'Version ';

  @override
  String get profileFeaturePantauEmisiTitle => 'Monitor Vehicle Emissions';

  @override
  String get profileFeaturePantauEmisiDesc =>
      'View average daily, weekly,\nmonthly, and yearly emissions.';

  @override
  String get profileFeatureFuelTitle => 'Fuel Comparison';

  @override
  String get profileFeatureFuelDesc =>
      'Compare emissions between Gasoline and\nDiesel.';

  @override
  String get profileFeatureHistoryTitle => 'Trip History';

  @override
  String get profileFeatureHistoryDesc =>
      'Check the emission history of every\ntrip you take.';

  @override
  String get profileFeatureDataTitle => 'Accurate Data';

  @override
  String get profileFeatureDataDesc =>
      'Emission calculations based on official\nand trusted emission factors.';

  @override
  String get profileCopyrightSuffix => '. All rights reserved.';

  @override
  String get vehiclesDeleteConfirmTitle => 'Delete this vehicle?';

  @override
  String vehiclesDeleteConfirmContent(String name, String plate) {
    return '$name ($plate) will be removed from your vehicle list.';
  }

  @override
  String get vehiclesDeleteButton => 'Delete';

  @override
  String get vehiclesAvgEmission => 'Average Emission';

  @override
  String get vehiclesTotalEmissionThisMonth => 'Total Emission This Month';

  @override
  String get vehiclesListTitle => 'My Vehicle List';

  @override
  String get vehiclesListSubtitle =>
      'Manage your vehicle data for more accurate emission calculations.';

  @override
  String vehiclesYearText(String year) {
    return 'Year $year';
  }

  @override
  String get vehiclesFuelConsumptionUnknown => 'Fuel Consumption -';

  @override
  String get vehiclesNoEmissionData => 'No emission data yet';

  @override
  String get vehiclesDetailTitle => 'Vehicle Detail';

  @override
  String get vehiclesEditButton => 'Edit';

  @override
  String get vehiclesTypeLabel => 'Vehicle Type';

  @override
  String get vehiclesFuelLabel => 'Fuel Type';

  @override
  String get vehiclesProductionYear => 'Production Year';

  @override
  String get vehiclesFuelConsumptionAvg => 'Average Fuel Consumption';

  @override
  String get vehiclesEstimatedEmission => 'Estimated Emission';

  @override
  String get vehiclesNoData => 'No data yet';

  @override
  String get vehiclesLast7Days => 'Last 7 Days';

  @override
  String get vehiclesLast30Days => 'Last 30 Days';

  @override
  String get vehiclesLast90Days => 'Last 90 Days';

  @override
  String get vehiclesUsageStatsTitle => 'Usage Statistics';

  @override
  String get vehiclesMaintenanceTipsTitle => 'Maintenance & Emission Tips';

  @override
  String get vehiclesNoTips => 'No tips yet.';

  @override
  String get vehiclesCloseButton => 'Close';

  @override
  String get vehiclesTypeMotorcycle => 'Motorcycle';

  @override
  String get vehiclesTypeGeneric => 'Vehicle';

  @override
  String vehiclesTripsWithUnit(int count) {
    return '$count trips';
  }

  @override
  String get vehiclesEmptyStateText => 'No vehicle yet.';

  @override
  String get adminDashboardTitle => 'Admin Dashboard';

  @override
  String get adminDashboardSubtitle =>
      'Monitor Emission Analysis and User Activity';

  @override
  String get adminThisPeriod => 'this period';

  @override
  String get adminEmissionSummaryTitle => 'Emission Summary';

  @override
  String get adminAvgEcoScore => 'Average Eco Score';

  @override
  String get adminPointsUnit => 'points';

  @override
  String get adminTotalEmissionPerGas => 'Total Emission per Gas';

  @override
  String get adminEmissionDistributionPerGas => 'Emission Distribution per Gas';

  @override
  String adminTopVehiclesByGas(String gas) {
    return 'Top Vehicles by $gas (Kg)';
  }

  @override
  String adminTopUsersByGas(String gas) {
    return 'Top Users by $gas (Kg)';
  }

  @override
  String get adminNoUserData => 'No user data yet.';

  @override
  String get adminEmissionsChartTitle =>
      'Total Diesel & Gasoline Emission Chart by 3 Gas Types';

  @override
  String get adminVisitsChartTitle => 'User Visits Chart';

  @override
  String get adminVisitsChartSubtitle =>
      'Login and unique user trend over time';

  @override
  String get adminVisitsTotalLabel => 'Total Visits';

  @override
  String get adminVisitsUniqueLabel => 'Unique Users';

  @override
  String get adminVisitsPeriodWeek => '7 Days';

  @override
  String get adminVisitsPeriodMonth => '30 Days';

  @override
  String get adminVisitsPeriodYear => 'Monthly';

  @override
  String get adminVisitsPeak => 'Peak visits';

  @override
  String get adminVisitsAverage => 'Average visits';

  @override
  String get adminVisitsPerDay => '/ day';

  @override
  String get adminVisitsEmpty => 'No login data for this period yet.';

  @override
  String get adminVisitsLoadError => 'Failed to load the visits chart.';

  @override
  String get adminRecentActivityTitle => 'Recent Activity';

  @override
  String get adminNoSignificantChanges => 'No significant changes this period.';

  @override
  String get adminPeriodLast7Days => 'Last 7 Days';

  @override
  String get adminNotificationsTitle => 'Notifications';

  @override
  String get adminMarkAllRead => 'Mark all as read';

  @override
  String get adminViewAllNotifications => 'View All Notifications';

  @override
  String get adminReportTitle => 'AI Report';

  @override
  String get adminCollapseMenu => 'Collapse menu';

  @override
  String get adminExpandMenu => 'Expand menu';

  @override
  String get adminContactSuperadmin => 'Contact the superadmin';

  @override
  String get adminAllSystemUsers => 'All system users';

  @override
  String get adminAllSystemVehicles => 'All system vehicles';

  @override
  String get adminSinceLabel => 'Admin Since';

  @override
  String get adminProfileQuote =>
      'Every admin decision affects the accuracy of emission data for all users.';

  @override
  String get adminRoleAccessLevel => 'Role / Access Level';

  @override
  String get adminPasswordLastChanged => 'Password Last Changed';

  @override
  String get adminNeverChanged => 'Never changed';

  @override
  String get adminEditAboutDesc => 'Edit information about the app';

  @override
  String get adminManageFaqDesc => 'Manage the help center and FAQs';

  @override
  String get adminCacheCleared => 'App cache cleared successfully.';

  @override
  String get adminNotifSystemOn => 'System notifications are on';

  @override
  String get adminNotifSystemOff => 'System notifications are off';

  @override
  String get adminSystemNotifTitle => 'System Notifications';

  @override
  String get adminSystemNotifDesc => 'Notification bell across all Admin menus';

  @override
  String get adminManageContentLabel => 'Manage App Content';

  @override
  String get adminEditAboutCemtrackDesc =>
      'Edit information about the CEMTrack app';

  @override
  String get adminManageFaqListDesc =>
      'Manage the list of frequently asked questions';

  @override
  String get adminEmissionInsightTitle => 'Emission Measurement Insight';

  @override
  String get adminEmissionInsightDesc =>
      'The \"Did You Know?\" text on the user page';

  @override
  String get adminEcoTipsManageDesc =>
      'The tip list in the \"Eco-Friendly Tips\" card';

  @override
  String get adminEditPrivacyDesc => 'Edit user data and privacy terms';

  @override
  String get adminAppDataLabel => 'App Data';

  @override
  String get adminBottomNavLaporan => 'Report';

  @override
  String get adminDataUpdateSuccess => 'Data updated successfully';

  @override
  String adminSortOrderValue(int order) {
    return 'Order: $order';
  }

  @override
  String get adminSortOrderFieldLabel => 'Order (lower number shows first)';

  @override
  String get adminEditAboutTitle => 'Edit About the App';

  @override
  String get adminAboutBannerTitle => 'Information about the app';

  @override
  String get adminAboutBannerDesc =>
      'This information will be shown\non the app\'s about page.';

  @override
  String get adminAppNameLabel => 'App Name';

  @override
  String get adminAppVersionLabel => 'App Version';

  @override
  String get adminAppDescLabel => 'App Description';

  @override
  String get adminSaveChanges => 'Save Changes';

  @override
  String get adminDeleteTipConfirmTitle => 'Delete this tip?';

  @override
  String get adminTipDeleted => 'Tip deleted';

  @override
  String get adminManageEcoTipsTitle => 'Manage Eco-Friendly Tips';

  @override
  String get adminAddTip => 'Add Tip';

  @override
  String get adminEditTip => 'Edit Tip';

  @override
  String get adminNoTipsYet => 'No tips yet. Tap \"Add Tip\" to create one.';

  @override
  String get adminTipTitleLabel => 'Title';

  @override
  String get adminTipContentLabel => 'Tip Content';

  @override
  String get adminDeleteInsightConfirmTitle => 'Delete this insight?';

  @override
  String get adminInsightDeleted => 'Insight deleted';

  @override
  String get adminManageInsightTitle => 'Manage Emission Measurement Insight';

  @override
  String get adminAddInsight => 'Add Insight';

  @override
  String get adminEditInsight => 'Edit Insight';

  @override
  String get adminNoInsightsYet =>
      'No insights yet. Tap \"Add Insight\" to create one.';

  @override
  String get adminInsightTitleLabel => 'Insight Title';

  @override
  String get adminInsightContentLabel => 'Insight Content';

  @override
  String get adminEditFaqTitle => 'Edit Help & FAQ';

  @override
  String get adminManageFaqBannerTitle => 'Manage questions & answers';

  @override
  String get adminManageFaqBannerDesc =>
      'Add, edit, or delete FAQs that\nusers ask most often.';

  @override
  String get adminFaqListTitle => 'FAQ List';

  @override
  String get adminAddFaqNew => 'Add New FAQ';

  @override
  String get adminDeleteFaqTitle => 'Delete FAQ';

  @override
  String get adminDeleteFaqConfirmContent =>
      'Are you sure you want to delete this FAQ?';

  @override
  String get adminEditFaqTitleShort => 'Edit FAQ';

  @override
  String get adminQuestionFieldLabel => 'Question (Title)';

  @override
  String get adminQuestionHint => 'e.g. How do I reset my password?';

  @override
  String get adminAnswerFieldLabel => 'Answer (Description)';

  @override
  String get adminAnswerHint => 'Write the full answer or description here...';

  @override
  String get adminCreateFaqBannerTitle => 'Create New FAQ';

  @override
  String get adminEditFaqBannerDesc =>
      'Update the question and answer\nas needed.';

  @override
  String get adminCreateFaqBannerDesc =>
      'Enter a question and answer\nto help your users.';

  @override
  String get adminSaveFaq => 'Save FAQ';

  @override
  String get adminManagePrivacyTitle => 'Manage Privacy Policy';

  @override
  String get adminPrivacyContentLabel => 'Privacy Policy Content';

  @override
  String get adminPrivacyContentHint =>
      'Write the full privacy policy here. Separate sections with a blank line.';

  @override
  String get adminPrivacyBannerDesc =>
      'This text will be shown in the \"Privacy Policy\" popup\nusers can open from the Settings menu.';

  @override
  String get validatorThisField => 'This field';

  @override
  String get validatorVersionLabel => 'Version';

  @override
  String validatorRequiredField(String label) {
    return '$label must be filled in';
  }

  @override
  String validatorMinLength(String label, int min) {
    return '$label must be at least $min characters';
  }

  @override
  String validatorMustBeNumber(String label) {
    return '$label must be a number';
  }

  @override
  String validatorMinValue(String label, int min) {
    return '$label must be at least $min';
  }

  @override
  String validatorVersionFormat(String label) {
    return '$label must be in number format, e.g. 1.2.0';
  }

  @override
  String get adminValidatorAppName => 'App name';

  @override
  String get adminValidatorAppVersion => 'App version';

  @override
  String get adminValidatorAppDesc => 'App description';

  @override
  String get adminValidatorTipContent => 'Tip content';

  @override
  String get adminValidatorOrder => 'Order';

  @override
  String get adminValidatorInsightTitle => 'Insight title';

  @override
  String get adminValidatorInsightContent => 'Insight content';

  @override
  String get adminValidatorQuestion => 'Question';

  @override
  String get adminValidatorAnswer => 'Answer';

  @override
  String get adminValidatorPrivacyContent => 'Privacy policy content';

  @override
  String get adminReportHeaderTitle => 'Emission Prediction Report';

  @override
  String get adminReportHeaderSubtitle =>
      'AI analysis based on LSTM, N-BEATS & XAI';

  @override
  String adminReportErrorMessage(String error) {
    return 'An error occurred: $error';
  }

  @override
  String get adminPredictionByGasTitle => 'Prediction by Gas';

  @override
  String get adminSelectPredictionPeriod => 'Select Prediction Period';

  @override
  String get adminPeriodTabWeek => 'Week';

  @override
  String get adminPeriodTabMonth => 'Month';

  @override
  String get adminPeriodTabYear => 'Year';

  @override
  String get adminLast30DaysDropdown => 'Last 30 Days';

  @override
  String get adminLast1YearDropdown => 'Last 1 Year';

  @override
  String get adminPredictionCo2Title => 'CO₂ Prediction';

  @override
  String get adminPredictionCh4Title => 'CH₄ Prediction';

  @override
  String get adminPredictionN2oTitle => 'N₂O Prediction';

  @override
  String get adminTotalPredictedEmission => 'Total Predicted Emission';

  @override
  String get adminVsPreviousPeriod => 'vs previous period';

  @override
  String adminTrendChartTitle(String period) {
    return 'Emission Prediction Trend ($period)';
  }

  @override
  String get adminActualLegend => 'Actual';

  @override
  String adminPredictedModelLegend(String model) {
    return '$model Prediction';
  }

  @override
  String get adminNext4Days => 'Next 4 Days';

  @override
  String get adminNext4Years => 'Next 4 Years';

  @override
  String get adminNext4Months => 'Next 4 Months';

  @override
  String get adminCo2FullName => 'CO₂ (Carbon Dioxide)';

  @override
  String get adminCh4FullName => 'CH₄ (Methane)';

  @override
  String get adminN2oFullName => 'N₂O (Nitrous Oxide)';

  @override
  String get adminFuelTypeBensin => 'Fuel Type: Gasoline';

  @override
  String get adminFuelTypeDiesel => 'Fuel Type: Diesel';

  @override
  String get adminViewShapAnalysis => 'View SHAP Value analysis';

  @override
  String get adminPredictionByFuelTitle => 'Prediction by Fuel Type';

  @override
  String get adminXaiFactorsTitle => 'Most Influential Factors (XAI)';

  @override
  String get vehicleEditSuccessMessage => 'Vehicle updated successfully';

  @override
  String get vehicleManageFormTitle => 'Manage Vehicle';

  @override
  String get vehicleManageFormSubtitle => 'Add your vehicle information';

  @override
  String get vehiclePhotoSectionTitle => 'Vehicle Photo';

  @override
  String get vehiclePhotoSectionSubtitle =>
      'Upload a vehicle photo for identification';

  @override
  String get vehicleUploadPhotoLabel => 'Upload Vehicle Photo';

  @override
  String get vehiclePhotoFormatHint => 'JPG, PNG (less than 1MB)';

  @override
  String get vehicleNameSectionTitle => 'Vehicle Name';

  @override
  String get vehicleNameSectionSubtitle => 'Your vehicle\'s name';

  @override
  String get vehicleNameHint => 'Enter Vehicle Name';

  @override
  String get vehicleFuelSectionTitle => 'Fuel Type';

  @override
  String get vehicleFuelSectionSubtitle =>
      'Choose the fuel type your vehicle uses';

  @override
  String get vehicleFuelSolarLabel => 'Diesel';

  @override
  String get adminVehicleYearTitle => 'Production Year';

  @override
  String get adminVehicleYearSubtitle =>
      'The production year affects emission levels';

  @override
  String get vehicleYearHint => 'Select Production Year';

  @override
  String get vehicleEngineSectionTitle => 'Engine Capacity';

  @override
  String get vehicleEngineSectionSubtitle =>
      'Engine capacity affects exhaust gas emissions';

  @override
  String get vehicleEngineNotNumberError => 'only accepts numbers';

  @override
  String get vehicleEngineRangeError =>
      'Unreasonable engine capacity (1-10000 cc)';

  @override
  String get vehicleEngineHint => 'Enter Engine Capacity';

  @override
  String get vehicleStatusSectionTitle => 'Vehicle Status';

  @override
  String get vehicleStatusSectionSubtitle =>
      'Set the vehicle\'s active status for emission measurement';

  @override
  String get vehicleStatusInUse => 'In use';

  @override
  String get vehicleStatusNotInUse => 'Not in use';

  @override
  String get vehiclePlateSectionTitle => 'License Plate';

  @override
  String get vehiclePlateSectionSubtitle =>
      'Enter the license plate to help identify the vehicle';

  @override
  String get vehiclePlateFormatExamplePrefix => 'Example format: ';

  @override
  String get vehiclePlateFormatExampleSuffix =>
      ' (region letters, numbers, sub-region letters)';

  @override
  String get vehiclePlateFormatError =>
      'Invalid plate format. Use 1-2 region letters, 1-4 numbers, then 1-4 sub-region letters (e.g. B1234ABC)';

  @override
  String get vehiclePlateHint => 'License Plate (e.g. B1234ABC)';

  @override
  String get adminAllFieldsRequiredSnackbar => 'all fields must be filled in';

  @override
  String get vehiclePhotoFormatHintMax => 'JPG, PNG (max. 1MB)';

  @override
  String get vehiclePlateDuplicateError =>
      'This plate number is already registered';

  @override
  String get vehicleAddSuccessMessage => 'Vehicle added successfully';

  @override
  String get updatePasswordTitle => 'Change Password';

  @override
  String get updatePasswordSubtitle => 'Enter your old and new password';

  @override
  String get updatePasswordOldLabel => 'Old Password';

  @override
  String get updatePasswordOldHint => 'Enter old password';

  @override
  String get updatePasswordNewLabel => 'New Password';

  @override
  String get updatePasswordNewHint => 'Enter new password';

  @override
  String get updatePasswordMinLengthError =>
      'password must be at least 8 characters';

  @override
  String get updatePasswordCaseError =>
      'password must contain uppercase and lowercase letters';

  @override
  String get updatePasswordSymbolError =>
      'password must contain a number or symbol';

  @override
  String get updatePasswordSameAsOldError =>
      'new password must not be the same as the old password';

  @override
  String get updatePasswordMinLengthHint => 'At least 8 characters';

  @override
  String get updatePasswordCaseHint =>
      'Contains uppercase and lowercase letters';

  @override
  String get updatePasswordSymbolHint => 'Contains a number and symbol';

  @override
  String get updatePasswordConfirmLabel => 'Confirm New Password';

  @override
  String get updatePasswordConfirmHint => 'Confirm new password';

  @override
  String get updatePasswordMismatchError => 'passwords do not match';

  @override
  String get updatePasswordSaveButton => 'Save Password';

  @override
  String get updatePasswordSuccessMessage => 'Password updated successfully.';

  @override
  String get tripRouteDialogTitle => 'Trip Route';

  @override
  String get tripDepartureLabel => 'Departure';

  @override
  String get tripArrivalLabel => 'Arrival';

  @override
  String get tripUnknownLocation => 'Unknown location';

  @override
  String get tripMaxSpeedLabel => 'Max Speed';

  @override
  String tripDurationMinutesOnly(int m) {
    return '${m}m';
  }

  @override
  String get tripOpenInGoogleMapsButton => 'Open in Google Maps';

  @override
  String get tripMapsOpenError => 'Couldn\'t open Google Maps.';

  @override
  String get vehicleAddDialogTitle => 'Add New Vehicle';

  @override
  String get vehicleEditDialogTitle => 'Edit Vehicle';

  @override
  String get vehicleDialogSubtitle => 'Complete your vehicle information';

  @override
  String get vehiclePhotoDialogSubtitle =>
      'Upload a vehicle photo for identification (Max. 1MB, JPG/PNG)';

  @override
  String get vehicleNameDialogHint => 'Enter your vehicle\'s name';

  @override
  String get vehicleNameExampleHint =>
      'e.g. Honda Beat 2021, Toyota Avanza, etc.';

  @override
  String get vehiclePlateDialogHint => 'Enter license plate';

  @override
  String get vehiclePlateFormatErrorShort =>
      'Invalid plate format (e.g. B1234ABC)';

  @override
  String get vehiclePlateDuplicateErrorShort =>
      'This plate number is already registered';

  @override
  String get vehiclePlateExampleHint =>
      'e.g. B1234XYZ (region letters, numbers, sub-region letters)';

  @override
  String get vehicleFuelDialogSubtitle => 'Choose the fuel type used';

  @override
  String get vehicleYearDialogHint => 'Select production year';

  @override
  String get vehicleEngineDialogHint => 'Enter engine capacity';

  @override
  String get vehicleStatusDialogSubtitle =>
      'Set the vehicle status for emission measurement';

  @override
  String get vehicleSaveButton => 'Save Vehicle';

  @override
  String get vehiclePhotoSelectedTitle => 'Vehicle photo selected';

  @override
  String get vehiclePhotoTapToChange => 'Tap to change photo';

  @override
  String get vehiclePhotoClickToUpload => 'Click to upload photo';

  @override
  String get vehiclePhotoDragDropHint => 'or drag and drop here';

  @override
  String get vehicleEngineExampleHint => 'e.g. 110, 150, 200, etc.';

  @override
  String get notificationEmptyState => 'No notifications yet.';

  @override
  String get notificationStartLocationUnknown => 'unknown start location';

  @override
  String get notificationEndLocationUnknown => 'end location not recorded';

  @override
  String get notificationEmissionCompletedTitle =>
      'Emission Measurement Completed';

  @override
  String get notificationEmptyStateEmission =>
      'No emission measurement notifications yet.';

  @override
  String notificationTripDescription(
    String start,
    String end,
    String distance,
    String startClock,
    String endClock,
  ) {
    return 'Trip from $start to $end covering $distance km recorded successfully. From $startClock to $endClock.';
  }

  @override
  String get themeModeSheetSubtitle =>
      'Choose the app\'s appearance to suit your preference';

  @override
  String get themeModeLightLabel => 'Light';

  @override
  String get themeModeLightDesc => 'Always use light appearance';

  @override
  String get themeModeDarkLabel => 'Dark';

  @override
  String get themeModeDarkDesc => 'Always use dark appearance';

  @override
  String get themeModeSystemLabel => 'Follow System';

  @override
  String get themeModeSystemDesc => 'Matches your device settings';

  @override
  String get vehicleHistoryDialogTitle => 'Emission Per Vehicle';

  @override
  String get vehicleHistoryDialogSubtitle => 'Monitor vehicle emissions';

  @override
  String get vehicleChangeButton => 'Change';

  @override
  String get vehicleHistorySummaryTitle => 'Daily Average Summary';

  @override
  String get vehicleHistoryTotalEmission => 'Total Emission';

  @override
  String get vehiclePerDayUnit => 'g/day';

  @override
  String get perDaySuffix => 'day';

  @override
  String get vehicleEmissionTrendTitle => 'Emission Trend';

  @override
  String get vehicleNoEmissionDataYet => 'No emission data yet';

  @override
  String get vehicleLast4WeeksLabel => 'Last 4 Weeks';

  @override
  String get vehicleLast6MonthsLabel => 'Last 6 Months';

  @override
  String get vehicleLast3YearsLabel => 'Last 3 Years';

  @override
  String vehicleGasFallbackLabel(int n) {
    return 'Gas $n';
  }

  @override
  String get vehicleEmissionDetailTitle => 'Emission Detail';

  @override
  String get vehicleEmissionDetailSubtitle =>
      'Daily average based on the selected period';

  @override
  String get vehicleCo2FullLabel => 'Carbon Dioxide (CO₂)';

  @override
  String get vehicleCh4FullLabel => 'Methane (CH₄)';

  @override
  String get vehicleN2oFullLabel => 'Nitrous Oxide (N₂O)';

  @override
  String get tripHistorySubtitleDetail =>
      'Start/end time, distance, and CO2/CH4/N2O emissions per trip';

  @override
  String get tripSearchDateHint => 'Search date (e.g. 2026-08)';

  @override
  String get tripClearFilterButton => 'Clear Filter';

  @override
  String get tripDateTimeColumnHeader => 'Date & Time';

  @override
  String get tripDistanceColumnHeader => 'Distance (Km)';

  @override
  String get tripNoDataInRange => 'No trip data in this range.';

  @override
  String tripRecordedAt(String time) {
    return 'Recorded $time';
  }

  @override
  String tripPaginationSummary(int total, int current, int last) {
    return '$total entries - Page $current/$last';
  }

  @override
  String get speedUnitShort => 'km/h';

  @override
  String get splashSubtitle => 'Monitor your vehicle emissions smartly';

  @override
  String authGoogleSignInFailed(String error) {
    return 'Failed to sign in with Google: $error';
  }

  @override
  String get authGoogleTokenInvalid =>
      'Google did not return a valid ID token.';

  @override
  String get authEmailRequired => 'Email is required';

  @override
  String get authEmailInvalidFormat => 'Invalid email format';

  @override
  String get authPasswordRequired => 'Password is required';

  @override
  String get authPasswordMinLength => 'Password must be at least 8 characters';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authFillAllFieldsRequired =>
      'All fields must be filled in correctly';

  @override
  String get authEmailHint => 'Enter your email';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authSignInLabel => 'Sign In';

  @override
  String get authFeatureTrackTripsTitle => 'Track Trips';

  @override
  String get authFeatureViewStatsTitle => 'View Statistics';

  @override
  String get authOperationCancelled => 'Operation Cancelled';

  @override
  String get loginHeroTitleLine1 => 'Track Your Trips,';

  @override
  String get loginHeroTitleLine2 => 'Reduce Emissions';

  @override
  String get loginHeroDescription =>
      'CEMTrack helps you log trips, measure vehicle emissions, and contribute to a greener future.';

  @override
  String get loginFeatureMeasureTitle => 'Measure Emissions';

  @override
  String get loginFeatureMeasureSubtitleDesktop => 'In real time';

  @override
  String get loginFeatureTrackSubtitle => 'With GPS';

  @override
  String get loginFeatureStatsSubtitleDesktop => 'Easy analytics';

  @override
  String get loginMobileHeroLine1 => 'Together towards a\ncleaner environment';

  @override
  String get loginMobileHeroLine2 => 'Small journeys\nfor a greener\nfuture.';

  @override
  String get loginWelcomeBackTitle => 'Welcome Back';

  @override
  String get loginWelcomeBackSubtitle => 'Sign in to your account to continue';

  @override
  String get loginPasswordHint => 'Enter your password';

  @override
  String get loginForgotPasswordLink => 'Forgot password?';

  @override
  String get loginEmailNotVerified => 'Email not verified yet';

  @override
  String get loginResendVerification => 'Resend';

  @override
  String get loginOrSignInWith => 'or sign in with';

  @override
  String get loginWithGoogle => 'Sign in with Google';

  @override
  String get loginNoAccountYet => 'Don\'t have an account? ';

  @override
  String get loginRegisterNow => 'Register now';

  @override
  String get loginEcoBadgeText => 'Together towards a cleaner environment';

  @override
  String get loginMobileFeatureMeasureSubtitle => 'Real-time';

  @override
  String get loginMobileFeatureTrackTitle => 'Track';

  @override
  String get loginMobileFeatureStatsTitle => 'Stats';

  @override
  String get loginMobileFeatureStatsSubtitle => 'Easy to read';

  @override
  String get loginStatTripsValue => '12,450+';

  @override
  String get loginStatTripsLabel => 'Trips';

  @override
  String get loginStatCo2Value => '8.6 tons';

  @override
  String get loginStatCo2Label => 'CO₂ tracked';

  @override
  String get loginStatUsersValue => '1,200+';

  @override
  String get loginStatUsersLabel => 'Active users';

  @override
  String get loginStatTreesValue => '100+';

  @override
  String get loginStatTreesLabel => 'Trees equivalent';

  @override
  String get loginQuoteText =>
      'Every small trip\nmakes a big impact on the environment.';

  @override
  String get registerHeaderTagline => 'Towards Cleaner Transportation';

  @override
  String get registerTitleHeroLine1 => 'Smarter Trips\nfor ';

  @override
  String get registerTitleHeroLine2 => 'a Cleaner Earth';

  @override
  String get registerMobileSubtitle =>
      'Track your trips and vehicle emissions in one app.';

  @override
  String get registerDesktopSubtitle =>
      'CEMTrack helps you monitor trips, measure emissions, and contribute to a greener environment through technology.';

  @override
  String get registerFeatureEmisiTitle => 'Monitor Emissions';

  @override
  String get registerFeatureEmisiSubtitle =>
      'Know the carbon footprint of every trip your vehicle makes.';

  @override
  String get registerFeatureTrackSubtitle =>
      'Save and manage your trip history with ease.';

  @override
  String get registerFeatureStatsSubtitle =>
      'Get insights to drive more efficiently and eco-consciously.';

  @override
  String get registerTogetherBadge => 'Together with CEMTrack';

  @override
  String get registerCardTitle => 'Create Account';

  @override
  String get registerCardSubtitle =>
      'Create an account to start tracking your trips\nand vehicle emissions.';

  @override
  String get registerNameLabel => 'Full Name';

  @override
  String get registerNameHint => 'Enter your full name';

  @override
  String get registerUsernameLabel => 'Username';

  @override
  String get registerUsernameHint => 'Enter your username';

  @override
  String get registerPasswordLabel => 'Password';

  @override
  String get registerConfirmPasswordLabel => 'Confirm Password';

  @override
  String get registerConfirmPasswordHint => 'Re-enter your password';

  @override
  String get registerConfirmPasswordRequired =>
      'Password confirmation is required';

  @override
  String get registerConfirmPasswordMismatch =>
      'Password confirmation does not match';

  @override
  String get registerWithGoogle => 'Sign up with Google';

  @override
  String get registerAlreadyHaveAccount => 'Already have an account? ';

  @override
  String get registerNameRequired => 'Full name is required';

  @override
  String get registerNameTooShort => 'Full name must be at least 2 characters';

  @override
  String get registerNameTooLong => 'Full name must be at most 50 characters';

  @override
  String get registerUsernameRequired => 'Username is required';

  @override
  String get registerUsernameTooShort =>
      'Username must be at least 4 characters';

  @override
  String get registerUsernameTooLong =>
      'Username must be at most 30 characters';

  @override
  String get registerUsernameInvalidChars =>
      'Username may only contain letters, numbers, dots, and underscores';

  @override
  String get registerPasswordCaseError =>
      'Password must contain both uppercase and lowercase letters';

  @override
  String get registerPasswordSymbolError =>
      'Password must contain a number or symbol';

  @override
  String get registerOrSignUpWith => 'or sign up with';

  @override
  String get registerSubmitButton => 'Register';

  @override
  String get forgotPasswordHeaderTagline => 'Towards a Cleaner Future';

  @override
  String get forgotPasswordSceneBadge => 'Every Journey, a Better Impact';

  @override
  String get forgotPasswordMobileHeroLine1 => 'Together Towards a\n';

  @override
  String get forgotPasswordDesktopHeroLine1 => 'Together\nTowards a\n';

  @override
  String get forgotPasswordHeroHighlight => 'Better Environment';

  @override
  String get forgotPasswordSubtitleMobile =>
      'Track emissions, take action, build a cleaner future.';

  @override
  String get forgotPasswordDesktopSubtitle =>
      'Track emissions, take action, and build a cleaner, more sustainable future.';

  @override
  String get forgotPasswordQuote =>
      'A small step today,\na big impact for tomorrow\'s earth.';

  @override
  String get forgotPasswordTitle => 'Forgot Password';

  @override
  String get forgotPasswordCardSubtitle =>
      'Enter your registered email to receive a password reset OTP code.';

  @override
  String get forgotPasswordStepVerifyOtp => 'Verify OTP';

  @override
  String get forgotPasswordStepNewPassword => 'New Password';

  @override
  String get forgotPasswordOtpButton => 'Send OTP code';

  @override
  String get forgotPasswordOtpHelperText =>
      'We\'ll send an OTP code to your email\nso you can reset your password securely.';

  @override
  String get forgotPasswordOrDivider => 'or';

  @override
  String get forgotPasswordBackToLogin => 'Back to login';

  @override
  String get forgotPasswordInfoTitle =>
      'Make sure the email you enter is active and registered in the system.';

  @override
  String get forgotPasswordInfoSubtitle =>
      'If you don\'t receive the email, check your spam folder or contact an administrator.';

  @override
  String get authOtpTitle => 'Verify OTP';

  @override
  String authOtpSubtitle(String email) {
    return 'We\'ve sent a 6-digit code to $email';
  }

  @override
  String get authOtpEmptyError => 'Please enter the OTP code';

  @override
  String get authOtpVerifyButton => 'Verify OTP Code';

  @override
  String get authOtpResendHelper => 'Didn\'t get the code?';

  @override
  String get authOtpResendAction => 'Resend';

  @override
  String get authOtpResendSuccess => 'OTP code resent. Check your email.';

  @override
  String authOtpExpiresIn(Object time) {
    return 'OTP expires in $time';
  }

  @override
  String get authOtpExpired => 'The OTP has expired. Please request a new OTP.';

  @override
  String get authOtpResendAfterExpiry =>
      'You can request another code after the OTP expires.';

  @override
  String authOtpRequestLimitCountdown(Object time) {
    return 'The 3-request limit has been reached. Try again in $time';
  }

  @override
  String get authNewPasswordTitle => 'Set New Password';

  @override
  String get authNewPasswordSubtitle =>
      'Create a strong new password you\'ll remember';

  @override
  String get authNewPasswordHint => 'Enter new password';

  @override
  String get authConfirmPasswordHint => 'Confirm your new password';

  @override
  String get authSavePasswordButton => 'Save Password';

  @override
  String get authPasswordUpdatedSuccess => 'Password updated successfully.';

  @override
  String get authPasswordRuleMinLength => 'At least 8 characters';

  @override
  String get mfaTitle => 'Two-Factor Authentication';

  @override
  String get mfaIntro =>
      'Optional. When enabled, after your password or Google account is verified, you\'ll need one extra verification step when signing in.';

  @override
  String get mfaOptionOff => 'Off';

  @override
  String get mfaOptionOffDesc =>
      'Sign in with just your password or Google account.';

  @override
  String get mfaOptionEmail => 'Email OTP';

  @override
  String mfaOptionEmailDesc(String email) {
    return 'A 6-digit code is sent to $email every time you sign in.';
  }

  @override
  String get mfaOptionPasskey => 'Passkey';

  @override
  String get mfaPasskeyUnsupported =>
      'Available on CEMTrack Web in a modern browser.';

  @override
  String get mfaPasskeyDescNew =>
      'Face ID, fingerprint, or device PIN. You\'ll be asked to register a passkey.';

  @override
  String mfaPasskeyDescRegistered(int count) {
    return 'Face ID, fingerprint, or device PIN (registered passkeys: $count).';
  }

  @override
  String get mfaActiveBadge => 'Active';

  @override
  String get mfaClose => 'Close';

  @override
  String get mfaSave => 'Save';

  @override
  String get mfaRetry => 'Try again';

  @override
  String get mfaCancel => 'Cancel';

  @override
  String get mfaEnable => 'Enable';

  @override
  String get mfaVerify => 'Verify';

  @override
  String get mfaCurrentPassword => 'Current password';

  @override
  String get mfaCurrentPasswordHelper => 'Required to turn off MFA.';

  @override
  String mfaEnableConfirmHint(String email) {
    return 'First confirm you can receive email at $email.';
  }

  @override
  String mfaDisableConfirmHint(String email) {
    return 'To turn off MFA, confirm with the code sent to $email.';
  }

  @override
  String get mfaCodeLabel => '6-digit code';

  @override
  String get mfaSendCode => 'Send code';

  @override
  String mfaSecondsShort(int seconds) {
    return '${seconds}s';
  }

  @override
  String mfaCodeSentTo(String email) {
    return 'Code sent to $email.';
  }

  @override
  String get mfaEnterPassword => 'Enter your current password.';

  @override
  String get mfaEnterCodeFromEmail => 'Enter the 6-digit code from your email.';

  @override
  String get mfaInvalidSettingsResponse => 'Invalid settings response.';

  @override
  String get mfaDoneOff => 'Two-factor authentication is turned off.';

  @override
  String get mfaDoneEmail =>
      'Two-factor authentication with email OTP is turned on.';

  @override
  String get mfaDonePasskey =>
      'Two-factor authentication with passkey is turned on.';

  @override
  String get mfaLoginTitle => 'Two-Step Verification';

  @override
  String get mfaBackToLogin => 'Back to login';

  @override
  String get mfaUseRecoveryCode => 'Use a recovery code';

  @override
  String get mfaUseOtpInstead => 'Use a verification code';

  @override
  String get mfaRecoveryLoginBody =>
      'Enter one of the recovery codes you saved when enabling two-factor authentication.';

  @override
  String get mfaRecoveryCodeLabel => 'Recovery code';

  @override
  String get mfaRecoveryEnterCode => 'Enter your recovery code.';

  @override
  String get mfaRecoveryManage => 'Manage recovery codes';

  @override
  String mfaRecoveryRemaining(int count) {
    return '$count codes remaining. Each code can only be used once.';
  }

  @override
  String get mfaRecoveryGenerate => 'Generate recovery codes';

  @override
  String get mfaRecoveryRegenerate => 'Replace all recovery codes';

  @override
  String get mfaRecoveryWarning =>
      'Store these codes safely. They are shown only once; generating a new set invalidates the old codes.';

  @override
  String get mfaRecoveryCopy => 'Copy all codes';

  @override
  String get mfaRecoveryCopied => 'Recovery codes copied. Store them safely.';

  @override
  String mfaLoginBody(String email) {
    return 'We sent a 6-digit code to $email. Enter it to finish signing in.';
  }

  @override
  String get mfaYourEmail => 'your email';

  @override
  String get mfaLoginCodeLabel => 'Verification code';

  @override
  String get mfaEnter6Digits => 'Enter the 6-digit verification code.';

  @override
  String get mfaResend => 'Resend code';

  @override
  String mfaResendIn(int seconds) {
    return 'Resend code (${seconds}s)';
  }

  @override
  String get mfaInvalidVerifyResponse => 'Invalid verification response.';

  @override
  String get mfaSessionInvalid => 'Invalid verification session.';

  @override
  String get mfaVerificationCancelled => 'Verification cancelled.';

  @override
  String get mfaPasskeyEnableTitle => 'Enable Passkey';

  @override
  String get mfaPasskeyGoogleIntro =>
      'Confirm the same Google account, then use Face ID, Touch ID, fingerprint, or your device PIN. Biometric data is never sent to CEMTrack.';

  @override
  String get mfaPasskeyIntro =>
      'Use Face ID, Touch ID, fingerprint, or your device PIN. Biometric data is never sent to CEMTrack.';

  @override
  String get mfaGoogleConfirmed => 'Google account confirmed.';

  @override
  String get mfaGoogleReauthNeeded => 'Google re-authentication is required.';

  @override
  String get mfaPickGoogleAccount =>
      'Choose your Google account with the button below.';

  @override
  String get mfaPasskeyOptionsInvalid => 'Invalid passkey options.';

  @override
  String get mfaPasskeyRegistered => 'Passkey registered successfully.';

  @override
  String get mfaGoogleConfirmFirst =>
      'Choose and confirm your Google account first.';

  @override
  String get mfaGoogleNoToken => 'Google did not return a verification token.';

  @override
  String get mfaOptionTotp => 'Authenticator App';

  @override
  String get mfaOptionTotpDescNew =>
      'Google Authenticator, Microsoft Authenticator, or any other TOTP app. You\'ll be asked to scan a QR code.';

  @override
  String get mfaOptionTotpDescRegistered =>
      'Google Authenticator, Microsoft Authenticator, or any other TOTP app.';

  @override
  String get mfaDoneTotp =>
      'Two-factor authentication using an authenticator app is now enabled.';

  @override
  String get mfaTotpEnableTitle => 'Enable Authenticator App';

  @override
  String get mfaTotpResetTitle => 'Change Authenticator App';

  @override
  String get mfaTotpIntro =>
      'Scan the QR code below with Google Authenticator, Microsoft Authenticator, or any other TOTP app, then enter the 6-digit code it shows.';

  @override
  String get mfaTotpGoogleIntro =>
      'Confirm the same Google account, then scan the QR code below with Google Authenticator, Microsoft Authenticator, or any other TOTP app.';

  @override
  String get mfaTotpManualEntry =>
      'Can\'t scan it? Enter this key manually in your app:';

  @override
  String get mfaTotpSecretCopied => 'Key copied to clipboard.';

  @override
  String get mfaTotpEnterCode => 'Code from your authenticator app';

  @override
  String get mfaTotpOptionsInvalid => 'Invalid authenticator app setup.';

  @override
  String get mfaTotpConfirmed => 'Authenticator app confirmed successfully.';

  @override
  String get mfaTotpManageReset => 'Change authenticator device';

  @override
  String get mfaLoginTotpBody =>
      'Open your authenticator app and enter the 6-digit code it shows to finish signing in.';

  @override
  String get unusualLoginTitle => 'Unusual Login Detected';

  @override
  String get unusualLoginBody =>
      'We detected access to your account from a device and location that haven\'t been used before. Please confirm whether this was you.';

  @override
  String get unusualLoginTime => 'Time';

  @override
  String get unusualLoginDevice => 'Device';

  @override
  String get unusualLoginLocation => 'Location';

  @override
  String get unusualLoginIpAddress => 'IP Address';

  @override
  String get unusualLoginRiskLevel => 'Risk Level';

  @override
  String get unusualLoginRiskHigh => 'High';

  @override
  String get unusualLoginRiskMedium => 'Medium';

  @override
  String get unusualLoginUnknownLocation => 'Unknown';

  @override
  String get unusualLoginWarning =>
      'If this wasn\'t you, secure your account right away to protect your data and stop the suspicious session.';

  @override
  String get unusualLoginSecureAccount => 'Secure Account';

  @override
  String get unusualLoginConfirmItsMe => 'Yes, It\'s Me';

  @override
  String get unusualLoginSecured =>
      'Other sessions have been ended. Your account is now more secure.';

  @override
  String get unusualLoginConfirmed => 'Thanks for confirming.';

  @override
  String get historyExportPdf => 'Export PDF';

  @override
  String get historyExportSuccess => 'Trip history PDF is being downloaded.';

  @override
  String get historyExportFailed => 'Failed to export PDF. Please try again.';

  @override
  String get authApkDownloadLabel => 'Android App';

  @override
  String get authApkDownloadTooltip => 'Download the Android app (APK)';

  @override
  String get authApkDialogTitle => 'Download CEMTrack for Android';

  @override
  String get authApkDialogBody =>
      'The APK file will be downloaded to your phone. After it finishes, open the file and allow \"Install from this source\" when Android asks. The app is not distributed through Google Play, so install it only from cemtrack.id.';

  @override
  String get authApkDialogConfirm => 'Download APK';

  @override
  String get authApkDialogCancel => 'Cancel';

  @override
  String get authApkDownloadFailed =>
      'Could not open the download link. Please try again.';

  @override
  String get authApkHashTitle => 'Verify file integrity (SHA-256)';

  @override
  String get authApkHashCopy => 'Copy hash';

  @override
  String get authApkHashCopied => 'Hash copied';

  @override
  String get authApkHashHint =>
      'After downloading, the file\'s hash must match this value. If it differs, do not install it.';

  @override
  String get adminBackupMenuTitle => 'Backup Data';

  @override
  String get adminBackupMenuDesc =>
      'Create, download, and restore application data backups';

  @override
  String get adminBackupTitle => 'Backup Data';

  @override
  String get adminBackupSubtitle =>
      'Manage application data backups to keep your data safe and easy to recover.';

  @override
  String get adminBackupKpiTotal => 'Total Backups';

  @override
  String get adminBackupKpiTotalSubtitle => 'backups stored';

  @override
  String get adminBackupKpiLast => 'Last Backup';

  @override
  String get adminBackupKpiLastEmpty => 'None yet';

  @override
  String get adminBackupKpiLastSize => 'Last Size';

  @override
  String get adminBackupKpiLastSizeEmpty => '-';

  @override
  String get adminBackupCreateTitle => 'Create Backup';

  @override
  String get adminBackupCreateSubtitle =>
      'Choose what to back up and create a backup file.';

  @override
  String get adminBackupIncludeDatabase => 'Main database';

  @override
  String get adminBackupIncludeDatabaseDesc =>
      'User, vehicle, emission, report, app settings, and activity log data.';

  @override
  String get adminBackupIncludeUploads => 'Uploaded files';

  @override
  String get adminBackupIncludeUploadsDesc =>
      'Profile photos, vehicle photos, and bug report attachments uploaded by users.';

  @override
  String get adminBackupCreateButton => 'Create Backup Now';

  @override
  String get adminBackupCreateSuccess => 'Backup created successfully.';

  @override
  String get adminBackupCreateFailed =>
      'Failed to create backup. Please try again.';

  @override
  String get adminBackupValidationNoIncludes =>
      'Select at least one data type to back up.';

  @override
  String get adminBackupRestoreTitle => 'Restore Data';

  @override
  String get adminBackupRestoreNotice =>
      'For safety, restoring is ONLY possible from a backup already listed in the history below - not from a freely uploaded file. Click the restore icon on the row you want to restore.';

  @override
  String get adminBackupHistoryTitle => 'Backup History';

  @override
  String get adminBackupHistorySubtitle =>
      'List of backup files that have been created.';

  @override
  String get adminBackupSearchHint => 'Search filename...';

  @override
  String get adminBackupFilterStatus => 'Status';

  @override
  String get adminBackupStatusSuccess => 'Success';

  @override
  String get adminBackupStatusFailed => 'Failed';

  @override
  String get adminBackupColumnDate => 'Date & Time';

  @override
  String get adminBackupColumnFilename => 'Filename';

  @override
  String get adminBackupColumnIncludes => 'Data Types';

  @override
  String get adminBackupColumnSize => 'Size';

  @override
  String get adminBackupColumnStatus => 'Status';

  @override
  String get adminBackupColumnActions => 'Actions';

  @override
  String get adminBackupTypeManual => 'Manual';

  @override
  String get adminBackupTypeAuto => 'Automatic (pre-restore)';

  @override
  String get adminBackupDownload => 'Download';

  @override
  String get adminBackupRestoreAction => 'Restore';

  @override
  String get adminBackupDelete => 'Delete';

  @override
  String get adminBackupDeleteConfirmTitle => 'Delete this backup?';

  @override
  String adminBackupDeleteConfirmBody(String filename) {
    return '$filename will be permanently deleted from the server and cannot be recovered.';
  }

  @override
  String get adminBackupDeleteSuccess => 'Backup deleted successfully.';

  @override
  String get adminBackupDeleteFailed =>
      'Failed to delete backup. Please try again.';

  @override
  String get adminBackupDownloadFailed =>
      'Failed to create a download link. Please try again.';

  @override
  String adminBackupRestoreConfirmTitle(String filename) {
    return 'Restore from $filename?';
  }

  @override
  String get adminBackupRestoreConfirmBody =>
      'This will OVERWRITE the current application data with this backup\'s contents. A safety backup of the current state will be created first, but this action is still high-risk. Type the confirmation code below to continue.';

  @override
  String get adminBackupRestoreConfirmCodeLabel => 'Your confirmation code:';

  @override
  String get adminBackupRestoreConfirmInputLabel => 'Re-type the code above';

  @override
  String get adminBackupRestoreConfirmButton => 'Yes, Restore Data';

  @override
  String get adminBackupRestoreSuccess => 'Data restored successfully.';

  @override
  String get adminBackupRestoreFailed =>
      'Failed to restore data. Please try again.';

  @override
  String get adminBackupRestoreWrongCode => 'Confirmation code does not match.';

  @override
  String get adminBackupEmpty => 'No backups have been created yet.';

  @override
  String get maintenanceBadge => 'System Update in Progress';

  @override
  String get maintenanceTitleLine1 => 'Under';

  @override
  String get maintenanceTitleLine2 => 'Maintenance';

  @override
  String get maintenanceIntro =>
      'We are performing system maintenance to improve CEMTrack\'s performance and ease of use.';

  @override
  String get maintenanceFeatureServerTitle => 'Server optimization';

  @override
  String get maintenanceFeatureServerDesc =>
      'Improving system speed and stability.';

  @override
  String get maintenanceFeatureSecurityTitle => 'Security improvements';

  @override
  String get maintenanceFeatureSecurityDesc =>
      'Better protection for your data.';

  @override
  String get maintenanceFeatureFixesTitle => 'Minor bug fixes';

  @override
  String get maintenanceFeatureFixesDesc => 'A smoother experience.';

  @override
  String get maintenanceEstimateLabel => 'Estimated completion';

  @override
  String maintenanceRemainingHM(int hours, int minutes) {
    return '$hours h $minutes min left';
  }

  @override
  String maintenanceRemainingM(int minutes) {
    return '$minutes min left';
  }

  @override
  String get maintenanceRemainingSoon => 'Less than 1 minute left';

  @override
  String get maintenanceRemainingUnknown => 'Back soon';

  @override
  String get maintenanceStartedAt => 'Started';

  @override
  String get maintenanceEndsAt => 'Expected end';

  @override
  String get maintenanceTeamNote => 'Note from the team';

  @override
  String get maintenanceRetry => 'Try Again';

  @override
  String get maintenanceChecking => 'Checking...';

  @override
  String get maintenanceAdminLogin => 'Sign in as Admin';

  @override
  String get maintenanceThanks => 'Thank you for your patience.';

  @override
  String get maintenanceStatusServer => 'Server';

  @override
  String get maintenanceServerOnline => 'Connected';

  @override
  String get maintenanceServerOffline => 'Unreachable';

  @override
  String get maintenanceStatusAutoCheck => 'Automatic check';

  @override
  String get maintenanceEveryFifteenSeconds => 'Every 15 seconds';

  @override
  String get maintenanceStatusLastChecked => 'Last checked';

  @override
  String get maintenanceLoginNotice =>
      'Maintenance mode is active. Only admins can sign in.';

  @override
  String get adminMaintenanceMenuTitle => 'Maintenance Mode';

  @override
  String get adminMaintenanceMenuDesc =>
      'Temporarily close the app for regular users, set schedule and message';

  @override
  String get adminMaintenanceTitle => 'Maintenance Mode';

  @override
  String get adminMaintenanceSubtitle =>
      'Control a temporary shutdown of the app for regular users. Admins keep access during maintenance.';

  @override
  String get adminMaintenanceStateOff => 'Off';

  @override
  String get adminMaintenanceStateScheduled => 'Scheduled';

  @override
  String get adminMaintenanceStateActive => 'In progress';

  @override
  String get adminMaintenanceStateOffDesc =>
      'The app is running normally for everyone.';

  @override
  String adminMaintenanceStateScheduledDesc(String time) {
    return 'Starts $time';
  }

  @override
  String adminMaintenanceStateActiveDesc(String time) {
    return 'Ends $time';
  }

  @override
  String get adminMaintenanceSectionSchedule => 'Schedule';

  @override
  String get adminMaintenanceStartNow => 'Start now';

  @override
  String get adminMaintenanceStartLater => 'Schedule a start time';

  @override
  String get adminMaintenanceStartAt => 'Start time';

  @override
  String get adminMaintenanceEndAt => 'Expected end';

  @override
  String get adminMaintenanceQuickDuration => 'Quick duration';

  @override
  String adminMaintenanceDurationMinutes(int count) {
    return '$count min';
  }

  @override
  String adminMaintenanceDurationHours(int count) {
    return '$count h';
  }

  @override
  String get adminMaintenancePickDate => 'Pick date';

  @override
  String get adminMaintenancePickTime => 'Pick time';

  @override
  String get adminMaintenanceMessageLabel => 'Message for users (optional)';

  @override
  String get adminMaintenanceMessageHint => 'Example: Server capacity upgrade';

  @override
  String get adminMaintenanceBlockNote =>
      'While active, regular users cannot sign in or use the app and APK downloads are closed. Admins keep access.';

  @override
  String get adminMaintenanceActivate => 'Enable Maintenance';

  @override
  String get adminMaintenanceSave => 'Save Changes';

  @override
  String get adminMaintenanceEndNow => 'End Now';

  @override
  String get adminMaintenanceConfirmTitle => 'Enable maintenance?';

  @override
  String adminMaintenanceConfirmBodyNow(String time) {
    return 'Regular users will immediately lose access until $time.';
  }

  @override
  String adminMaintenanceConfirmBodyLater(String start, String end) {
    return 'Regular users will lose access from $start until $end.';
  }

  @override
  String get adminMaintenanceConfirmAction => 'Yes, Enable';

  @override
  String get adminMaintenanceEndConfirmTitle => 'End maintenance now?';

  @override
  String get adminMaintenanceEndConfirmBody =>
      'The app becomes available to everyone again right away.';

  @override
  String get adminMaintenanceSaved => 'Maintenance settings saved.';

  @override
  String get adminMaintenanceEnded => 'Maintenance ended.';

  @override
  String get adminMaintenanceLoadError => 'Failed to load maintenance status.';

  @override
  String get adminMaintenanceEndInPast =>
      'The end time must be in the future and after the start time.';

  @override
  String get adminMaintenanceSuperadminOnly =>
      'Only superadmins can change these settings.';

  @override
  String adminMaintenanceUpdatedBy(String name) {
    return 'Last changed by $name';
  }
}
