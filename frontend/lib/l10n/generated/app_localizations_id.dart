// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get navBeranda => 'Beranda';

  @override
  String get navPengukuranEmisi => 'Pengukuran Emisi';

  @override
  String get navRiwayatPerjalanan => 'Riwayat Perjalanan';

  @override
  String get navStatistik => 'Statistik';

  @override
  String get navKendaraanSaya => 'Kendaraan Saya';

  @override
  String get navProfile => 'Profile';

  @override
  String get navPengaturan => 'Pengaturan';

  @override
  String get navBerandaShort => 'Beranda';

  @override
  String get navUkurEmisi => 'Ukur Emisi';

  @override
  String get navRiwayatShort => 'Riwayat';

  @override
  String get navStatistikShort => 'Statistik';

  @override
  String get navKendaraanShort => 'Kendaraan';

  @override
  String get navProfileShort => 'Profile';

  @override
  String get homeTitle => 'Dashboard Pengguna';

  @override
  String get homeSubtitle =>
      'Pantau perjalanan dan kontribusi Anda untuk lingkungan yang lebih bersih.';

  @override
  String get measurementTitle => 'Pengukuran Emisi';

  @override
  String get measurementSubtitle =>
      'Pantau perjalanan, rute, dan estimasi emisi kendaraan Anda secara real-time.';

  @override
  String get measurementSubtitleMobile => 'Siap untuk memulai perjalanan';

  @override
  String get historyTitle => 'Riwayat Perjalanan';

  @override
  String get historySubtitle =>
      'Lihat daftar perjalanan, detail rute, dan ringkasan emisi kendaraan Anda.';

  @override
  String get statisticsTitle => 'Statistik';

  @override
  String get statisticsSubtitle =>
      'Analisis pola perjalanan, jarak, kecepatan, dan emisi kendaraan Anda.';

  @override
  String get vehiclesTitle => 'Kendaraan Saya';

  @override
  String get vehiclesSubtitle =>
      'Kelola kendaraan yang Anda gunakan untuk menghitung emisi perjalanan.';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileSubtitle => 'Kelola informasi akun dan preferensi Anda.';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get settingsSubtitle => 'Kelola preferensi akun dan aplikasi Anda.';

  @override
  String get settingsSecurityLabel => 'Keamanan Akun';

  @override
  String get settingsSecurityValue => 'Aman';

  @override
  String get settingsSecuritySubtitle => 'Akun terlindungi dengan baik';

  @override
  String get settingsNotifLabel => 'Notifikasi';

  @override
  String get settingsNotifActive => 'Aktif';

  @override
  String get settingsNotifInactive => 'Nonaktif';

  @override
  String get settingsNotifSubtitleOn => 'Notifikasi perjalanan aktif';

  @override
  String get settingsNotifSubtitleOff => 'Notifikasi perjalanan dimatikan';

  @override
  String get settingsSyncLabel => 'Sinkronisasi Data';

  @override
  String get settingsSyncValue => 'Tersinkron';

  @override
  String get settingsSyncSubtitle => 'Diperbarui otomatis saat online';

  @override
  String get settingsSyncAutomatic => 'Diperbaharui Otomatis';

  @override
  String get settingsLanguageModeLabel => 'Bahasa / Mode';

  @override
  String get settingsLanguageModeSubtitle => 'Sesuai preferensi Anda';

  @override
  String get settingsAccountSecurity => 'Akun & Keamanan';

  @override
  String get settingsChangePassword => 'Ubah Password';

  @override
  String get settingsChangePasswordDesc =>
      'Ganti password akun Anda secara berkala';

  @override
  String get settingsEmailVerif => 'Verifikasi Email';

  @override
  String get settingsEmailVerifDesc => 'Pastikan akun Anda tetap aman';

  @override
  String get settingsVerified => 'Terverifikasi';

  @override
  String get settings2fa => 'Autentikasi Dua Faktor';

  @override
  String get settings2faDesc => 'Tambahkan lapisan keamanan ekstra';

  @override
  String get settings2faSnackbar => 'Autentikasi dua faktor akan segera hadir.';

  @override
  String get settingsComingSoon => 'Segera hadir';

  @override
  String get settingsActivityHistory => 'Riwayat Aktivitas';

  @override
  String get settingsActivityHistoryDesc =>
      'Lihat riwayat login dan perubahan penting pada akun';

  @override
  String get activityHistoryTitle => 'Riwayat Aktivitas';

  @override
  String get activityHistorySubtitle =>
      'Lihat dan pantau semua aktivitas penting yang terjadi di akun Anda.';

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
      'Cari aktivitas (misalnya: login, ubah, hapus ...)';

  @override
  String get activityHistoryFilterAllTypes => 'Semua Aktivitas';

  @override
  String get activityHistoryFilterAllDevices => 'Semua Perangkat';

  @override
  String get activityHistoryFilterRange7 => '7 Hari Terakhir';

  @override
  String get activityHistoryFilterRange30 => '30 Hari Terakhir';

  @override
  String get activityHistoryFilterRange90 => '90 Hari Terakhir';

  @override
  String get activityHistoryFilterRangeAll => 'Semua Waktu';

  @override
  String get activityHistoryColumnTime => 'Waktu';

  @override
  String get activityHistoryColumnActivity => 'Aktivitas';

  @override
  String get activityHistoryColumnDetail => 'Detail';

  @override
  String get activityHistoryColumnDevice => 'Perangkat';

  @override
  String get activityHistoryColumnLocation => 'Lokasi / IP';

  @override
  String get activityHistoryEmpty => 'Belum ada aktivitas untuk filter ini.';

  @override
  String get activityHistoryLoadError => 'Gagal memuat riwayat aktivitas.';

  @override
  String get activityHistoryRetry => 'Coba lagi';

  @override
  String activityHistoryShowingRange(int from, int to, int total) {
    return 'Menampilkan $from - $to dari $total aktivitas';
  }

  @override
  String get activityHistoryDetailTitle => 'Detail Aktivitas';

  @override
  String get activityHistoryDetailTime => 'Waktu';

  @override
  String get activityHistoryDetailAccount => 'Akun';

  @override
  String get activityHistoryDetailDevice => 'Perangkat';

  @override
  String get activityHistoryDetailIp => 'IP Address';

  @override
  String get activityHistoryDetailLocation => 'Lokasi';

  @override
  String get activityHistoryDetailStatus => 'Status';

  @override
  String get activityHistoryDetailExtra => 'Detail Tambahan';

  @override
  String get activityHistoryDetailUserAgent => 'User Agent';

  @override
  String get activityHistoryDetailMethod => 'Metode Login';

  @override
  String get activityHistoryStatusSuccess => 'Berhasil';

  @override
  String get activityHistoryStatusFailed => 'Gagal';

  @override
  String get activityHistorySelectRowHint =>
      'Pilih salah satu aktivitas di tabel untuk melihat detailnya di sini.';

  @override
  String get activityHistoryUnknownLocation => 'Tidak diketahui';

  @override
  String get activityTypeLogin => 'Login Berhasil';

  @override
  String get activityTypeLogout => 'Logout';

  @override
  String get activityTypeRegister => 'Akun Dibuat';

  @override
  String get activityTypePasswordChange => 'Ubah Password';

  @override
  String get activityTypeMfaChange => 'Ubah Keamanan Akun';

  @override
  String get activityTypeProfileUpdate => 'Ubah Profil';

  @override
  String get activityTypeVehicleCreate => 'Tambah Kendaraan';

  @override
  String get activityTypeVehicleUpdate => 'Ubah Kendaraan';

  @override
  String get activityTypeVehicleDelete => 'Hapus Kendaraan';

  @override
  String get activityTypeUserUpdate => 'Kelola Pengguna';

  @override
  String get activityTypeUserDelete => 'Hapus Pengguna';

  @override
  String get activityTypeSettingsChange => 'Ubah Pengaturan';

  @override
  String get activityTypeExportReport => 'Ekspor Laporan';

  @override
  String get activityTypeCacheClear => 'Hapus Cache';

  @override
  String get activityTypeUploadSettingsChange => 'Pengaturan Upload Diubah';

  @override
  String get navKeamananAkses => 'Keamanan & Akses';

  @override
  String get securityAccessTitle => 'Keamanan & Akses';

  @override
  String get securityAccessSubtitle =>
      'Kelola akses pengguna, peran, dan pengaturan keamanan untuk menjaga sistem tetap aman.';

  @override
  String get securityAccessStatTotalUsers => 'Total Pengguna';

  @override
  String get securityAccessStatSuperadmin => 'Superadmin';

  @override
  String get securityAccessStatAdmin => 'Admin';

  @override
  String get securityAccessStatUser => 'User';

  @override
  String securityAccessNewInDays(int count) {
    return '$count baru dalam 30 hari';
  }

  @override
  String get securityAccessTabUsers => 'Pengguna Sistem';

  @override
  String get securityAccessTabRoles => 'Peran & Hak Akses';

  @override
  String get securityAccessTabPolicy => 'Kebijakan Keamanan';

  @override
  String get securityAccessTabSessions => 'Sesi Aktif';

  @override
  String get securityAccessTabLoginAttempts => 'Login Attempt';

  @override
  String get securityAccessQuickSettings => 'Pengaturan Cepat';

  @override
  String get securityAccessChangeAdminPassword => 'Ubah Password Admin';

  @override
  String get securityAccessChangeAdminPasswordDesc =>
      'Perbarui password akun admin';

  @override
  String get securityAccessTwoFactorDesc =>
      'Aktifkan 2FA untuk keamanan tambahan';

  @override
  String get securityAccessActiveSessionsDesc =>
      'Lihat perangkat yang sedang login';

  @override
  String get securityAccessIpRestriction => 'Batasi Akses IP (Opsional)';

  @override
  String get securityAccessIpRestrictionDesc => 'Atur daftar IP yang diizinkan';

  @override
  String get securityAccessRecentActivity => 'Aktivitas Keamanan Terbaru';

  @override
  String get securityAccessShowAll => 'Lihat Semua';

  @override
  String get securityAccessShowLess => 'Tampilkan Lebih Sedikit';

  @override
  String get securityAccessUserListTitle => 'Daftar Pengguna';

  @override
  String get securityAccessUserListSubtitle =>
      'Pengguna yang dapat mengakses sistem CEMTrack, beserta peran, status, dan informasi login terakhir.';

  @override
  String get securityAccessColumnName => 'Nama';

  @override
  String get securityAccessColumnEmail => 'Email';

  @override
  String get securityAccessColumnRole => 'Peran';

  @override
  String get securityAccessColumnStatus => 'Status';

  @override
  String get securityAccessColumnLastLogin => 'Terakhir Login';

  @override
  String get securityAccessRolesTitle => 'Peran & Hak Akses';

  @override
  String get securityAccessRolesSubtitle =>
      'Ringkasan hak akses berdasarkan peran saat ini. Pengaturan izin granular per-pengguna belum tersedia.';

  @override
  String get securityAccessCapDashboard => 'Lihat Dashboard & Laporan AI';

  @override
  String get securityAccessCapManageUsers =>
      'Kelola pengguna (lihat, aktifkan/nonaktifkan, hapus)';

  @override
  String get securityAccessCapManageUsersCaption =>
      'Admin hanya untuk peran User, Superadmin untuk User & Admin';

  @override
  String get securityAccessCapManageVehicles => 'Kelola data kendaraan';

  @override
  String get securityAccessCapRevokeSessions =>
      'Mencabut sesi login pengguna lain';

  @override
  String get securityAccessCapViewPolicy => 'Lihat Kebijakan Keamanan';

  @override
  String get securityAccessCapEditPolicy => 'Mengubah Kebijakan Keamanan';

  @override
  String get securityAccessCapChangeRole =>
      'Menaikkan/menurunkan peran (user ↔ admin)';

  @override
  String get securityAccessCapSeeAdmins => 'Melihat akun admin lain';

  @override
  String get securityAccessPolicyTitle => 'Kebijakan Keamanan';

  @override
  String get securityAccessPolicySubtitle =>
      'Aturan keamanan yang berlaku untuk seluruh akun di sistem.';

  @override
  String get securityAccessPolicyReadOnlyNotice =>
      'Hanya superadmin yang dapat mengubah kebijakan ini.';

  @override
  String get securityAccessPolicyMinPasswordLength =>
      'Panjang Password Minimum';

  @override
  String get securityAccessPolicyMaxLoginAttempts => 'Batas Percobaan Login';

  @override
  String get securityAccessPolicyLockoutMinutes =>
      'Lama Penguncian Akun (menit)';

  @override
  String get securityAccessPolicyIdleTimeout =>
      'Batas Waktu Sesi Menganggur (menit)';

  @override
  String get securityAccessPolicyIdleTimeoutDesc =>
      'Sesi yang tidak aktif melebihi batas ini akan otomatis dikeluarkan. Kosongkan untuk memakai nilai bawaan server.';

  @override
  String get securityAccessPolicyUseDefault => 'Pakai bawaan';

  @override
  String get securityAccessPolicyRequire2fa => 'Wajib 2FA untuk Admin';

  @override
  String get securityAccessPolicyRequire2faDesc =>
      'Admin/superadmin tanpa 2FA akan diberi tahu saat masuk - tidak memblokir login, supaya tidak terkunci dari jalan untuk menyiapkan 2FA.';

  @override
  String get securityAccessPolicySave => 'Simpan Kebijakan';

  @override
  String get securityAccessPolicySaved =>
      'Kebijakan keamanan berhasil disimpan.';

  @override
  String get securityAccessPolicySaveFailed =>
      'Gagal menyimpan kebijakan. Periksa kembali isiannya.';

  @override
  String get securityAccessSessionsTitle => 'Sesi Aktif';

  @override
  String get securityAccessSessionsSubtitle =>
      'Sesi login yang masih berlangsung di seluruh pengguna yang dapat Anda kelola.';

  @override
  String get securityAccessRevoke => 'Cabut';

  @override
  String get securityAccessRevokeConfirmTitle => 'Cabut sesi ini?';

  @override
  String securityAccessRevokeConfirmBody(String name) {
    return 'Pengguna $name akan langsung dikeluarkan dari sesi ini.';
  }

  @override
  String get securityAccessRevokeSuccess => 'Sesi berhasil dicabut.';

  @override
  String get securityAccessRevokeFailed => 'Gagal mencabut sesi. Coba lagi.';

  @override
  String securityAccessLastActive(String time) {
    return 'Terakhir aktif $time';
  }

  @override
  String get securityAccessLoginAttemptsTitle => 'Login Attempt';

  @override
  String get securityAccessLoginAttemptsSubtitle =>
      'Seluruh percobaan login (berhasil maupun gagal) untuk memantau pola percobaan mencurigakan.';

  @override
  String get securityAccessFilterAll => 'Semua';

  @override
  String get securityAccessFilterSuccessful => 'Berhasil';

  @override
  String get securityAccessFilterFailed => 'Gagal';

  @override
  String get securityAccessReasonWrongPassword => 'Password salah';

  @override
  String get securityAccessReasonAccountLocked => 'Akun terkunci sementara';

  @override
  String get settingsAppPreferences => 'Preferensi Aplikasi';

  @override
  String get settingsTripNotif => 'Notifikasi Perjalanan';

  @override
  String get settingsTripNotifDesc =>
      'Info penting seputar perjalanan dan emisi';

  @override
  String get settingsLanguage => 'Bahasa';

  @override
  String settingsLanguageCurrent(String lang) {
    return 'Saat ini: $lang';
  }

  @override
  String get settingsDisplayMode => 'Mode Tampilan';

  @override
  String settingsDisplayModeCurrent(String mode) {
    return 'Saat ini: $mode';
  }

  @override
  String get settingsUnit => 'Satuan Jarak & Emisi';

  @override
  String get settingsUnitCurrentMetric => 'Saat ini: km & kg CO2e';

  @override
  String get settingsUnitCurrentImperial => 'Saat ini: mi & lb CO2e';

  @override
  String get settingsUnitSheetSubtitle =>
      'Pilih satuan tampilan yang disimpan untuk perangkat ini.';

  @override
  String get settingsUnitMetricLabel => 'Metrik';

  @override
  String get settingsUnitMetricDesc => 'Kilometer (km) dan kilogram CO2e (kg)';

  @override
  String get settingsUnitImperialLabel => 'Imperial';

  @override
  String get settingsUnitImperialDesc => 'Mil (mi) dan pound CO2e (lb)';

  @override
  String get settingsHistoryData => 'Riwayat & Data';

  @override
  String get settingsCheckHistory => 'Cek Histori Emisi Kendaraan';

  @override
  String get settingsCheckHistoryDesc =>
      'Lihat riwayat emisi dari setiap perjalanan';

  @override
  String get settingsExport => 'Ekspor Data Perjalanan';

  @override
  String get settingsExportDesc => 'Unduh riwayat perjalanan dan emisi ke PDF';

  @override
  String get settingsClearCache => 'Hapus Cache';

  @override
  String get settingsClearCacheDesc =>
      'Bersihkan data cache untuk performa optimal';

  @override
  String get settingsHelpInfo => 'Bantuan & Informasi';

  @override
  String get settingsAbout => 'Tentang Aplikasi';

  @override
  String get settingsAboutDesc => 'Informasi seputar aplikasi CEMTrack';

  @override
  String get settingsFaq => 'Bantuan & FAQ';

  @override
  String get settingsFaqDesc => 'Dukungan dan informasi seputar CEMTrack';

  @override
  String get settingsPrivacy => 'Kebijakan Privasi';

  @override
  String get settingsPrivacyDesc => 'Ketentuan data dan privasi pengguna';

  @override
  String get settingsBugReport => 'Lapor Bug & Saran Fitur';

  @override
  String get settingsBugReportDesc =>
      'Laporkan kendala atau usulkan pengembangan fitur';

  @override
  String get bugReportDialogTitle => 'Lapor Bug & Saran Fitur';

  @override
  String get bugReportDialogSubtitle =>
      'Laporkan kendala atau usulkan pengembangan fitur untuk CEMTrack.';

  @override
  String get bugReportTabBug => 'Lapor Bug';

  @override
  String get bugReportTabFeature => 'Saran Fitur';

  @override
  String get bugReportCategoryLabel => 'Kategori';

  @override
  String get bugReportCategoryHintBug => 'Pilih kategori bug';

  @override
  String get bugReportCategoryHintFeature => 'Pilih kategori saran';

  @override
  String get bugReportCategoryDisplay => 'Tampilan/UI';

  @override
  String get bugReportCategoryPerformance => 'Performa/Lambat';

  @override
  String get bugReportCategoryData => 'Data/Sinkronisasi';

  @override
  String get bugReportCategoryAuth => 'Login/Akun';

  @override
  String get bugReportCategoryNotification => 'Notifikasi';

  @override
  String get bugReportCategoryOther => 'Lainnya';

  @override
  String get bugReportFeatureCategoryNew => 'Fitur Baru';

  @override
  String get bugReportFeatureCategoryImprovement => 'Peningkatan Fitur';

  @override
  String get bugReportFeatureCategoryIntegration => 'Integrasi';

  @override
  String get bugReportPageLabel => 'Halaman / Fitur Terkait';

  @override
  String get bugReportPageHint => 'Pilih halaman atau fitur';

  @override
  String get bugReportPageOther => 'Lainnya';

  @override
  String get bugReportTitleLabel => 'Judul Laporan';

  @override
  String get bugReportTitleHintBug => 'Contoh: Tombol simpan tidak berfungsi';

  @override
  String get bugReportTitleHintFeature => 'Contoh: Tambahkan mode offline';

  @override
  String get bugReportDescLabel => 'Deskripsi';

  @override
  String get bugReportDescHintBug =>
      'Jelaskan detail kendala yang Anda temui, termasuk langkah-langkah untuk mereproduksi, pesan error (jika ada), dan hasil yang diharapkan.';

  @override
  String get bugReportDescHintFeature =>
      'Jelaskan fitur yang Anda usulkan, masalah yang ingin diselesaikan, dan manfaatnya bagi pengguna.';

  @override
  String get bugReportDescMaxLength => 'Maks. 1000 karakter';

  @override
  String get bugReportAttachmentLabel => 'Lampiran Screenshot (Opsional)';

  @override
  String get bugReportAttachmentCta => 'Klik untuk mengunggah screenshot';

  @override
  String get bugReportAttachmentHint => 'PNG, JPG, atau WEBP (Maks. 5 MB)';

  @override
  String get bugReportAttachmentSelected => 'Screenshot terlampir';

  @override
  String get bugReportAttachmentTapToChange => 'Ketuk untuk mengganti';

  @override
  String get bugReportAllowContactLabel =>
      'Izinkan tim menghubungi saya untuk tindak lanjut';

  @override
  String get bugReportAllowContactDesc =>
      'Kami dapat menghubungi Anda melalui email terkait laporan ini.';

  @override
  String get bugReportInfoBanner =>
      'Masukan Anda membantu kami meningkatkan kualitas layanan CEMTrack. Setiap laporan dan saran sangat berarti untuk pengembangan sistem yang lebih baik.';

  @override
  String get bugReportCancelButton => 'Batal';

  @override
  String get bugReportSubmitButton => 'Kirim Laporan';

  @override
  String get bugReportValidationError => 'Mohon lengkapi semua kolom wajib.';

  @override
  String get bugReportSuccessMessage =>
      'Laporan berhasil dikirim. Terima kasih atas masukan Anda!';

  @override
  String get bugReportErrorGeneric => 'Gagal mengirim laporan. Coba lagi.';

  @override
  String get adminBugReportsMenuTitle => 'Rekap Laporan Bug & Fitur';

  @override
  String get adminBugReportsMenuDesc =>
      'Lihat ringkasan laporan bug dan usulan fitur pengguna';

  @override
  String get adminBugReportsTitle => 'Rekap Laporan Bug & Fitur';

  @override
  String get adminBugReportsSubtitle =>
      'Monitor, filter, dan tinjau laporan bug dari pengguna serta saran fitur untuk pengembangan CEMTrack.';

  @override
  String get adminBugReportsTabAll => 'Semua Laporan';

  @override
  String get adminBugReportsTabBug => 'Bug';

  @override
  String get adminBugReportsTabFeature => 'Saran Fitur';

  @override
  String get adminBugReportsTabStats => 'Statistik';

  @override
  String get adminBugReportsStatusNew => 'Baru';

  @override
  String get adminBugReportsStatusInReview => 'Ditinjau';

  @override
  String get adminBugReportsStatusInProgress => 'Diproses';

  @override
  String get adminBugReportsStatusDone => 'Selesai';

  @override
  String get adminBugReportsStatusBacklog => 'Backlog';

  @override
  String get adminBugReportsPriorityHigh => 'Tinggi';

  @override
  String get adminBugReportsPriorityMedium => 'Sedang';

  @override
  String get adminBugReportsPriorityLow => 'Rendah';

  @override
  String get adminBugReportsKpiTotal => 'Total Laporan';

  @override
  String get adminBugReportsKpiBug => 'Bug Dilaporkan';

  @override
  String get adminBugReportsKpiFeature => 'Saran Fitur';

  @override
  String get adminBugReportsKpiCompleted => 'Selesai Minggu Ini';

  @override
  String get adminBugReportsTrendLabel => 'dari minggu lalu';

  @override
  String get adminBugReportsSearchHint => 'Cari judul, pelapor, atau fitur...';

  @override
  String get adminBugReportsFilterStatus => 'Status';

  @override
  String get adminBugReportsFilterPriority => 'Prioritas';

  @override
  String get adminBugReportsFilterPeriod => 'Periode';

  @override
  String get adminBugReportsFilterAll => 'Semua';

  @override
  String get adminBugReportsPeriod7 => '7 Hari Terakhir';

  @override
  String get adminBugReportsPeriod30 => '30 Hari Terakhir';

  @override
  String get adminBugReportsPeriod90 => '90 Hari Terakhir';

  @override
  String get adminBugReportsExport => 'Ekspor Rekap';

  @override
  String get adminBugReportsExportFailed =>
      'Gagal mengekspor rekap. Coba lagi.';

  @override
  String adminBugReportsListTitle(int count) {
    return 'Daftar Laporan ($count)';
  }

  @override
  String get adminBugReportsColumnTitle => 'Judul';

  @override
  String get adminBugReportsColumnType => 'Jenis';

  @override
  String get adminBugReportsColumnStatus => 'Status';

  @override
  String get adminBugReportsColumnPriority => 'Prioritas';

  @override
  String get adminBugReportsColumnReporter => 'Pelapor';

  @override
  String get adminBugReportsColumnDate => 'Tanggal';

  @override
  String get adminBugReportsTypeBug => 'Bug';

  @override
  String get adminBugReportsTypeFeature => 'Saran Fitur';

  @override
  String adminBugReportsReporterLine(String name, String date) {
    return 'Dilaporkan oleh $name · $date';
  }

  @override
  String get adminBugReportsSave => 'Simpan';

  @override
  String get adminBugReportsStatsSummary => 'Ringkasan Statistik';

  @override
  String get adminBugReportsStatusBreakdown => 'Status Laporan';

  @override
  String get adminBugReportsRecent => 'Laporan Terbaru';

  @override
  String get adminBugReportsUpdateSuccess => 'Laporan berhasil diperbarui.';

  @override
  String get adminBugReportsUpdateFailed =>
      'Gagal memperbarui laporan. Coba lagi.';

  @override
  String get adminUploadSettingsMenuTitle => 'Pengaturan Upload File';

  @override
  String get adminUploadSettingsMenuDesc =>
      'Atur endpoint upload, tipe file, ukuran maksimum, dan hak akses';

  @override
  String get adminUploadSettingsTitle => 'Pengaturan Upload File';

  @override
  String get adminUploadSettingsSubtitle =>
      'Atur hak akses endpoint upload, tipe file, ukuran maksimum, dan validasi untuk admin maupun pengguna.';

  @override
  String get adminUploadSettingsTabAll => 'Semua Endpoint';

  @override
  String get adminUploadSettingsTabAdmin => 'Admin';

  @override
  String get adminUploadSettingsTabUser => 'User';

  @override
  String get adminUploadSettingsTabGeneral => 'Aturan Umum';

  @override
  String get adminUploadSettingsSearchHint => 'Cari endpoint upload...';

  @override
  String get adminUploadSettingsFilterStatus => 'Status';

  @override
  String get adminUploadSettingsActive => 'Aktif';

  @override
  String get adminUploadSettingsInactive => 'Nonaktif';

  @override
  String get adminUploadSettingsColumnEndpoint => 'Endpoint';

  @override
  String get adminUploadSettingsColumnRole => 'Digunakan Oleh';

  @override
  String get adminUploadSettingsColumnTypes => 'Tipe File';

  @override
  String get adminUploadSettingsColumnMaxSize => 'Maks. Ukuran';

  @override
  String get adminUploadSettingsColumnStatus => 'Status';

  @override
  String get adminUploadSettingsEdit => 'Ubah';

  @override
  String get adminUploadSettingsRoleAdmin => 'Admin';

  @override
  String get adminUploadSettingsRoleUser => 'User';

  @override
  String get adminUploadSettingsRoleBoth => 'Admin & User';

  @override
  String get adminUploadSettingsKpiTotal => 'Total Endpoint';

  @override
  String get adminUploadSettingsKpiTotalSubtitle => 'Semua endpoint upload';

  @override
  String get adminUploadSettingsKpiAdmin => 'Endpoint Admin';

  @override
  String get adminUploadSettingsKpiAdminSubtitle => 'Dipakai sisi admin';

  @override
  String get adminUploadSettingsKpiUser => 'Endpoint User';

  @override
  String get adminUploadSettingsKpiUserSubtitle => 'Dipakai sisi pengguna';

  @override
  String get adminUploadSettingsKpiActive => 'Aturan Aktif';

  @override
  String get adminUploadSettingsKpiActiveSubtitle =>
      'Endpoint yang sedang aktif';

  @override
  String get adminUploadSettingsGeneralTitle => 'Aturan Umum Upload';

  @override
  String get adminUploadSettingsGeneralSubtitle =>
      'Batasan yang berlaku untuk seluruh endpoint upload.';

  @override
  String adminUploadSettingsGeneralCeiling(String size) {
    return 'Batas maksimum mutlak per file: $size - tidak ada endpoint yang bisa disetel melebihi ini.';
  }

  @override
  String adminUploadSettingsGeneralFormats(String formats) {
    return 'Format yang bisa diverifikasi sistem: $formats - hanya format ini yang tersedia saat mengedit endpoint.';
  }

  @override
  String get adminUploadSettingsGeneralRandomName =>
      'Nama file selalu diacak otomatis saat disimpan - nama asli dari pengguna tidak pernah dipakai.';

  @override
  String get adminUploadSettingsGeneralMagicNumber =>
      'Setiap file diverifikasi isi byte sungguhannya (magic number), bukan cuma ekstensi atau Content-Type yang dikirim klien.';

  @override
  String get adminUploadSettingsValidationError =>
      'Pilih minimal satu tipe file dan isi ukuran maksimum yang valid.';

  @override
  String get adminUploadSettingsSaveSuccess =>
      'Pengaturan endpoint berhasil disimpan.';

  @override
  String get adminUploadSettingsSaveFailed =>
      'Gagal menyimpan pengaturan. Coba lagi.';

  @override
  String adminUploadSettingsRoleUsedBy(String role) {
    return 'Digunakan oleh: $role';
  }

  @override
  String adminUploadSettingsMaxSizeHint(String min, String max) {
    return 'Antara $min MB dan $max MB.';
  }

  @override
  String get adminUploadSettingsActiveLabel => 'Endpoint Aktif';

  @override
  String get adminUploadSettingsActiveHint =>
      'Jika dimatikan, unggahan file ke endpoint ini akan ditolak.';

  @override
  String get adminBugReportsNoteLabel => 'Catatan untuk Pelapor';

  @override
  String get adminBugReportsNoteHint =>
      'Catatan ini akan terlihat oleh pengguna di tab Tracking Laporan mereka.';

  @override
  String get adminBugReportsNotePlaceholder =>
      'Tulis catatan singkat untuk pelapor (opsional)...';

  @override
  String get bugReportTabTracking => 'Tracking Laporan';

  @override
  String get bugReportTrackingCloseButton => 'Tutup';

  @override
  String get bugReportTrackingStatTotal => 'Total Laporan';

  @override
  String get bugReportTrackingStatInProgress => 'Diproses';

  @override
  String get bugReportTrackingStatDone => 'Selesai';

  @override
  String get bugReportTrackingSearchHint =>
      'Cari laporan berdasarkan judul atau ID...';

  @override
  String get bugReportTrackingFilterAllStatus => 'Semua Status';

  @override
  String get bugReportTrackingEmpty => 'Belum ada laporan yang dikirim.';

  @override
  String bugReportTrackingSubmittedOn(String date) {
    return 'Dikirim $date';
  }

  @override
  String get bugReportTrackingBackToList => 'Kembali ke Daftar';

  @override
  String get bugReportTrackingSelectPrompt =>
      'Pilih laporan untuk melihat detail.';

  @override
  String get bugReportTrackingStepSubmitted => 'Dikirim';

  @override
  String get bugReportTrackingDetailTitle => 'Detail Laporan';

  @override
  String get bugReportTrackingReportId => 'ID Laporan';

  @override
  String get bugReportTrackingIdCopied => 'ID laporan disalin.';

  @override
  String get bugReportTrackingDateSubmitted => 'Tanggal Kirim';

  @override
  String get bugReportTrackingNoteTitle => 'Catatan dari Tim CEMTrack';

  @override
  String get bugReportTrackingViewFull => 'Lihat Detail Lengkap';

  @override
  String get bugReportTrackingNoAttachment => 'Tidak ada lampiran screenshot.';

  @override
  String get settingsDangerZone => 'Zona Berbahaya';

  @override
  String get settingsDangerZoneWarning =>
      'Tindakan ini tidak dapat dibatalkan.';

  @override
  String get settingsLogout => 'Keluar Akun';

  @override
  String get settingsDeleteAccount => 'Hapus Akun';

  @override
  String get languagePickerTitle => 'Pilih Bahasa';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get languageEnglish => 'English';

  @override
  String get overviewTripsLabel => 'Total Perjalanan';

  @override
  String get overviewTripsUnit => 'perjalanan';

  @override
  String get overviewDistanceLabel => 'Total Jarak';

  @override
  String get overviewEmissionLabel => 'Total Emisi CO₂e';

  @override
  String get overviewGramUnit => 'gram';

  @override
  String get overviewSpeedLabel => 'Rata-rata Kecepatan';

  @override
  String get overviewSpeedUnit => 'km/jam';

  @override
  String get overviewMapTitle => 'Peta Perjalanan Hari Ini';

  @override
  String get overviewMapSubtitleEmpty =>
      'Pantau rute dan lokasi kendaraan secara real-time';

  @override
  String get overviewMapSubtitleTrip =>
      'Menampilkan rute perjalanan terakhir Anda';

  @override
  String get overviewViewRoute => 'Lihat Rute';

  @override
  String get overviewStartMeasurement => 'Mulai Pengukuran';

  @override
  String get overviewMyLocation => 'Lokasi Saya';

  @override
  String get overviewCurrentLocation => 'Lokasi Saat Ini';

  @override
  String get overviewZoomIn => 'Perbesar peta';

  @override
  String get overviewZoomOut => 'Perkecil peta';

  @override
  String get overviewStartLocation => 'Lokasi Awal';

  @override
  String get overviewEndLocation => 'Lokasi Akhir';

  @override
  String get overviewGpsStatus => 'Status GPS';

  @override
  String get overviewLocationUnknown => 'Lokasi tidak diketahui';

  @override
  String get overviewNotStarted => 'Belum dimulai';

  @override
  String get overviewNotFinished => 'Belum selesai';

  @override
  String get overviewRouteSaved => 'Rute tersimpan';

  @override
  String get overviewReadyToUse => 'Siap digunakan';

  @override
  String get overviewWeeklyEmissionTitle => 'Emisi Minggu Ini';

  @override
  String get overviewWeeklyEmissionSubtitle =>
      'Ringkasan emisi dari seluruh perjalanan Anda';

  @override
  String get overviewVehicleCardTitle => 'Kendaraan Saya';

  @override
  String get overviewManage => 'Kelola';

  @override
  String get overviewNoVehicleText =>
      'Belum ada kendaraan. Tambahkan kendaraan untuk mulai.';

  @override
  String get overviewActive => 'Aktif';

  @override
  String get overviewInactive => 'Nonaktif';

  @override
  String get overviewEmissionTargetTitle => 'Target Pengurangan Emisi';

  @override
  String get overviewWeeklyTarget => 'Target Mingguan';

  @override
  String get overviewTargetGoodMessage =>
      'Bagus! Anda berada di jalur yang tepat untuk mencapai target.';

  @override
  String get overviewTargetAlmostMessage =>
      'Target hampir tercapai. Pilih perjalanan yang lebih efisien.';

  @override
  String get overviewEcoTipsTitle => 'Tips Ramah Lingkungan';

  @override
  String get overviewLatestTripsTitle => 'Riwayat Perjalanan Terbaru';

  @override
  String get overviewViewAll => 'Lihat Semua';

  @override
  String get overviewNoTripsText => 'Belum ada perjalanan yang tercatat.';

  @override
  String get overviewRecentTripsTitle => 'Perjalanan Terakhir';

  @override
  String get overviewTableNo => 'No';

  @override
  String get overviewTableRoute => 'Rute Perjalanan';

  @override
  String get overviewTableDate => 'Tanggal';

  @override
  String get overviewTableDistance => 'Jarak';

  @override
  String get overviewTableDuration => 'Durasi';

  @override
  String get overviewTableEmission => 'Emisi';

  @override
  String get overviewTableAvgSpeed => 'Kecepatan Rata-rata';

  @override
  String get overviewTableAction => 'Aksi';

  @override
  String get overviewMinuteUnit => 'mnt';

  @override
  String get overviewViewTripDetail => 'Lihat detail perjalanan';

  @override
  String get adminUsersTitle => 'Manajemen User';

  @override
  String get adminUsersSubtitleSuperadmin =>
      'Kelola semua akun admin & user aplikasi';

  @override
  String get adminUsersSubtitle => 'Kelola semua pengguna aplikasi';

  @override
  String get adminTotalUsers => 'Total User';

  @override
  String get adminActiveUsers => 'User Aktif';

  @override
  String get adminInactiveUsers => 'User Nonaktif';

  @override
  String get adminUsersSearchHint => 'Cari user...';

  @override
  String get adminTrendThisWeek => 'minggu ini';

  @override
  String get adminPctOfTotalUsers => 'dari total user';

  @override
  String get adminUsersRecentActivity => 'Aktivitas User Terbaru';

  @override
  String get adminVehiclesTitle => 'Manajemen Kendaraan';

  @override
  String get adminVehiclesSubtitle => 'Kelola semua kendaraan yang terdaftar';

  @override
  String get adminTotalVehicles => 'Total Kendaraan';

  @override
  String get adminActiveVehicles => 'Kendaraan Aktif';

  @override
  String get adminInactiveVehicles => 'Kendaraan Nonaktif';

  @override
  String get adminVehiclesSearchHint => 'Cari kendaraan...';

  @override
  String get adminPctOfTotalVehicles => 'dari total kendaraan';

  @override
  String get adminTrendVsLastWeek => 'dibanding 7 hari lalu';

  @override
  String get adminFilterStatusLabel => 'Status ';

  @override
  String get adminFilterRoleLabel => 'Role ';

  @override
  String get adminFilterFuelLabel => 'BBM ';

  @override
  String get adminFilterSortLabel => 'Urutkan ';

  @override
  String get adminStatusAll => 'Semua Status';

  @override
  String get adminStatusActive => 'Aktif';

  @override
  String get adminStatusInactive => 'Nonaktif';

  @override
  String get adminRoleAll => 'Semua Role';

  @override
  String get adminRoleAdmin => 'Admin';

  @override
  String get adminRoleUser => 'User';

  @override
  String get adminRoleSuperadmin => 'Superadmin';

  @override
  String get adminFuelAll => 'Semua BBM';

  @override
  String get adminFuelGasoline => 'Bensin';

  @override
  String get adminFuelDiesel => 'Solar';

  @override
  String get adminSortNone => 'Tidak Diurutkan';

  @override
  String get adminSortNewestUser => 'Pengguna Terbaru';

  @override
  String get adminSortNewestVehicle => 'Kendaraan Terbaru';

  @override
  String get adminSortLatestLogin => 'Login Terbaru';

  @override
  String get adminSortOldestLogin => 'Login Terlama';

  @override
  String get adminSortVehicleCount => 'Jumlah Kendaraan';

  @override
  String get adminSortEcoScore => 'Eco Score';

  @override
  String get adminSortDistance => 'Jarak Tempuh';

  @override
  String get adminSortTripCount => 'Jumlah Perjalanan';

  @override
  String get adminSortTotalEmission => 'Total Emisi';

  @override
  String adminPageOf(int current, int total) {
    return 'Halaman $current dari $total';
  }

  @override
  String get adminMetricCo2 => 'CO₂ (g)';

  @override
  String get adminMetricCh4 => 'CH₄ (g)';

  @override
  String get adminMetricN2o => 'N₂O (g)';

  @override
  String get adminMetricDistanceKm => 'Jarak (Km)';

  @override
  String get adminMetricEcoScore => 'Eco Score';

  @override
  String get adminMetricVehicleCount => 'Kendaraan';

  @override
  String get adminMetricTripCount => 'Perjalanan';

  @override
  String get adminLoginHistory => 'Riwayat Login';

  @override
  String get adminMakeUser => 'Jadikan User';

  @override
  String get adminMakeAdmin => 'Jadikan Admin';

  @override
  String adminConfirmDemoteToUser(String name) {
    return 'Jadikan \"$name\" kembali menjadi user biasa?';
  }

  @override
  String adminConfirmPromoteToAdmin(String name) {
    return 'Jadikan \"$name\" sebagai admin?';
  }

  @override
  String get adminConfirmDeleteAdmin => 'Anda yakin ingin menghapus admin ini?';

  @override
  String get adminConfirmDeleteUser => 'Anda yakin ingin menghapus user ini?';

  @override
  String get adminConfirmDeleteVehicle =>
      'Anda yakin ingin menghapus kendaraan ini?';

  @override
  String get adminOwnerLabel => 'Pemilik: ';

  @override
  String get adminMetricDistanceLabel => 'Jarak';

  @override
  String get adminFuelTypeLabel => 'Jenis BBM';

  @override
  String adminLoginHistoryFor(String name) {
    return 'Riwayat Login - $name';
  }

  @override
  String get adminNoLoginHistory => 'Belum ada riwayat login.';

  @override
  String adminPageOfShort(int current, int total) {
    return 'Halaman $current/$total';
  }

  @override
  String get adminTripHistoryTitle => 'Riwayat Emisi Perjalanan';

  @override
  String get adminEmissionDistribution => 'Distribusi Emisi';

  @override
  String get adminUserRouteDetailTitle => 'Detail Rute Pengguna';

  @override
  String get adminSelectTripHint =>
      'Pilih perjalanan pada tabel untuk melihat rutenya.';

  @override
  String get adminVehicleLabel => 'Kendaraan';

  @override
  String get adminEmissionGasBreakdownLabel => 'Emisi\nCO₂ | CH₄ | N₂O';

  @override
  String get adminNoTripHistory => 'Belum ada riwayat perjalanan.';

  @override
  String get adminNoMatchingTrips =>
      'Tidak ada perjalanan yang cocok dengan pencarian/filter.';

  @override
  String get adminSearchRouteOrVehicleHint => 'Cari rute atau kendaraan...';

  @override
  String get adminAllVehicles => 'Semua Kendaraan';

  @override
  String get adminAllDates => 'Semua Tanggal';

  @override
  String get adminTotalLabel => 'TOTAL';

  @override
  String get adminRouteLabel => 'Rute';

  @override
  String adminShowingRange(int start, int end, int total) {
    return 'Menampilkan $start-$end dari $total data';
  }

  @override
  String get adminVehicleRouteDetailTitle => 'Detail Rute Kendaraan';

  @override
  String get adminNoMatchingTripsSearch =>
      'Tidak ada perjalanan yang cocok dengan pencarian.';

  @override
  String get adminSearchRouteHint => 'Cari rute...';

  @override
  String get measurementDistanceUpdatedFromGps => 'Diperbarui dari GPS';

  @override
  String get measurementDurationLabel => 'Durasi';

  @override
  String get measurementSinceStarted => 'Sejak pengukuran dimulai';

  @override
  String get measurementAvgSpeedLabel => 'Kecepatan Rata-rata';

  @override
  String get measurementGpsSampleSubtitle => 'Sampel GPS 15 detik terakhir';

  @override
  String get measurementTotalEmissionEstimate => 'Estimasi Emisi Total';

  @override
  String get measurementEmissionFromVehicle => 'CO₂e dari kendaraan terpilih';

  @override
  String get measurementMapTitle => 'Peta Perjalanan';

  @override
  String get measurementMapSubtitle =>
      'Pantau rute dan posisi kendaraan Anda secara real-time';

  @override
  String get measurementUseLocationHint =>
      'Gunakan tombol Lokasi Saya untuk memuat GPS';

  @override
  String get measurementSavingEllipsis => 'Menyimpan...';

  @override
  String get measurementEndTrip => 'Akhiri Perjalanan';

  @override
  String get measurementTracking => 'Sedang dilacak...';

  @override
  String get measurementStartTime => 'Waktu Mulai';

  @override
  String get measurementEndTime => 'Waktu Selesai';

  @override
  String get measurementGpsConnectedRecording =>
      'Terhubung\nMerekam perjalanan';

  @override
  String get measurementConnectedVehicle => 'Kendaraan Terhubung';

  @override
  String get measurementSelectAtStart => 'Pilih saat mulai';

  @override
  String get measurementCurrentEmissionTitle => 'Emisi Saat Ini';

  @override
  String get measurementEmissionSubtitleTracking =>
      'Diperbarui mengikuti perjalanan yang sedang berlangsung';

  @override
  String get measurementEmissionSubtitleIdle =>
      'Mulai pengukuran untuk menghitung emisi aktual';

  @override
  String get measurementEcoTipsTitle => 'Tips Berkendara Ramah Lingkungan';

  @override
  String get measurementSavingDataEllipsis => 'Menyimpan Data...';

  @override
  String get measurementRecorded => 'Tercatat';

  @override
  String get measurementSearchingLocation => 'Mencari lokasi...';

  @override
  String get measurementEmissionTodayTitle => 'Emisi Hari Ini';

  @override
  String get measurementWaitGpsMessage =>
      'Mohon tunggu lokasi GPS dan peta siap.';

  @override
  String get measurementStopMeasurement => 'Hentikan Pengukuran';

  @override
  String get measurementSavingDataPlain => 'Menyimpan data';

  @override
  String get measurementHourUnit => 'jam';

  @override
  String get measurementGramPerDayUnit => 'g/hari';

  @override
  String get measurementGpsActive => 'GPS Aktif';

  @override
  String get measurementSearchingGps => 'Mencari GPS';

  @override
  String get measurementHighAccuracy => 'Akurasi tinggi';

  @override
  String get measurementWaitingSignal => 'Menunggu sinyal...';

  @override
  String get measurementReadyToMonitor => 'Siap memantau emisi';

  @override
  String get measurementTrafficNone => 'Tidak Macet';

  @override
  String get measurementTrafficLow => 'Macet Rendah';

  @override
  String get measurementTrafficMedium => 'Macet Sedang';

  @override
  String get measurementTrafficHeavy => 'Macet Parah';

  @override
  String get historyDeleteVehicleSuccess => 'Kendaraan berhasil di hapus';

  @override
  String get historyAllPeriods => 'Semua periode';

  @override
  String get historySearchRouteHint => 'Cari rute, lokasi, atau tujuan...';

  @override
  String get historyStatusAll => 'Semua Status';

  @override
  String get historyStatusDone => 'Selesai';

  @override
  String get historyTotalDuration => 'Total Durasi';

  @override
  String get historyListTitle => 'Daftar Riwayat Perjalanan';

  @override
  String get historyListSubtitle =>
      'Klik salah satu perjalanan untuk melihat detail rute dan informasi lengkap.';

  @override
  String get historySortNewest => 'Terbaru';

  @override
  String get historySortOldest => 'Terlama';

  @override
  String historyShowingRange(int start, int end, int total) {
    return 'Menampilkan $start-$end dari $total perjalanan';
  }

  @override
  String get historyViewDetailTooltip => 'Lihat detail';

  @override
  String get historyDetailTitle => 'Detail Perjalanan';

  @override
  String get historyRouteNotAvailable =>
      'Rute tidak tersedia untuk perjalanan ini.';

  @override
  String get historyViewInMaps => 'Lihat di Maps';

  @override
  String get historyGasBreakdownTitle => 'Rincian Emisi Gas Rumah Kaca';

  @override
  String get historyTableEmissionCo2e => 'Emisi CO₂e';

  @override
  String get historyNoMatchingTrips => 'Belum ada perjalanan yang sesuai.';

  @override
  String get historyNoMatchingTripsShort => 'Tidak ada perjalanan yang cocok.';

  @override
  String get historyStartLocationFallback => 'Lokasi awal';

  @override
  String get historyEndLocationFallback => 'Lokasi akhir';

  @override
  String historyDurationHoursMinutes(int h, int m) {
    return '${h}j ${m}m';
  }

  @override
  String historyDurationMinutesOnly(int m) {
    return '$m menit';
  }

  @override
  String get historyStatTrips => 'Perjalanan';

  @override
  String get historyMinutesWord => 'menit';

  @override
  String get statisticsPeriodWeekly => 'Mingguan';

  @override
  String get statisticsPeriodMonthly => 'Bulanan';

  @override
  String get statisticsPeriodYearly => 'Tahunan';

  @override
  String get statisticsEmissionSummaryTitle => 'Ringkasan Emisi Kendaraan';

  @override
  String get statisticsNoEmissionData => 'Belum ada data emisi kendaraan.';

  @override
  String statisticsTotalEmissionText(String value) {
    return 'Total emisi $value kg CO₂e. ';
  }

  @override
  String statisticsTreeEquivalentText(String trees) {
    return 'Setara dengan penyerapan karbon oleh $trees pohon selama 1 tahun.';
  }

  @override
  String statisticsTripsCount(int trips) {
    return '$trips perjalanan';
  }

  @override
  String get statisticsSummaryTableTitle => 'Ringkasan Statistik Perjalanan';

  @override
  String get statisticsSearchHint => 'Cari rute, lokasi, atau tanggal...';

  @override
  String get statisticsExportButton => 'Export';

  @override
  String get statisticsNoTripData => 'Belum ada data perjalanan.';

  @override
  String get statisticsNoMatchingVehicles =>
      'Tidak ada kendaraan yang cocok dengan pencarian.';

  @override
  String get statisticsColDistanceKm => 'Total Jarak (km)';

  @override
  String get statisticsColAvgSpeed => 'Kecepatan Rata-rata (km/jam)';

  @override
  String get statisticsTotalRowLabel => 'Total';

  @override
  String get statisticsTravelStatsTitle => 'Statistik Perjalanan';

  @override
  String get statisticsTabSummary => 'Ringkasan';

  @override
  String get statisticsTabDistance => 'Jarak';

  @override
  String get statisticsTabSpeed => 'Kecepatan';

  @override
  String get statisticsTabEmission => 'Emisi';

  @override
  String get statisticsChartDistanceKm => 'Jarak (km)';

  @override
  String get statisticsChartAvgSpeed => 'Kecepatan Rata-rata (km/jam)';

  @override
  String get statisticsChartEfficiency => 'Efisiensi Kendaraan (skor 1-5)';

  @override
  String get statisticsNoData => 'Tidak ada data';

  @override
  String statisticsVehicleFallback(int index) {
    return 'Kendaraan $index';
  }

  @override
  String get profileAccountStatus => 'Status Akun';

  @override
  String get profileAccountGoodCondition => 'Akun dalam kondisi baik';

  @override
  String get profileContactAdmin => 'Hubungi admin';

  @override
  String get profileAllTime => 'Sepanjang waktu';

  @override
  String get profileRegisteredVehicles => 'Kendaraan Terdaftar';

  @override
  String get profileYourActiveVehicles => 'Kendaraan aktif Anda';

  @override
  String get profileJoinedSince => 'Bergabung Sejak';

  @override
  String get profileJoinedSubtitle => 'Menjadi bagian CEMTrack';

  @override
  String get profileRoleAdmin => 'Admin';

  @override
  String get profileRoleUser => 'Pengguna';

  @override
  String get profileQuote =>
      'Setiap kilometer lebih berarti untuk lingkungan yang lebih bersih.';

  @override
  String get profilePersonalInfoTitle => 'Informasi Pribadi';

  @override
  String get profileEditProfileButton => 'Edit Profil';

  @override
  String get profileFullName => 'Nama Lengkap';

  @override
  String get profileEmail => 'Email';

  @override
  String get profilePhoneNumber => 'Nomor Telepon';

  @override
  String get profileDateOfBirth => 'Tanggal Lahir';

  @override
  String get profileGender => 'Jenis Kelamin';

  @override
  String get profileAddress => 'Alamat';

  @override
  String get profileActivityTitle => 'Aktivitas Akun';

  @override
  String get profileLastLogin => 'Login Terakhir';

  @override
  String get profileNoHistory => 'Belum ada riwayat';

  @override
  String get profileDevice => 'Perangkat';

  @override
  String get profileEstimatedLocation => 'Lokasi Perkiraan';

  @override
  String get profileUnknown => 'Tidak diketahui';

  @override
  String get profileIpAddress => 'Alamat IP';

  @override
  String get profileSessionStatus => 'Status Sesi';

  @override
  String get profileLoginMethod => 'Metode Login';

  @override
  String get profileLastActive => 'Terakhir Aktif';

  @override
  String get profileColumnTime => 'Waktu';

  @override
  String get profileColumnDevice => 'Perangkat';

  @override
  String get profileColumnLocation => 'Lokasi';

  @override
  String get profileColumnIp => 'Alamat IP';

  @override
  String get profileColumnStatus => 'Status';

  @override
  String get profileSessionActiveBadge => 'Aktif sekarang';

  @override
  String get profileHistoryLoadError => 'Gagal memuat riwayat login.';

  @override
  String get profileRetryButton => 'Coba lagi';

  @override
  String get profileNotFilled => 'Belum diisi';

  @override
  String get profileAccountSectionLabel => 'Akun';

  @override
  String get profileAddVehicle => 'Tambah Kendaraan';

  @override
  String get profileAddVehicleDesc => 'Daftarkan kendaraan baru';

  @override
  String get profileChangePasswordDesc => 'Ganti password akun Anda';

  @override
  String get profileOtherSectionLabel => 'Lainnya';

  @override
  String get profileAboutDesc => 'Informasi seputar aplikasi';

  @override
  String get profileFaqDesc => 'Pusat bantuan dan pertanyaan umum';

  @override
  String get profileDisplayModeDesc => 'Terang, gelap, atau ikuti sistem';

  @override
  String get profileLogoutButton => 'Logout';

  @override
  String get profileLogoutSubtitle => 'Keluar dari akun Anda';

  @override
  String get profileDefaultName => 'Pengguna CEMTrack';

  @override
  String get profileAccountActive => 'Akun Aktif';

  @override
  String get profileViewProfile => 'Lihat Profil';

  @override
  String get profileMyProfile => 'Profil Saya';

  @override
  String get profilePhotoLabel => 'Foto Profil';

  @override
  String get profilePhotoHint => 'JPG atau PNG, maks. 1MB';

  @override
  String get profileNameMinLength => 'Nama minimal 2 karakter';

  @override
  String get profileNameMaxLength => 'Nama maksimal 50 karakter';

  @override
  String get profilePhoneHint => 'Contoh: 0812xxxxxxx';

  @override
  String get profileSelectDateOfBirth => 'Pilih tanggal lahir';

  @override
  String get profileGenderMale => 'Laki-laki';

  @override
  String get profileGenderFemale => 'Perempuan';

  @override
  String get profileAddressHint => 'Alamat tempat tinggal';

  @override
  String get profileAddressMaxLength => 'Alamat maksimal 200 karakter';

  @override
  String get profileCancelButton => 'Batal';

  @override
  String get profileSaveButton => 'Simpan';

  @override
  String get profilePhoneDigitsError => 'Nomor telepon harus 8-15 digit angka.';

  @override
  String get profileUpdateSuccess => 'Profile berhasil diperbarui';

  @override
  String get profileVersionPrefix => 'Versi ';

  @override
  String get profileFeaturePantauEmisiTitle => 'Pantau Emisi Kendaraan';

  @override
  String get profileFeaturePantauEmisiDesc =>
      'Lihat rata-rata emisi harian, mingguan,\nbulanan, dan tahunan.';

  @override
  String get profileFeatureFuelTitle => 'Perbandingan Bahan Bakar';

  @override
  String get profileFeatureFuelDesc =>
      'Bandingkan emisi antara Bensin dan\nSolar (Diesel).';

  @override
  String get profileFeatureHistoryTitle => 'Histori Perjalanan';

  @override
  String get profileFeatureHistoryDesc =>
      'Cek riwayat emisi dari setiap perjalanan\nAnda.';

  @override
  String get profileFeatureDataTitle => 'Data Akurat';

  @override
  String get profileFeatureDataDesc =>
      'Perhitungan emisi berdasarkan faktor\nemisi resmi dan terpercaya.';

  @override
  String get profileCopyrightSuffix => '. Semua hak dilindungi.';

  @override
  String get vehiclesDeleteConfirmTitle => 'Hapus kendaraan ini?';

  @override
  String vehiclesDeleteConfirmContent(String name, String plate) {
    return '$name ($plate) akan dihapus dari daftar kendaraan Anda.';
  }

  @override
  String get vehiclesDeleteButton => 'Hapus';

  @override
  String get vehiclesAvgEmission => 'Rata-rata Emisi';

  @override
  String get vehiclesTotalEmissionThisMonth => 'Total Emisi Bulan Ini';

  @override
  String get vehiclesListTitle => 'Daftar Kendaraan Saya';

  @override
  String get vehiclesListSubtitle =>
      'Kelola data kendaraan untuk perhitungan emisi yang lebih akurat.';

  @override
  String vehiclesYearText(String year) {
    return 'Tahun $year';
  }

  @override
  String get vehiclesFuelConsumptionUnknown => 'Konsumsi BBM -';

  @override
  String get vehiclesNoEmissionData => 'Belum ada data emisi';

  @override
  String get vehiclesDetailTitle => 'Detail Kendaraan';

  @override
  String get vehiclesEditButton => 'Ubah';

  @override
  String get vehiclesTypeLabel => 'Jenis Kendaraan';

  @override
  String get vehiclesFuelLabel => 'Bahan Bakar';

  @override
  String get vehiclesProductionYear => 'Tahun Produksi';

  @override
  String get vehiclesFuelConsumptionAvg => 'Konsumsi BBM (rata-rata)';

  @override
  String get vehiclesEstimatedEmission => 'Estimasi Emisi';

  @override
  String get vehiclesNoData => 'Belum ada data';

  @override
  String get vehiclesLast7Days => '7 Hari Terakhir';

  @override
  String get vehiclesLast30Days => '30 Hari Terakhir';

  @override
  String get vehiclesLast90Days => '90 Hari Terakhir';

  @override
  String get vehiclesUsageStatsTitle => 'Statistik Penggunaan';

  @override
  String get vehiclesMaintenanceTipsTitle => 'Tips Perawatan & Emisi';

  @override
  String get vehiclesNoTips => 'Belum ada tips.';

  @override
  String get vehiclesCloseButton => 'Tutup';

  @override
  String get vehiclesTypeMotorcycle => 'Sepeda Motor';

  @override
  String get vehiclesTypeGeneric => 'Kendaraan';

  @override
  String vehiclesTripsWithUnit(int count) {
    return '$count perjalanan';
  }

  @override
  String get vehiclesEmptyStateText => 'Belum ada kendaraan.';

  @override
  String get adminDashboardTitle => 'Dashboard Admin';

  @override
  String get adminDashboardSubtitle =>
      'Pantau Analisis Emisi dan Aktivitas Pengguna';

  @override
  String get adminThisPeriod => 'periode ini';

  @override
  String get adminEmissionSummaryTitle => 'Ringkasan Emisi';

  @override
  String get adminAvgEcoScore => 'Rata-rata Eco Score';

  @override
  String get adminPointsUnit => 'poin';

  @override
  String get adminTotalEmissionPerGas => 'Total Emisi per Gas';

  @override
  String get adminEmissionDistributionPerGas => 'Distribusi Emisi per Gas';

  @override
  String adminTopVehiclesByGas(String gas) {
    return 'Top Kendaraan Berdasarkan $gas (Kg)';
  }

  @override
  String adminTopUsersByGas(String gas) {
    return 'Top User Berdasarkan $gas (Kg)';
  }

  @override
  String get adminNoUserData => 'Belum ada data user.';

  @override
  String get adminEmissionsChartTitle =>
      'Grafik Total Emisi Diesel & Bensin Berdasarkan 3 Jenis Gas';

  @override
  String get adminVisitsChartTitle => 'Grafik Jumlah Kunjungan User';

  @override
  String get adminVisitsChartSubtitle =>
      'Tren login dan user unik dari waktu ke waktu';

  @override
  String get adminVisitsTotalLabel => 'Total Kunjungan';

  @override
  String get adminVisitsUniqueLabel => 'User Unik';

  @override
  String get adminVisitsPeriodWeek => '7 Hari';

  @override
  String get adminVisitsPeriodMonth => '30 Hari';

  @override
  String get adminVisitsPeriodYear => 'Bulanan';

  @override
  String get adminVisitsPeak => 'Puncak kunjungan';

  @override
  String get adminVisitsAverage => 'Rata-rata kunjungan';

  @override
  String get adminVisitsPerDay => '/ hari';

  @override
  String get adminVisitsEmpty => 'Belum ada data login pada periode ini.';

  @override
  String get adminVisitsLoadError => 'Gagal memuat grafik kunjungan.';

  @override
  String get adminRecentActivityTitle => 'Aktivitas Terbaru';

  @override
  String get adminNoSignificantChanges =>
      'Belum ada perubahan berarti pada periode ini.';

  @override
  String get adminPeriodLast7Days => '7 Hari Terakhir';

  @override
  String get adminNotificationsTitle => 'Notifikasi';

  @override
  String get adminMarkAllRead => 'Tandai semua sudah dibaca';

  @override
  String get adminViewAllNotifications => 'Lihat Semua Notifikasi';

  @override
  String get adminReportTitle => 'Laporan AI';

  @override
  String get adminCollapseMenu => 'Ciutkan menu';

  @override
  String get adminExpandMenu => 'Perluas menu';

  @override
  String get adminContactSuperadmin => 'Hubungi superadmin';

  @override
  String get adminAllSystemUsers => 'Seluruh pengguna sistem';

  @override
  String get adminAllSystemVehicles => 'Seluruh kendaraan sistem';

  @override
  String get adminSinceLabel => 'Admin Sejak';

  @override
  String get adminProfileQuote =>
      'Setiap keputusan admin berdampak pada akurasi data emisi seluruh pengguna.';

  @override
  String get adminRoleAccessLevel => 'Peran / Level Akses';

  @override
  String get adminPasswordLastChanged => 'Kata Sandi Terakhir Diubah';

  @override
  String get adminNeverChanged => 'Belum pernah diubah';

  @override
  String get adminEditAboutDesc => 'Edit informasi seputar aplikasi';

  @override
  String get adminManageFaqDesc => 'Kelola pusat bantuan dan pertanyaan umum';

  @override
  String get adminCacheCleared => 'Cache aplikasi berhasil dibersihkan.';

  @override
  String get adminNotifSystemOn => 'Notifikasi sistem aktif';

  @override
  String get adminNotifSystemOff => 'Notifikasi sistem dimatikan';

  @override
  String get adminSystemNotifTitle => 'Notifikasi Sistem';

  @override
  String get adminSystemNotifDesc => 'Lonceng notifikasi di seluruh menu Admin';

  @override
  String get adminManageContentLabel => 'Kelola Konten Aplikasi';

  @override
  String get adminEditAboutCemtrackDesc =>
      'Edit informasi seputar aplikasi CEMTrack';

  @override
  String get adminManageFaqListDesc =>
      'Kelola daftar pertanyaan yang sering diajukan';

  @override
  String get adminEmissionInsightTitle => 'Insight Pengukuran Emisi';

  @override
  String get adminEmissionInsightDesc =>
      'Teks \"Tahukah Anda?\" di halaman pengguna';

  @override
  String get adminEcoTipsManageDesc =>
      'Daftar tips di kartu \"Tips Ramah Lingkungan\"';

  @override
  String get adminEditPrivacyDesc => 'Edit ketentuan data dan privasi pengguna';

  @override
  String get adminAppDataLabel => 'Data Aplikasi';

  @override
  String get adminBottomNavLaporan => 'Laporan';

  @override
  String get adminDataUpdateSuccess => 'Sukses mengubah data';

  @override
  String adminSortOrderValue(int order) {
    return 'Urutan: $order';
  }

  @override
  String get adminSortOrderFieldLabel =>
      'Urutan (angka kecil tampil lebih dulu)';

  @override
  String get adminEditAboutTitle => 'Edit Tentang Aplikasi';

  @override
  String get adminAboutBannerTitle => 'Informasi seputar aplikasi';

  @override
  String get adminAboutBannerDesc =>
      'Informasi ini akan ditampilkan\ndi halaman tentang aplikasi.';

  @override
  String get adminAppNameLabel => 'Nama Aplikasi';

  @override
  String get adminAppVersionLabel => 'Versi Aplikasi';

  @override
  String get adminAppDescLabel => 'Deskripsi Aplikasi';

  @override
  String get adminSaveChanges => 'Simpan Perubahan';

  @override
  String get adminDeleteTipConfirmTitle => 'Hapus tips ini?';

  @override
  String get adminTipDeleted => 'Tips dihapus';

  @override
  String get adminManageEcoTipsTitle => 'Kelola Tips Ramah Lingkungan';

  @override
  String get adminAddTip => 'Tambah Tips';

  @override
  String get adminEditTip => 'Ubah Tips';

  @override
  String get adminNoTipsYet =>
      'Belum ada tips. Tekan \"Tambah Tips\" untuk membuat.';

  @override
  String get adminTipTitleLabel => 'Judul';

  @override
  String get adminTipContentLabel => 'Isi Tips';

  @override
  String get adminDeleteInsightConfirmTitle => 'Hapus insight ini?';

  @override
  String get adminInsightDeleted => 'Insight dihapus';

  @override
  String get adminManageInsightTitle => 'Kelola Insight Pengukuran Emisi';

  @override
  String get adminAddInsight => 'Tambah Insight';

  @override
  String get adminEditInsight => 'Ubah Insight';

  @override
  String get adminNoInsightsYet =>
      'Belum ada insight. Tekan \"Tambah Insight\" untuk membuat.';

  @override
  String get adminInsightTitleLabel => 'Judul Insight';

  @override
  String get adminInsightContentLabel => 'Isi Insight';

  @override
  String get adminEditFaqTitle => 'Edit Bantuan & FAQ';

  @override
  String get adminManageFaqBannerTitle => 'Kelola pertanyaan & jawaban';

  @override
  String get adminManageFaqBannerDesc =>
      'Tambah, ubah, atau hapus FAQ yang\nsering ditanyakan pengguna.';

  @override
  String get adminFaqListTitle => 'Daftar FAQ';

  @override
  String get adminAddFaqNew => 'Tambah FAQ Baru';

  @override
  String get adminDeleteFaqTitle => 'Hapus FAQ';

  @override
  String get adminDeleteFaqConfirmContent =>
      'Apakah Anda yakin ingin menghapus FAQ ini?';

  @override
  String get adminEditFaqTitleShort => 'Edit FAQ';

  @override
  String get adminQuestionFieldLabel => 'Pertanyaan (Title)';

  @override
  String get adminQuestionHint => 'Contoh: Bagaimana cara mereset password?';

  @override
  String get adminAnswerFieldLabel => 'Jawaban (Description)';

  @override
  String get adminAnswerHint =>
      'Tuliskan jawaban atau deskripsi lengkap di sini...';

  @override
  String get adminCreateFaqBannerTitle => 'Buat FAQ Baru';

  @override
  String get adminEditFaqBannerDesc =>
      'Ubah pertanyaan dan jawaban\nsesuai kebutuhan.';

  @override
  String get adminCreateFaqBannerDesc =>
      'Masukkan pertanyaan dan jawaban\nuntuk membantu pengguna Anda.';

  @override
  String get adminSaveFaq => 'Simpan FAQ';

  @override
  String get adminManagePrivacyTitle => 'Kelola Kebijakan Privasi';

  @override
  String get adminPrivacyContentLabel => 'Isi Kebijakan Privasi';

  @override
  String get adminPrivacyContentHint =>
      'Tuliskan seluruh kebijakan privasi di sini. Pisahkan antar bagian dengan baris kosong.';

  @override
  String get adminPrivacyBannerDesc =>
      'Teks ini akan ditampilkan di popup \"Kebijakan Privasi\"\nyang bisa dibuka pengguna dari menu Pengaturan.';

  @override
  String get validatorThisField => 'Kolom ini';

  @override
  String get validatorVersionLabel => 'Versi';

  @override
  String validatorRequiredField(String label) {
    return '$label harus diisi';
  }

  @override
  String validatorMinLength(String label, int min) {
    return '$label minimal $min karakter';
  }

  @override
  String validatorMustBeNumber(String label) {
    return '$label harus berupa angka';
  }

  @override
  String validatorMinValue(String label, int min) {
    return '$label minimal $min';
  }

  @override
  String validatorVersionFormat(String label) {
    return '$label harus berformat angka, mis. 1.2.0';
  }

  @override
  String get adminValidatorAppName => 'Nama aplikasi';

  @override
  String get adminValidatorAppVersion => 'Versi aplikasi';

  @override
  String get adminValidatorAppDesc => 'Deskripsi aplikasi';

  @override
  String get adminValidatorTipContent => 'Isi tips';

  @override
  String get adminValidatorOrder => 'Urutan';

  @override
  String get adminValidatorInsightTitle => 'Judul insight';

  @override
  String get adminValidatorInsightContent => 'Isi insight';

  @override
  String get adminValidatorQuestion => 'Pertanyaan';

  @override
  String get adminValidatorAnswer => 'Jawaban';

  @override
  String get adminValidatorPrivacyContent => 'Isi kebijakan privasi';

  @override
  String get adminReportHeaderTitle => 'Laporan Prediksi Emisi';

  @override
  String get adminReportHeaderSubtitle =>
      'Analisis AI berbasis LSTM, N-BEATS & XAI';

  @override
  String adminReportErrorMessage(String error) {
    return 'Terjadi kesalahan: $error';
  }

  @override
  String get adminPredictionByGasTitle => 'Prediksi Berdasarkan Gas';

  @override
  String get adminSelectPredictionPeriod => 'Pilih Periode Prediksi';

  @override
  String get adminPeriodTabWeek => 'Minggu';

  @override
  String get adminPeriodTabMonth => 'Bulan';

  @override
  String get adminPeriodTabYear => 'Tahun';

  @override
  String get adminLast30DaysDropdown => '30 Hari Terakhir';

  @override
  String get adminLast1YearDropdown => '1 Tahun Terakhir';

  @override
  String get adminPredictionCo2Title => 'Prediksi CO₂';

  @override
  String get adminPredictionCh4Title => 'Prediksi CH₄';

  @override
  String get adminPredictionN2oTitle => 'Prediksi N₂O';

  @override
  String get adminTotalPredictedEmission => 'Total Emisi Prediksi';

  @override
  String get adminVsPreviousPeriod => 'vs periode sebelumnya';

  @override
  String adminTrendChartTitle(String period) {
    return 'Tren Prediksi Emisi ($period)';
  }

  @override
  String get adminActualLegend => 'Aktual';

  @override
  String adminPredictedModelLegend(String model) {
    return 'Prediksi $model';
  }

  @override
  String get adminNext4Days => '4 Hari Kedepan';

  @override
  String get adminNext4Years => '4 Tahun Kedepan';

  @override
  String get adminNext4Months => '4 Bulan Kedepan';

  @override
  String get adminCo2FullName => 'CO₂ (Karbon Dioksida)';

  @override
  String get adminCh4FullName => 'CH₄ (Metana)';

  @override
  String get adminN2oFullName => 'N₂O (Dinitrogen Oksida)';

  @override
  String get adminFuelTypeBensin => 'Tipe BBM: Bensin';

  @override
  String get adminFuelTypeDiesel => 'Tipe BBM: Diesel';

  @override
  String get adminViewShapAnalysis => 'Lihat analisis SHAP Value';

  @override
  String get adminPredictionByFuelTitle => 'Prediksi Berdasarkan Bahan Bakar';

  @override
  String get adminXaiFactorsTitle => 'Faktor Paling Berpengaruh (XAI)';

  @override
  String get vehicleEditSuccessMessage => 'Kendaraan berhasil diubah';

  @override
  String get vehicleManageFormTitle => 'Kelola Kendaraan';

  @override
  String get vehicleManageFormSubtitle => 'Tambahkan informasi kendaraan anda';

  @override
  String get vehiclePhotoSectionTitle => 'Foto Kendaraan';

  @override
  String get vehiclePhotoSectionSubtitle =>
      'Upload foto kendaraan untuk indentifikasi';

  @override
  String get vehicleUploadPhotoLabel => 'Upload Foto Kendaraan';

  @override
  String get vehiclePhotoFormatHint => 'JPG, PNG (kurang dari 1MB)';

  @override
  String get vehicleNameSectionTitle => 'Nama Kendaraan';

  @override
  String get vehicleNameSectionSubtitle => 'Nama Kendaraan Anda';

  @override
  String get vehicleNameHint => 'Masukan Nama Kendaraan';

  @override
  String get vehicleFuelSectionTitle => 'Jenis Bahan Bakar';

  @override
  String get vehicleFuelSectionSubtitle =>
      'Pilih jenis bahan bakar yang digunakan kendaraan anda';

  @override
  String get vehicleFuelSolarLabel => 'Solar (Diesel)';

  @override
  String get adminVehicleYearTitle => 'Tahun Pembuatan';

  @override
  String get adminVehicleYearSubtitle =>
      'Tahun pembuatan mempengaruhi tingkat emisi';

  @override
  String get vehicleYearHint => 'Pilih Tahun Pembuatan';

  @override
  String get vehicleEngineSectionTitle => 'Kapasitas Mesin';

  @override
  String get vehicleEngineSectionSubtitle =>
      'Kapasitas mesin berpengaruh pada emisi gas buang';

  @override
  String get vehicleEngineNotNumberError => 'hanya boleh menerima angka';

  @override
  String get vehicleEngineRangeError =>
      'Kapasitas mesin tidak wajar (1-10000 cc)';

  @override
  String get vehicleEngineHint => 'Masukan Kapasitas Mesin';

  @override
  String get vehicleStatusSectionTitle => 'Status Kendaraan';

  @override
  String get vehicleStatusSectionSubtitle =>
      'Tentukan status aktif kendaraan untuk pengukuran emisi';

  @override
  String get vehicleStatusInUse => 'Digunakan';

  @override
  String get vehicleStatusNotInUse => 'Tidak digunakan';

  @override
  String get vehiclePlateSectionTitle => 'Plat Kendaraan';

  @override
  String get vehiclePlateSectionSubtitle =>
      'Masukan plat kendaraan untuk memudahkan identifikasi kendaraan';

  @override
  String get vehiclePlateFormatExamplePrefix => 'Contoh format: ';

  @override
  String get vehiclePlateFormatExampleSuffix =>
      ' (huruf wilayah, angka, huruf sub wilayah)';

  @override
  String get vehiclePlateFormatError =>
      'Format plat tidak sesuai. Gunakan 1-2 huruf wilayah, 1-4 angka, lalu 1-4 huruf sub wilayah (contoh: B1234ABC)';

  @override
  String get vehiclePlateHint => 'Plat Kendaraan (contoh: B1234ABC)';

  @override
  String get adminAllFieldsRequiredSnackbar => 'semua field harus diisi';

  @override
  String get vehiclePhotoFormatHintMax => 'JPG, PNG (maks. 1MB)';

  @override
  String get vehiclePlateDuplicateError =>
      'Plat nomor ini sudah terdaftar sebelumnya';

  @override
  String get vehicleAddSuccessMessage => 'Kendaraan berhasil ditambahkan';

  @override
  String get updatePasswordTitle => 'Ubah Password';

  @override
  String get updatePasswordSubtitle =>
      'Masukan password lama dan password baru Anda';

  @override
  String get updatePasswordOldLabel => 'Password Lama';

  @override
  String get updatePasswordOldHint => 'Masukan password lama';

  @override
  String get updatePasswordNewLabel => 'Password Baru';

  @override
  String get updatePasswordNewHint => 'Masukan password baru';

  @override
  String get updatePasswordMinLengthError => 'password minimal 8 karakter';

  @override
  String get updatePasswordCaseError =>
      'password harus mengandung huruf besar dan kecil';

  @override
  String get updatePasswordSymbolError =>
      'password harus mengandung angka atau simbol';

  @override
  String get updatePasswordSameAsOldError =>
      'password baru tidak boleh sama dengan password lama';

  @override
  String get updatePasswordMinLengthHint => 'Minimal 8 karakter';

  @override
  String get updatePasswordCaseHint => 'Mengandung huruf besar dan kecil';

  @override
  String get updatePasswordSymbolHint => 'Mengandung angka dan simbol';

  @override
  String get updatePasswordConfirmLabel => 'Konfirmasi Password Baru';

  @override
  String get updatePasswordConfirmHint => 'Konfirmasi password baru';

  @override
  String get updatePasswordMismatchError => 'password tidak sama';

  @override
  String get updatePasswordSaveButton => 'Simpan Password';

  @override
  String get updatePasswordSuccessMessage => 'Password berhasil diperbarui.';

  @override
  String get tripRouteDialogTitle => 'Rute Perjalanan';

  @override
  String get tripDepartureLabel => 'Keberangkatan';

  @override
  String get tripArrivalLabel => 'Tiba';

  @override
  String get tripUnknownLocation => 'Lokasi tidak diketahui';

  @override
  String get tripMaxSpeedLabel => 'Kecepatan Maks';

  @override
  String tripDurationMinutesOnly(int m) {
    return '${m}m';
  }

  @override
  String get tripOpenInGoogleMapsButton => 'Buka di Google Maps';

  @override
  String get tripMapsOpenError => 'Tidak bisa membuka Google Maps.';

  @override
  String get vehicleAddDialogTitle => 'Tambah Kendaraan Baru';

  @override
  String get vehicleEditDialogTitle => 'Ubah Kendaraan';

  @override
  String get vehicleDialogSubtitle => 'Lengkapi informasi kendaraan Anda';

  @override
  String get vehiclePhotoDialogSubtitle =>
      'Upload foto kendaraan untuk memudahkan identifikasi (Maks. 1MB, JPG/PNG)';

  @override
  String get vehicleNameDialogHint => 'Masukkan nama kendaraan Anda';

  @override
  String get vehicleNameExampleHint =>
      'Contoh: Honda Beat 2021, Toyota Avanza, dll.';

  @override
  String get vehiclePlateDialogHint => 'Masukkan plat kendaraan';

  @override
  String get vehiclePlateFormatErrorShort =>
      'Format plat tidak sesuai (contoh: B1234ABC)';

  @override
  String get vehiclePlateDuplicateErrorShort =>
      'Plat nomor ini sudah terdaftar';

  @override
  String get vehiclePlateExampleHint =>
      'Contoh: B1234XYZ (huruf wilayah, angka, huruf sub wilayah)';

  @override
  String get vehicleFuelDialogSubtitle =>
      'Pilih jenis bahan bakar yang digunakan';

  @override
  String get vehicleYearDialogHint => 'Pilih tahun pembuatan';

  @override
  String get vehicleEngineDialogHint => 'Masukkan kapasitas mesin';

  @override
  String get vehicleStatusDialogSubtitle =>
      'Tentukan status kendaraan untuk pengukuran emisi';

  @override
  String get vehicleSaveButton => 'Simpan Kendaraan';

  @override
  String get vehiclePhotoSelectedTitle => 'Foto kendaraan dipilih';

  @override
  String get vehiclePhotoTapToChange => 'Ketuk untuk mengganti foto';

  @override
  String get vehiclePhotoClickToUpload => 'Klik untuk upload foto';

  @override
  String get vehiclePhotoDragDropHint => 'atau seret dan lepas di sini';

  @override
  String get vehicleEngineExampleHint => 'Contoh: 110, 150, 200, dll.';

  @override
  String get notificationEmptyState => 'Belum ada notifikasi.';

  @override
  String get notificationStartLocationUnknown => 'lokasi awal tidak diketahui';

  @override
  String get notificationEndLocationUnknown => 'lokasi akhir belum tercatat';

  @override
  String get notificationEmissionCompletedTitle => 'Pengukuran Emisi Selesai';

  @override
  String get notificationEmptyStateEmission =>
      'Belum ada notifikasi pengukuran emisi.';

  @override
  String notificationTripDescription(
    String start,
    String end,
    String distance,
    String startClock,
    String endClock,
  ) {
    return 'Perjalanan dari $start ke $end sejauh $distance km berhasil direkam. Berlangsung pukul $startClock - $endClock.';
  }

  @override
  String get themeModeSheetSubtitle =>
      'Pilih tampilan aplikasi sesuai preferensi Anda';

  @override
  String get themeModeLightLabel => 'Terang';

  @override
  String get themeModeLightDesc => 'Selalu gunakan tampilan terang';

  @override
  String get themeModeDarkLabel => 'Gelap';

  @override
  String get themeModeDarkDesc => 'Selalu gunakan tampilan gelap';

  @override
  String get themeModeSystemLabel => 'Ikuti Sistem';

  @override
  String get themeModeSystemDesc => 'Menyesuaikan pengaturan perangkat Anda';

  @override
  String get vehicleHistoryDialogTitle => 'Emisi Per Kendaraan';

  @override
  String get vehicleHistoryDialogSubtitle => 'Pantau emisi kendaraan';

  @override
  String get vehicleChangeButton => 'Ganti';

  @override
  String get vehicleHistorySummaryTitle => 'Ringkasan Rata-rata Harian';

  @override
  String get vehicleHistoryTotalEmission => 'Total Emisi';

  @override
  String get vehiclePerDayUnit => 'g/hari';

  @override
  String get perDaySuffix => 'hari';

  @override
  String get vehicleEmissionTrendTitle => 'Tren Emisi';

  @override
  String get vehicleNoEmissionDataYet => 'Belum ada data emisi';

  @override
  String get vehicleLast4WeeksLabel => '4 Minggu Terakhir';

  @override
  String get vehicleLast6MonthsLabel => '6 Bulan Terakhir';

  @override
  String get vehicleLast3YearsLabel => '3 Tahun Terakhir';

  @override
  String vehicleGasFallbackLabel(int n) {
    return 'Gas $n';
  }

  @override
  String get vehicleEmissionDetailTitle => 'Rincian Emisi';

  @override
  String get vehicleEmissionDetailSubtitle =>
      'Rata-rata harian berdasarkan periode yang dipilih';

  @override
  String get vehicleCo2FullLabel => 'Karbon Dioksida (CO₂)';

  @override
  String get vehicleCh4FullLabel => 'Metana (CH₄)';

  @override
  String get vehicleN2oFullLabel => 'Dinitrogen Oksida (N₂O)';

  @override
  String get tripHistorySubtitleDetail =>
      'Jam mulai/selesai, jarak, dan emisi CO2/CH4/N2O per perjalanan';

  @override
  String get tripSearchDateHint => 'Cari tanggal (mis. 2026-08)';

  @override
  String get tripClearFilterButton => 'Hapus Filter';

  @override
  String get tripDateTimeColumnHeader => 'Tanggal & Waktu';

  @override
  String get tripDistanceColumnHeader => 'Jarak (Km)';

  @override
  String get tripNoDataInRange => 'Tidak ada data perjalanan pada rentang ini.';

  @override
  String tripRecordedAt(String time) {
    return 'Dicatat $time';
  }

  @override
  String tripPaginationSummary(int total, int current, int last) {
    return '$total data - Halaman $current/$last';
  }

  @override
  String get speedUnitShort => 'km/j';

  @override
  String get splashSubtitle => 'Monitor emisi kendaraan pintar anda';

  @override
  String authGoogleSignInFailed(String error) {
    return 'Gagal masuk dengan Google: $error';
  }

  @override
  String get authGoogleTokenInvalid =>
      'Google tidak mengembalikan ID token yang valid.';

  @override
  String get authEmailRequired => 'Email harus diisi';

  @override
  String get authEmailInvalidFormat => 'Format email tidak valid';

  @override
  String get authPasswordRequired => 'Password harus diisi';

  @override
  String get authPasswordMinLength => 'Password minimal 8 karakter';

  @override
  String get authHidePassword => 'Sembunyikan password';

  @override
  String get authShowPassword => 'Lihat password';

  @override
  String get authFillAllFieldsRequired =>
      'Semua field harus diisi dengan benar';

  @override
  String get authEmailHint => 'Masukkan email Anda';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authSignInLabel => 'Masuk';

  @override
  String get authFeatureTrackTripsTitle => 'Lacak Perjalanan';

  @override
  String get authFeatureViewStatsTitle => 'Lihat Statistik';

  @override
  String get authOperationCancelled => 'Operasi Dibatalkan';

  @override
  String get loginHeroTitleLine1 => 'Pantau Perjalanan,';

  @override
  String get loginHeroTitleLine2 => 'Kurangi Emisi';

  @override
  String get loginHeroDescription =>
      'CEMTrack membantu Anda mencatat perjalanan, mengukur emisi kendaraan, dan berkontribusi untuk masa depan yang lebih hijau.';

  @override
  String get loginFeatureMeasureTitle => 'Ukur Emisi';

  @override
  String get loginFeatureMeasureSubtitleDesktop => 'Secara real-time';

  @override
  String get loginFeatureTrackSubtitle => 'Dengan GPS';

  @override
  String get loginFeatureStatsSubtitleDesktop => 'Analisis yang mudah';

  @override
  String get loginMobileHeroLine1 =>
      'Bersama menuju lingkungan\nyang lebih bersih';

  @override
  String get loginMobileHeroLine2 =>
      'Perjalanan kecil\nuntuk masa depan\nyang lebih hijau.';

  @override
  String get loginWelcomeBackTitle => 'Selamat Datang Kembali';

  @override
  String get loginWelcomeBackSubtitle => 'Masuk ke akun Anda untuk melanjutkan';

  @override
  String get loginPasswordHint => 'Masukkan password Anda';

  @override
  String get loginForgotPasswordLink => 'Lupa password?';

  @override
  String get loginEmailNotVerified => 'Email belum diverifikasi';

  @override
  String get loginResendVerification => 'Kirim ulang';

  @override
  String get loginOrSignInWith => 'atau masuk dengan';

  @override
  String get loginWithGoogle => 'Masuk dengan Google';

  @override
  String get loginNoAccountYet => 'Belum punya akun? ';

  @override
  String get loginRegisterNow => 'Daftar sekarang';

  @override
  String get loginEcoBadgeText => 'Bersama menuju lingkungan yang lebih bersih';

  @override
  String get loginMobileFeatureMeasureSubtitle => 'Real-time';

  @override
  String get loginMobileFeatureTrackTitle => 'Lacak';

  @override
  String get loginMobileFeatureStatsTitle => 'Statistik';

  @override
  String get loginMobileFeatureStatsSubtitle => 'Mudah dibaca';

  @override
  String get loginStatTripsValue => '12.450+';

  @override
  String get loginStatTripsLabel => 'Perjalanan';

  @override
  String get loginStatCo2Value => '8,6 ton';

  @override
  String get loginStatCo2Label => 'CO₂ dipantau';

  @override
  String get loginStatUsersValue => '1.200+';

  @override
  String get loginStatUsersLabel => 'Pengguna aktif';

  @override
  String get loginStatTreesValue => '100+';

  @override
  String get loginStatTreesLabel => 'Pohon setara';

  @override
  String get loginQuoteText =>
      'Setiap perjalanan kecil\nmemberi dampak besar untuk lingkungan.';

  @override
  String get registerHeaderTagline => 'Menuju Transportasi yang Lebih Bersih';

  @override
  String get registerTitleHeroLine1 => 'Perjalanan Lebih Cerdas\nuntuk ';

  @override
  String get registerTitleHeroLine2 => 'Bumi yang Lebih Bersih';

  @override
  String get registerMobileSubtitle =>
      'Pantau perjalanan dan emisi kendaraan Anda dalam satu aplikasi.';

  @override
  String get registerDesktopSubtitle =>
      'CEMTrack membantu Anda memantau perjalanan, mengukur emisi, dan berkontribusi pada lingkungan yang lebih hijau melalui teknologi.';

  @override
  String get registerFeatureEmisiTitle => 'Pantau Emisi';

  @override
  String get registerFeatureEmisiSubtitle =>
      'Ketahui jejak karbon dari setiap perjalanan kendaraan Anda.';

  @override
  String get registerFeatureTrackSubtitle =>
      'Simpan dan kelola riwayat perjalanan dengan mudah.';

  @override
  String get registerFeatureStatsSubtitle =>
      'Dapatkan insight untuk berkendara lebih efisien dan ramah lingkungan.';

  @override
  String get registerTogetherBadge => 'Bersama CEMTrack';

  @override
  String get registerCardTitle => 'Daftar Akun';

  @override
  String get registerCardSubtitle =>
      'Buat akun untuk mulai memantau perjalanan\ndan emisi kendaraan Anda.';

  @override
  String get registerNameLabel => 'Nama Lengkap';

  @override
  String get registerNameHint => 'Masukkan nama lengkap Anda';

  @override
  String get registerUsernameLabel => 'Username';

  @override
  String get registerUsernameHint => 'Masukkan username Anda';

  @override
  String get registerPasswordLabel => 'Password';

  @override
  String get registerConfirmPasswordLabel => 'Konfirmasi Password';

  @override
  String get registerConfirmPasswordHint => 'Masukkan konfirmasi password';

  @override
  String get registerConfirmPasswordRequired =>
      'Konfirmasi password harus diisi';

  @override
  String get registerConfirmPasswordMismatch =>
      'Konfirmasi password tidak sesuai';

  @override
  String get registerWithGoogle => 'Daftar dengan Google';

  @override
  String get registerAlreadyHaveAccount => 'Sudah punya akun? ';

  @override
  String get registerNameRequired => 'Nama lengkap harus diisi';

  @override
  String get registerNameTooShort => 'Nama lengkap minimal 2 karakter';

  @override
  String get registerNameTooLong => 'Nama lengkap maksimal 50 karakter';

  @override
  String get registerUsernameRequired => 'Username harus diisi';

  @override
  String get registerUsernameTooShort => 'Username minimal 4 karakter';

  @override
  String get registerUsernameTooLong => 'Username maksimal 30 karakter';

  @override
  String get registerUsernameInvalidChars =>
      'Username hanya boleh huruf, angka, titik, dan garis bawah';

  @override
  String get registerPasswordCaseError =>
      'Password harus mengandung huruf besar dan kecil';

  @override
  String get registerPasswordSymbolError =>
      'Password harus mengandung angka atau simbol';

  @override
  String get registerOrSignUpWith => 'atau daftar dengan';

  @override
  String get registerSubmitButton => 'Daftar';

  @override
  String get forgotPasswordHeaderTagline =>
      'Menuju Masa Depan yang Lebih Bersih';

  @override
  String get forgotPasswordSceneBadge => 'Setiap Perjalanan, Dampak Lebih Baik';

  @override
  String get forgotPasswordMobileHeroLine1 => 'Bersama Menuju\nLingkungan ';

  @override
  String get forgotPasswordDesktopHeroLine1 => 'Bersama\nMenuju Lingkungan\n';

  @override
  String get forgotPasswordHeroHighlight => 'Yang Lebih Baik';

  @override
  String get forgotPasswordSubtitleMobile =>
      'Pantau emisi, ambil aksi, wujudkan masa depan yang lebih bersih.';

  @override
  String get forgotPasswordDesktopSubtitle =>
      'Pantau emisi, ambil aksi, wujudkan masa depan yang lebih bersih dan berkelanjutan.';

  @override
  String get forgotPasswordQuote =>
      'Langkah kecil hari ini,\nberdampak besar untuk bumi esok hari.';

  @override
  String get forgotPasswordTitle => 'Lupa Password';

  @override
  String get forgotPasswordCardSubtitle =>
      'Masukkan email terdaftar untuk menerima kode OTP reset password.';

  @override
  String get forgotPasswordStepVerifyOtp => 'Verifikasi OTP';

  @override
  String get forgotPasswordStepNewPassword => 'Password Baru';

  @override
  String get forgotPasswordOtpButton => 'Kirim kode OTP';

  @override
  String get forgotPasswordOtpHelperText =>
      'Kami akan mengirimkan kode OTP ke email Anda\nuntuk mengatur ulang password secara aman.';

  @override
  String get forgotPasswordOrDivider => 'atau';

  @override
  String get forgotPasswordBackToLogin => 'Kembali ke login';

  @override
  String get forgotPasswordInfoTitle =>
      'Pastikan email yang Anda masukkan aktif dan terdaftar di sistem.';

  @override
  String get forgotPasswordInfoSubtitle =>
      'Jika tidak menerima email, periksa folder spam atau hubungi administrator.';

  @override
  String get authOtpTitle => 'Verifikasi OTP';

  @override
  String authOtpSubtitle(String email) {
    return 'Kami telah mengirim kode 6 digit ke $email';
  }

  @override
  String get authOtpEmptyError => 'Silakan isi kode OTP';

  @override
  String get authOtpVerifyButton => 'Verifikasi Kode OTP';

  @override
  String get authOtpResendHelper => 'Belum menerima kodenya?';

  @override
  String get authOtpResendAction => 'Kirim ulang';

  @override
  String get authOtpResendSuccess => 'Kode OTP dikirim ulang. Cek email Anda.';

  @override
  String authOtpExpiresIn(Object time) {
    return 'OTP berlaku selama $time';
  }

  @override
  String get authOtpExpired => 'Waktu OTP telah habis. Silakan minta OTP lagi.';

  @override
  String get authOtpResendAfterExpiry =>
      'Kode dapat diminta ulang setelah waktu OTP habis.';

  @override
  String authOtpRequestLimitCountdown(Object time) {
    return 'Batas 3 permintaan tercapai. Coba lagi dalam $time';
  }

  @override
  String get authNewPasswordTitle => 'Atur Password Baru';

  @override
  String get authNewPasswordSubtitle =>
      'Buat password baru yang kuat dan mudah Anda ingat';

  @override
  String get authNewPasswordHint => 'Masukan password baru';

  @override
  String get authConfirmPasswordHint => 'Konfirmasi password baru Anda';

  @override
  String get authSavePasswordButton => 'Simpan Password';

  @override
  String get authPasswordUpdatedSuccess => 'Password berhasil diperbarui.';

  @override
  String get authPasswordRuleMinLength => 'Minimal 8 karakter';

  @override
  String get mfaTitle => 'Autentikasi Dua Faktor';

  @override
  String get mfaIntro =>
      'Bersifat pilihan. Bila diaktifkan, setelah password atau akun Google Anda benar, Anda perlu satu langkah verifikasi tambahan saat login.';

  @override
  String get mfaOptionOff => 'Nonaktif';

  @override
  String get mfaOptionOffDesc =>
      'Login hanya dengan password atau akun Google.';

  @override
  String get mfaOptionEmail => 'OTP via Email';

  @override
  String mfaOptionEmailDesc(String email) {
    return 'Kode 6 digit dikirim ke $email setiap login.';
  }

  @override
  String get mfaOptionPasskey => 'Passkey';

  @override
  String get mfaPasskeyUnsupported =>
      'Tersedia di CEMTrack Web pada browser modern.';

  @override
  String get mfaPasskeyDescNew =>
      'Face ID, sidik jari, atau PIN perangkat. Anda akan diminta mendaftarkan passkey.';

  @override
  String mfaPasskeyDescRegistered(int count) {
    return 'Face ID, sidik jari, atau PIN perangkat (passkey terdaftar: $count).';
  }

  @override
  String get mfaActiveBadge => 'Aktif';

  @override
  String get mfaClose => 'Tutup';

  @override
  String get mfaSave => 'Simpan';

  @override
  String get mfaRetry => 'Coba lagi';

  @override
  String get mfaCancel => 'Batal';

  @override
  String get mfaEnable => 'Aktifkan';

  @override
  String get mfaVerify => 'Verifikasi';

  @override
  String get mfaCurrentPassword => 'Password saat ini';

  @override
  String get mfaCurrentPasswordHelper => 'Diperlukan untuk menonaktifkan MFA.';

  @override
  String mfaEnableConfirmHint(String email) {
    return 'Konfirmasi dulu bahwa Anda dapat menerima email di $email.';
  }

  @override
  String mfaDisableConfirmHint(String email) {
    return 'Untuk menonaktifkan MFA, konfirmasi dengan kode yang dikirim ke $email.';
  }

  @override
  String get mfaCodeLabel => 'Kode 6 digit';

  @override
  String get mfaSendCode => 'Kirim kode';

  @override
  String mfaSecondsShort(int seconds) {
    return '$seconds dtk';
  }

  @override
  String mfaCodeSentTo(String email) {
    return 'Kode dikirim ke $email.';
  }

  @override
  String get mfaEnterPassword => 'Masukkan password saat ini.';

  @override
  String get mfaEnterCodeFromEmail => 'Masukkan 6 digit kode dari email Anda.';

  @override
  String get mfaInvalidSettingsResponse => 'Respons pengaturan tidak valid.';

  @override
  String get mfaDoneOff => 'Autentikasi dua faktor dinonaktifkan.';

  @override
  String get mfaDoneEmail =>
      'Autentikasi dua faktor memakai OTP email diaktifkan.';

  @override
  String get mfaDonePasskey =>
      'Autentikasi dua faktor memakai passkey diaktifkan.';

  @override
  String get mfaLoginTitle => 'Verifikasi Dua Langkah';

  @override
  String get mfaBackToLogin => 'Kembali ke Login';

  @override
  String get mfaUseRecoveryCode => 'Gunakan kode pemulihan';

  @override
  String get mfaUseOtpInstead => 'Gunakan kode verifikasi';

  @override
  String get mfaRecoveryLoginBody =>
      'Masukkan satu kode pemulihan yang Anda simpan saat mengaktifkan autentikasi dua faktor.';

  @override
  String get mfaRecoveryCodeLabel => 'Kode pemulihan';

  @override
  String get mfaRecoveryEnterCode => 'Masukkan kode pemulihan Anda.';

  @override
  String get mfaRecoveryManage => 'Kelola kode pemulihan';

  @override
  String mfaRecoveryRemaining(int count) {
    return '$count kode tersisa. Tiap kode hanya dapat digunakan sekali.';
  }

  @override
  String get mfaRecoveryGenerate => 'Buat kode pemulihan baru';

  @override
  String get mfaRecoveryRegenerate => 'Ganti semua kode pemulihan';

  @override
  String get mfaRecoveryWarning =>
      'Simpan kode ini di tempat aman. Kode hanya ditampilkan sekali; membuat ulang akan membatalkan kode lama.';

  @override
  String get mfaRecoveryCopy => 'Salin semua kode';

  @override
  String get mfaRecoveryCopied =>
      'Kode pemulihan disalin. Simpan di tempat aman.';

  @override
  String mfaLoginBody(String email) {
    return 'Kami mengirim kode 6 digit ke $email. Masukkan kode tersebut untuk menyelesaikan login.';
  }

  @override
  String get mfaYourEmail => 'email Anda';

  @override
  String get mfaLoginCodeLabel => 'Kode verifikasi';

  @override
  String get mfaEnter6Digits => 'Masukkan 6 digit kode verifikasi.';

  @override
  String get mfaResend => 'Kirim ulang kode';

  @override
  String mfaResendIn(int seconds) {
    return 'Kirim ulang kode ($seconds dtk)';
  }

  @override
  String get mfaInvalidVerifyResponse => 'Respons verifikasi tidak valid.';

  @override
  String get mfaSessionInvalid => 'Sesi verifikasi tidak valid.';

  @override
  String get mfaVerificationCancelled => 'Verifikasi dibatalkan.';

  @override
  String get mfaPasskeyEnableTitle => 'Aktifkan Passkey';

  @override
  String get mfaPasskeyGoogleIntro =>
      'Konfirmasi akun Google yang sama, lalu gunakan Face ID, Touch ID, sidik jari, atau PIN perangkat. Data biometrik tidak pernah dikirim ke CEMTrack.';

  @override
  String get mfaPasskeyIntro =>
      'Gunakan Face ID, Touch ID, sidik jari, atau PIN perangkat. Data biometrik tidak pernah dikirim ke CEMTrack.';

  @override
  String get mfaGoogleConfirmed => 'Akun Google berhasil dikonfirmasi.';

  @override
  String get mfaGoogleReauthNeeded => 'Re-autentikasi Google diperlukan.';

  @override
  String get mfaPickGoogleAccount =>
      'Pilih akun Google Anda di tombol berikut.';

  @override
  String get mfaPasskeyOptionsInvalid => 'Pilihan passkey tidak valid.';

  @override
  String get mfaPasskeyRegistered => 'Passkey berhasil didaftarkan.';

  @override
  String get mfaGoogleConfirmFirst =>
      'Pilih dan konfirmasi akun Google Anda terlebih dahulu.';

  @override
  String get mfaGoogleNoToken => 'Google tidak mengembalikan token verifikasi.';

  @override
  String get mfaOptionTotp => 'Aplikasi Autentikator';

  @override
  String get mfaOptionTotpDescNew =>
      'Google Authenticator, Microsoft Authenticator, atau aplikasi TOTP lainnya. Anda akan diminta memindai kode QR.';

  @override
  String get mfaOptionTotpDescRegistered =>
      'Google Authenticator, Microsoft Authenticator, atau aplikasi TOTP lainnya.';

  @override
  String get mfaDoneTotp =>
      'Autentikasi dua faktor memakai aplikasi autentikator diaktifkan.';

  @override
  String get mfaTotpEnableTitle => 'Aktifkan Aplikasi Autentikator';

  @override
  String get mfaTotpResetTitle => 'Ganti Aplikasi Autentikator';

  @override
  String get mfaTotpIntro =>
      'Pindai kode QR berikut dengan Google Authenticator, Microsoft Authenticator, atau aplikasi TOTP lainnya, lalu masukkan kode 6 digit yang muncul.';

  @override
  String get mfaTotpGoogleIntro =>
      'Konfirmasi akun Google yang sama, lalu pindai kode QR berikut dengan Google Authenticator, Microsoft Authenticator, atau aplikasi TOTP lainnya.';

  @override
  String get mfaTotpManualEntry =>
      'Tidak bisa memindai? Masukkan kunci ini secara manual di aplikasi Anda:';

  @override
  String get mfaTotpSecretCopied => 'Kunci disalin ke clipboard.';

  @override
  String get mfaTotpEnterCode => 'Kode dari aplikasi autentikator';

  @override
  String get mfaTotpOptionsInvalid =>
      'Penyiapan aplikasi autentikator tidak valid.';

  @override
  String get mfaTotpConfirmed => 'Aplikasi autentikator berhasil dikonfirmasi.';

  @override
  String get mfaTotpManageReset => 'Ganti perangkat autentikator';

  @override
  String get mfaLoginTotpBody =>
      'Buka aplikasi autentikator Anda dan masukkan 6 digit kode yang ditampilkan untuk menyelesaikan login.';

  @override
  String get unusualLoginTitle => 'Login Tidak Lazim Terdeteksi';

  @override
  String get unusualLoginBody =>
      'Kami mendeteksi akses ke akun Anda dari perangkat dan lokasi yang belum pernah digunakan sebelumnya. Mohon konfirmasi apakah aktivitas ini memang Anda lakukan.';

  @override
  String get unusualLoginTime => 'Waktu';

  @override
  String get unusualLoginDevice => 'Perangkat';

  @override
  String get unusualLoginLocation => 'Lokasi';

  @override
  String get unusualLoginIpAddress => 'Alamat IP';

  @override
  String get unusualLoginRiskLevel => 'Tingkat Risiko';

  @override
  String get unusualLoginRiskHigh => 'Tinggi';

  @override
  String get unusualLoginRiskMedium => 'Sedang';

  @override
  String get unusualLoginUnknownLocation => 'Tidak diketahui';

  @override
  String get unusualLoginWarning =>
      'Jika ini bukan Anda, segera amankan akun untuk melindungi data dan menghentikan sesi mencurigakan.';

  @override
  String get unusualLoginSecureAccount => 'Amankan Akun';

  @override
  String get unusualLoginConfirmItsMe => 'Ya, Ini Saya';

  @override
  String get unusualLoginSecured =>
      'Sesi lain berhasil dihentikan. Akun Anda sudah lebih aman.';

  @override
  String get unusualLoginConfirmed => 'Terima kasih sudah dikonfirmasi.';

  @override
  String get historyExportPdf => 'Export PDF';

  @override
  String get historyExportSuccess => 'PDF riwayat perjalanan sedang diunduh.';

  @override
  String get historyExportFailed => 'Gagal mengekspor PDF. Silakan coba lagi.';

  @override
  String get authApkDownloadLabel => 'Aplikasi Android';

  @override
  String get authApkDownloadTooltip => 'Unduh aplikasi Android (APK)';

  @override
  String get authApkDialogTitle => 'Unduh CEMTrack untuk Android';

  @override
  String get authApkDialogBody =>
      'File APK akan diunduh ke ponsel Anda. Setelah selesai, buka file tersebut dan izinkan \"Instal dari sumber ini\" saat Android memintanya. Aplikasi ini tidak dibagikan lewat Google Play, jadi pasang hanya dari cemtrack.id.';

  @override
  String get authApkDialogConfirm => 'Unduh APK';

  @override
  String get authApkDialogCancel => 'Batal';

  @override
  String get authApkDownloadFailed =>
      'Tautan unduhan tidak bisa dibuka. Silakan coba lagi.';

  @override
  String get authApkHashTitle => 'Verifikasi keaslian file (SHA-256)';

  @override
  String get authApkHashCopy => 'Salin hash';

  @override
  String get authApkHashCopied => 'Hash disalin';

  @override
  String get authApkHashHint =>
      'Setelah diunduh, hash file harus sama dengan nilai ini. Jika berbeda, jangan dipasang.';

  @override
  String get adminBackupMenuTitle => 'Backup Data';

  @override
  String get adminBackupMenuDesc =>
      'Buat, unduh, dan pulihkan cadangan data aplikasi';

  @override
  String get adminBackupTitle => 'Backup Data';

  @override
  String get adminBackupSubtitle =>
      'Kelola cadangan data aplikasi untuk menjaga keamanan dan kemudahan pemulihan.';

  @override
  String get adminBackupKpiTotal => 'Total Backup';

  @override
  String get adminBackupKpiTotalSubtitle => 'cadangan tersimpan';

  @override
  String get adminBackupKpiLast => 'Backup Terakhir';

  @override
  String get adminBackupKpiLastEmpty => 'Belum ada';

  @override
  String get adminBackupKpiLastSize => 'Ukuran Terakhir';

  @override
  String get adminBackupKpiLastSizeEmpty => '-';

  @override
  String get adminBackupCreateTitle => 'Buat Backup Data';

  @override
  String get adminBackupCreateSubtitle =>
      'Pilih data yang ingin dicadangkan dan buat file backup.';

  @override
  String get adminBackupIncludeDatabase => 'Database utama';

  @override
  String get adminBackupIncludeDatabaseDesc =>
      'Data pengguna, kendaraan, emisi, laporan, pengaturan aplikasi, dan log aktivitas.';

  @override
  String get adminBackupIncludeUploads => 'File upload';

  @override
  String get adminBackupIncludeUploadsDesc =>
      'Foto profil, foto kendaraan, dan lampiran laporan bug yang diunggah pengguna.';

  @override
  String get adminBackupCreateButton => 'Buat Backup Sekarang';

  @override
  String get adminBackupCreateSuccess => 'Backup berhasil dibuat.';

  @override
  String get adminBackupCreateFailed => 'Gagal membuat backup. Coba lagi.';

  @override
  String get adminBackupValidationNoIncludes =>
      'Pilih minimal satu jenis data untuk di-backup.';

  @override
  String get adminBackupRestoreTitle => 'Pulihkan Data';

  @override
  String get adminBackupRestoreNotice =>
      'Demi keamanan, pemulihan data HANYA bisa dilakukan dari cadangan yang sudah ada di Riwayat Backup di bawah - bukan dari file yang diunggah bebas. Klik ikon pulihkan pada baris yang ingin dipulihkan.';

  @override
  String get adminBackupHistoryTitle => 'Riwayat Backup';

  @override
  String get adminBackupHistorySubtitle =>
      'Daftar file backup yang pernah dibuat.';

  @override
  String get adminBackupSearchHint => 'Cari nama file...';

  @override
  String get adminBackupFilterStatus => 'Status';

  @override
  String get adminBackupStatusSuccess => 'Berhasil';

  @override
  String get adminBackupStatusFailed => 'Gagal';

  @override
  String get adminBackupColumnDate => 'Tanggal & Waktu';

  @override
  String get adminBackupColumnFilename => 'Nama File';

  @override
  String get adminBackupColumnIncludes => 'Jenis Data';

  @override
  String get adminBackupColumnSize => 'Ukuran';

  @override
  String get adminBackupColumnStatus => 'Status';

  @override
  String get adminBackupColumnActions => 'Aksi';

  @override
  String get adminBackupTypeManual => 'Manual';

  @override
  String get adminBackupTypeAuto => 'Otomatis (sebelum pulihkan)';

  @override
  String get adminBackupDownload => 'Unduh';

  @override
  String get adminBackupRestoreAction => 'Pulihkan';

  @override
  String get adminBackupDelete => 'Hapus';

  @override
  String get adminBackupDeleteConfirmTitle => 'Hapus backup ini?';

  @override
  String adminBackupDeleteConfirmBody(String filename) {
    return 'File $filename akan dihapus permanen dari server dan tidak bisa dikembalikan.';
  }

  @override
  String get adminBackupDeleteSuccess => 'Backup berhasil dihapus.';

  @override
  String get adminBackupDeleteFailed => 'Gagal menghapus backup. Coba lagi.';

  @override
  String get adminBackupDownloadFailed =>
      'Gagal membuat tautan unduhan. Coba lagi.';

  @override
  String adminBackupRestoreConfirmTitle(String filename) {
    return 'Pulihkan dari $filename?';
  }

  @override
  String get adminBackupRestoreConfirmBody =>
      'Ini akan MENIMPA data aplikasi saat ini dengan isi backup tersebut. Backup pengaman otomatis dari kondisi sekarang akan dibuat lebih dulu, tapi tindakan ini tetap berisiko tinggi. Ketik kode konfirmasi di bawah untuk melanjutkan.';

  @override
  String get adminBackupRestoreConfirmCodeLabel => 'Kode konfirmasi Anda:';

  @override
  String get adminBackupRestoreConfirmInputLabel => 'Ketik ulang kode di atas';

  @override
  String get adminBackupRestoreConfirmButton => 'Ya, Pulihkan Data';

  @override
  String get adminBackupRestoreSuccess => 'Data berhasil dipulihkan.';

  @override
  String get adminBackupRestoreFailed => 'Gagal memulihkan data. Coba lagi.';

  @override
  String get adminBackupRestoreWrongCode => 'Kode konfirmasi tidak cocok.';

  @override
  String get adminBackupEmpty => 'Belum ada backup yang dibuat.';

  @override
  String get maintenanceBadge => 'Pembaruan Sistem Berlangsung';

  @override
  String get maintenanceTitleLine1 => 'Sedang';

  @override
  String get maintenanceTitleLine2 => 'Maintenance';

  @override
  String get maintenanceIntro =>
      'Kami sedang melakukan pemeliharaan sistem untuk meningkatkan performa dan kenyamanan penggunaan CEMTrack.';

  @override
  String get maintenanceFeatureServerTitle => 'Optimalisasi server';

  @override
  String get maintenanceFeatureServerDesc =>
      'Meningkatkan kecepatan dan stabilitas sistem.';

  @override
  String get maintenanceFeatureSecurityTitle => 'Peningkatan keamanan';

  @override
  String get maintenanceFeatureSecurityDesc =>
      'Perlindungan data yang lebih baik.';

  @override
  String get maintenanceFeatureFixesTitle => 'Perbaikan bug minor';

  @override
  String get maintenanceFeatureFixesDesc =>
      'Pengalaman penggunaan yang lebih lancar.';

  @override
  String get maintenanceEstimateLabel => 'Estimasi selesai';

  @override
  String maintenanceRemainingHM(int hours, int minutes) {
    return '$hours jam $minutes menit lagi';
  }

  @override
  String maintenanceRemainingM(int minutes) {
    return '$minutes menit lagi';
  }

  @override
  String get maintenanceRemainingSoon => 'Kurang dari 1 menit lagi';

  @override
  String get maintenanceRemainingUnknown => 'Segera kembali';

  @override
  String get maintenanceStartedAt => 'Mulai';

  @override
  String get maintenanceEndsAt => 'Perkiraan selesai';

  @override
  String get maintenanceTeamNote => 'Catatan dari tim';

  @override
  String get maintenanceRetry => 'Coba Lagi';

  @override
  String get maintenanceChecking => 'Memeriksa...';

  @override
  String get maintenanceAdminLogin => 'Masuk sebagai Admin';

  @override
  String get maintenanceThanks => 'Terima kasih atas kesabaran Anda.';

  @override
  String get maintenanceStatusServer => 'Server';

  @override
  String get maintenanceServerOnline => 'Terhubung';

  @override
  String get maintenanceServerOffline => 'Tidak terjangkau';

  @override
  String get maintenanceStatusAutoCheck => 'Pemeriksaan otomatis';

  @override
  String get maintenanceEveryFifteenSeconds => 'Tiap 15 detik';

  @override
  String get maintenanceStatusLastChecked => 'Terakhir diperiksa';

  @override
  String get maintenanceLoginNotice =>
      'Mode maintenance sedang aktif. Hanya admin yang dapat masuk.';

  @override
  String get adminMaintenanceMenuTitle => 'Mode Maintenance';

  @override
  String get adminMaintenanceMenuDesc =>
      'Tutup aplikasi sementara untuk pengguna biasa, atur jadwal dan pesan';

  @override
  String get adminMaintenanceTitle => 'Mode Maintenance';

  @override
  String get adminMaintenanceSubtitle =>
      'Atur penutupan sementara aplikasi untuk pengguna biasa. Admin tetap dapat mengakses selama maintenance.';

  @override
  String get adminMaintenanceStateOff => 'Nonaktif';

  @override
  String get adminMaintenanceStateScheduled => 'Terjadwal';

  @override
  String get adminMaintenanceStateActive => 'Sedang berlangsung';

  @override
  String get adminMaintenanceStateOffDesc =>
      'Aplikasi berjalan normal untuk semua pengguna.';

  @override
  String adminMaintenanceStateScheduledDesc(String time) {
    return 'Dimulai $time';
  }

  @override
  String adminMaintenanceStateActiveDesc(String time) {
    return 'Berakhir $time';
  }

  @override
  String get adminMaintenanceSectionSchedule => 'Jadwal';

  @override
  String get adminMaintenanceStartNow => 'Mulai sekarang';

  @override
  String get adminMaintenanceStartLater => 'Jadwalkan waktu mulai';

  @override
  String get adminMaintenanceStartAt => 'Waktu mulai';

  @override
  String get adminMaintenanceEndAt => 'Perkiraan selesai';

  @override
  String get adminMaintenanceQuickDuration => 'Durasi cepat';

  @override
  String adminMaintenanceDurationMinutes(int count) {
    return '$count menit';
  }

  @override
  String adminMaintenanceDurationHours(int count) {
    return '$count jam';
  }

  @override
  String get adminMaintenancePickDate => 'Pilih tanggal';

  @override
  String get adminMaintenancePickTime => 'Pilih jam';

  @override
  String get adminMaintenanceMessageLabel => 'Pesan untuk pengguna (opsional)';

  @override
  String get adminMaintenanceMessageHint =>
      'Contoh: Peningkatan kapasitas server';

  @override
  String get adminMaintenanceBlockNote =>
      'Selama aktif, pengguna biasa tidak dapat masuk atau memakai aplikasi dan unduhan APK ditutup. Admin tetap dapat mengakses.';

  @override
  String get adminMaintenanceActivate => 'Aktifkan Maintenance';

  @override
  String get adminMaintenanceSave => 'Simpan Perubahan';

  @override
  String get adminMaintenanceEndNow => 'Akhiri Sekarang';

  @override
  String get adminMaintenanceConfirmTitle => 'Aktifkan maintenance?';

  @override
  String adminMaintenanceConfirmBodyNow(String time) {
    return 'Pengguna biasa akan langsung tidak dapat memakai aplikasi sampai $time.';
  }

  @override
  String adminMaintenanceConfirmBodyLater(String start, String end) {
    return 'Pengguna biasa tidak dapat memakai aplikasi mulai $start sampai $end.';
  }

  @override
  String get adminMaintenanceConfirmAction => 'Ya, Aktifkan';

  @override
  String get adminMaintenanceEndConfirmTitle => 'Akhiri maintenance sekarang?';

  @override
  String get adminMaintenanceEndConfirmBody =>
      'Aplikasi langsung dapat dipakai kembali oleh semua pengguna.';

  @override
  String get adminMaintenanceSaved => 'Pengaturan maintenance disimpan.';

  @override
  String get adminMaintenanceEnded => 'Maintenance diakhiri.';

  @override
  String get adminMaintenanceLoadError => 'Gagal memuat status maintenance.';

  @override
  String get adminMaintenanceEndInPast =>
      'Waktu selesai harus di masa depan dan setelah waktu mulai.';

  @override
  String get adminMaintenanceSuperadminOnly =>
      'Hanya superadmin yang dapat mengubah pengaturan ini.';

  @override
  String adminMaintenanceUpdatedBy(String name) {
    return 'Terakhir diubah oleh $name';
  }
}
