import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @navBeranda.
  ///
  /// In id, this message translates to:
  /// **'Beranda'**
  String get navBeranda;

  /// No description provided for @navPengukuranEmisi.
  ///
  /// In id, this message translates to:
  /// **'Pengukuran Emisi'**
  String get navPengukuranEmisi;

  /// No description provided for @navRiwayatPerjalanan.
  ///
  /// In id, this message translates to:
  /// **'Riwayat Perjalanan'**
  String get navRiwayatPerjalanan;

  /// No description provided for @navStatistik.
  ///
  /// In id, this message translates to:
  /// **'Statistik'**
  String get navStatistik;

  /// No description provided for @navKendaraanSaya.
  ///
  /// In id, this message translates to:
  /// **'Kendaraan Saya'**
  String get navKendaraanSaya;

  /// No description provided for @navProfile.
  ///
  /// In id, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navPengaturan.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get navPengaturan;

  /// No description provided for @navBerandaShort.
  ///
  /// In id, this message translates to:
  /// **'Beranda'**
  String get navBerandaShort;

  /// No description provided for @navUkurEmisi.
  ///
  /// In id, this message translates to:
  /// **'Ukur Emisi'**
  String get navUkurEmisi;

  /// No description provided for @navRiwayatShort.
  ///
  /// In id, this message translates to:
  /// **'Riwayat'**
  String get navRiwayatShort;

  /// No description provided for @navStatistikShort.
  ///
  /// In id, this message translates to:
  /// **'Statistik'**
  String get navStatistikShort;

  /// No description provided for @navKendaraanShort.
  ///
  /// In id, this message translates to:
  /// **'Kendaraan'**
  String get navKendaraanShort;

  /// No description provided for @navProfileShort.
  ///
  /// In id, this message translates to:
  /// **'Profile'**
  String get navProfileShort;

  /// No description provided for @homeTitle.
  ///
  /// In id, this message translates to:
  /// **'Dashboard Pengguna'**
  String get homeTitle;

  /// No description provided for @homeSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pantau perjalanan dan kontribusi Anda untuk lingkungan yang lebih bersih.'**
  String get homeSubtitle;

  /// No description provided for @measurementTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengukuran Emisi'**
  String get measurementTitle;

  /// No description provided for @measurementSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pantau perjalanan, rute, dan estimasi emisi kendaraan Anda secara real-time.'**
  String get measurementSubtitle;

  /// No description provided for @measurementSubtitleMobile.
  ///
  /// In id, this message translates to:
  /// **'Siap untuk memulai perjalanan'**
  String get measurementSubtitleMobile;

  /// No description provided for @historyTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat Perjalanan'**
  String get historyTitle;

  /// No description provided for @historySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Lihat daftar perjalanan, detail rute, dan ringkasan emisi kendaraan Anda.'**
  String get historySubtitle;

  /// No description provided for @statisticsTitle.
  ///
  /// In id, this message translates to:
  /// **'Statistik'**
  String get statisticsTitle;

  /// No description provided for @statisticsSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Analisis pola perjalanan, jarak, kecepatan, dan emisi kendaraan Anda.'**
  String get statisticsSubtitle;

  /// No description provided for @vehiclesTitle.
  ///
  /// In id, this message translates to:
  /// **'Kendaraan Saya'**
  String get vehiclesTitle;

  /// No description provided for @vehiclesSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola kendaraan yang Anda gunakan untuk menghitung emisi perjalanan.'**
  String get vehiclesSubtitle;

  /// No description provided for @profileTitle.
  ///
  /// In id, this message translates to:
  /// **'Profil'**
  String get profileTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola informasi akun dan preferensi Anda.'**
  String get profileSubtitle;

  /// No description provided for @settingsTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola preferensi akun dan aplikasi Anda.'**
  String get settingsSubtitle;

  /// No description provided for @settingsSecurityLabel.
  ///
  /// In id, this message translates to:
  /// **'Keamanan Akun'**
  String get settingsSecurityLabel;

  /// No description provided for @settingsSecurityValue.
  ///
  /// In id, this message translates to:
  /// **'Aman'**
  String get settingsSecurityValue;

  /// No description provided for @settingsSecuritySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Akun terlindungi dengan baik'**
  String get settingsSecuritySubtitle;

  /// No description provided for @settingsNotifLabel.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi'**
  String get settingsNotifLabel;

  /// No description provided for @settingsNotifActive.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get settingsNotifActive;

  /// No description provided for @settingsNotifInactive.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif'**
  String get settingsNotifInactive;

  /// No description provided for @settingsNotifSubtitleOn.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi perjalanan aktif'**
  String get settingsNotifSubtitleOn;

  /// No description provided for @settingsNotifSubtitleOff.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi perjalanan dimatikan'**
  String get settingsNotifSubtitleOff;

  /// No description provided for @settingsSyncLabel.
  ///
  /// In id, this message translates to:
  /// **'Sinkronisasi Data'**
  String get settingsSyncLabel;

  /// No description provided for @settingsSyncValue.
  ///
  /// In id, this message translates to:
  /// **'Tersinkron'**
  String get settingsSyncValue;

  /// No description provided for @settingsSyncSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Diperbarui otomatis saat online'**
  String get settingsSyncSubtitle;

  /// No description provided for @settingsSyncAutomatic.
  ///
  /// In id, this message translates to:
  /// **'Diperbaharui Otomatis'**
  String get settingsSyncAutomatic;

  /// No description provided for @settingsLanguageModeLabel.
  ///
  /// In id, this message translates to:
  /// **'Bahasa / Mode'**
  String get settingsLanguageModeLabel;

  /// No description provided for @settingsLanguageModeSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Sesuai preferensi Anda'**
  String get settingsLanguageModeSubtitle;

  /// No description provided for @settingsAccountSecurity.
  ///
  /// In id, this message translates to:
  /// **'Akun & Keamanan'**
  String get settingsAccountSecurity;

  /// No description provided for @settingsChangePassword.
  ///
  /// In id, this message translates to:
  /// **'Ubah Password'**
  String get settingsChangePassword;

  /// No description provided for @settingsChangePasswordDesc.
  ///
  /// In id, this message translates to:
  /// **'Ganti password akun Anda secara berkala'**
  String get settingsChangePasswordDesc;

  /// No description provided for @settingsEmailVerif.
  ///
  /// In id, this message translates to:
  /// **'Verifikasi Email'**
  String get settingsEmailVerif;

  /// No description provided for @settingsEmailVerifDesc.
  ///
  /// In id, this message translates to:
  /// **'Pastikan akun Anda tetap aman'**
  String get settingsEmailVerifDesc;

  /// No description provided for @settingsVerified.
  ///
  /// In id, this message translates to:
  /// **'Terverifikasi'**
  String get settingsVerified;

  /// No description provided for @settings2fa.
  ///
  /// In id, this message translates to:
  /// **'Autentikasi Dua Faktor'**
  String get settings2fa;

  /// No description provided for @settings2faDesc.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan lapisan keamanan ekstra'**
  String get settings2faDesc;

  /// No description provided for @settings2faSnackbar.
  ///
  /// In id, this message translates to:
  /// **'Autentikasi dua faktor akan segera hadir.'**
  String get settings2faSnackbar;

  /// No description provided for @settingsComingSoon.
  ///
  /// In id, this message translates to:
  /// **'Segera hadir'**
  String get settingsComingSoon;

  /// No description provided for @settingsActivityHistory.
  ///
  /// In id, this message translates to:
  /// **'Riwayat Aktivitas'**
  String get settingsActivityHistory;

  /// No description provided for @settingsActivityHistoryDesc.
  ///
  /// In id, this message translates to:
  /// **'Lihat riwayat login dan perubahan penting pada akun'**
  String get settingsActivityHistoryDesc;

  /// No description provided for @activityHistoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat Aktivitas'**
  String get activityHistoryTitle;

  /// No description provided for @activityHistorySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Lihat dan pantau semua aktivitas penting yang terjadi di akun Anda.'**
  String get activityHistorySubtitle;

  /// No description provided for @activityHistoryBreadcrumb.
  ///
  /// In id, this message translates to:
  /// **'{home} / {settings} / {current}'**
  String activityHistoryBreadcrumb(
    String home,
    String settings,
    String current,
  );

  /// No description provided for @activityHistorySearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari aktivitas (misalnya: login, ubah, hapus ...)'**
  String get activityHistorySearchHint;

  /// No description provided for @activityHistoryFilterAllTypes.
  ///
  /// In id, this message translates to:
  /// **'Semua Aktivitas'**
  String get activityHistoryFilterAllTypes;

  /// No description provided for @activityHistoryFilterAllDevices.
  ///
  /// In id, this message translates to:
  /// **'Semua Perangkat'**
  String get activityHistoryFilterAllDevices;

  /// No description provided for @activityHistoryFilterRange7.
  ///
  /// In id, this message translates to:
  /// **'7 Hari Terakhir'**
  String get activityHistoryFilterRange7;

  /// No description provided for @activityHistoryFilterRange30.
  ///
  /// In id, this message translates to:
  /// **'30 Hari Terakhir'**
  String get activityHistoryFilterRange30;

  /// No description provided for @activityHistoryFilterRange90.
  ///
  /// In id, this message translates to:
  /// **'90 Hari Terakhir'**
  String get activityHistoryFilterRange90;

  /// No description provided for @activityHistoryFilterRangeAll.
  ///
  /// In id, this message translates to:
  /// **'Semua Waktu'**
  String get activityHistoryFilterRangeAll;

  /// No description provided for @activityHistoryColumnTime.
  ///
  /// In id, this message translates to:
  /// **'Waktu'**
  String get activityHistoryColumnTime;

  /// No description provided for @activityHistoryColumnActivity.
  ///
  /// In id, this message translates to:
  /// **'Aktivitas'**
  String get activityHistoryColumnActivity;

  /// No description provided for @activityHistoryColumnDetail.
  ///
  /// In id, this message translates to:
  /// **'Detail'**
  String get activityHistoryColumnDetail;

  /// No description provided for @activityHistoryColumnDevice.
  ///
  /// In id, this message translates to:
  /// **'Perangkat'**
  String get activityHistoryColumnDevice;

  /// No description provided for @activityHistoryColumnLocation.
  ///
  /// In id, this message translates to:
  /// **'Lokasi / IP'**
  String get activityHistoryColumnLocation;

  /// No description provided for @activityHistoryEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada aktivitas untuk filter ini.'**
  String get activityHistoryEmpty;

  /// No description provided for @activityHistoryLoadError.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat riwayat aktivitas.'**
  String get activityHistoryLoadError;

  /// No description provided for @activityHistoryRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get activityHistoryRetry;

  /// No description provided for @activityHistoryShowingRange.
  ///
  /// In id, this message translates to:
  /// **'Menampilkan {from} - {to} dari {total} aktivitas'**
  String activityHistoryShowingRange(int from, int to, int total);

  /// No description provided for @activityHistoryDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail Aktivitas'**
  String get activityHistoryDetailTitle;

  /// No description provided for @activityHistoryDetailTime.
  ///
  /// In id, this message translates to:
  /// **'Waktu'**
  String get activityHistoryDetailTime;

  /// No description provided for @activityHistoryDetailAccount.
  ///
  /// In id, this message translates to:
  /// **'Akun'**
  String get activityHistoryDetailAccount;

  /// No description provided for @activityHistoryDetailDevice.
  ///
  /// In id, this message translates to:
  /// **'Perangkat'**
  String get activityHistoryDetailDevice;

  /// No description provided for @activityHistoryDetailIp.
  ///
  /// In id, this message translates to:
  /// **'IP Address'**
  String get activityHistoryDetailIp;

  /// No description provided for @activityHistoryDetailLocation.
  ///
  /// In id, this message translates to:
  /// **'Lokasi'**
  String get activityHistoryDetailLocation;

  /// No description provided for @activityHistoryDetailStatus.
  ///
  /// In id, this message translates to:
  /// **'Status'**
  String get activityHistoryDetailStatus;

  /// No description provided for @activityHistoryDetailExtra.
  ///
  /// In id, this message translates to:
  /// **'Detail Tambahan'**
  String get activityHistoryDetailExtra;

  /// No description provided for @activityHistoryDetailUserAgent.
  ///
  /// In id, this message translates to:
  /// **'User Agent'**
  String get activityHistoryDetailUserAgent;

  /// No description provided for @activityHistoryDetailMethod.
  ///
  /// In id, this message translates to:
  /// **'Metode Login'**
  String get activityHistoryDetailMethod;

  /// No description provided for @activityHistoryStatusSuccess.
  ///
  /// In id, this message translates to:
  /// **'Berhasil'**
  String get activityHistoryStatusSuccess;

  /// No description provided for @activityHistoryStatusFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal'**
  String get activityHistoryStatusFailed;

  /// No description provided for @activityHistorySelectRowHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih salah satu aktivitas di tabel untuk melihat detailnya di sini.'**
  String get activityHistorySelectRowHint;

  /// No description provided for @activityHistoryUnknownLocation.
  ///
  /// In id, this message translates to:
  /// **'Tidak diketahui'**
  String get activityHistoryUnknownLocation;

  /// No description provided for @activityTypeLogin.
  ///
  /// In id, this message translates to:
  /// **'Login Berhasil'**
  String get activityTypeLogin;

  /// No description provided for @activityTypeLogout.
  ///
  /// In id, this message translates to:
  /// **'Logout'**
  String get activityTypeLogout;

  /// No description provided for @activityTypeRegister.
  ///
  /// In id, this message translates to:
  /// **'Akun Dibuat'**
  String get activityTypeRegister;

  /// No description provided for @activityTypePasswordChange.
  ///
  /// In id, this message translates to:
  /// **'Ubah Password'**
  String get activityTypePasswordChange;

  /// No description provided for @activityTypeMfaChange.
  ///
  /// In id, this message translates to:
  /// **'Ubah Keamanan Akun'**
  String get activityTypeMfaChange;

  /// No description provided for @activityTypeProfileUpdate.
  ///
  /// In id, this message translates to:
  /// **'Ubah Profil'**
  String get activityTypeProfileUpdate;

  /// No description provided for @activityTypeVehicleCreate.
  ///
  /// In id, this message translates to:
  /// **'Tambah Kendaraan'**
  String get activityTypeVehicleCreate;

  /// No description provided for @activityTypeVehicleUpdate.
  ///
  /// In id, this message translates to:
  /// **'Ubah Kendaraan'**
  String get activityTypeVehicleUpdate;

  /// No description provided for @activityTypeVehicleDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus Kendaraan'**
  String get activityTypeVehicleDelete;

  /// No description provided for @activityTypeUserUpdate.
  ///
  /// In id, this message translates to:
  /// **'Kelola Pengguna'**
  String get activityTypeUserUpdate;

  /// No description provided for @activityTypeUserDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus Pengguna'**
  String get activityTypeUserDelete;

  /// No description provided for @activityTypeSettingsChange.
  ///
  /// In id, this message translates to:
  /// **'Ubah Pengaturan'**
  String get activityTypeSettingsChange;

  /// No description provided for @activityTypeExportReport.
  ///
  /// In id, this message translates to:
  /// **'Ekspor Laporan'**
  String get activityTypeExportReport;

  /// No description provided for @activityTypeCacheClear.
  ///
  /// In id, this message translates to:
  /// **'Hapus Cache'**
  String get activityTypeCacheClear;

  /// No description provided for @activityTypeUploadSettingsChange.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan Upload Diubah'**
  String get activityTypeUploadSettingsChange;

  /// No description provided for @navKeamananAkses.
  ///
  /// In id, this message translates to:
  /// **'Keamanan & Akses'**
  String get navKeamananAkses;

  /// No description provided for @securityAccessTitle.
  ///
  /// In id, this message translates to:
  /// **'Keamanan & Akses'**
  String get securityAccessTitle;

  /// No description provided for @securityAccessSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola akses pengguna, peran, dan pengaturan keamanan untuk menjaga sistem tetap aman.'**
  String get securityAccessSubtitle;

  /// No description provided for @securityAccessStatTotalUsers.
  ///
  /// In id, this message translates to:
  /// **'Total Pengguna'**
  String get securityAccessStatTotalUsers;

  /// No description provided for @securityAccessStatSuperadmin.
  ///
  /// In id, this message translates to:
  /// **'Superadmin'**
  String get securityAccessStatSuperadmin;

  /// No description provided for @securityAccessStatAdmin.
  ///
  /// In id, this message translates to:
  /// **'Admin'**
  String get securityAccessStatAdmin;

  /// No description provided for @securityAccessStatUser.
  ///
  /// In id, this message translates to:
  /// **'User'**
  String get securityAccessStatUser;

  /// No description provided for @securityAccessNewInDays.
  ///
  /// In id, this message translates to:
  /// **'{count} baru dalam 30 hari'**
  String securityAccessNewInDays(int count);

  /// No description provided for @securityAccessTabUsers.
  ///
  /// In id, this message translates to:
  /// **'Pengguna Sistem'**
  String get securityAccessTabUsers;

  /// No description provided for @securityAccessTabRoles.
  ///
  /// In id, this message translates to:
  /// **'Peran & Hak Akses'**
  String get securityAccessTabRoles;

  /// No description provided for @securityAccessTabPolicy.
  ///
  /// In id, this message translates to:
  /// **'Kebijakan Keamanan'**
  String get securityAccessTabPolicy;

  /// No description provided for @securityAccessTabSessions.
  ///
  /// In id, this message translates to:
  /// **'Sesi Aktif'**
  String get securityAccessTabSessions;

  /// No description provided for @securityAccessTabLoginAttempts.
  ///
  /// In id, this message translates to:
  /// **'Login Attempt'**
  String get securityAccessTabLoginAttempts;

  /// No description provided for @securityAccessQuickSettings.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan Cepat'**
  String get securityAccessQuickSettings;

  /// No description provided for @securityAccessChangeAdminPassword.
  ///
  /// In id, this message translates to:
  /// **'Ubah Password Admin'**
  String get securityAccessChangeAdminPassword;

  /// No description provided for @securityAccessChangeAdminPasswordDesc.
  ///
  /// In id, this message translates to:
  /// **'Perbarui password akun admin'**
  String get securityAccessChangeAdminPasswordDesc;

  /// No description provided for @securityAccessTwoFactorDesc.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan 2FA untuk keamanan tambahan'**
  String get securityAccessTwoFactorDesc;

  /// No description provided for @securityAccessActiveSessionsDesc.
  ///
  /// In id, this message translates to:
  /// **'Lihat perangkat yang sedang login'**
  String get securityAccessActiveSessionsDesc;

  /// No description provided for @securityAccessIpRestriction.
  ///
  /// In id, this message translates to:
  /// **'Batasi Akses IP (Opsional)'**
  String get securityAccessIpRestriction;

  /// No description provided for @securityAccessIpRestrictionDesc.
  ///
  /// In id, this message translates to:
  /// **'Atur daftar IP yang diizinkan'**
  String get securityAccessIpRestrictionDesc;

  /// No description provided for @securityAccessRecentActivity.
  ///
  /// In id, this message translates to:
  /// **'Aktivitas Keamanan Terbaru'**
  String get securityAccessRecentActivity;

  /// No description provided for @securityAccessShowAll.
  ///
  /// In id, this message translates to:
  /// **'Lihat Semua'**
  String get securityAccessShowAll;

  /// No description provided for @securityAccessShowLess.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan Lebih Sedikit'**
  String get securityAccessShowLess;

  /// No description provided for @securityAccessUserListTitle.
  ///
  /// In id, this message translates to:
  /// **'Daftar Pengguna'**
  String get securityAccessUserListTitle;

  /// No description provided for @securityAccessUserListSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pengguna yang dapat mengakses sistem CEMTrack, beserta peran, status, dan informasi login terakhir.'**
  String get securityAccessUserListSubtitle;

  /// No description provided for @securityAccessColumnName.
  ///
  /// In id, this message translates to:
  /// **'Nama'**
  String get securityAccessColumnName;

  /// No description provided for @securityAccessColumnEmail.
  ///
  /// In id, this message translates to:
  /// **'Email'**
  String get securityAccessColumnEmail;

  /// No description provided for @securityAccessColumnRole.
  ///
  /// In id, this message translates to:
  /// **'Peran'**
  String get securityAccessColumnRole;

  /// No description provided for @securityAccessColumnStatus.
  ///
  /// In id, this message translates to:
  /// **'Status'**
  String get securityAccessColumnStatus;

  /// No description provided for @securityAccessColumnLastLogin.
  ///
  /// In id, this message translates to:
  /// **'Terakhir Login'**
  String get securityAccessColumnLastLogin;

  /// No description provided for @securityAccessRolesTitle.
  ///
  /// In id, this message translates to:
  /// **'Peran & Hak Akses'**
  String get securityAccessRolesTitle;

  /// No description provided for @securityAccessRolesSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan hak akses berdasarkan peran saat ini. Pengaturan izin granular per-pengguna belum tersedia.'**
  String get securityAccessRolesSubtitle;

  /// No description provided for @securityAccessCapDashboard.
  ///
  /// In id, this message translates to:
  /// **'Lihat Dashboard & Laporan AI'**
  String get securityAccessCapDashboard;

  /// No description provided for @securityAccessCapManageUsers.
  ///
  /// In id, this message translates to:
  /// **'Kelola pengguna (lihat, aktifkan/nonaktifkan, hapus)'**
  String get securityAccessCapManageUsers;

  /// No description provided for @securityAccessCapManageUsersCaption.
  ///
  /// In id, this message translates to:
  /// **'Admin hanya untuk peran User, Superadmin untuk User & Admin'**
  String get securityAccessCapManageUsersCaption;

  /// No description provided for @securityAccessCapManageVehicles.
  ///
  /// In id, this message translates to:
  /// **'Kelola data kendaraan'**
  String get securityAccessCapManageVehicles;

  /// No description provided for @securityAccessCapRevokeSessions.
  ///
  /// In id, this message translates to:
  /// **'Mencabut sesi login pengguna lain'**
  String get securityAccessCapRevokeSessions;

  /// No description provided for @securityAccessCapViewPolicy.
  ///
  /// In id, this message translates to:
  /// **'Lihat Kebijakan Keamanan'**
  String get securityAccessCapViewPolicy;

  /// No description provided for @securityAccessCapEditPolicy.
  ///
  /// In id, this message translates to:
  /// **'Mengubah Kebijakan Keamanan'**
  String get securityAccessCapEditPolicy;

  /// No description provided for @securityAccessCapChangeRole.
  ///
  /// In id, this message translates to:
  /// **'Menaikkan/menurunkan peran (user ↔ admin)'**
  String get securityAccessCapChangeRole;

  /// No description provided for @securityAccessCapSeeAdmins.
  ///
  /// In id, this message translates to:
  /// **'Melihat akun admin lain'**
  String get securityAccessCapSeeAdmins;

  /// No description provided for @securityAccessPolicyTitle.
  ///
  /// In id, this message translates to:
  /// **'Kebijakan Keamanan'**
  String get securityAccessPolicyTitle;

  /// No description provided for @securityAccessPolicySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Aturan keamanan yang berlaku untuk seluruh akun di sistem.'**
  String get securityAccessPolicySubtitle;

  /// No description provided for @securityAccessPolicyReadOnlyNotice.
  ///
  /// In id, this message translates to:
  /// **'Hanya superadmin yang dapat mengubah kebijakan ini.'**
  String get securityAccessPolicyReadOnlyNotice;

  /// No description provided for @securityAccessPolicyMinPasswordLength.
  ///
  /// In id, this message translates to:
  /// **'Panjang Password Minimum'**
  String get securityAccessPolicyMinPasswordLength;

  /// No description provided for @securityAccessPolicyMaxLoginAttempts.
  ///
  /// In id, this message translates to:
  /// **'Batas Percobaan Login'**
  String get securityAccessPolicyMaxLoginAttempts;

  /// No description provided for @securityAccessPolicyLockoutMinutes.
  ///
  /// In id, this message translates to:
  /// **'Lama Penguncian Akun (menit)'**
  String get securityAccessPolicyLockoutMinutes;

  /// No description provided for @securityAccessPolicyIdleTimeout.
  ///
  /// In id, this message translates to:
  /// **'Batas Waktu Sesi Menganggur (menit)'**
  String get securityAccessPolicyIdleTimeout;

  /// No description provided for @securityAccessPolicyIdleTimeoutDesc.
  ///
  /// In id, this message translates to:
  /// **'Sesi yang tidak aktif melebihi batas ini akan otomatis dikeluarkan. Kosongkan untuk memakai nilai bawaan server.'**
  String get securityAccessPolicyIdleTimeoutDesc;

  /// No description provided for @securityAccessPolicyUseDefault.
  ///
  /// In id, this message translates to:
  /// **'Pakai bawaan'**
  String get securityAccessPolicyUseDefault;

  /// No description provided for @securityAccessPolicyRequire2fa.
  ///
  /// In id, this message translates to:
  /// **'Wajib 2FA untuk Admin'**
  String get securityAccessPolicyRequire2fa;

  /// No description provided for @securityAccessPolicyRequire2faDesc.
  ///
  /// In id, this message translates to:
  /// **'Admin/superadmin tanpa 2FA akan diberi tahu saat masuk - tidak memblokir login, supaya tidak terkunci dari jalan untuk menyiapkan 2FA.'**
  String get securityAccessPolicyRequire2faDesc;

  /// No description provided for @securityAccessPolicySave.
  ///
  /// In id, this message translates to:
  /// **'Simpan Kebijakan'**
  String get securityAccessPolicySave;

  /// No description provided for @securityAccessPolicySaved.
  ///
  /// In id, this message translates to:
  /// **'Kebijakan keamanan berhasil disimpan.'**
  String get securityAccessPolicySaved;

  /// No description provided for @securityAccessPolicySaveFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan kebijakan. Periksa kembali isiannya.'**
  String get securityAccessPolicySaveFailed;

  /// No description provided for @securityAccessSessionsTitle.
  ///
  /// In id, this message translates to:
  /// **'Sesi Aktif'**
  String get securityAccessSessionsTitle;

  /// No description provided for @securityAccessSessionsSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Sesi login yang masih berlangsung di seluruh pengguna yang dapat Anda kelola.'**
  String get securityAccessSessionsSubtitle;

  /// No description provided for @securityAccessRevoke.
  ///
  /// In id, this message translates to:
  /// **'Cabut'**
  String get securityAccessRevoke;

  /// No description provided for @securityAccessRevokeConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Cabut sesi ini?'**
  String get securityAccessRevokeConfirmTitle;

  /// No description provided for @securityAccessRevokeConfirmBody.
  ///
  /// In id, this message translates to:
  /// **'Pengguna {name} akan langsung dikeluarkan dari sesi ini.'**
  String securityAccessRevokeConfirmBody(String name);

  /// No description provided for @securityAccessRevokeSuccess.
  ///
  /// In id, this message translates to:
  /// **'Sesi berhasil dicabut.'**
  String get securityAccessRevokeSuccess;

  /// No description provided for @securityAccessRevokeFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mencabut sesi. Coba lagi.'**
  String get securityAccessRevokeFailed;

  /// No description provided for @securityAccessLastActive.
  ///
  /// In id, this message translates to:
  /// **'Terakhir aktif {time}'**
  String securityAccessLastActive(String time);

  /// No description provided for @securityAccessLoginAttemptsTitle.
  ///
  /// In id, this message translates to:
  /// **'Login Attempt'**
  String get securityAccessLoginAttemptsTitle;

  /// No description provided for @securityAccessLoginAttemptsSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Seluruh percobaan login (berhasil maupun gagal) untuk memantau pola percobaan mencurigakan.'**
  String get securityAccessLoginAttemptsSubtitle;

  /// No description provided for @securityAccessFilterAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get securityAccessFilterAll;

  /// No description provided for @securityAccessFilterSuccessful.
  ///
  /// In id, this message translates to:
  /// **'Berhasil'**
  String get securityAccessFilterSuccessful;

  /// No description provided for @securityAccessFilterFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal'**
  String get securityAccessFilterFailed;

  /// No description provided for @securityAccessReasonWrongPassword.
  ///
  /// In id, this message translates to:
  /// **'Password salah'**
  String get securityAccessReasonWrongPassword;

  /// No description provided for @securityAccessReasonAccountLocked.
  ///
  /// In id, this message translates to:
  /// **'Akun terkunci sementara'**
  String get securityAccessReasonAccountLocked;

  /// No description provided for @settingsAppPreferences.
  ///
  /// In id, this message translates to:
  /// **'Preferensi Aplikasi'**
  String get settingsAppPreferences;

  /// No description provided for @settingsTripNotif.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi Perjalanan'**
  String get settingsTripNotif;

  /// No description provided for @settingsTripNotifDesc.
  ///
  /// In id, this message translates to:
  /// **'Info penting seputar perjalanan dan emisi'**
  String get settingsTripNotifDesc;

  /// No description provided for @settingsLanguage.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageCurrent.
  ///
  /// In id, this message translates to:
  /// **'Saat ini: {lang}'**
  String settingsLanguageCurrent(String lang);

  /// No description provided for @settingsDisplayMode.
  ///
  /// In id, this message translates to:
  /// **'Mode Tampilan'**
  String get settingsDisplayMode;

  /// No description provided for @settingsDisplayModeCurrent.
  ///
  /// In id, this message translates to:
  /// **'Saat ini: {mode}'**
  String settingsDisplayModeCurrent(String mode);

  /// No description provided for @settingsUnit.
  ///
  /// In id, this message translates to:
  /// **'Satuan Jarak & Emisi'**
  String get settingsUnit;

  /// No description provided for @settingsUnitCurrentMetric.
  ///
  /// In id, this message translates to:
  /// **'Saat ini: km & kg CO2e'**
  String get settingsUnitCurrentMetric;

  /// No description provided for @settingsUnitCurrentImperial.
  ///
  /// In id, this message translates to:
  /// **'Saat ini: mi & lb CO2e'**
  String get settingsUnitCurrentImperial;

  /// No description provided for @settingsUnitSheetSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih satuan tampilan yang disimpan untuk perangkat ini.'**
  String get settingsUnitSheetSubtitle;

  /// No description provided for @settingsUnitMetricLabel.
  ///
  /// In id, this message translates to:
  /// **'Metrik'**
  String get settingsUnitMetricLabel;

  /// No description provided for @settingsUnitMetricDesc.
  ///
  /// In id, this message translates to:
  /// **'Kilometer (km) dan kilogram CO2e (kg)'**
  String get settingsUnitMetricDesc;

  /// No description provided for @settingsUnitImperialLabel.
  ///
  /// In id, this message translates to:
  /// **'Imperial'**
  String get settingsUnitImperialLabel;

  /// No description provided for @settingsUnitImperialDesc.
  ///
  /// In id, this message translates to:
  /// **'Mil (mi) dan pound CO2e (lb)'**
  String get settingsUnitImperialDesc;

  /// No description provided for @settingsHistoryData.
  ///
  /// In id, this message translates to:
  /// **'Riwayat & Data'**
  String get settingsHistoryData;

  /// No description provided for @settingsCheckHistory.
  ///
  /// In id, this message translates to:
  /// **'Cek Histori Emisi Kendaraan'**
  String get settingsCheckHistory;

  /// No description provided for @settingsCheckHistoryDesc.
  ///
  /// In id, this message translates to:
  /// **'Lihat riwayat emisi dari setiap perjalanan'**
  String get settingsCheckHistoryDesc;

  /// No description provided for @settingsExport.
  ///
  /// In id, this message translates to:
  /// **'Ekspor Data Perjalanan'**
  String get settingsExport;

  /// No description provided for @settingsExportDesc.
  ///
  /// In id, this message translates to:
  /// **'Unduh riwayat perjalanan dan emisi ke PDF'**
  String get settingsExportDesc;

  /// No description provided for @settingsClearCache.
  ///
  /// In id, this message translates to:
  /// **'Hapus Cache'**
  String get settingsClearCache;

  /// No description provided for @settingsClearCacheDesc.
  ///
  /// In id, this message translates to:
  /// **'Bersihkan data cache untuk performa optimal'**
  String get settingsClearCacheDesc;

  /// No description provided for @settingsHelpInfo.
  ///
  /// In id, this message translates to:
  /// **'Bantuan & Informasi'**
  String get settingsHelpInfo;

  /// No description provided for @settingsAbout.
  ///
  /// In id, this message translates to:
  /// **'Tentang Aplikasi'**
  String get settingsAbout;

  /// No description provided for @settingsAboutDesc.
  ///
  /// In id, this message translates to:
  /// **'Informasi seputar aplikasi CEMTrack'**
  String get settingsAboutDesc;

  /// No description provided for @settingsFaq.
  ///
  /// In id, this message translates to:
  /// **'Bantuan & FAQ'**
  String get settingsFaq;

  /// No description provided for @settingsFaqDesc.
  ///
  /// In id, this message translates to:
  /// **'Dukungan dan informasi seputar CEMTrack'**
  String get settingsFaqDesc;

  /// No description provided for @settingsPrivacy.
  ///
  /// In id, this message translates to:
  /// **'Kebijakan Privasi'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacyDesc.
  ///
  /// In id, this message translates to:
  /// **'Ketentuan data dan privasi pengguna'**
  String get settingsPrivacyDesc;

  /// No description provided for @settingsBugReport.
  ///
  /// In id, this message translates to:
  /// **'Lapor Bug & Saran Fitur'**
  String get settingsBugReport;

  /// No description provided for @settingsBugReportDesc.
  ///
  /// In id, this message translates to:
  /// **'Laporkan kendala atau usulkan pengembangan fitur'**
  String get settingsBugReportDesc;

  /// No description provided for @bugReportDialogTitle.
  ///
  /// In id, this message translates to:
  /// **'Lapor Bug & Saran Fitur'**
  String get bugReportDialogTitle;

  /// No description provided for @bugReportDialogSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Laporkan kendala atau usulkan pengembangan fitur untuk CEMTrack.'**
  String get bugReportDialogSubtitle;

  /// No description provided for @bugReportTabBug.
  ///
  /// In id, this message translates to:
  /// **'Lapor Bug'**
  String get bugReportTabBug;

  /// No description provided for @bugReportTabFeature.
  ///
  /// In id, this message translates to:
  /// **'Saran Fitur'**
  String get bugReportTabFeature;

  /// No description provided for @bugReportCategoryLabel.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get bugReportCategoryLabel;

  /// No description provided for @bugReportCategoryHintBug.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori bug'**
  String get bugReportCategoryHintBug;

  /// No description provided for @bugReportCategoryHintFeature.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori saran'**
  String get bugReportCategoryHintFeature;

  /// No description provided for @bugReportCategoryDisplay.
  ///
  /// In id, this message translates to:
  /// **'Tampilan/UI'**
  String get bugReportCategoryDisplay;

  /// No description provided for @bugReportCategoryPerformance.
  ///
  /// In id, this message translates to:
  /// **'Performa/Lambat'**
  String get bugReportCategoryPerformance;

  /// No description provided for @bugReportCategoryData.
  ///
  /// In id, this message translates to:
  /// **'Data/Sinkronisasi'**
  String get bugReportCategoryData;

  /// No description provided for @bugReportCategoryAuth.
  ///
  /// In id, this message translates to:
  /// **'Login/Akun'**
  String get bugReportCategoryAuth;

  /// No description provided for @bugReportCategoryNotification.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi'**
  String get bugReportCategoryNotification;

  /// No description provided for @bugReportCategoryOther.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get bugReportCategoryOther;

  /// No description provided for @bugReportFeatureCategoryNew.
  ///
  /// In id, this message translates to:
  /// **'Fitur Baru'**
  String get bugReportFeatureCategoryNew;

  /// No description provided for @bugReportFeatureCategoryImprovement.
  ///
  /// In id, this message translates to:
  /// **'Peningkatan Fitur'**
  String get bugReportFeatureCategoryImprovement;

  /// No description provided for @bugReportFeatureCategoryIntegration.
  ///
  /// In id, this message translates to:
  /// **'Integrasi'**
  String get bugReportFeatureCategoryIntegration;

  /// No description provided for @bugReportPageLabel.
  ///
  /// In id, this message translates to:
  /// **'Halaman / Fitur Terkait'**
  String get bugReportPageLabel;

  /// No description provided for @bugReportPageHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih halaman atau fitur'**
  String get bugReportPageHint;

  /// No description provided for @bugReportPageOther.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get bugReportPageOther;

  /// No description provided for @bugReportTitleLabel.
  ///
  /// In id, this message translates to:
  /// **'Judul Laporan'**
  String get bugReportTitleLabel;

  /// No description provided for @bugReportTitleHintBug.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Tombol simpan tidak berfungsi'**
  String get bugReportTitleHintBug;

  /// No description provided for @bugReportTitleHintFeature.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Tambahkan mode offline'**
  String get bugReportTitleHintFeature;

  /// No description provided for @bugReportDescLabel.
  ///
  /// In id, this message translates to:
  /// **'Deskripsi'**
  String get bugReportDescLabel;

  /// No description provided for @bugReportDescHintBug.
  ///
  /// In id, this message translates to:
  /// **'Jelaskan detail kendala yang Anda temui, termasuk langkah-langkah untuk mereproduksi, pesan error (jika ada), dan hasil yang diharapkan.'**
  String get bugReportDescHintBug;

  /// No description provided for @bugReportDescHintFeature.
  ///
  /// In id, this message translates to:
  /// **'Jelaskan fitur yang Anda usulkan, masalah yang ingin diselesaikan, dan manfaatnya bagi pengguna.'**
  String get bugReportDescHintFeature;

  /// No description provided for @bugReportDescMaxLength.
  ///
  /// In id, this message translates to:
  /// **'Maks. 1000 karakter'**
  String get bugReportDescMaxLength;

  /// No description provided for @bugReportAttachmentLabel.
  ///
  /// In id, this message translates to:
  /// **'Lampiran Screenshot (Opsional)'**
  String get bugReportAttachmentLabel;

  /// No description provided for @bugReportAttachmentCta.
  ///
  /// In id, this message translates to:
  /// **'Klik untuk mengunggah screenshot'**
  String get bugReportAttachmentCta;

  /// No description provided for @bugReportAttachmentHint.
  ///
  /// In id, this message translates to:
  /// **'PNG, JPG, atau WEBP (Maks. 5 MB)'**
  String get bugReportAttachmentHint;

  /// No description provided for @bugReportAttachmentSelected.
  ///
  /// In id, this message translates to:
  /// **'Screenshot terlampir'**
  String get bugReportAttachmentSelected;

  /// No description provided for @bugReportAttachmentTapToChange.
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk mengganti'**
  String get bugReportAttachmentTapToChange;

  /// No description provided for @bugReportAllowContactLabel.
  ///
  /// In id, this message translates to:
  /// **'Izinkan tim menghubungi saya untuk tindak lanjut'**
  String get bugReportAllowContactLabel;

  /// No description provided for @bugReportAllowContactDesc.
  ///
  /// In id, this message translates to:
  /// **'Kami dapat menghubungi Anda melalui email terkait laporan ini.'**
  String get bugReportAllowContactDesc;

  /// No description provided for @bugReportInfoBanner.
  ///
  /// In id, this message translates to:
  /// **'Masukan Anda membantu kami meningkatkan kualitas layanan CEMTrack. Setiap laporan dan saran sangat berarti untuk pengembangan sistem yang lebih baik.'**
  String get bugReportInfoBanner;

  /// No description provided for @bugReportCancelButton.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get bugReportCancelButton;

  /// No description provided for @bugReportSubmitButton.
  ///
  /// In id, this message translates to:
  /// **'Kirim Laporan'**
  String get bugReportSubmitButton;

  /// No description provided for @bugReportValidationError.
  ///
  /// In id, this message translates to:
  /// **'Mohon lengkapi semua kolom wajib.'**
  String get bugReportValidationError;

  /// No description provided for @bugReportSuccessMessage.
  ///
  /// In id, this message translates to:
  /// **'Laporan berhasil dikirim. Terima kasih atas masukan Anda!'**
  String get bugReportSuccessMessage;

  /// No description provided for @bugReportErrorGeneric.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengirim laporan. Coba lagi.'**
  String get bugReportErrorGeneric;

  /// No description provided for @adminBugReportsMenuTitle.
  ///
  /// In id, this message translates to:
  /// **'Rekap Laporan Bug & Fitur'**
  String get adminBugReportsMenuTitle;

  /// No description provided for @adminBugReportsMenuDesc.
  ///
  /// In id, this message translates to:
  /// **'Lihat ringkasan laporan bug dan usulan fitur pengguna'**
  String get adminBugReportsMenuDesc;

  /// No description provided for @adminBugReportsTitle.
  ///
  /// In id, this message translates to:
  /// **'Rekap Laporan Bug & Fitur'**
  String get adminBugReportsTitle;

  /// No description provided for @adminBugReportsSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Monitor, filter, dan tinjau laporan bug dari pengguna serta saran fitur untuk pengembangan CEMTrack.'**
  String get adminBugReportsSubtitle;

  /// No description provided for @adminBugReportsTabAll.
  ///
  /// In id, this message translates to:
  /// **'Semua Laporan'**
  String get adminBugReportsTabAll;

  /// No description provided for @adminBugReportsTabBug.
  ///
  /// In id, this message translates to:
  /// **'Bug'**
  String get adminBugReportsTabBug;

  /// No description provided for @adminBugReportsTabFeature.
  ///
  /// In id, this message translates to:
  /// **'Saran Fitur'**
  String get adminBugReportsTabFeature;

  /// No description provided for @adminBugReportsTabStats.
  ///
  /// In id, this message translates to:
  /// **'Statistik'**
  String get adminBugReportsTabStats;

  /// No description provided for @adminBugReportsStatusNew.
  ///
  /// In id, this message translates to:
  /// **'Baru'**
  String get adminBugReportsStatusNew;

  /// No description provided for @adminBugReportsStatusInReview.
  ///
  /// In id, this message translates to:
  /// **'Ditinjau'**
  String get adminBugReportsStatusInReview;

  /// No description provided for @adminBugReportsStatusInProgress.
  ///
  /// In id, this message translates to:
  /// **'Diproses'**
  String get adminBugReportsStatusInProgress;

  /// No description provided for @adminBugReportsStatusDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get adminBugReportsStatusDone;

  /// No description provided for @adminBugReportsStatusBacklog.
  ///
  /// In id, this message translates to:
  /// **'Backlog'**
  String get adminBugReportsStatusBacklog;

  /// No description provided for @adminBugReportsPriorityHigh.
  ///
  /// In id, this message translates to:
  /// **'Tinggi'**
  String get adminBugReportsPriorityHigh;

  /// No description provided for @adminBugReportsPriorityMedium.
  ///
  /// In id, this message translates to:
  /// **'Sedang'**
  String get adminBugReportsPriorityMedium;

  /// No description provided for @adminBugReportsPriorityLow.
  ///
  /// In id, this message translates to:
  /// **'Rendah'**
  String get adminBugReportsPriorityLow;

  /// No description provided for @adminBugReportsKpiTotal.
  ///
  /// In id, this message translates to:
  /// **'Total Laporan'**
  String get adminBugReportsKpiTotal;

  /// No description provided for @adminBugReportsKpiBug.
  ///
  /// In id, this message translates to:
  /// **'Bug Dilaporkan'**
  String get adminBugReportsKpiBug;

  /// No description provided for @adminBugReportsKpiFeature.
  ///
  /// In id, this message translates to:
  /// **'Saran Fitur'**
  String get adminBugReportsKpiFeature;

  /// No description provided for @adminBugReportsKpiCompleted.
  ///
  /// In id, this message translates to:
  /// **'Selesai Minggu Ini'**
  String get adminBugReportsKpiCompleted;

  /// No description provided for @adminBugReportsTrendLabel.
  ///
  /// In id, this message translates to:
  /// **'dari minggu lalu'**
  String get adminBugReportsTrendLabel;

  /// No description provided for @adminBugReportsSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari judul, pelapor, atau fitur...'**
  String get adminBugReportsSearchHint;

  /// No description provided for @adminBugReportsFilterStatus.
  ///
  /// In id, this message translates to:
  /// **'Status'**
  String get adminBugReportsFilterStatus;

  /// No description provided for @adminBugReportsFilterPriority.
  ///
  /// In id, this message translates to:
  /// **'Prioritas'**
  String get adminBugReportsFilterPriority;

  /// No description provided for @adminBugReportsFilterPeriod.
  ///
  /// In id, this message translates to:
  /// **'Periode'**
  String get adminBugReportsFilterPeriod;

  /// No description provided for @adminBugReportsFilterAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get adminBugReportsFilterAll;

  /// No description provided for @adminBugReportsPeriod7.
  ///
  /// In id, this message translates to:
  /// **'7 Hari Terakhir'**
  String get adminBugReportsPeriod7;

  /// No description provided for @adminBugReportsPeriod30.
  ///
  /// In id, this message translates to:
  /// **'30 Hari Terakhir'**
  String get adminBugReportsPeriod30;

  /// No description provided for @adminBugReportsPeriod90.
  ///
  /// In id, this message translates to:
  /// **'90 Hari Terakhir'**
  String get adminBugReportsPeriod90;

  /// No description provided for @adminBugReportsExport.
  ///
  /// In id, this message translates to:
  /// **'Ekspor Rekap'**
  String get adminBugReportsExport;

  /// No description provided for @adminBugReportsExportFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengekspor rekap. Coba lagi.'**
  String get adminBugReportsExportFailed;

  /// No description provided for @adminBugReportsListTitle.
  ///
  /// In id, this message translates to:
  /// **'Daftar Laporan ({count})'**
  String adminBugReportsListTitle(int count);

  /// No description provided for @adminBugReportsColumnTitle.
  ///
  /// In id, this message translates to:
  /// **'Judul'**
  String get adminBugReportsColumnTitle;

  /// No description provided for @adminBugReportsColumnType.
  ///
  /// In id, this message translates to:
  /// **'Jenis'**
  String get adminBugReportsColumnType;

  /// No description provided for @adminBugReportsColumnStatus.
  ///
  /// In id, this message translates to:
  /// **'Status'**
  String get adminBugReportsColumnStatus;

  /// No description provided for @adminBugReportsColumnPriority.
  ///
  /// In id, this message translates to:
  /// **'Prioritas'**
  String get adminBugReportsColumnPriority;

  /// No description provided for @adminBugReportsColumnReporter.
  ///
  /// In id, this message translates to:
  /// **'Pelapor'**
  String get adminBugReportsColumnReporter;

  /// No description provided for @adminBugReportsColumnDate.
  ///
  /// In id, this message translates to:
  /// **'Tanggal'**
  String get adminBugReportsColumnDate;

  /// No description provided for @adminBugReportsTypeBug.
  ///
  /// In id, this message translates to:
  /// **'Bug'**
  String get adminBugReportsTypeBug;

  /// No description provided for @adminBugReportsTypeFeature.
  ///
  /// In id, this message translates to:
  /// **'Saran Fitur'**
  String get adminBugReportsTypeFeature;

  /// No description provided for @adminBugReportsReporterLine.
  ///
  /// In id, this message translates to:
  /// **'Dilaporkan oleh {name} · {date}'**
  String adminBugReportsReporterLine(String name, String date);

  /// No description provided for @adminBugReportsSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get adminBugReportsSave;

  /// No description provided for @adminBugReportsStatsSummary.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan Statistik'**
  String get adminBugReportsStatsSummary;

  /// No description provided for @adminBugReportsStatusBreakdown.
  ///
  /// In id, this message translates to:
  /// **'Status Laporan'**
  String get adminBugReportsStatusBreakdown;

  /// No description provided for @adminBugReportsRecent.
  ///
  /// In id, this message translates to:
  /// **'Laporan Terbaru'**
  String get adminBugReportsRecent;

  /// No description provided for @adminBugReportsUpdateSuccess.
  ///
  /// In id, this message translates to:
  /// **'Laporan berhasil diperbarui.'**
  String get adminBugReportsUpdateSuccess;

  /// No description provided for @adminBugReportsUpdateFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memperbarui laporan. Coba lagi.'**
  String get adminBugReportsUpdateFailed;

  /// No description provided for @adminUploadSettingsMenuTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan Upload File'**
  String get adminUploadSettingsMenuTitle;

  /// No description provided for @adminUploadSettingsMenuDesc.
  ///
  /// In id, this message translates to:
  /// **'Atur endpoint upload, tipe file, ukuran maksimum, dan hak akses'**
  String get adminUploadSettingsMenuDesc;

  /// No description provided for @adminUploadSettingsTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan Upload File'**
  String get adminUploadSettingsTitle;

  /// No description provided for @adminUploadSettingsSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Atur hak akses endpoint upload, tipe file, ukuran maksimum, dan validasi untuk admin maupun pengguna.'**
  String get adminUploadSettingsSubtitle;

  /// No description provided for @adminUploadSettingsTabAll.
  ///
  /// In id, this message translates to:
  /// **'Semua Endpoint'**
  String get adminUploadSettingsTabAll;

  /// No description provided for @adminUploadSettingsTabAdmin.
  ///
  /// In id, this message translates to:
  /// **'Admin'**
  String get adminUploadSettingsTabAdmin;

  /// No description provided for @adminUploadSettingsTabUser.
  ///
  /// In id, this message translates to:
  /// **'User'**
  String get adminUploadSettingsTabUser;

  /// No description provided for @adminUploadSettingsTabGeneral.
  ///
  /// In id, this message translates to:
  /// **'Aturan Umum'**
  String get adminUploadSettingsTabGeneral;

  /// No description provided for @adminUploadSettingsSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari endpoint upload...'**
  String get adminUploadSettingsSearchHint;

  /// No description provided for @adminUploadSettingsFilterStatus.
  ///
  /// In id, this message translates to:
  /// **'Status'**
  String get adminUploadSettingsFilterStatus;

  /// No description provided for @adminUploadSettingsActive.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get adminUploadSettingsActive;

  /// No description provided for @adminUploadSettingsInactive.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif'**
  String get adminUploadSettingsInactive;

  /// No description provided for @adminUploadSettingsColumnEndpoint.
  ///
  /// In id, this message translates to:
  /// **'Endpoint'**
  String get adminUploadSettingsColumnEndpoint;

  /// No description provided for @adminUploadSettingsColumnRole.
  ///
  /// In id, this message translates to:
  /// **'Digunakan Oleh'**
  String get adminUploadSettingsColumnRole;

  /// No description provided for @adminUploadSettingsColumnTypes.
  ///
  /// In id, this message translates to:
  /// **'Tipe File'**
  String get adminUploadSettingsColumnTypes;

  /// No description provided for @adminUploadSettingsColumnMaxSize.
  ///
  /// In id, this message translates to:
  /// **'Maks. Ukuran'**
  String get adminUploadSettingsColumnMaxSize;

  /// No description provided for @adminUploadSettingsColumnStatus.
  ///
  /// In id, this message translates to:
  /// **'Status'**
  String get adminUploadSettingsColumnStatus;

  /// No description provided for @adminUploadSettingsEdit.
  ///
  /// In id, this message translates to:
  /// **'Ubah'**
  String get adminUploadSettingsEdit;

  /// No description provided for @adminUploadSettingsRoleAdmin.
  ///
  /// In id, this message translates to:
  /// **'Admin'**
  String get adminUploadSettingsRoleAdmin;

  /// No description provided for @adminUploadSettingsRoleUser.
  ///
  /// In id, this message translates to:
  /// **'User'**
  String get adminUploadSettingsRoleUser;

  /// No description provided for @adminUploadSettingsRoleBoth.
  ///
  /// In id, this message translates to:
  /// **'Admin & User'**
  String get adminUploadSettingsRoleBoth;

  /// No description provided for @adminUploadSettingsKpiTotal.
  ///
  /// In id, this message translates to:
  /// **'Total Endpoint'**
  String get adminUploadSettingsKpiTotal;

  /// No description provided for @adminUploadSettingsKpiTotalSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Semua endpoint upload'**
  String get adminUploadSettingsKpiTotalSubtitle;

  /// No description provided for @adminUploadSettingsKpiAdmin.
  ///
  /// In id, this message translates to:
  /// **'Endpoint Admin'**
  String get adminUploadSettingsKpiAdmin;

  /// No description provided for @adminUploadSettingsKpiAdminSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Dipakai sisi admin'**
  String get adminUploadSettingsKpiAdminSubtitle;

  /// No description provided for @adminUploadSettingsKpiUser.
  ///
  /// In id, this message translates to:
  /// **'Endpoint User'**
  String get adminUploadSettingsKpiUser;

  /// No description provided for @adminUploadSettingsKpiUserSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Dipakai sisi pengguna'**
  String get adminUploadSettingsKpiUserSubtitle;

  /// No description provided for @adminUploadSettingsKpiActive.
  ///
  /// In id, this message translates to:
  /// **'Aturan Aktif'**
  String get adminUploadSettingsKpiActive;

  /// No description provided for @adminUploadSettingsKpiActiveSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Endpoint yang sedang aktif'**
  String get adminUploadSettingsKpiActiveSubtitle;

  /// No description provided for @adminUploadSettingsGeneralTitle.
  ///
  /// In id, this message translates to:
  /// **'Aturan Umum Upload'**
  String get adminUploadSettingsGeneralTitle;

  /// No description provided for @adminUploadSettingsGeneralSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Batasan yang berlaku untuk seluruh endpoint upload.'**
  String get adminUploadSettingsGeneralSubtitle;

  /// No description provided for @adminUploadSettingsGeneralCeiling.
  ///
  /// In id, this message translates to:
  /// **'Batas maksimum mutlak per file: {size} - tidak ada endpoint yang bisa disetel melebihi ini.'**
  String adminUploadSettingsGeneralCeiling(String size);

  /// No description provided for @adminUploadSettingsGeneralFormats.
  ///
  /// In id, this message translates to:
  /// **'Format yang bisa diverifikasi sistem: {formats} - hanya format ini yang tersedia saat mengedit endpoint.'**
  String adminUploadSettingsGeneralFormats(String formats);

  /// No description provided for @adminUploadSettingsGeneralRandomName.
  ///
  /// In id, this message translates to:
  /// **'Nama file selalu diacak otomatis saat disimpan - nama asli dari pengguna tidak pernah dipakai.'**
  String get adminUploadSettingsGeneralRandomName;

  /// No description provided for @adminUploadSettingsGeneralMagicNumber.
  ///
  /// In id, this message translates to:
  /// **'Setiap file diverifikasi isi byte sungguhannya (magic number), bukan cuma ekstensi atau Content-Type yang dikirim klien.'**
  String get adminUploadSettingsGeneralMagicNumber;

  /// No description provided for @adminUploadSettingsValidationError.
  ///
  /// In id, this message translates to:
  /// **'Pilih minimal satu tipe file dan isi ukuran maksimum yang valid.'**
  String get adminUploadSettingsValidationError;

  /// No description provided for @adminUploadSettingsSaveSuccess.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan endpoint berhasil disimpan.'**
  String get adminUploadSettingsSaveSuccess;

  /// No description provided for @adminUploadSettingsSaveFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan pengaturan. Coba lagi.'**
  String get adminUploadSettingsSaveFailed;

  /// No description provided for @adminUploadSettingsRoleUsedBy.
  ///
  /// In id, this message translates to:
  /// **'Digunakan oleh: {role}'**
  String adminUploadSettingsRoleUsedBy(String role);

  /// No description provided for @adminUploadSettingsMaxSizeHint.
  ///
  /// In id, this message translates to:
  /// **'Antara {min} MB dan {max} MB.'**
  String adminUploadSettingsMaxSizeHint(String min, String max);

  /// No description provided for @adminUploadSettingsActiveLabel.
  ///
  /// In id, this message translates to:
  /// **'Endpoint Aktif'**
  String get adminUploadSettingsActiveLabel;

  /// No description provided for @adminUploadSettingsActiveHint.
  ///
  /// In id, this message translates to:
  /// **'Jika dimatikan, unggahan file ke endpoint ini akan ditolak.'**
  String get adminUploadSettingsActiveHint;

  /// No description provided for @adminBugReportsNoteLabel.
  ///
  /// In id, this message translates to:
  /// **'Catatan untuk Pelapor'**
  String get adminBugReportsNoteLabel;

  /// No description provided for @adminBugReportsNoteHint.
  ///
  /// In id, this message translates to:
  /// **'Catatan ini akan terlihat oleh pengguna di tab Tracking Laporan mereka.'**
  String get adminBugReportsNoteHint;

  /// No description provided for @adminBugReportsNotePlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Tulis catatan singkat untuk pelapor (opsional)...'**
  String get adminBugReportsNotePlaceholder;

  /// No description provided for @bugReportTabTracking.
  ///
  /// In id, this message translates to:
  /// **'Tracking Laporan'**
  String get bugReportTabTracking;

  /// No description provided for @bugReportTrackingCloseButton.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get bugReportTrackingCloseButton;

  /// No description provided for @bugReportTrackingStatTotal.
  ///
  /// In id, this message translates to:
  /// **'Total Laporan'**
  String get bugReportTrackingStatTotal;

  /// No description provided for @bugReportTrackingStatInProgress.
  ///
  /// In id, this message translates to:
  /// **'Diproses'**
  String get bugReportTrackingStatInProgress;

  /// No description provided for @bugReportTrackingStatDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get bugReportTrackingStatDone;

  /// No description provided for @bugReportTrackingSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari laporan berdasarkan judul atau ID...'**
  String get bugReportTrackingSearchHint;

  /// No description provided for @bugReportTrackingFilterAllStatus.
  ///
  /// In id, this message translates to:
  /// **'Semua Status'**
  String get bugReportTrackingFilterAllStatus;

  /// No description provided for @bugReportTrackingEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada laporan yang dikirim.'**
  String get bugReportTrackingEmpty;

  /// No description provided for @bugReportTrackingSubmittedOn.
  ///
  /// In id, this message translates to:
  /// **'Dikirim {date}'**
  String bugReportTrackingSubmittedOn(String date);

  /// No description provided for @bugReportTrackingBackToList.
  ///
  /// In id, this message translates to:
  /// **'Kembali ke Daftar'**
  String get bugReportTrackingBackToList;

  /// No description provided for @bugReportTrackingSelectPrompt.
  ///
  /// In id, this message translates to:
  /// **'Pilih laporan untuk melihat detail.'**
  String get bugReportTrackingSelectPrompt;

  /// No description provided for @bugReportTrackingStepSubmitted.
  ///
  /// In id, this message translates to:
  /// **'Dikirim'**
  String get bugReportTrackingStepSubmitted;

  /// No description provided for @bugReportTrackingDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail Laporan'**
  String get bugReportTrackingDetailTitle;

  /// No description provided for @bugReportTrackingReportId.
  ///
  /// In id, this message translates to:
  /// **'ID Laporan'**
  String get bugReportTrackingReportId;

  /// No description provided for @bugReportTrackingIdCopied.
  ///
  /// In id, this message translates to:
  /// **'ID laporan disalin.'**
  String get bugReportTrackingIdCopied;

  /// No description provided for @bugReportTrackingDateSubmitted.
  ///
  /// In id, this message translates to:
  /// **'Tanggal Kirim'**
  String get bugReportTrackingDateSubmitted;

  /// No description provided for @bugReportTrackingNoteTitle.
  ///
  /// In id, this message translates to:
  /// **'Catatan dari Tim CEMTrack'**
  String get bugReportTrackingNoteTitle;

  /// No description provided for @bugReportTrackingViewFull.
  ///
  /// In id, this message translates to:
  /// **'Lihat Detail Lengkap'**
  String get bugReportTrackingViewFull;

  /// No description provided for @bugReportTrackingNoAttachment.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada lampiran screenshot.'**
  String get bugReportTrackingNoAttachment;

  /// No description provided for @settingsDangerZone.
  ///
  /// In id, this message translates to:
  /// **'Zona Berbahaya'**
  String get settingsDangerZone;

  /// No description provided for @settingsDangerZoneWarning.
  ///
  /// In id, this message translates to:
  /// **'Tindakan ini tidak dapat dibatalkan.'**
  String get settingsDangerZoneWarning;

  /// No description provided for @settingsLogout.
  ///
  /// In id, this message translates to:
  /// **'Keluar Akun'**
  String get settingsLogout;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In id, this message translates to:
  /// **'Hapus Akun'**
  String get settingsDeleteAccount;

  /// No description provided for @languagePickerTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih Bahasa'**
  String get languagePickerTitle;

  /// No description provided for @languageIndonesian.
  ///
  /// In id, this message translates to:
  /// **'Bahasa Indonesia'**
  String get languageIndonesian;

  /// No description provided for @languageEnglish.
  ///
  /// In id, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @overviewTripsLabel.
  ///
  /// In id, this message translates to:
  /// **'Total Perjalanan'**
  String get overviewTripsLabel;

  /// No description provided for @overviewTripsUnit.
  ///
  /// In id, this message translates to:
  /// **'perjalanan'**
  String get overviewTripsUnit;

  /// No description provided for @overviewDistanceLabel.
  ///
  /// In id, this message translates to:
  /// **'Total Jarak'**
  String get overviewDistanceLabel;

  /// No description provided for @overviewEmissionLabel.
  ///
  /// In id, this message translates to:
  /// **'Total Emisi CO₂e'**
  String get overviewEmissionLabel;

  /// No description provided for @overviewGramUnit.
  ///
  /// In id, this message translates to:
  /// **'gram'**
  String get overviewGramUnit;

  /// No description provided for @overviewSpeedLabel.
  ///
  /// In id, this message translates to:
  /// **'Rata-rata Kecepatan'**
  String get overviewSpeedLabel;

  /// No description provided for @overviewSpeedUnit.
  ///
  /// In id, this message translates to:
  /// **'km/jam'**
  String get overviewSpeedUnit;

  /// No description provided for @overviewMapTitle.
  ///
  /// In id, this message translates to:
  /// **'Peta Perjalanan Hari Ini'**
  String get overviewMapTitle;

  /// No description provided for @overviewMapSubtitleEmpty.
  ///
  /// In id, this message translates to:
  /// **'Pantau rute dan lokasi kendaraan secara real-time'**
  String get overviewMapSubtitleEmpty;

  /// No description provided for @overviewMapSubtitleTrip.
  ///
  /// In id, this message translates to:
  /// **'Menampilkan rute perjalanan terakhir Anda'**
  String get overviewMapSubtitleTrip;

  /// No description provided for @overviewViewRoute.
  ///
  /// In id, this message translates to:
  /// **'Lihat Rute'**
  String get overviewViewRoute;

  /// No description provided for @overviewStartMeasurement.
  ///
  /// In id, this message translates to:
  /// **'Mulai Pengukuran'**
  String get overviewStartMeasurement;

  /// No description provided for @overviewMyLocation.
  ///
  /// In id, this message translates to:
  /// **'Lokasi Saya'**
  String get overviewMyLocation;

  /// No description provided for @overviewCurrentLocation.
  ///
  /// In id, this message translates to:
  /// **'Lokasi Saat Ini'**
  String get overviewCurrentLocation;

  /// No description provided for @overviewZoomIn.
  ///
  /// In id, this message translates to:
  /// **'Perbesar peta'**
  String get overviewZoomIn;

  /// No description provided for @overviewZoomOut.
  ///
  /// In id, this message translates to:
  /// **'Perkecil peta'**
  String get overviewZoomOut;

  /// No description provided for @overviewStartLocation.
  ///
  /// In id, this message translates to:
  /// **'Lokasi Awal'**
  String get overviewStartLocation;

  /// No description provided for @overviewEndLocation.
  ///
  /// In id, this message translates to:
  /// **'Lokasi Akhir'**
  String get overviewEndLocation;

  /// No description provided for @overviewGpsStatus.
  ///
  /// In id, this message translates to:
  /// **'Status GPS'**
  String get overviewGpsStatus;

  /// No description provided for @overviewLocationUnknown.
  ///
  /// In id, this message translates to:
  /// **'Lokasi tidak diketahui'**
  String get overviewLocationUnknown;

  /// No description provided for @overviewNotStarted.
  ///
  /// In id, this message translates to:
  /// **'Belum dimulai'**
  String get overviewNotStarted;

  /// No description provided for @overviewNotFinished.
  ///
  /// In id, this message translates to:
  /// **'Belum selesai'**
  String get overviewNotFinished;

  /// No description provided for @overviewRouteSaved.
  ///
  /// In id, this message translates to:
  /// **'Rute tersimpan'**
  String get overviewRouteSaved;

  /// No description provided for @overviewReadyToUse.
  ///
  /// In id, this message translates to:
  /// **'Siap digunakan'**
  String get overviewReadyToUse;

  /// No description provided for @overviewWeeklyEmissionTitle.
  ///
  /// In id, this message translates to:
  /// **'Emisi Minggu Ini'**
  String get overviewWeeklyEmissionTitle;

  /// No description provided for @overviewWeeklyEmissionSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan emisi dari seluruh perjalanan Anda'**
  String get overviewWeeklyEmissionSubtitle;

  /// No description provided for @overviewVehicleCardTitle.
  ///
  /// In id, this message translates to:
  /// **'Kendaraan Saya'**
  String get overviewVehicleCardTitle;

  /// No description provided for @overviewManage.
  ///
  /// In id, this message translates to:
  /// **'Kelola'**
  String get overviewManage;

  /// No description provided for @overviewNoVehicleText.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kendaraan. Tambahkan kendaraan untuk mulai.'**
  String get overviewNoVehicleText;

  /// No description provided for @overviewActive.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get overviewActive;

  /// No description provided for @overviewInactive.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif'**
  String get overviewInactive;

  /// No description provided for @overviewEmissionTargetTitle.
  ///
  /// In id, this message translates to:
  /// **'Target Pengurangan Emisi'**
  String get overviewEmissionTargetTitle;

  /// No description provided for @overviewWeeklyTarget.
  ///
  /// In id, this message translates to:
  /// **'Target Mingguan'**
  String get overviewWeeklyTarget;

  /// No description provided for @overviewTargetGoodMessage.
  ///
  /// In id, this message translates to:
  /// **'Bagus! Anda berada di jalur yang tepat untuk mencapai target.'**
  String get overviewTargetGoodMessage;

  /// No description provided for @overviewTargetAlmostMessage.
  ///
  /// In id, this message translates to:
  /// **'Target hampir tercapai. Pilih perjalanan yang lebih efisien.'**
  String get overviewTargetAlmostMessage;

  /// No description provided for @overviewEcoTipsTitle.
  ///
  /// In id, this message translates to:
  /// **'Tips Ramah Lingkungan'**
  String get overviewEcoTipsTitle;

  /// No description provided for @overviewLatestTripsTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat Perjalanan Terbaru'**
  String get overviewLatestTripsTitle;

  /// No description provided for @overviewViewAll.
  ///
  /// In id, this message translates to:
  /// **'Lihat Semua'**
  String get overviewViewAll;

  /// No description provided for @overviewNoTripsText.
  ///
  /// In id, this message translates to:
  /// **'Belum ada perjalanan yang tercatat.'**
  String get overviewNoTripsText;

  /// No description provided for @overviewRecentTripsTitle.
  ///
  /// In id, this message translates to:
  /// **'Perjalanan Terakhir'**
  String get overviewRecentTripsTitle;

  /// No description provided for @overviewTableNo.
  ///
  /// In id, this message translates to:
  /// **'No'**
  String get overviewTableNo;

  /// No description provided for @overviewTableRoute.
  ///
  /// In id, this message translates to:
  /// **'Rute Perjalanan'**
  String get overviewTableRoute;

  /// No description provided for @overviewTableDate.
  ///
  /// In id, this message translates to:
  /// **'Tanggal'**
  String get overviewTableDate;

  /// No description provided for @overviewTableDistance.
  ///
  /// In id, this message translates to:
  /// **'Jarak'**
  String get overviewTableDistance;

  /// No description provided for @overviewTableDuration.
  ///
  /// In id, this message translates to:
  /// **'Durasi'**
  String get overviewTableDuration;

  /// No description provided for @overviewTableEmission.
  ///
  /// In id, this message translates to:
  /// **'Emisi'**
  String get overviewTableEmission;

  /// No description provided for @overviewTableAvgSpeed.
  ///
  /// In id, this message translates to:
  /// **'Kecepatan Rata-rata'**
  String get overviewTableAvgSpeed;

  /// No description provided for @overviewTableAction.
  ///
  /// In id, this message translates to:
  /// **'Aksi'**
  String get overviewTableAction;

  /// No description provided for @overviewMinuteUnit.
  ///
  /// In id, this message translates to:
  /// **'mnt'**
  String get overviewMinuteUnit;

  /// No description provided for @overviewViewTripDetail.
  ///
  /// In id, this message translates to:
  /// **'Lihat detail perjalanan'**
  String get overviewViewTripDetail;

  /// No description provided for @adminUsersTitle.
  ///
  /// In id, this message translates to:
  /// **'Manajemen User'**
  String get adminUsersTitle;

  /// No description provided for @adminUsersSubtitleSuperadmin.
  ///
  /// In id, this message translates to:
  /// **'Kelola semua akun admin & user aplikasi'**
  String get adminUsersSubtitleSuperadmin;

  /// No description provided for @adminUsersSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola semua pengguna aplikasi'**
  String get adminUsersSubtitle;

  /// No description provided for @adminTotalUsers.
  ///
  /// In id, this message translates to:
  /// **'Total User'**
  String get adminTotalUsers;

  /// No description provided for @adminActiveUsers.
  ///
  /// In id, this message translates to:
  /// **'User Aktif'**
  String get adminActiveUsers;

  /// No description provided for @adminInactiveUsers.
  ///
  /// In id, this message translates to:
  /// **'User Nonaktif'**
  String get adminInactiveUsers;

  /// No description provided for @adminUsersSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari user...'**
  String get adminUsersSearchHint;

  /// No description provided for @adminTrendThisWeek.
  ///
  /// In id, this message translates to:
  /// **'minggu ini'**
  String get adminTrendThisWeek;

  /// No description provided for @adminPctOfTotalUsers.
  ///
  /// In id, this message translates to:
  /// **'dari total user'**
  String get adminPctOfTotalUsers;

  /// No description provided for @adminUsersRecentActivity.
  ///
  /// In id, this message translates to:
  /// **'Aktivitas User Terbaru'**
  String get adminUsersRecentActivity;

  /// No description provided for @adminVehiclesTitle.
  ///
  /// In id, this message translates to:
  /// **'Manajemen Kendaraan'**
  String get adminVehiclesTitle;

  /// No description provided for @adminVehiclesSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola semua kendaraan yang terdaftar'**
  String get adminVehiclesSubtitle;

  /// No description provided for @adminTotalVehicles.
  ///
  /// In id, this message translates to:
  /// **'Total Kendaraan'**
  String get adminTotalVehicles;

  /// No description provided for @adminActiveVehicles.
  ///
  /// In id, this message translates to:
  /// **'Kendaraan Aktif'**
  String get adminActiveVehicles;

  /// No description provided for @adminInactiveVehicles.
  ///
  /// In id, this message translates to:
  /// **'Kendaraan Nonaktif'**
  String get adminInactiveVehicles;

  /// No description provided for @adminVehiclesSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari kendaraan...'**
  String get adminVehiclesSearchHint;

  /// No description provided for @adminPctOfTotalVehicles.
  ///
  /// In id, this message translates to:
  /// **'dari total kendaraan'**
  String get adminPctOfTotalVehicles;

  /// No description provided for @adminTrendVsLastWeek.
  ///
  /// In id, this message translates to:
  /// **'dibanding 7 hari lalu'**
  String get adminTrendVsLastWeek;

  /// No description provided for @adminFilterStatusLabel.
  ///
  /// In id, this message translates to:
  /// **'Status '**
  String get adminFilterStatusLabel;

  /// No description provided for @adminFilterRoleLabel.
  ///
  /// In id, this message translates to:
  /// **'Role '**
  String get adminFilterRoleLabel;

  /// No description provided for @adminFilterFuelLabel.
  ///
  /// In id, this message translates to:
  /// **'BBM '**
  String get adminFilterFuelLabel;

  /// No description provided for @adminFilterSortLabel.
  ///
  /// In id, this message translates to:
  /// **'Urutkan '**
  String get adminFilterSortLabel;

  /// No description provided for @adminStatusAll.
  ///
  /// In id, this message translates to:
  /// **'Semua Status'**
  String get adminStatusAll;

  /// No description provided for @adminStatusActive.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get adminStatusActive;

  /// No description provided for @adminStatusInactive.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif'**
  String get adminStatusInactive;

  /// No description provided for @adminRoleAll.
  ///
  /// In id, this message translates to:
  /// **'Semua Role'**
  String get adminRoleAll;

  /// No description provided for @adminRoleAdmin.
  ///
  /// In id, this message translates to:
  /// **'Admin'**
  String get adminRoleAdmin;

  /// No description provided for @adminRoleUser.
  ///
  /// In id, this message translates to:
  /// **'User'**
  String get adminRoleUser;

  /// No description provided for @adminRoleSuperadmin.
  ///
  /// In id, this message translates to:
  /// **'Superadmin'**
  String get adminRoleSuperadmin;

  /// No description provided for @adminFuelAll.
  ///
  /// In id, this message translates to:
  /// **'Semua BBM'**
  String get adminFuelAll;

  /// No description provided for @adminFuelGasoline.
  ///
  /// In id, this message translates to:
  /// **'Bensin'**
  String get adminFuelGasoline;

  /// No description provided for @adminFuelDiesel.
  ///
  /// In id, this message translates to:
  /// **'Solar'**
  String get adminFuelDiesel;

  /// No description provided for @adminSortNone.
  ///
  /// In id, this message translates to:
  /// **'Tidak Diurutkan'**
  String get adminSortNone;

  /// No description provided for @adminSortNewestUser.
  ///
  /// In id, this message translates to:
  /// **'Pengguna Terbaru'**
  String get adminSortNewestUser;

  /// No description provided for @adminSortNewestVehicle.
  ///
  /// In id, this message translates to:
  /// **'Kendaraan Terbaru'**
  String get adminSortNewestVehicle;

  /// No description provided for @adminSortLatestLogin.
  ///
  /// In id, this message translates to:
  /// **'Login Terbaru'**
  String get adminSortLatestLogin;

  /// No description provided for @adminSortOldestLogin.
  ///
  /// In id, this message translates to:
  /// **'Login Terlama'**
  String get adminSortOldestLogin;

  /// No description provided for @adminSortVehicleCount.
  ///
  /// In id, this message translates to:
  /// **'Jumlah Kendaraan'**
  String get adminSortVehicleCount;

  /// No description provided for @adminSortEcoScore.
  ///
  /// In id, this message translates to:
  /// **'Eco Score'**
  String get adminSortEcoScore;

  /// No description provided for @adminSortDistance.
  ///
  /// In id, this message translates to:
  /// **'Jarak Tempuh'**
  String get adminSortDistance;

  /// No description provided for @adminSortTripCount.
  ///
  /// In id, this message translates to:
  /// **'Jumlah Perjalanan'**
  String get adminSortTripCount;

  /// No description provided for @adminSortTotalEmission.
  ///
  /// In id, this message translates to:
  /// **'Total Emisi'**
  String get adminSortTotalEmission;

  /// No description provided for @adminPageOf.
  ///
  /// In id, this message translates to:
  /// **'Halaman {current} dari {total}'**
  String adminPageOf(int current, int total);

  /// No description provided for @adminMetricCo2.
  ///
  /// In id, this message translates to:
  /// **'CO₂ (g)'**
  String get adminMetricCo2;

  /// No description provided for @adminMetricCh4.
  ///
  /// In id, this message translates to:
  /// **'CH₄ (g)'**
  String get adminMetricCh4;

  /// No description provided for @adminMetricN2o.
  ///
  /// In id, this message translates to:
  /// **'N₂O (g)'**
  String get adminMetricN2o;

  /// No description provided for @adminMetricDistanceKm.
  ///
  /// In id, this message translates to:
  /// **'Jarak (Km)'**
  String get adminMetricDistanceKm;

  /// No description provided for @adminMetricEcoScore.
  ///
  /// In id, this message translates to:
  /// **'Eco Score'**
  String get adminMetricEcoScore;

  /// No description provided for @adminMetricVehicleCount.
  ///
  /// In id, this message translates to:
  /// **'Kendaraan'**
  String get adminMetricVehicleCount;

  /// No description provided for @adminMetricTripCount.
  ///
  /// In id, this message translates to:
  /// **'Perjalanan'**
  String get adminMetricTripCount;

  /// No description provided for @adminLoginHistory.
  ///
  /// In id, this message translates to:
  /// **'Riwayat Login'**
  String get adminLoginHistory;

  /// No description provided for @adminMakeUser.
  ///
  /// In id, this message translates to:
  /// **'Jadikan User'**
  String get adminMakeUser;

  /// No description provided for @adminMakeAdmin.
  ///
  /// In id, this message translates to:
  /// **'Jadikan Admin'**
  String get adminMakeAdmin;

  /// No description provided for @adminConfirmDemoteToUser.
  ///
  /// In id, this message translates to:
  /// **'Jadikan \"{name}\" kembali menjadi user biasa?'**
  String adminConfirmDemoteToUser(String name);

  /// No description provided for @adminConfirmPromoteToAdmin.
  ///
  /// In id, this message translates to:
  /// **'Jadikan \"{name}\" sebagai admin?'**
  String adminConfirmPromoteToAdmin(String name);

  /// No description provided for @adminConfirmDeleteAdmin.
  ///
  /// In id, this message translates to:
  /// **'Anda yakin ingin menghapus admin ini?'**
  String get adminConfirmDeleteAdmin;

  /// No description provided for @adminConfirmDeleteUser.
  ///
  /// In id, this message translates to:
  /// **'Anda yakin ingin menghapus user ini?'**
  String get adminConfirmDeleteUser;

  /// No description provided for @adminConfirmDeleteVehicle.
  ///
  /// In id, this message translates to:
  /// **'Anda yakin ingin menghapus kendaraan ini?'**
  String get adminConfirmDeleteVehicle;

  /// No description provided for @adminOwnerLabel.
  ///
  /// In id, this message translates to:
  /// **'Pemilik: '**
  String get adminOwnerLabel;

  /// No description provided for @adminMetricDistanceLabel.
  ///
  /// In id, this message translates to:
  /// **'Jarak'**
  String get adminMetricDistanceLabel;

  /// No description provided for @adminFuelTypeLabel.
  ///
  /// In id, this message translates to:
  /// **'Jenis BBM'**
  String get adminFuelTypeLabel;

  /// No description provided for @adminLoginHistoryFor.
  ///
  /// In id, this message translates to:
  /// **'Riwayat Login - {name}'**
  String adminLoginHistoryFor(String name);

  /// No description provided for @adminNoLoginHistory.
  ///
  /// In id, this message translates to:
  /// **'Belum ada riwayat login.'**
  String get adminNoLoginHistory;

  /// No description provided for @adminPageOfShort.
  ///
  /// In id, this message translates to:
  /// **'Halaman {current}/{total}'**
  String adminPageOfShort(int current, int total);

  /// No description provided for @adminTripHistoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat Emisi Perjalanan'**
  String get adminTripHistoryTitle;

  /// No description provided for @adminEmissionDistribution.
  ///
  /// In id, this message translates to:
  /// **'Distribusi Emisi'**
  String get adminEmissionDistribution;

  /// No description provided for @adminUserRouteDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail Rute Pengguna'**
  String get adminUserRouteDetailTitle;

  /// No description provided for @adminSelectTripHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih perjalanan pada tabel untuk melihat rutenya.'**
  String get adminSelectTripHint;

  /// No description provided for @adminVehicleLabel.
  ///
  /// In id, this message translates to:
  /// **'Kendaraan'**
  String get adminVehicleLabel;

  /// No description provided for @adminEmissionGasBreakdownLabel.
  ///
  /// In id, this message translates to:
  /// **'Emisi\nCO₂ | CH₄ | N₂O'**
  String get adminEmissionGasBreakdownLabel;

  /// No description provided for @adminNoTripHistory.
  ///
  /// In id, this message translates to:
  /// **'Belum ada riwayat perjalanan.'**
  String get adminNoTripHistory;

  /// No description provided for @adminNoMatchingTrips.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada perjalanan yang cocok dengan pencarian/filter.'**
  String get adminNoMatchingTrips;

  /// No description provided for @adminSearchRouteOrVehicleHint.
  ///
  /// In id, this message translates to:
  /// **'Cari rute atau kendaraan...'**
  String get adminSearchRouteOrVehicleHint;

  /// No description provided for @adminAllVehicles.
  ///
  /// In id, this message translates to:
  /// **'Semua Kendaraan'**
  String get adminAllVehicles;

  /// No description provided for @adminAllDates.
  ///
  /// In id, this message translates to:
  /// **'Semua Tanggal'**
  String get adminAllDates;

  /// No description provided for @adminTotalLabel.
  ///
  /// In id, this message translates to:
  /// **'TOTAL'**
  String get adminTotalLabel;

  /// No description provided for @adminRouteLabel.
  ///
  /// In id, this message translates to:
  /// **'Rute'**
  String get adminRouteLabel;

  /// No description provided for @adminShowingRange.
  ///
  /// In id, this message translates to:
  /// **'Menampilkan {start}-{end} dari {total} data'**
  String adminShowingRange(int start, int end, int total);

  /// No description provided for @adminVehicleRouteDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail Rute Kendaraan'**
  String get adminVehicleRouteDetailTitle;

  /// No description provided for @adminNoMatchingTripsSearch.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada perjalanan yang cocok dengan pencarian.'**
  String get adminNoMatchingTripsSearch;

  /// No description provided for @adminSearchRouteHint.
  ///
  /// In id, this message translates to:
  /// **'Cari rute...'**
  String get adminSearchRouteHint;

  /// No description provided for @measurementDistanceUpdatedFromGps.
  ///
  /// In id, this message translates to:
  /// **'Diperbarui dari GPS'**
  String get measurementDistanceUpdatedFromGps;

  /// No description provided for @measurementDurationLabel.
  ///
  /// In id, this message translates to:
  /// **'Durasi'**
  String get measurementDurationLabel;

  /// No description provided for @measurementSinceStarted.
  ///
  /// In id, this message translates to:
  /// **'Sejak pengukuran dimulai'**
  String get measurementSinceStarted;

  /// No description provided for @measurementAvgSpeedLabel.
  ///
  /// In id, this message translates to:
  /// **'Kecepatan Rata-rata'**
  String get measurementAvgSpeedLabel;

  /// No description provided for @measurementGpsSampleSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Sampel GPS 15 detik terakhir'**
  String get measurementGpsSampleSubtitle;

  /// No description provided for @measurementTotalEmissionEstimate.
  ///
  /// In id, this message translates to:
  /// **'Estimasi Emisi Total'**
  String get measurementTotalEmissionEstimate;

  /// No description provided for @measurementEmissionFromVehicle.
  ///
  /// In id, this message translates to:
  /// **'CO₂e dari kendaraan terpilih'**
  String get measurementEmissionFromVehicle;

  /// No description provided for @measurementMapTitle.
  ///
  /// In id, this message translates to:
  /// **'Peta Perjalanan'**
  String get measurementMapTitle;

  /// No description provided for @measurementMapSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pantau rute dan posisi kendaraan Anda secara real-time'**
  String get measurementMapSubtitle;

  /// No description provided for @measurementUseLocationHint.
  ///
  /// In id, this message translates to:
  /// **'Gunakan tombol Lokasi Saya untuk memuat GPS'**
  String get measurementUseLocationHint;

  /// No description provided for @measurementSavingEllipsis.
  ///
  /// In id, this message translates to:
  /// **'Menyimpan...'**
  String get measurementSavingEllipsis;

  /// No description provided for @measurementEndTrip.
  ///
  /// In id, this message translates to:
  /// **'Akhiri Perjalanan'**
  String get measurementEndTrip;

  /// No description provided for @measurementTracking.
  ///
  /// In id, this message translates to:
  /// **'Sedang dilacak...'**
  String get measurementTracking;

  /// No description provided for @measurementStartTime.
  ///
  /// In id, this message translates to:
  /// **'Waktu Mulai'**
  String get measurementStartTime;

  /// No description provided for @measurementEndTime.
  ///
  /// In id, this message translates to:
  /// **'Waktu Selesai'**
  String get measurementEndTime;

  /// No description provided for @measurementGpsConnectedRecording.
  ///
  /// In id, this message translates to:
  /// **'Terhubung\nMerekam perjalanan'**
  String get measurementGpsConnectedRecording;

  /// No description provided for @measurementConnectedVehicle.
  ///
  /// In id, this message translates to:
  /// **'Kendaraan Terhubung'**
  String get measurementConnectedVehicle;

  /// No description provided for @measurementSelectAtStart.
  ///
  /// In id, this message translates to:
  /// **'Pilih saat mulai'**
  String get measurementSelectAtStart;

  /// No description provided for @measurementCurrentEmissionTitle.
  ///
  /// In id, this message translates to:
  /// **'Emisi Saat Ini'**
  String get measurementCurrentEmissionTitle;

  /// No description provided for @measurementEmissionSubtitleTracking.
  ///
  /// In id, this message translates to:
  /// **'Diperbarui mengikuti perjalanan yang sedang berlangsung'**
  String get measurementEmissionSubtitleTracking;

  /// No description provided for @measurementEmissionSubtitleIdle.
  ///
  /// In id, this message translates to:
  /// **'Mulai pengukuran untuk menghitung emisi aktual'**
  String get measurementEmissionSubtitleIdle;

  /// No description provided for @measurementEcoTipsTitle.
  ///
  /// In id, this message translates to:
  /// **'Tips Berkendara Ramah Lingkungan'**
  String get measurementEcoTipsTitle;

  /// No description provided for @measurementSavingDataEllipsis.
  ///
  /// In id, this message translates to:
  /// **'Menyimpan Data...'**
  String get measurementSavingDataEllipsis;

  /// No description provided for @measurementRecorded.
  ///
  /// In id, this message translates to:
  /// **'Tercatat'**
  String get measurementRecorded;

  /// No description provided for @measurementSearchingLocation.
  ///
  /// In id, this message translates to:
  /// **'Mencari lokasi...'**
  String get measurementSearchingLocation;

  /// No description provided for @measurementEmissionTodayTitle.
  ///
  /// In id, this message translates to:
  /// **'Emisi Hari Ini'**
  String get measurementEmissionTodayTitle;

  /// No description provided for @measurementWaitGpsMessage.
  ///
  /// In id, this message translates to:
  /// **'Mohon tunggu lokasi GPS dan peta siap.'**
  String get measurementWaitGpsMessage;

  /// No description provided for @measurementStopMeasurement.
  ///
  /// In id, this message translates to:
  /// **'Hentikan Pengukuran'**
  String get measurementStopMeasurement;

  /// No description provided for @measurementSavingDataPlain.
  ///
  /// In id, this message translates to:
  /// **'Menyimpan data'**
  String get measurementSavingDataPlain;

  /// No description provided for @measurementHourUnit.
  ///
  /// In id, this message translates to:
  /// **'jam'**
  String get measurementHourUnit;

  /// No description provided for @measurementGramPerDayUnit.
  ///
  /// In id, this message translates to:
  /// **'g/hari'**
  String get measurementGramPerDayUnit;

  /// No description provided for @measurementGpsActive.
  ///
  /// In id, this message translates to:
  /// **'GPS Aktif'**
  String get measurementGpsActive;

  /// No description provided for @measurementSearchingGps.
  ///
  /// In id, this message translates to:
  /// **'Mencari GPS'**
  String get measurementSearchingGps;

  /// No description provided for @measurementHighAccuracy.
  ///
  /// In id, this message translates to:
  /// **'Akurasi tinggi'**
  String get measurementHighAccuracy;

  /// No description provided for @measurementWaitingSignal.
  ///
  /// In id, this message translates to:
  /// **'Menunggu sinyal...'**
  String get measurementWaitingSignal;

  /// No description provided for @measurementReadyToMonitor.
  ///
  /// In id, this message translates to:
  /// **'Siap memantau emisi'**
  String get measurementReadyToMonitor;

  /// No description provided for @measurementTrafficNone.
  ///
  /// In id, this message translates to:
  /// **'Tidak Macet'**
  String get measurementTrafficNone;

  /// No description provided for @measurementTrafficLow.
  ///
  /// In id, this message translates to:
  /// **'Macet Rendah'**
  String get measurementTrafficLow;

  /// No description provided for @measurementTrafficMedium.
  ///
  /// In id, this message translates to:
  /// **'Macet Sedang'**
  String get measurementTrafficMedium;

  /// No description provided for @measurementTrafficHeavy.
  ///
  /// In id, this message translates to:
  /// **'Macet Parah'**
  String get measurementTrafficHeavy;

  /// No description provided for @historyDeleteVehicleSuccess.
  ///
  /// In id, this message translates to:
  /// **'Kendaraan berhasil di hapus'**
  String get historyDeleteVehicleSuccess;

  /// No description provided for @historyAllPeriods.
  ///
  /// In id, this message translates to:
  /// **'Semua periode'**
  String get historyAllPeriods;

  /// No description provided for @historySearchRouteHint.
  ///
  /// In id, this message translates to:
  /// **'Cari rute, lokasi, atau tujuan...'**
  String get historySearchRouteHint;

  /// No description provided for @historyStatusAll.
  ///
  /// In id, this message translates to:
  /// **'Semua Status'**
  String get historyStatusAll;

  /// No description provided for @historyStatusDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get historyStatusDone;

  /// No description provided for @historyTotalDuration.
  ///
  /// In id, this message translates to:
  /// **'Total Durasi'**
  String get historyTotalDuration;

  /// No description provided for @historyListTitle.
  ///
  /// In id, this message translates to:
  /// **'Daftar Riwayat Perjalanan'**
  String get historyListTitle;

  /// No description provided for @historyListSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Klik salah satu perjalanan untuk melihat detail rute dan informasi lengkap.'**
  String get historyListSubtitle;

  /// No description provided for @historySortNewest.
  ///
  /// In id, this message translates to:
  /// **'Terbaru'**
  String get historySortNewest;

  /// No description provided for @historySortOldest.
  ///
  /// In id, this message translates to:
  /// **'Terlama'**
  String get historySortOldest;

  /// No description provided for @historyShowingRange.
  ///
  /// In id, this message translates to:
  /// **'Menampilkan {start}-{end} dari {total} perjalanan'**
  String historyShowingRange(int start, int end, int total);

  /// No description provided for @historyViewDetailTooltip.
  ///
  /// In id, this message translates to:
  /// **'Lihat detail'**
  String get historyViewDetailTooltip;

  /// No description provided for @historyDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail Perjalanan'**
  String get historyDetailTitle;

  /// No description provided for @historyRouteNotAvailable.
  ///
  /// In id, this message translates to:
  /// **'Rute tidak tersedia untuk perjalanan ini.'**
  String get historyRouteNotAvailable;

  /// No description provided for @historyViewInMaps.
  ///
  /// In id, this message translates to:
  /// **'Lihat di Maps'**
  String get historyViewInMaps;

  /// No description provided for @historyGasBreakdownTitle.
  ///
  /// In id, this message translates to:
  /// **'Rincian Emisi Gas Rumah Kaca'**
  String get historyGasBreakdownTitle;

  /// No description provided for @historyTableEmissionCo2e.
  ///
  /// In id, this message translates to:
  /// **'Emisi CO₂e'**
  String get historyTableEmissionCo2e;

  /// No description provided for @historyNoMatchingTrips.
  ///
  /// In id, this message translates to:
  /// **'Belum ada perjalanan yang sesuai.'**
  String get historyNoMatchingTrips;

  /// No description provided for @historyNoMatchingTripsShort.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada perjalanan yang cocok.'**
  String get historyNoMatchingTripsShort;

  /// No description provided for @historyStartLocationFallback.
  ///
  /// In id, this message translates to:
  /// **'Lokasi awal'**
  String get historyStartLocationFallback;

  /// No description provided for @historyEndLocationFallback.
  ///
  /// In id, this message translates to:
  /// **'Lokasi akhir'**
  String get historyEndLocationFallback;

  /// No description provided for @historyDurationHoursMinutes.
  ///
  /// In id, this message translates to:
  /// **'{h}j {m}m'**
  String historyDurationHoursMinutes(int h, int m);

  /// No description provided for @historyDurationMinutesOnly.
  ///
  /// In id, this message translates to:
  /// **'{m} menit'**
  String historyDurationMinutesOnly(int m);

  /// No description provided for @historyStatTrips.
  ///
  /// In id, this message translates to:
  /// **'Perjalanan'**
  String get historyStatTrips;

  /// No description provided for @historyMinutesWord.
  ///
  /// In id, this message translates to:
  /// **'menit'**
  String get historyMinutesWord;

  /// No description provided for @statisticsPeriodWeekly.
  ///
  /// In id, this message translates to:
  /// **'Mingguan'**
  String get statisticsPeriodWeekly;

  /// No description provided for @statisticsPeriodMonthly.
  ///
  /// In id, this message translates to:
  /// **'Bulanan'**
  String get statisticsPeriodMonthly;

  /// No description provided for @statisticsPeriodYearly.
  ///
  /// In id, this message translates to:
  /// **'Tahunan'**
  String get statisticsPeriodYearly;

  /// No description provided for @statisticsEmissionSummaryTitle.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan Emisi Kendaraan'**
  String get statisticsEmissionSummaryTitle;

  /// No description provided for @statisticsNoEmissionData.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data emisi kendaraan.'**
  String get statisticsNoEmissionData;

  /// No description provided for @statisticsTotalEmissionText.
  ///
  /// In id, this message translates to:
  /// **'Total emisi {value} kg CO₂e. '**
  String statisticsTotalEmissionText(String value);

  /// No description provided for @statisticsTreeEquivalentText.
  ///
  /// In id, this message translates to:
  /// **'Setara dengan penyerapan karbon oleh {trees} pohon selama 1 tahun.'**
  String statisticsTreeEquivalentText(String trees);

  /// No description provided for @statisticsTripsCount.
  ///
  /// In id, this message translates to:
  /// **'{trips} perjalanan'**
  String statisticsTripsCount(int trips);

  /// No description provided for @statisticsSummaryTableTitle.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan Statistik Perjalanan'**
  String get statisticsSummaryTableTitle;

  /// No description provided for @statisticsSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari rute, lokasi, atau tanggal...'**
  String get statisticsSearchHint;

  /// No description provided for @statisticsExportButton.
  ///
  /// In id, this message translates to:
  /// **'Export'**
  String get statisticsExportButton;

  /// No description provided for @statisticsNoTripData.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data perjalanan.'**
  String get statisticsNoTripData;

  /// No description provided for @statisticsNoMatchingVehicles.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada kendaraan yang cocok dengan pencarian.'**
  String get statisticsNoMatchingVehicles;

  /// No description provided for @statisticsColDistanceKm.
  ///
  /// In id, this message translates to:
  /// **'Total Jarak (km)'**
  String get statisticsColDistanceKm;

  /// No description provided for @statisticsColAvgSpeed.
  ///
  /// In id, this message translates to:
  /// **'Kecepatan Rata-rata (km/jam)'**
  String get statisticsColAvgSpeed;

  /// No description provided for @statisticsTotalRowLabel.
  ///
  /// In id, this message translates to:
  /// **'Total'**
  String get statisticsTotalRowLabel;

  /// No description provided for @statisticsTravelStatsTitle.
  ///
  /// In id, this message translates to:
  /// **'Statistik Perjalanan'**
  String get statisticsTravelStatsTitle;

  /// No description provided for @statisticsTabSummary.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan'**
  String get statisticsTabSummary;

  /// No description provided for @statisticsTabDistance.
  ///
  /// In id, this message translates to:
  /// **'Jarak'**
  String get statisticsTabDistance;

  /// No description provided for @statisticsTabSpeed.
  ///
  /// In id, this message translates to:
  /// **'Kecepatan'**
  String get statisticsTabSpeed;

  /// No description provided for @statisticsTabEmission.
  ///
  /// In id, this message translates to:
  /// **'Emisi'**
  String get statisticsTabEmission;

  /// No description provided for @statisticsChartDistanceKm.
  ///
  /// In id, this message translates to:
  /// **'Jarak (km)'**
  String get statisticsChartDistanceKm;

  /// No description provided for @statisticsChartAvgSpeed.
  ///
  /// In id, this message translates to:
  /// **'Kecepatan Rata-rata (km/jam)'**
  String get statisticsChartAvgSpeed;

  /// No description provided for @statisticsChartEfficiency.
  ///
  /// In id, this message translates to:
  /// **'Efisiensi Kendaraan (skor 1-5)'**
  String get statisticsChartEfficiency;

  /// No description provided for @statisticsNoData.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada data'**
  String get statisticsNoData;

  /// No description provided for @statisticsVehicleFallback.
  ///
  /// In id, this message translates to:
  /// **'Kendaraan {index}'**
  String statisticsVehicleFallback(int index);

  /// No description provided for @profileAccountStatus.
  ///
  /// In id, this message translates to:
  /// **'Status Akun'**
  String get profileAccountStatus;

  /// No description provided for @profileAccountGoodCondition.
  ///
  /// In id, this message translates to:
  /// **'Akun dalam kondisi baik'**
  String get profileAccountGoodCondition;

  /// No description provided for @profileContactAdmin.
  ///
  /// In id, this message translates to:
  /// **'Hubungi admin'**
  String get profileContactAdmin;

  /// No description provided for @profileAllTime.
  ///
  /// In id, this message translates to:
  /// **'Sepanjang waktu'**
  String get profileAllTime;

  /// No description provided for @profileRegisteredVehicles.
  ///
  /// In id, this message translates to:
  /// **'Kendaraan Terdaftar'**
  String get profileRegisteredVehicles;

  /// No description provided for @profileYourActiveVehicles.
  ///
  /// In id, this message translates to:
  /// **'Kendaraan aktif Anda'**
  String get profileYourActiveVehicles;

  /// No description provided for @profileJoinedSince.
  ///
  /// In id, this message translates to:
  /// **'Bergabung Sejak'**
  String get profileJoinedSince;

  /// No description provided for @profileJoinedSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Menjadi bagian CEMTrack'**
  String get profileJoinedSubtitle;

  /// No description provided for @profileRoleAdmin.
  ///
  /// In id, this message translates to:
  /// **'Admin'**
  String get profileRoleAdmin;

  /// No description provided for @profileRoleUser.
  ///
  /// In id, this message translates to:
  /// **'Pengguna'**
  String get profileRoleUser;

  /// No description provided for @profileQuote.
  ///
  /// In id, this message translates to:
  /// **'Setiap kilometer lebih berarti untuk lingkungan yang lebih bersih.'**
  String get profileQuote;

  /// No description provided for @profilePersonalInfoTitle.
  ///
  /// In id, this message translates to:
  /// **'Informasi Pribadi'**
  String get profilePersonalInfoTitle;

  /// No description provided for @profileEditProfileButton.
  ///
  /// In id, this message translates to:
  /// **'Edit Profil'**
  String get profileEditProfileButton;

  /// No description provided for @profileFullName.
  ///
  /// In id, this message translates to:
  /// **'Nama Lengkap'**
  String get profileFullName;

  /// No description provided for @profileEmail.
  ///
  /// In id, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profilePhoneNumber.
  ///
  /// In id, this message translates to:
  /// **'Nomor Telepon'**
  String get profilePhoneNumber;

  /// No description provided for @profileDateOfBirth.
  ///
  /// In id, this message translates to:
  /// **'Tanggal Lahir'**
  String get profileDateOfBirth;

  /// No description provided for @profileGender.
  ///
  /// In id, this message translates to:
  /// **'Jenis Kelamin'**
  String get profileGender;

  /// No description provided for @profileAddress.
  ///
  /// In id, this message translates to:
  /// **'Alamat'**
  String get profileAddress;

  /// No description provided for @profileActivityTitle.
  ///
  /// In id, this message translates to:
  /// **'Aktivitas Akun'**
  String get profileActivityTitle;

  /// No description provided for @profileLastLogin.
  ///
  /// In id, this message translates to:
  /// **'Login Terakhir'**
  String get profileLastLogin;

  /// No description provided for @profileNoHistory.
  ///
  /// In id, this message translates to:
  /// **'Belum ada riwayat'**
  String get profileNoHistory;

  /// No description provided for @profileDevice.
  ///
  /// In id, this message translates to:
  /// **'Perangkat'**
  String get profileDevice;

  /// No description provided for @profileEstimatedLocation.
  ///
  /// In id, this message translates to:
  /// **'Lokasi Perkiraan'**
  String get profileEstimatedLocation;

  /// No description provided for @profileUnknown.
  ///
  /// In id, this message translates to:
  /// **'Tidak diketahui'**
  String get profileUnknown;

  /// No description provided for @profileIpAddress.
  ///
  /// In id, this message translates to:
  /// **'Alamat IP'**
  String get profileIpAddress;

  /// No description provided for @profileSessionStatus.
  ///
  /// In id, this message translates to:
  /// **'Status Sesi'**
  String get profileSessionStatus;

  /// No description provided for @profileLoginMethod.
  ///
  /// In id, this message translates to:
  /// **'Metode Login'**
  String get profileLoginMethod;

  /// No description provided for @profileLastActive.
  ///
  /// In id, this message translates to:
  /// **'Terakhir Aktif'**
  String get profileLastActive;

  /// No description provided for @profileColumnTime.
  ///
  /// In id, this message translates to:
  /// **'Waktu'**
  String get profileColumnTime;

  /// No description provided for @profileColumnDevice.
  ///
  /// In id, this message translates to:
  /// **'Perangkat'**
  String get profileColumnDevice;

  /// No description provided for @profileColumnLocation.
  ///
  /// In id, this message translates to:
  /// **'Lokasi'**
  String get profileColumnLocation;

  /// No description provided for @profileColumnIp.
  ///
  /// In id, this message translates to:
  /// **'Alamat IP'**
  String get profileColumnIp;

  /// No description provided for @profileColumnStatus.
  ///
  /// In id, this message translates to:
  /// **'Status'**
  String get profileColumnStatus;

  /// No description provided for @profileSessionActiveBadge.
  ///
  /// In id, this message translates to:
  /// **'Aktif sekarang'**
  String get profileSessionActiveBadge;

  /// No description provided for @profileHistoryLoadError.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat riwayat login.'**
  String get profileHistoryLoadError;

  /// No description provided for @profileRetryButton.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get profileRetryButton;

  /// No description provided for @profileNotFilled.
  ///
  /// In id, this message translates to:
  /// **'Belum diisi'**
  String get profileNotFilled;

  /// No description provided for @profileAccountSectionLabel.
  ///
  /// In id, this message translates to:
  /// **'Akun'**
  String get profileAccountSectionLabel;

  /// No description provided for @profileAddVehicle.
  ///
  /// In id, this message translates to:
  /// **'Tambah Kendaraan'**
  String get profileAddVehicle;

  /// No description provided for @profileAddVehicleDesc.
  ///
  /// In id, this message translates to:
  /// **'Daftarkan kendaraan baru'**
  String get profileAddVehicleDesc;

  /// No description provided for @profileChangePasswordDesc.
  ///
  /// In id, this message translates to:
  /// **'Ganti password akun Anda'**
  String get profileChangePasswordDesc;

  /// No description provided for @profileOtherSectionLabel.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get profileOtherSectionLabel;

  /// No description provided for @profileAboutDesc.
  ///
  /// In id, this message translates to:
  /// **'Informasi seputar aplikasi'**
  String get profileAboutDesc;

  /// No description provided for @profileFaqDesc.
  ///
  /// In id, this message translates to:
  /// **'Pusat bantuan dan pertanyaan umum'**
  String get profileFaqDesc;

  /// No description provided for @profileDisplayModeDesc.
  ///
  /// In id, this message translates to:
  /// **'Terang, gelap, atau ikuti sistem'**
  String get profileDisplayModeDesc;

  /// No description provided for @profileLogoutButton.
  ///
  /// In id, this message translates to:
  /// **'Logout'**
  String get profileLogoutButton;

  /// No description provided for @profileLogoutSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Keluar dari akun Anda'**
  String get profileLogoutSubtitle;

  /// No description provided for @profileDefaultName.
  ///
  /// In id, this message translates to:
  /// **'Pengguna CEMTrack'**
  String get profileDefaultName;

  /// No description provided for @profileAccountActive.
  ///
  /// In id, this message translates to:
  /// **'Akun Aktif'**
  String get profileAccountActive;

  /// No description provided for @profileViewProfile.
  ///
  /// In id, this message translates to:
  /// **'Lihat Profil'**
  String get profileViewProfile;

  /// No description provided for @profileMyProfile.
  ///
  /// In id, this message translates to:
  /// **'Profil Saya'**
  String get profileMyProfile;

  /// No description provided for @profilePhotoLabel.
  ///
  /// In id, this message translates to:
  /// **'Foto Profil'**
  String get profilePhotoLabel;

  /// No description provided for @profilePhotoHint.
  ///
  /// In id, this message translates to:
  /// **'JPG atau PNG, maks. 1MB'**
  String get profilePhotoHint;

  /// No description provided for @profileNameMinLength.
  ///
  /// In id, this message translates to:
  /// **'Nama minimal 2 karakter'**
  String get profileNameMinLength;

  /// No description provided for @profileNameMaxLength.
  ///
  /// In id, this message translates to:
  /// **'Nama maksimal 50 karakter'**
  String get profileNameMaxLength;

  /// No description provided for @profilePhoneHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: 0812xxxxxxx'**
  String get profilePhoneHint;

  /// No description provided for @profileSelectDateOfBirth.
  ///
  /// In id, this message translates to:
  /// **'Pilih tanggal lahir'**
  String get profileSelectDateOfBirth;

  /// No description provided for @profileGenderMale.
  ///
  /// In id, this message translates to:
  /// **'Laki-laki'**
  String get profileGenderMale;

  /// No description provided for @profileGenderFemale.
  ///
  /// In id, this message translates to:
  /// **'Perempuan'**
  String get profileGenderFemale;

  /// No description provided for @profileAddressHint.
  ///
  /// In id, this message translates to:
  /// **'Alamat tempat tinggal'**
  String get profileAddressHint;

  /// No description provided for @profileAddressMaxLength.
  ///
  /// In id, this message translates to:
  /// **'Alamat maksimal 200 karakter'**
  String get profileAddressMaxLength;

  /// No description provided for @profileCancelButton.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get profileCancelButton;

  /// No description provided for @profileSaveButton.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get profileSaveButton;

  /// No description provided for @profilePhoneDigitsError.
  ///
  /// In id, this message translates to:
  /// **'Nomor telepon harus 8-15 digit angka.'**
  String get profilePhoneDigitsError;

  /// No description provided for @profileUpdateSuccess.
  ///
  /// In id, this message translates to:
  /// **'Profile berhasil diperbarui'**
  String get profileUpdateSuccess;

  /// No description provided for @profileVersionPrefix.
  ///
  /// In id, this message translates to:
  /// **'Versi '**
  String get profileVersionPrefix;

  /// No description provided for @profileFeaturePantauEmisiTitle.
  ///
  /// In id, this message translates to:
  /// **'Pantau Emisi Kendaraan'**
  String get profileFeaturePantauEmisiTitle;

  /// No description provided for @profileFeaturePantauEmisiDesc.
  ///
  /// In id, this message translates to:
  /// **'Lihat rata-rata emisi harian, mingguan,\nbulanan, dan tahunan.'**
  String get profileFeaturePantauEmisiDesc;

  /// No description provided for @profileFeatureFuelTitle.
  ///
  /// In id, this message translates to:
  /// **'Perbandingan Bahan Bakar'**
  String get profileFeatureFuelTitle;

  /// No description provided for @profileFeatureFuelDesc.
  ///
  /// In id, this message translates to:
  /// **'Bandingkan emisi antara Bensin dan\nSolar (Diesel).'**
  String get profileFeatureFuelDesc;

  /// No description provided for @profileFeatureHistoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Histori Perjalanan'**
  String get profileFeatureHistoryTitle;

  /// No description provided for @profileFeatureHistoryDesc.
  ///
  /// In id, this message translates to:
  /// **'Cek riwayat emisi dari setiap perjalanan\nAnda.'**
  String get profileFeatureHistoryDesc;

  /// No description provided for @profileFeatureDataTitle.
  ///
  /// In id, this message translates to:
  /// **'Data Akurat'**
  String get profileFeatureDataTitle;

  /// No description provided for @profileFeatureDataDesc.
  ///
  /// In id, this message translates to:
  /// **'Perhitungan emisi berdasarkan faktor\nemisi resmi dan terpercaya.'**
  String get profileFeatureDataDesc;

  /// No description provided for @profileCopyrightSuffix.
  ///
  /// In id, this message translates to:
  /// **'. Semua hak dilindungi.'**
  String get profileCopyrightSuffix;

  /// No description provided for @vehiclesDeleteConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus kendaraan ini?'**
  String get vehiclesDeleteConfirmTitle;

  /// No description provided for @vehiclesDeleteConfirmContent.
  ///
  /// In id, this message translates to:
  /// **'{name} ({plate}) akan dihapus dari daftar kendaraan Anda.'**
  String vehiclesDeleteConfirmContent(String name, String plate);

  /// No description provided for @vehiclesDeleteButton.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get vehiclesDeleteButton;

  /// No description provided for @vehiclesAvgEmission.
  ///
  /// In id, this message translates to:
  /// **'Rata-rata Emisi'**
  String get vehiclesAvgEmission;

  /// No description provided for @vehiclesTotalEmissionThisMonth.
  ///
  /// In id, this message translates to:
  /// **'Total Emisi Bulan Ini'**
  String get vehiclesTotalEmissionThisMonth;

  /// No description provided for @vehiclesListTitle.
  ///
  /// In id, this message translates to:
  /// **'Daftar Kendaraan Saya'**
  String get vehiclesListTitle;

  /// No description provided for @vehiclesListSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola data kendaraan untuk perhitungan emisi yang lebih akurat.'**
  String get vehiclesListSubtitle;

  /// No description provided for @vehiclesYearText.
  ///
  /// In id, this message translates to:
  /// **'Tahun {year}'**
  String vehiclesYearText(String year);

  /// No description provided for @vehiclesFuelConsumptionUnknown.
  ///
  /// In id, this message translates to:
  /// **'Konsumsi BBM -'**
  String get vehiclesFuelConsumptionUnknown;

  /// No description provided for @vehiclesNoEmissionData.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data emisi'**
  String get vehiclesNoEmissionData;

  /// No description provided for @vehiclesDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Detail Kendaraan'**
  String get vehiclesDetailTitle;

  /// No description provided for @vehiclesEditButton.
  ///
  /// In id, this message translates to:
  /// **'Ubah'**
  String get vehiclesEditButton;

  /// No description provided for @vehiclesTypeLabel.
  ///
  /// In id, this message translates to:
  /// **'Jenis Kendaraan'**
  String get vehiclesTypeLabel;

  /// No description provided for @vehiclesFuelLabel.
  ///
  /// In id, this message translates to:
  /// **'Bahan Bakar'**
  String get vehiclesFuelLabel;

  /// No description provided for @vehiclesProductionYear.
  ///
  /// In id, this message translates to:
  /// **'Tahun Produksi'**
  String get vehiclesProductionYear;

  /// No description provided for @vehiclesFuelConsumptionAvg.
  ///
  /// In id, this message translates to:
  /// **'Konsumsi BBM (rata-rata)'**
  String get vehiclesFuelConsumptionAvg;

  /// No description provided for @vehiclesEstimatedEmission.
  ///
  /// In id, this message translates to:
  /// **'Estimasi Emisi'**
  String get vehiclesEstimatedEmission;

  /// No description provided for @vehiclesNoData.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data'**
  String get vehiclesNoData;

  /// No description provided for @vehiclesLast7Days.
  ///
  /// In id, this message translates to:
  /// **'7 Hari Terakhir'**
  String get vehiclesLast7Days;

  /// No description provided for @vehiclesLast30Days.
  ///
  /// In id, this message translates to:
  /// **'30 Hari Terakhir'**
  String get vehiclesLast30Days;

  /// No description provided for @vehiclesLast90Days.
  ///
  /// In id, this message translates to:
  /// **'90 Hari Terakhir'**
  String get vehiclesLast90Days;

  /// No description provided for @vehiclesUsageStatsTitle.
  ///
  /// In id, this message translates to:
  /// **'Statistik Penggunaan'**
  String get vehiclesUsageStatsTitle;

  /// No description provided for @vehiclesMaintenanceTipsTitle.
  ///
  /// In id, this message translates to:
  /// **'Tips Perawatan & Emisi'**
  String get vehiclesMaintenanceTipsTitle;

  /// No description provided for @vehiclesNoTips.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tips.'**
  String get vehiclesNoTips;

  /// No description provided for @vehiclesCloseButton.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get vehiclesCloseButton;

  /// No description provided for @vehiclesTypeMotorcycle.
  ///
  /// In id, this message translates to:
  /// **'Sepeda Motor'**
  String get vehiclesTypeMotorcycle;

  /// No description provided for @vehiclesTypeGeneric.
  ///
  /// In id, this message translates to:
  /// **'Kendaraan'**
  String get vehiclesTypeGeneric;

  /// No description provided for @vehiclesTripsWithUnit.
  ///
  /// In id, this message translates to:
  /// **'{count} perjalanan'**
  String vehiclesTripsWithUnit(int count);

  /// No description provided for @vehiclesEmptyStateText.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kendaraan.'**
  String get vehiclesEmptyStateText;

  /// No description provided for @adminDashboardTitle.
  ///
  /// In id, this message translates to:
  /// **'Dashboard Admin'**
  String get adminDashboardTitle;

  /// No description provided for @adminDashboardSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pantau Analisis Emisi dan Aktivitas Pengguna'**
  String get adminDashboardSubtitle;

  /// No description provided for @adminThisPeriod.
  ///
  /// In id, this message translates to:
  /// **'periode ini'**
  String get adminThisPeriod;

  /// No description provided for @adminEmissionSummaryTitle.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan Emisi'**
  String get adminEmissionSummaryTitle;

  /// No description provided for @adminAvgEcoScore.
  ///
  /// In id, this message translates to:
  /// **'Rata-rata Eco Score'**
  String get adminAvgEcoScore;

  /// No description provided for @adminPointsUnit.
  ///
  /// In id, this message translates to:
  /// **'poin'**
  String get adminPointsUnit;

  /// No description provided for @adminTotalEmissionPerGas.
  ///
  /// In id, this message translates to:
  /// **'Total Emisi per Gas'**
  String get adminTotalEmissionPerGas;

  /// No description provided for @adminEmissionDistributionPerGas.
  ///
  /// In id, this message translates to:
  /// **'Distribusi Emisi per Gas'**
  String get adminEmissionDistributionPerGas;

  /// No description provided for @adminTopVehiclesByGas.
  ///
  /// In id, this message translates to:
  /// **'Top Kendaraan Berdasarkan {gas} (Kg)'**
  String adminTopVehiclesByGas(String gas);

  /// No description provided for @adminTopUsersByGas.
  ///
  /// In id, this message translates to:
  /// **'Top User Berdasarkan {gas} (Kg)'**
  String adminTopUsersByGas(String gas);

  /// No description provided for @adminNoUserData.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data user.'**
  String get adminNoUserData;

  /// No description provided for @adminEmissionsChartTitle.
  ///
  /// In id, this message translates to:
  /// **'Grafik Total Emisi Diesel & Bensin Berdasarkan 3 Jenis Gas'**
  String get adminEmissionsChartTitle;

  /// No description provided for @adminVisitsChartTitle.
  ///
  /// In id, this message translates to:
  /// **'Grafik Jumlah Kunjungan User'**
  String get adminVisitsChartTitle;

  /// No description provided for @adminVisitsChartSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tren login dan user unik dari waktu ke waktu'**
  String get adminVisitsChartSubtitle;

  /// No description provided for @adminVisitsTotalLabel.
  ///
  /// In id, this message translates to:
  /// **'Total Kunjungan'**
  String get adminVisitsTotalLabel;

  /// No description provided for @adminVisitsUniqueLabel.
  ///
  /// In id, this message translates to:
  /// **'User Unik'**
  String get adminVisitsUniqueLabel;

  /// No description provided for @adminVisitsPeriodWeek.
  ///
  /// In id, this message translates to:
  /// **'7 Hari'**
  String get adminVisitsPeriodWeek;

  /// No description provided for @adminVisitsPeriodMonth.
  ///
  /// In id, this message translates to:
  /// **'30 Hari'**
  String get adminVisitsPeriodMonth;

  /// No description provided for @adminVisitsPeriodYear.
  ///
  /// In id, this message translates to:
  /// **'Bulanan'**
  String get adminVisitsPeriodYear;

  /// No description provided for @adminVisitsPeak.
  ///
  /// In id, this message translates to:
  /// **'Puncak kunjungan'**
  String get adminVisitsPeak;

  /// No description provided for @adminVisitsAverage.
  ///
  /// In id, this message translates to:
  /// **'Rata-rata kunjungan'**
  String get adminVisitsAverage;

  /// No description provided for @adminVisitsPerDay.
  ///
  /// In id, this message translates to:
  /// **'/ hari'**
  String get adminVisitsPerDay;

  /// No description provided for @adminVisitsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data login pada periode ini.'**
  String get adminVisitsEmpty;

  /// No description provided for @adminVisitsLoadError.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat grafik kunjungan.'**
  String get adminVisitsLoadError;

  /// No description provided for @adminRecentActivityTitle.
  ///
  /// In id, this message translates to:
  /// **'Aktivitas Terbaru'**
  String get adminRecentActivityTitle;

  /// No description provided for @adminNoSignificantChanges.
  ///
  /// In id, this message translates to:
  /// **'Belum ada perubahan berarti pada periode ini.'**
  String get adminNoSignificantChanges;

  /// No description provided for @adminPeriodLast7Days.
  ///
  /// In id, this message translates to:
  /// **'7 Hari Terakhir'**
  String get adminPeriodLast7Days;

  /// No description provided for @adminNotificationsTitle.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi'**
  String get adminNotificationsTitle;

  /// No description provided for @adminMarkAllRead.
  ///
  /// In id, this message translates to:
  /// **'Tandai semua sudah dibaca'**
  String get adminMarkAllRead;

  /// No description provided for @adminViewAllNotifications.
  ///
  /// In id, this message translates to:
  /// **'Lihat Semua Notifikasi'**
  String get adminViewAllNotifications;

  /// No description provided for @adminReportTitle.
  ///
  /// In id, this message translates to:
  /// **'Laporan AI'**
  String get adminReportTitle;

  /// No description provided for @adminCollapseMenu.
  ///
  /// In id, this message translates to:
  /// **'Ciutkan menu'**
  String get adminCollapseMenu;

  /// No description provided for @adminExpandMenu.
  ///
  /// In id, this message translates to:
  /// **'Perluas menu'**
  String get adminExpandMenu;

  /// No description provided for @adminContactSuperadmin.
  ///
  /// In id, this message translates to:
  /// **'Hubungi superadmin'**
  String get adminContactSuperadmin;

  /// No description provided for @adminAllSystemUsers.
  ///
  /// In id, this message translates to:
  /// **'Seluruh pengguna sistem'**
  String get adminAllSystemUsers;

  /// No description provided for @adminAllSystemVehicles.
  ///
  /// In id, this message translates to:
  /// **'Seluruh kendaraan sistem'**
  String get adminAllSystemVehicles;

  /// No description provided for @adminSinceLabel.
  ///
  /// In id, this message translates to:
  /// **'Admin Sejak'**
  String get adminSinceLabel;

  /// No description provided for @adminProfileQuote.
  ///
  /// In id, this message translates to:
  /// **'Setiap keputusan admin berdampak pada akurasi data emisi seluruh pengguna.'**
  String get adminProfileQuote;

  /// No description provided for @adminRoleAccessLevel.
  ///
  /// In id, this message translates to:
  /// **'Peran / Level Akses'**
  String get adminRoleAccessLevel;

  /// No description provided for @adminPasswordLastChanged.
  ///
  /// In id, this message translates to:
  /// **'Kata Sandi Terakhir Diubah'**
  String get adminPasswordLastChanged;

  /// No description provided for @adminNeverChanged.
  ///
  /// In id, this message translates to:
  /// **'Belum pernah diubah'**
  String get adminNeverChanged;

  /// No description provided for @adminEditAboutDesc.
  ///
  /// In id, this message translates to:
  /// **'Edit informasi seputar aplikasi'**
  String get adminEditAboutDesc;

  /// No description provided for @adminManageFaqDesc.
  ///
  /// In id, this message translates to:
  /// **'Kelola pusat bantuan dan pertanyaan umum'**
  String get adminManageFaqDesc;

  /// No description provided for @adminCacheCleared.
  ///
  /// In id, this message translates to:
  /// **'Cache aplikasi berhasil dibersihkan.'**
  String get adminCacheCleared;

  /// No description provided for @adminNotifSystemOn.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi sistem aktif'**
  String get adminNotifSystemOn;

  /// No description provided for @adminNotifSystemOff.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi sistem dimatikan'**
  String get adminNotifSystemOff;

  /// No description provided for @adminSystemNotifTitle.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi Sistem'**
  String get adminSystemNotifTitle;

  /// No description provided for @adminSystemNotifDesc.
  ///
  /// In id, this message translates to:
  /// **'Lonceng notifikasi di seluruh menu Admin'**
  String get adminSystemNotifDesc;

  /// No description provided for @adminManageContentLabel.
  ///
  /// In id, this message translates to:
  /// **'Kelola Konten Aplikasi'**
  String get adminManageContentLabel;

  /// No description provided for @adminEditAboutCemtrackDesc.
  ///
  /// In id, this message translates to:
  /// **'Edit informasi seputar aplikasi CEMTrack'**
  String get adminEditAboutCemtrackDesc;

  /// No description provided for @adminManageFaqListDesc.
  ///
  /// In id, this message translates to:
  /// **'Kelola daftar pertanyaan yang sering diajukan'**
  String get adminManageFaqListDesc;

  /// No description provided for @adminEmissionInsightTitle.
  ///
  /// In id, this message translates to:
  /// **'Insight Pengukuran Emisi'**
  String get adminEmissionInsightTitle;

  /// No description provided for @adminEmissionInsightDesc.
  ///
  /// In id, this message translates to:
  /// **'Teks \"Tahukah Anda?\" di halaman pengguna'**
  String get adminEmissionInsightDesc;

  /// No description provided for @adminEcoTipsManageDesc.
  ///
  /// In id, this message translates to:
  /// **'Daftar tips di kartu \"Tips Ramah Lingkungan\"'**
  String get adminEcoTipsManageDesc;

  /// No description provided for @adminEditPrivacyDesc.
  ///
  /// In id, this message translates to:
  /// **'Edit ketentuan data dan privasi pengguna'**
  String get adminEditPrivacyDesc;

  /// No description provided for @adminAppDataLabel.
  ///
  /// In id, this message translates to:
  /// **'Data Aplikasi'**
  String get adminAppDataLabel;

  /// No description provided for @adminBottomNavLaporan.
  ///
  /// In id, this message translates to:
  /// **'Laporan'**
  String get adminBottomNavLaporan;

  /// No description provided for @adminDataUpdateSuccess.
  ///
  /// In id, this message translates to:
  /// **'Sukses mengubah data'**
  String get adminDataUpdateSuccess;

  /// No description provided for @adminSortOrderValue.
  ///
  /// In id, this message translates to:
  /// **'Urutan: {order}'**
  String adminSortOrderValue(int order);

  /// No description provided for @adminSortOrderFieldLabel.
  ///
  /// In id, this message translates to:
  /// **'Urutan (angka kecil tampil lebih dulu)'**
  String get adminSortOrderFieldLabel;

  /// No description provided for @adminEditAboutTitle.
  ///
  /// In id, this message translates to:
  /// **'Edit Tentang Aplikasi'**
  String get adminEditAboutTitle;

  /// No description provided for @adminAboutBannerTitle.
  ///
  /// In id, this message translates to:
  /// **'Informasi seputar aplikasi'**
  String get adminAboutBannerTitle;

  /// No description provided for @adminAboutBannerDesc.
  ///
  /// In id, this message translates to:
  /// **'Informasi ini akan ditampilkan\ndi halaman tentang aplikasi.'**
  String get adminAboutBannerDesc;

  /// No description provided for @adminAppNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama Aplikasi'**
  String get adminAppNameLabel;

  /// No description provided for @adminAppVersionLabel.
  ///
  /// In id, this message translates to:
  /// **'Versi Aplikasi'**
  String get adminAppVersionLabel;

  /// No description provided for @adminAppDescLabel.
  ///
  /// In id, this message translates to:
  /// **'Deskripsi Aplikasi'**
  String get adminAppDescLabel;

  /// No description provided for @adminSaveChanges.
  ///
  /// In id, this message translates to:
  /// **'Simpan Perubahan'**
  String get adminSaveChanges;

  /// No description provided for @adminDeleteTipConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus tips ini?'**
  String get adminDeleteTipConfirmTitle;

  /// No description provided for @adminTipDeleted.
  ///
  /// In id, this message translates to:
  /// **'Tips dihapus'**
  String get adminTipDeleted;

  /// No description provided for @adminManageEcoTipsTitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola Tips Ramah Lingkungan'**
  String get adminManageEcoTipsTitle;

  /// No description provided for @adminAddTip.
  ///
  /// In id, this message translates to:
  /// **'Tambah Tips'**
  String get adminAddTip;

  /// No description provided for @adminEditTip.
  ///
  /// In id, this message translates to:
  /// **'Ubah Tips'**
  String get adminEditTip;

  /// No description provided for @adminNoTipsYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tips. Tekan \"Tambah Tips\" untuk membuat.'**
  String get adminNoTipsYet;

  /// No description provided for @adminTipTitleLabel.
  ///
  /// In id, this message translates to:
  /// **'Judul'**
  String get adminTipTitleLabel;

  /// No description provided for @adminTipContentLabel.
  ///
  /// In id, this message translates to:
  /// **'Isi Tips'**
  String get adminTipContentLabel;

  /// No description provided for @adminDeleteInsightConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus insight ini?'**
  String get adminDeleteInsightConfirmTitle;

  /// No description provided for @adminInsightDeleted.
  ///
  /// In id, this message translates to:
  /// **'Insight dihapus'**
  String get adminInsightDeleted;

  /// No description provided for @adminManageInsightTitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola Insight Pengukuran Emisi'**
  String get adminManageInsightTitle;

  /// No description provided for @adminAddInsight.
  ///
  /// In id, this message translates to:
  /// **'Tambah Insight'**
  String get adminAddInsight;

  /// No description provided for @adminEditInsight.
  ///
  /// In id, this message translates to:
  /// **'Ubah Insight'**
  String get adminEditInsight;

  /// No description provided for @adminNoInsightsYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada insight. Tekan \"Tambah Insight\" untuk membuat.'**
  String get adminNoInsightsYet;

  /// No description provided for @adminInsightTitleLabel.
  ///
  /// In id, this message translates to:
  /// **'Judul Insight'**
  String get adminInsightTitleLabel;

  /// No description provided for @adminInsightContentLabel.
  ///
  /// In id, this message translates to:
  /// **'Isi Insight'**
  String get adminInsightContentLabel;

  /// No description provided for @adminEditFaqTitle.
  ///
  /// In id, this message translates to:
  /// **'Edit Bantuan & FAQ'**
  String get adminEditFaqTitle;

  /// No description provided for @adminManageFaqBannerTitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola pertanyaan & jawaban'**
  String get adminManageFaqBannerTitle;

  /// No description provided for @adminManageFaqBannerDesc.
  ///
  /// In id, this message translates to:
  /// **'Tambah, ubah, atau hapus FAQ yang\nsering ditanyakan pengguna.'**
  String get adminManageFaqBannerDesc;

  /// No description provided for @adminFaqListTitle.
  ///
  /// In id, this message translates to:
  /// **'Daftar FAQ'**
  String get adminFaqListTitle;

  /// No description provided for @adminAddFaqNew.
  ///
  /// In id, this message translates to:
  /// **'Tambah FAQ Baru'**
  String get adminAddFaqNew;

  /// No description provided for @adminDeleteFaqTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus FAQ'**
  String get adminDeleteFaqTitle;

  /// No description provided for @adminDeleteFaqConfirmContent.
  ///
  /// In id, this message translates to:
  /// **'Apakah Anda yakin ingin menghapus FAQ ini?'**
  String get adminDeleteFaqConfirmContent;

  /// No description provided for @adminEditFaqTitleShort.
  ///
  /// In id, this message translates to:
  /// **'Edit FAQ'**
  String get adminEditFaqTitleShort;

  /// No description provided for @adminQuestionFieldLabel.
  ///
  /// In id, this message translates to:
  /// **'Pertanyaan (Title)'**
  String get adminQuestionFieldLabel;

  /// No description provided for @adminQuestionHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Bagaimana cara mereset password?'**
  String get adminQuestionHint;

  /// No description provided for @adminAnswerFieldLabel.
  ///
  /// In id, this message translates to:
  /// **'Jawaban (Description)'**
  String get adminAnswerFieldLabel;

  /// No description provided for @adminAnswerHint.
  ///
  /// In id, this message translates to:
  /// **'Tuliskan jawaban atau deskripsi lengkap di sini...'**
  String get adminAnswerHint;

  /// No description provided for @adminCreateFaqBannerTitle.
  ///
  /// In id, this message translates to:
  /// **'Buat FAQ Baru'**
  String get adminCreateFaqBannerTitle;

  /// No description provided for @adminEditFaqBannerDesc.
  ///
  /// In id, this message translates to:
  /// **'Ubah pertanyaan dan jawaban\nsesuai kebutuhan.'**
  String get adminEditFaqBannerDesc;

  /// No description provided for @adminCreateFaqBannerDesc.
  ///
  /// In id, this message translates to:
  /// **'Masukkan pertanyaan dan jawaban\nuntuk membantu pengguna Anda.'**
  String get adminCreateFaqBannerDesc;

  /// No description provided for @adminSaveFaq.
  ///
  /// In id, this message translates to:
  /// **'Simpan FAQ'**
  String get adminSaveFaq;

  /// No description provided for @adminManagePrivacyTitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola Kebijakan Privasi'**
  String get adminManagePrivacyTitle;

  /// No description provided for @adminPrivacyContentLabel.
  ///
  /// In id, this message translates to:
  /// **'Isi Kebijakan Privasi'**
  String get adminPrivacyContentLabel;

  /// No description provided for @adminPrivacyContentHint.
  ///
  /// In id, this message translates to:
  /// **'Tuliskan seluruh kebijakan privasi di sini. Pisahkan antar bagian dengan baris kosong.'**
  String get adminPrivacyContentHint;

  /// No description provided for @adminPrivacyBannerDesc.
  ///
  /// In id, this message translates to:
  /// **'Teks ini akan ditampilkan di popup \"Kebijakan Privasi\"\nyang bisa dibuka pengguna dari menu Pengaturan.'**
  String get adminPrivacyBannerDesc;

  /// No description provided for @validatorThisField.
  ///
  /// In id, this message translates to:
  /// **'Kolom ini'**
  String get validatorThisField;

  /// No description provided for @validatorVersionLabel.
  ///
  /// In id, this message translates to:
  /// **'Versi'**
  String get validatorVersionLabel;

  /// No description provided for @validatorRequiredField.
  ///
  /// In id, this message translates to:
  /// **'{label} harus diisi'**
  String validatorRequiredField(String label);

  /// No description provided for @validatorMinLength.
  ///
  /// In id, this message translates to:
  /// **'{label} minimal {min} karakter'**
  String validatorMinLength(String label, int min);

  /// No description provided for @validatorMustBeNumber.
  ///
  /// In id, this message translates to:
  /// **'{label} harus berupa angka'**
  String validatorMustBeNumber(String label);

  /// No description provided for @validatorMinValue.
  ///
  /// In id, this message translates to:
  /// **'{label} minimal {min}'**
  String validatorMinValue(String label, int min);

  /// No description provided for @validatorVersionFormat.
  ///
  /// In id, this message translates to:
  /// **'{label} harus berformat angka, mis. 1.2.0'**
  String validatorVersionFormat(String label);

  /// No description provided for @adminValidatorAppName.
  ///
  /// In id, this message translates to:
  /// **'Nama aplikasi'**
  String get adminValidatorAppName;

  /// No description provided for @adminValidatorAppVersion.
  ///
  /// In id, this message translates to:
  /// **'Versi aplikasi'**
  String get adminValidatorAppVersion;

  /// No description provided for @adminValidatorAppDesc.
  ///
  /// In id, this message translates to:
  /// **'Deskripsi aplikasi'**
  String get adminValidatorAppDesc;

  /// No description provided for @adminValidatorTipContent.
  ///
  /// In id, this message translates to:
  /// **'Isi tips'**
  String get adminValidatorTipContent;

  /// No description provided for @adminValidatorOrder.
  ///
  /// In id, this message translates to:
  /// **'Urutan'**
  String get adminValidatorOrder;

  /// No description provided for @adminValidatorInsightTitle.
  ///
  /// In id, this message translates to:
  /// **'Judul insight'**
  String get adminValidatorInsightTitle;

  /// No description provided for @adminValidatorInsightContent.
  ///
  /// In id, this message translates to:
  /// **'Isi insight'**
  String get adminValidatorInsightContent;

  /// No description provided for @adminValidatorQuestion.
  ///
  /// In id, this message translates to:
  /// **'Pertanyaan'**
  String get adminValidatorQuestion;

  /// No description provided for @adminValidatorAnswer.
  ///
  /// In id, this message translates to:
  /// **'Jawaban'**
  String get adminValidatorAnswer;

  /// No description provided for @adminValidatorPrivacyContent.
  ///
  /// In id, this message translates to:
  /// **'Isi kebijakan privasi'**
  String get adminValidatorPrivacyContent;

  /// No description provided for @adminReportHeaderTitle.
  ///
  /// In id, this message translates to:
  /// **'Laporan Prediksi Emisi'**
  String get adminReportHeaderTitle;

  /// No description provided for @adminReportHeaderSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Analisis AI berbasis LSTM, N-BEATS & XAI'**
  String get adminReportHeaderSubtitle;

  /// No description provided for @adminReportErrorMessage.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan: {error}'**
  String adminReportErrorMessage(String error);

  /// No description provided for @adminPredictionByGasTitle.
  ///
  /// In id, this message translates to:
  /// **'Prediksi Berdasarkan Gas'**
  String get adminPredictionByGasTitle;

  /// No description provided for @adminSelectPredictionPeriod.
  ///
  /// In id, this message translates to:
  /// **'Pilih Periode Prediksi'**
  String get adminSelectPredictionPeriod;

  /// No description provided for @adminPeriodTabWeek.
  ///
  /// In id, this message translates to:
  /// **'Minggu'**
  String get adminPeriodTabWeek;

  /// No description provided for @adminPeriodTabMonth.
  ///
  /// In id, this message translates to:
  /// **'Bulan'**
  String get adminPeriodTabMonth;

  /// No description provided for @adminPeriodTabYear.
  ///
  /// In id, this message translates to:
  /// **'Tahun'**
  String get adminPeriodTabYear;

  /// No description provided for @adminLast30DaysDropdown.
  ///
  /// In id, this message translates to:
  /// **'30 Hari Terakhir'**
  String get adminLast30DaysDropdown;

  /// No description provided for @adminLast1YearDropdown.
  ///
  /// In id, this message translates to:
  /// **'1 Tahun Terakhir'**
  String get adminLast1YearDropdown;

  /// No description provided for @adminPredictionCo2Title.
  ///
  /// In id, this message translates to:
  /// **'Prediksi CO₂'**
  String get adminPredictionCo2Title;

  /// No description provided for @adminPredictionCh4Title.
  ///
  /// In id, this message translates to:
  /// **'Prediksi CH₄'**
  String get adminPredictionCh4Title;

  /// No description provided for @adminPredictionN2oTitle.
  ///
  /// In id, this message translates to:
  /// **'Prediksi N₂O'**
  String get adminPredictionN2oTitle;

  /// No description provided for @adminTotalPredictedEmission.
  ///
  /// In id, this message translates to:
  /// **'Total Emisi Prediksi'**
  String get adminTotalPredictedEmission;

  /// No description provided for @adminVsPreviousPeriod.
  ///
  /// In id, this message translates to:
  /// **'vs periode sebelumnya'**
  String get adminVsPreviousPeriod;

  /// No description provided for @adminTrendChartTitle.
  ///
  /// In id, this message translates to:
  /// **'Tren Prediksi Emisi ({period})'**
  String adminTrendChartTitle(String period);

  /// No description provided for @adminActualLegend.
  ///
  /// In id, this message translates to:
  /// **'Aktual'**
  String get adminActualLegend;

  /// No description provided for @adminPredictedModelLegend.
  ///
  /// In id, this message translates to:
  /// **'Prediksi {model}'**
  String adminPredictedModelLegend(String model);

  /// No description provided for @adminNext4Days.
  ///
  /// In id, this message translates to:
  /// **'4 Hari Kedepan'**
  String get adminNext4Days;

  /// No description provided for @adminNext4Years.
  ///
  /// In id, this message translates to:
  /// **'4 Tahun Kedepan'**
  String get adminNext4Years;

  /// No description provided for @adminNext4Months.
  ///
  /// In id, this message translates to:
  /// **'4 Bulan Kedepan'**
  String get adminNext4Months;

  /// No description provided for @adminCo2FullName.
  ///
  /// In id, this message translates to:
  /// **'CO₂ (Karbon Dioksida)'**
  String get adminCo2FullName;

  /// No description provided for @adminCh4FullName.
  ///
  /// In id, this message translates to:
  /// **'CH₄ (Metana)'**
  String get adminCh4FullName;

  /// No description provided for @adminN2oFullName.
  ///
  /// In id, this message translates to:
  /// **'N₂O (Dinitrogen Oksida)'**
  String get adminN2oFullName;

  /// No description provided for @adminFuelTypeBensin.
  ///
  /// In id, this message translates to:
  /// **'Tipe BBM: Bensin'**
  String get adminFuelTypeBensin;

  /// No description provided for @adminFuelTypeDiesel.
  ///
  /// In id, this message translates to:
  /// **'Tipe BBM: Diesel'**
  String get adminFuelTypeDiesel;

  /// No description provided for @adminViewShapAnalysis.
  ///
  /// In id, this message translates to:
  /// **'Lihat analisis SHAP Value'**
  String get adminViewShapAnalysis;

  /// No description provided for @adminPredictionByFuelTitle.
  ///
  /// In id, this message translates to:
  /// **'Prediksi Berdasarkan Bahan Bakar'**
  String get adminPredictionByFuelTitle;

  /// No description provided for @adminXaiFactorsTitle.
  ///
  /// In id, this message translates to:
  /// **'Faktor Paling Berpengaruh (XAI)'**
  String get adminXaiFactorsTitle;

  /// No description provided for @vehicleEditSuccessMessage.
  ///
  /// In id, this message translates to:
  /// **'Kendaraan berhasil diubah'**
  String get vehicleEditSuccessMessage;

  /// No description provided for @vehicleManageFormTitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola Kendaraan'**
  String get vehicleManageFormTitle;

  /// No description provided for @vehicleManageFormSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan informasi kendaraan anda'**
  String get vehicleManageFormSubtitle;

  /// No description provided for @vehiclePhotoSectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Foto Kendaraan'**
  String get vehiclePhotoSectionTitle;

  /// No description provided for @vehiclePhotoSectionSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Upload foto kendaraan untuk indentifikasi'**
  String get vehiclePhotoSectionSubtitle;

  /// No description provided for @vehicleUploadPhotoLabel.
  ///
  /// In id, this message translates to:
  /// **'Upload Foto Kendaraan'**
  String get vehicleUploadPhotoLabel;

  /// No description provided for @vehiclePhotoFormatHint.
  ///
  /// In id, this message translates to:
  /// **'JPG, PNG (kurang dari 1MB)'**
  String get vehiclePhotoFormatHint;

  /// No description provided for @vehicleNameSectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Nama Kendaraan'**
  String get vehicleNameSectionTitle;

  /// No description provided for @vehicleNameSectionSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Nama Kendaraan Anda'**
  String get vehicleNameSectionSubtitle;

  /// No description provided for @vehicleNameHint.
  ///
  /// In id, this message translates to:
  /// **'Masukan Nama Kendaraan'**
  String get vehicleNameHint;

  /// No description provided for @vehicleFuelSectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Jenis Bahan Bakar'**
  String get vehicleFuelSectionTitle;

  /// No description provided for @vehicleFuelSectionSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih jenis bahan bakar yang digunakan kendaraan anda'**
  String get vehicleFuelSectionSubtitle;

  /// No description provided for @vehicleFuelSolarLabel.
  ///
  /// In id, this message translates to:
  /// **'Solar (Diesel)'**
  String get vehicleFuelSolarLabel;

  /// No description provided for @adminVehicleYearTitle.
  ///
  /// In id, this message translates to:
  /// **'Tahun Pembuatan'**
  String get adminVehicleYearTitle;

  /// No description provided for @adminVehicleYearSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tahun pembuatan mempengaruhi tingkat emisi'**
  String get adminVehicleYearSubtitle;

  /// No description provided for @vehicleYearHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih Tahun Pembuatan'**
  String get vehicleYearHint;

  /// No description provided for @vehicleEngineSectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Kapasitas Mesin'**
  String get vehicleEngineSectionTitle;

  /// No description provided for @vehicleEngineSectionSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kapasitas mesin berpengaruh pada emisi gas buang'**
  String get vehicleEngineSectionSubtitle;

  /// No description provided for @vehicleEngineNotNumberError.
  ///
  /// In id, this message translates to:
  /// **'hanya boleh menerima angka'**
  String get vehicleEngineNotNumberError;

  /// No description provided for @vehicleEngineRangeError.
  ///
  /// In id, this message translates to:
  /// **'Kapasitas mesin tidak wajar (1-10000 cc)'**
  String get vehicleEngineRangeError;

  /// No description provided for @vehicleEngineHint.
  ///
  /// In id, this message translates to:
  /// **'Masukan Kapasitas Mesin'**
  String get vehicleEngineHint;

  /// No description provided for @vehicleStatusSectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Status Kendaraan'**
  String get vehicleStatusSectionTitle;

  /// No description provided for @vehicleStatusSectionSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tentukan status aktif kendaraan untuk pengukuran emisi'**
  String get vehicleStatusSectionSubtitle;

  /// No description provided for @vehicleStatusInUse.
  ///
  /// In id, this message translates to:
  /// **'Digunakan'**
  String get vehicleStatusInUse;

  /// No description provided for @vehicleStatusNotInUse.
  ///
  /// In id, this message translates to:
  /// **'Tidak digunakan'**
  String get vehicleStatusNotInUse;

  /// No description provided for @vehiclePlateSectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Plat Kendaraan'**
  String get vehiclePlateSectionTitle;

  /// No description provided for @vehiclePlateSectionSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Masukan plat kendaraan untuk memudahkan identifikasi kendaraan'**
  String get vehiclePlateSectionSubtitle;

  /// No description provided for @vehiclePlateFormatExamplePrefix.
  ///
  /// In id, this message translates to:
  /// **'Contoh format: '**
  String get vehiclePlateFormatExamplePrefix;

  /// No description provided for @vehiclePlateFormatExampleSuffix.
  ///
  /// In id, this message translates to:
  /// **' (huruf wilayah, angka, huruf sub wilayah)'**
  String get vehiclePlateFormatExampleSuffix;

  /// No description provided for @vehiclePlateFormatError.
  ///
  /// In id, this message translates to:
  /// **'Format plat tidak sesuai. Gunakan 1-2 huruf wilayah, 1-4 angka, lalu 1-4 huruf sub wilayah (contoh: B1234ABC)'**
  String get vehiclePlateFormatError;

  /// No description provided for @vehiclePlateHint.
  ///
  /// In id, this message translates to:
  /// **'Plat Kendaraan (contoh: B1234ABC)'**
  String get vehiclePlateHint;

  /// No description provided for @adminAllFieldsRequiredSnackbar.
  ///
  /// In id, this message translates to:
  /// **'semua field harus diisi'**
  String get adminAllFieldsRequiredSnackbar;

  /// No description provided for @vehiclePhotoFormatHintMax.
  ///
  /// In id, this message translates to:
  /// **'JPG, PNG (maks. 1MB)'**
  String get vehiclePhotoFormatHintMax;

  /// No description provided for @vehiclePlateDuplicateError.
  ///
  /// In id, this message translates to:
  /// **'Plat nomor ini sudah terdaftar sebelumnya'**
  String get vehiclePlateDuplicateError;

  /// No description provided for @vehicleAddSuccessMessage.
  ///
  /// In id, this message translates to:
  /// **'Kendaraan berhasil ditambahkan'**
  String get vehicleAddSuccessMessage;

  /// No description provided for @updatePasswordTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah Password'**
  String get updatePasswordTitle;

  /// No description provided for @updatePasswordSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Masukan password lama dan password baru Anda'**
  String get updatePasswordSubtitle;

  /// No description provided for @updatePasswordOldLabel.
  ///
  /// In id, this message translates to:
  /// **'Password Lama'**
  String get updatePasswordOldLabel;

  /// No description provided for @updatePasswordOldHint.
  ///
  /// In id, this message translates to:
  /// **'Masukan password lama'**
  String get updatePasswordOldHint;

  /// No description provided for @updatePasswordNewLabel.
  ///
  /// In id, this message translates to:
  /// **'Password Baru'**
  String get updatePasswordNewLabel;

  /// No description provided for @updatePasswordNewHint.
  ///
  /// In id, this message translates to:
  /// **'Masukan password baru'**
  String get updatePasswordNewHint;

  /// No description provided for @updatePasswordMinLengthError.
  ///
  /// In id, this message translates to:
  /// **'password minimal 8 karakter'**
  String get updatePasswordMinLengthError;

  /// No description provided for @updatePasswordCaseError.
  ///
  /// In id, this message translates to:
  /// **'password harus mengandung huruf besar dan kecil'**
  String get updatePasswordCaseError;

  /// No description provided for @updatePasswordSymbolError.
  ///
  /// In id, this message translates to:
  /// **'password harus mengandung angka atau simbol'**
  String get updatePasswordSymbolError;

  /// No description provided for @updatePasswordSameAsOldError.
  ///
  /// In id, this message translates to:
  /// **'password baru tidak boleh sama dengan password lama'**
  String get updatePasswordSameAsOldError;

  /// No description provided for @updatePasswordMinLengthHint.
  ///
  /// In id, this message translates to:
  /// **'Minimal 8 karakter'**
  String get updatePasswordMinLengthHint;

  /// No description provided for @updatePasswordCaseHint.
  ///
  /// In id, this message translates to:
  /// **'Mengandung huruf besar dan kecil'**
  String get updatePasswordCaseHint;

  /// No description provided for @updatePasswordSymbolHint.
  ///
  /// In id, this message translates to:
  /// **'Mengandung angka dan simbol'**
  String get updatePasswordSymbolHint;

  /// No description provided for @updatePasswordConfirmLabel.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi Password Baru'**
  String get updatePasswordConfirmLabel;

  /// No description provided for @updatePasswordConfirmHint.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi password baru'**
  String get updatePasswordConfirmHint;

  /// No description provided for @updatePasswordMismatchError.
  ///
  /// In id, this message translates to:
  /// **'password tidak sama'**
  String get updatePasswordMismatchError;

  /// No description provided for @updatePasswordSaveButton.
  ///
  /// In id, this message translates to:
  /// **'Simpan Password'**
  String get updatePasswordSaveButton;

  /// No description provided for @updatePasswordSuccessMessage.
  ///
  /// In id, this message translates to:
  /// **'Password berhasil diperbarui.'**
  String get updatePasswordSuccessMessage;

  /// No description provided for @tripRouteDialogTitle.
  ///
  /// In id, this message translates to:
  /// **'Rute Perjalanan'**
  String get tripRouteDialogTitle;

  /// No description provided for @tripDepartureLabel.
  ///
  /// In id, this message translates to:
  /// **'Keberangkatan'**
  String get tripDepartureLabel;

  /// No description provided for @tripArrivalLabel.
  ///
  /// In id, this message translates to:
  /// **'Tiba'**
  String get tripArrivalLabel;

  /// No description provided for @tripUnknownLocation.
  ///
  /// In id, this message translates to:
  /// **'Lokasi tidak diketahui'**
  String get tripUnknownLocation;

  /// No description provided for @tripMaxSpeedLabel.
  ///
  /// In id, this message translates to:
  /// **'Kecepatan Maks'**
  String get tripMaxSpeedLabel;

  /// No description provided for @tripDurationMinutesOnly.
  ///
  /// In id, this message translates to:
  /// **'{m}m'**
  String tripDurationMinutesOnly(int m);

  /// No description provided for @tripOpenInGoogleMapsButton.
  ///
  /// In id, this message translates to:
  /// **'Buka di Google Maps'**
  String get tripOpenInGoogleMapsButton;

  /// No description provided for @tripMapsOpenError.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa membuka Google Maps.'**
  String get tripMapsOpenError;

  /// No description provided for @vehicleAddDialogTitle.
  ///
  /// In id, this message translates to:
  /// **'Tambah Kendaraan Baru'**
  String get vehicleAddDialogTitle;

  /// No description provided for @vehicleEditDialogTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah Kendaraan'**
  String get vehicleEditDialogTitle;

  /// No description provided for @vehicleDialogSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Lengkapi informasi kendaraan Anda'**
  String get vehicleDialogSubtitle;

  /// No description provided for @vehiclePhotoDialogSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Upload foto kendaraan untuk memudahkan identifikasi (Maks. 1MB, JPG/PNG)'**
  String get vehiclePhotoDialogSubtitle;

  /// No description provided for @vehicleNameDialogHint.
  ///
  /// In id, this message translates to:
  /// **'Masukkan nama kendaraan Anda'**
  String get vehicleNameDialogHint;

  /// No description provided for @vehicleNameExampleHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Honda Beat 2021, Toyota Avanza, dll.'**
  String get vehicleNameExampleHint;

  /// No description provided for @vehiclePlateDialogHint.
  ///
  /// In id, this message translates to:
  /// **'Masukkan plat kendaraan'**
  String get vehiclePlateDialogHint;

  /// No description provided for @vehiclePlateFormatErrorShort.
  ///
  /// In id, this message translates to:
  /// **'Format plat tidak sesuai (contoh: B1234ABC)'**
  String get vehiclePlateFormatErrorShort;

  /// No description provided for @vehiclePlateDuplicateErrorShort.
  ///
  /// In id, this message translates to:
  /// **'Plat nomor ini sudah terdaftar'**
  String get vehiclePlateDuplicateErrorShort;

  /// No description provided for @vehiclePlateExampleHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: B1234XYZ (huruf wilayah, angka, huruf sub wilayah)'**
  String get vehiclePlateExampleHint;

  /// No description provided for @vehicleFuelDialogSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih jenis bahan bakar yang digunakan'**
  String get vehicleFuelDialogSubtitle;

  /// No description provided for @vehicleYearDialogHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih tahun pembuatan'**
  String get vehicleYearDialogHint;

  /// No description provided for @vehicleEngineDialogHint.
  ///
  /// In id, this message translates to:
  /// **'Masukkan kapasitas mesin'**
  String get vehicleEngineDialogHint;

  /// No description provided for @vehicleStatusDialogSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tentukan status kendaraan untuk pengukuran emisi'**
  String get vehicleStatusDialogSubtitle;

  /// No description provided for @vehicleSaveButton.
  ///
  /// In id, this message translates to:
  /// **'Simpan Kendaraan'**
  String get vehicleSaveButton;

  /// No description provided for @vehiclePhotoSelectedTitle.
  ///
  /// In id, this message translates to:
  /// **'Foto kendaraan dipilih'**
  String get vehiclePhotoSelectedTitle;

  /// No description provided for @vehiclePhotoTapToChange.
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk mengganti foto'**
  String get vehiclePhotoTapToChange;

  /// No description provided for @vehiclePhotoClickToUpload.
  ///
  /// In id, this message translates to:
  /// **'Klik untuk upload foto'**
  String get vehiclePhotoClickToUpload;

  /// No description provided for @vehiclePhotoDragDropHint.
  ///
  /// In id, this message translates to:
  /// **'atau seret dan lepas di sini'**
  String get vehiclePhotoDragDropHint;

  /// No description provided for @vehicleEngineExampleHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: 110, 150, 200, dll.'**
  String get vehicleEngineExampleHint;

  /// No description provided for @notificationEmptyState.
  ///
  /// In id, this message translates to:
  /// **'Belum ada notifikasi.'**
  String get notificationEmptyState;

  /// No description provided for @notificationStartLocationUnknown.
  ///
  /// In id, this message translates to:
  /// **'lokasi awal tidak diketahui'**
  String get notificationStartLocationUnknown;

  /// No description provided for @notificationEndLocationUnknown.
  ///
  /// In id, this message translates to:
  /// **'lokasi akhir belum tercatat'**
  String get notificationEndLocationUnknown;

  /// No description provided for @notificationEmissionCompletedTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengukuran Emisi Selesai'**
  String get notificationEmissionCompletedTitle;

  /// No description provided for @notificationEmptyStateEmission.
  ///
  /// In id, this message translates to:
  /// **'Belum ada notifikasi pengukuran emisi.'**
  String get notificationEmptyStateEmission;

  /// No description provided for @notificationTripDescription.
  ///
  /// In id, this message translates to:
  /// **'Perjalanan dari {start} ke {end} sejauh {distance} km berhasil direkam. Berlangsung pukul {startClock} - {endClock}.'**
  String notificationTripDescription(
    String start,
    String end,
    String distance,
    String startClock,
    String endClock,
  );

  /// No description provided for @themeModeSheetSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih tampilan aplikasi sesuai preferensi Anda'**
  String get themeModeSheetSubtitle;

  /// No description provided for @themeModeLightLabel.
  ///
  /// In id, this message translates to:
  /// **'Terang'**
  String get themeModeLightLabel;

  /// No description provided for @themeModeLightDesc.
  ///
  /// In id, this message translates to:
  /// **'Selalu gunakan tampilan terang'**
  String get themeModeLightDesc;

  /// No description provided for @themeModeDarkLabel.
  ///
  /// In id, this message translates to:
  /// **'Gelap'**
  String get themeModeDarkLabel;

  /// No description provided for @themeModeDarkDesc.
  ///
  /// In id, this message translates to:
  /// **'Selalu gunakan tampilan gelap'**
  String get themeModeDarkDesc;

  /// No description provided for @themeModeSystemLabel.
  ///
  /// In id, this message translates to:
  /// **'Ikuti Sistem'**
  String get themeModeSystemLabel;

  /// No description provided for @themeModeSystemDesc.
  ///
  /// In id, this message translates to:
  /// **'Menyesuaikan pengaturan perangkat Anda'**
  String get themeModeSystemDesc;

  /// No description provided for @vehicleHistoryDialogTitle.
  ///
  /// In id, this message translates to:
  /// **'Emisi Per Kendaraan'**
  String get vehicleHistoryDialogTitle;

  /// No description provided for @vehicleHistoryDialogSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pantau emisi kendaraan'**
  String get vehicleHistoryDialogSubtitle;

  /// No description provided for @vehicleChangeButton.
  ///
  /// In id, this message translates to:
  /// **'Ganti'**
  String get vehicleChangeButton;

  /// No description provided for @vehicleHistorySummaryTitle.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan Rata-rata Harian'**
  String get vehicleHistorySummaryTitle;

  /// No description provided for @vehicleHistoryTotalEmission.
  ///
  /// In id, this message translates to:
  /// **'Total Emisi'**
  String get vehicleHistoryTotalEmission;

  /// No description provided for @vehiclePerDayUnit.
  ///
  /// In id, this message translates to:
  /// **'g/hari'**
  String get vehiclePerDayUnit;

  /// No description provided for @perDaySuffix.
  ///
  /// In id, this message translates to:
  /// **'hari'**
  String get perDaySuffix;

  /// No description provided for @vehicleEmissionTrendTitle.
  ///
  /// In id, this message translates to:
  /// **'Tren Emisi'**
  String get vehicleEmissionTrendTitle;

  /// No description provided for @vehicleNoEmissionDataYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data emisi'**
  String get vehicleNoEmissionDataYet;

  /// No description provided for @vehicleLast4WeeksLabel.
  ///
  /// In id, this message translates to:
  /// **'4 Minggu Terakhir'**
  String get vehicleLast4WeeksLabel;

  /// No description provided for @vehicleLast6MonthsLabel.
  ///
  /// In id, this message translates to:
  /// **'6 Bulan Terakhir'**
  String get vehicleLast6MonthsLabel;

  /// No description provided for @vehicleLast3YearsLabel.
  ///
  /// In id, this message translates to:
  /// **'3 Tahun Terakhir'**
  String get vehicleLast3YearsLabel;

  /// No description provided for @vehicleGasFallbackLabel.
  ///
  /// In id, this message translates to:
  /// **'Gas {n}'**
  String vehicleGasFallbackLabel(int n);

  /// No description provided for @vehicleEmissionDetailTitle.
  ///
  /// In id, this message translates to:
  /// **'Rincian Emisi'**
  String get vehicleEmissionDetailTitle;

  /// No description provided for @vehicleEmissionDetailSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Rata-rata harian berdasarkan periode yang dipilih'**
  String get vehicleEmissionDetailSubtitle;

  /// No description provided for @vehicleCo2FullLabel.
  ///
  /// In id, this message translates to:
  /// **'Karbon Dioksida (CO₂)'**
  String get vehicleCo2FullLabel;

  /// No description provided for @vehicleCh4FullLabel.
  ///
  /// In id, this message translates to:
  /// **'Metana (CH₄)'**
  String get vehicleCh4FullLabel;

  /// No description provided for @vehicleN2oFullLabel.
  ///
  /// In id, this message translates to:
  /// **'Dinitrogen Oksida (N₂O)'**
  String get vehicleN2oFullLabel;

  /// No description provided for @tripHistorySubtitleDetail.
  ///
  /// In id, this message translates to:
  /// **'Jam mulai/selesai, jarak, dan emisi CO2/CH4/N2O per perjalanan'**
  String get tripHistorySubtitleDetail;

  /// No description provided for @tripSearchDateHint.
  ///
  /// In id, this message translates to:
  /// **'Cari tanggal (mis. 2026-08)'**
  String get tripSearchDateHint;

  /// No description provided for @tripClearFilterButton.
  ///
  /// In id, this message translates to:
  /// **'Hapus Filter'**
  String get tripClearFilterButton;

  /// No description provided for @tripDateTimeColumnHeader.
  ///
  /// In id, this message translates to:
  /// **'Tanggal & Waktu'**
  String get tripDateTimeColumnHeader;

  /// No description provided for @tripDistanceColumnHeader.
  ///
  /// In id, this message translates to:
  /// **'Jarak (Km)'**
  String get tripDistanceColumnHeader;

  /// No description provided for @tripNoDataInRange.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada data perjalanan pada rentang ini.'**
  String get tripNoDataInRange;

  /// No description provided for @tripRecordedAt.
  ///
  /// In id, this message translates to:
  /// **'Dicatat {time}'**
  String tripRecordedAt(String time);

  /// No description provided for @tripPaginationSummary.
  ///
  /// In id, this message translates to:
  /// **'{total} data - Halaman {current}/{last}'**
  String tripPaginationSummary(int total, int current, int last);

  /// No description provided for @speedUnitShort.
  ///
  /// In id, this message translates to:
  /// **'km/j'**
  String get speedUnitShort;

  /// No description provided for @splashSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Monitor emisi kendaraan pintar anda'**
  String get splashSubtitle;

  /// No description provided for @authGoogleSignInFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal masuk dengan Google: {error}'**
  String authGoogleSignInFailed(String error);

  /// No description provided for @authGoogleTokenInvalid.
  ///
  /// In id, this message translates to:
  /// **'Google tidak mengembalikan ID token yang valid.'**
  String get authGoogleTokenInvalid;

  /// No description provided for @authEmailRequired.
  ///
  /// In id, this message translates to:
  /// **'Email harus diisi'**
  String get authEmailRequired;

  /// No description provided for @authEmailInvalidFormat.
  ///
  /// In id, this message translates to:
  /// **'Format email tidak valid'**
  String get authEmailInvalidFormat;

  /// No description provided for @authPasswordRequired.
  ///
  /// In id, this message translates to:
  /// **'Password harus diisi'**
  String get authPasswordRequired;

  /// No description provided for @authPasswordMinLength.
  ///
  /// In id, this message translates to:
  /// **'Password minimal 8 karakter'**
  String get authPasswordMinLength;

  /// No description provided for @authHidePassword.
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan password'**
  String get authHidePassword;

  /// No description provided for @authShowPassword.
  ///
  /// In id, this message translates to:
  /// **'Lihat password'**
  String get authShowPassword;

  /// No description provided for @authFillAllFieldsRequired.
  ///
  /// In id, this message translates to:
  /// **'Semua field harus diisi dengan benar'**
  String get authFillAllFieldsRequired;

  /// No description provided for @authEmailHint.
  ///
  /// In id, this message translates to:
  /// **'Masukkan email Anda'**
  String get authEmailHint;

  /// No description provided for @authEmailLabel.
  ///
  /// In id, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authSignInLabel.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get authSignInLabel;

  /// No description provided for @authFeatureTrackTripsTitle.
  ///
  /// In id, this message translates to:
  /// **'Lacak Perjalanan'**
  String get authFeatureTrackTripsTitle;

  /// No description provided for @authFeatureViewStatsTitle.
  ///
  /// In id, this message translates to:
  /// **'Lihat Statistik'**
  String get authFeatureViewStatsTitle;

  /// No description provided for @authOperationCancelled.
  ///
  /// In id, this message translates to:
  /// **'Operasi Dibatalkan'**
  String get authOperationCancelled;

  /// No description provided for @loginHeroTitleLine1.
  ///
  /// In id, this message translates to:
  /// **'Pantau Perjalanan,'**
  String get loginHeroTitleLine1;

  /// No description provided for @loginHeroTitleLine2.
  ///
  /// In id, this message translates to:
  /// **'Kurangi Emisi'**
  String get loginHeroTitleLine2;

  /// No description provided for @loginHeroDescription.
  ///
  /// In id, this message translates to:
  /// **'CEMTrack membantu Anda mencatat perjalanan, mengukur emisi kendaraan, dan berkontribusi untuk masa depan yang lebih hijau.'**
  String get loginHeroDescription;

  /// No description provided for @loginFeatureMeasureTitle.
  ///
  /// In id, this message translates to:
  /// **'Ukur Emisi'**
  String get loginFeatureMeasureTitle;

  /// No description provided for @loginFeatureMeasureSubtitleDesktop.
  ///
  /// In id, this message translates to:
  /// **'Secara real-time'**
  String get loginFeatureMeasureSubtitleDesktop;

  /// No description provided for @loginFeatureTrackSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Dengan GPS'**
  String get loginFeatureTrackSubtitle;

  /// No description provided for @loginFeatureStatsSubtitleDesktop.
  ///
  /// In id, this message translates to:
  /// **'Analisis yang mudah'**
  String get loginFeatureStatsSubtitleDesktop;

  /// No description provided for @loginMobileHeroLine1.
  ///
  /// In id, this message translates to:
  /// **'Bersama menuju lingkungan\nyang lebih bersih'**
  String get loginMobileHeroLine1;

  /// No description provided for @loginMobileHeroLine2.
  ///
  /// In id, this message translates to:
  /// **'Perjalanan kecil\nuntuk masa depan\nyang lebih hijau.'**
  String get loginMobileHeroLine2;

  /// No description provided for @loginWelcomeBackTitle.
  ///
  /// In id, this message translates to:
  /// **'Selamat Datang Kembali'**
  String get loginWelcomeBackTitle;

  /// No description provided for @loginWelcomeBackSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Masuk ke akun Anda untuk melanjutkan'**
  String get loginWelcomeBackSubtitle;

  /// No description provided for @loginPasswordHint.
  ///
  /// In id, this message translates to:
  /// **'Masukkan password Anda'**
  String get loginPasswordHint;

  /// No description provided for @loginForgotPasswordLink.
  ///
  /// In id, this message translates to:
  /// **'Lupa password?'**
  String get loginForgotPasswordLink;

  /// No description provided for @loginEmailNotVerified.
  ///
  /// In id, this message translates to:
  /// **'Email belum diverifikasi'**
  String get loginEmailNotVerified;

  /// No description provided for @loginResendVerification.
  ///
  /// In id, this message translates to:
  /// **'Kirim ulang'**
  String get loginResendVerification;

  /// No description provided for @loginOrSignInWith.
  ///
  /// In id, this message translates to:
  /// **'atau masuk dengan'**
  String get loginOrSignInWith;

  /// No description provided for @loginWithGoogle.
  ///
  /// In id, this message translates to:
  /// **'Masuk dengan Google'**
  String get loginWithGoogle;

  /// No description provided for @loginNoAccountYet.
  ///
  /// In id, this message translates to:
  /// **'Belum punya akun? '**
  String get loginNoAccountYet;

  /// No description provided for @loginRegisterNow.
  ///
  /// In id, this message translates to:
  /// **'Daftar sekarang'**
  String get loginRegisterNow;

  /// No description provided for @loginEcoBadgeText.
  ///
  /// In id, this message translates to:
  /// **'Bersama menuju lingkungan yang lebih bersih'**
  String get loginEcoBadgeText;

  /// No description provided for @loginMobileFeatureMeasureSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Real-time'**
  String get loginMobileFeatureMeasureSubtitle;

  /// No description provided for @loginMobileFeatureTrackTitle.
  ///
  /// In id, this message translates to:
  /// **'Lacak'**
  String get loginMobileFeatureTrackTitle;

  /// No description provided for @loginMobileFeatureStatsTitle.
  ///
  /// In id, this message translates to:
  /// **'Statistik'**
  String get loginMobileFeatureStatsTitle;

  /// No description provided for @loginMobileFeatureStatsSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Mudah dibaca'**
  String get loginMobileFeatureStatsSubtitle;

  /// No description provided for @loginStatTripsValue.
  ///
  /// In id, this message translates to:
  /// **'12.450+'**
  String get loginStatTripsValue;

  /// No description provided for @loginStatTripsLabel.
  ///
  /// In id, this message translates to:
  /// **'Perjalanan'**
  String get loginStatTripsLabel;

  /// No description provided for @loginStatCo2Value.
  ///
  /// In id, this message translates to:
  /// **'8,6 ton'**
  String get loginStatCo2Value;

  /// No description provided for @loginStatCo2Label.
  ///
  /// In id, this message translates to:
  /// **'CO₂ dipantau'**
  String get loginStatCo2Label;

  /// No description provided for @loginStatUsersValue.
  ///
  /// In id, this message translates to:
  /// **'1.200+'**
  String get loginStatUsersValue;

  /// No description provided for @loginStatUsersLabel.
  ///
  /// In id, this message translates to:
  /// **'Pengguna aktif'**
  String get loginStatUsersLabel;

  /// No description provided for @loginStatTreesValue.
  ///
  /// In id, this message translates to:
  /// **'100+'**
  String get loginStatTreesValue;

  /// No description provided for @loginStatTreesLabel.
  ///
  /// In id, this message translates to:
  /// **'Pohon setara'**
  String get loginStatTreesLabel;

  /// No description provided for @loginQuoteText.
  ///
  /// In id, this message translates to:
  /// **'Setiap perjalanan kecil\nmemberi dampak besar untuk lingkungan.'**
  String get loginQuoteText;

  /// No description provided for @registerHeaderTagline.
  ///
  /// In id, this message translates to:
  /// **'Menuju Transportasi yang Lebih Bersih'**
  String get registerHeaderTagline;

  /// No description provided for @registerTitleHeroLine1.
  ///
  /// In id, this message translates to:
  /// **'Perjalanan Lebih Cerdas\nuntuk '**
  String get registerTitleHeroLine1;

  /// No description provided for @registerTitleHeroLine2.
  ///
  /// In id, this message translates to:
  /// **'Bumi yang Lebih Bersih'**
  String get registerTitleHeroLine2;

  /// No description provided for @registerMobileSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pantau perjalanan dan emisi kendaraan Anda dalam satu aplikasi.'**
  String get registerMobileSubtitle;

  /// No description provided for @registerDesktopSubtitle.
  ///
  /// In id, this message translates to:
  /// **'CEMTrack membantu Anda memantau perjalanan, mengukur emisi, dan berkontribusi pada lingkungan yang lebih hijau melalui teknologi.'**
  String get registerDesktopSubtitle;

  /// No description provided for @registerFeatureEmisiTitle.
  ///
  /// In id, this message translates to:
  /// **'Pantau Emisi'**
  String get registerFeatureEmisiTitle;

  /// No description provided for @registerFeatureEmisiSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Ketahui jejak karbon dari setiap perjalanan kendaraan Anda.'**
  String get registerFeatureEmisiSubtitle;

  /// No description provided for @registerFeatureTrackSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Simpan dan kelola riwayat perjalanan dengan mudah.'**
  String get registerFeatureTrackSubtitle;

  /// No description provided for @registerFeatureStatsSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Dapatkan insight untuk berkendara lebih efisien dan ramah lingkungan.'**
  String get registerFeatureStatsSubtitle;

  /// No description provided for @registerTogetherBadge.
  ///
  /// In id, this message translates to:
  /// **'Bersama CEMTrack'**
  String get registerTogetherBadge;

  /// No description provided for @registerCardTitle.
  ///
  /// In id, this message translates to:
  /// **'Daftar Akun'**
  String get registerCardTitle;

  /// No description provided for @registerCardSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Buat akun untuk mulai memantau perjalanan\ndan emisi kendaraan Anda.'**
  String get registerCardSubtitle;

  /// No description provided for @registerNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama Lengkap'**
  String get registerNameLabel;

  /// No description provided for @registerNameHint.
  ///
  /// In id, this message translates to:
  /// **'Masukkan nama lengkap Anda'**
  String get registerNameHint;

  /// No description provided for @registerUsernameLabel.
  ///
  /// In id, this message translates to:
  /// **'Username'**
  String get registerUsernameLabel;

  /// No description provided for @registerUsernameHint.
  ///
  /// In id, this message translates to:
  /// **'Masukkan username Anda'**
  String get registerUsernameHint;

  /// No description provided for @registerPasswordLabel.
  ///
  /// In id, this message translates to:
  /// **'Password'**
  String get registerPasswordLabel;

  /// No description provided for @registerConfirmPasswordLabel.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi Password'**
  String get registerConfirmPasswordLabel;

  /// No description provided for @registerConfirmPasswordHint.
  ///
  /// In id, this message translates to:
  /// **'Masukkan konfirmasi password'**
  String get registerConfirmPasswordHint;

  /// No description provided for @registerConfirmPasswordRequired.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi password harus diisi'**
  String get registerConfirmPasswordRequired;

  /// No description provided for @registerConfirmPasswordMismatch.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi password tidak sesuai'**
  String get registerConfirmPasswordMismatch;

  /// No description provided for @registerWithGoogle.
  ///
  /// In id, this message translates to:
  /// **'Daftar dengan Google'**
  String get registerWithGoogle;

  /// No description provided for @registerAlreadyHaveAccount.
  ///
  /// In id, this message translates to:
  /// **'Sudah punya akun? '**
  String get registerAlreadyHaveAccount;

  /// No description provided for @registerNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama lengkap harus diisi'**
  String get registerNameRequired;

  /// No description provided for @registerNameTooShort.
  ///
  /// In id, this message translates to:
  /// **'Nama lengkap minimal 2 karakter'**
  String get registerNameTooShort;

  /// No description provided for @registerNameTooLong.
  ///
  /// In id, this message translates to:
  /// **'Nama lengkap maksimal 50 karakter'**
  String get registerNameTooLong;

  /// No description provided for @registerUsernameRequired.
  ///
  /// In id, this message translates to:
  /// **'Username harus diisi'**
  String get registerUsernameRequired;

  /// No description provided for @registerUsernameTooShort.
  ///
  /// In id, this message translates to:
  /// **'Username minimal 4 karakter'**
  String get registerUsernameTooShort;

  /// No description provided for @registerUsernameTooLong.
  ///
  /// In id, this message translates to:
  /// **'Username maksimal 30 karakter'**
  String get registerUsernameTooLong;

  /// No description provided for @registerUsernameInvalidChars.
  ///
  /// In id, this message translates to:
  /// **'Username hanya boleh huruf, angka, titik, dan garis bawah'**
  String get registerUsernameInvalidChars;

  /// No description provided for @registerPasswordCaseError.
  ///
  /// In id, this message translates to:
  /// **'Password harus mengandung huruf besar dan kecil'**
  String get registerPasswordCaseError;

  /// No description provided for @registerPasswordSymbolError.
  ///
  /// In id, this message translates to:
  /// **'Password harus mengandung angka atau simbol'**
  String get registerPasswordSymbolError;

  /// No description provided for @registerOrSignUpWith.
  ///
  /// In id, this message translates to:
  /// **'atau daftar dengan'**
  String get registerOrSignUpWith;

  /// No description provided for @registerSubmitButton.
  ///
  /// In id, this message translates to:
  /// **'Daftar'**
  String get registerSubmitButton;

  /// No description provided for @forgotPasswordHeaderTagline.
  ///
  /// In id, this message translates to:
  /// **'Menuju Masa Depan yang Lebih Bersih'**
  String get forgotPasswordHeaderTagline;

  /// No description provided for @forgotPasswordSceneBadge.
  ///
  /// In id, this message translates to:
  /// **'Setiap Perjalanan, Dampak Lebih Baik'**
  String get forgotPasswordSceneBadge;

  /// No description provided for @forgotPasswordMobileHeroLine1.
  ///
  /// In id, this message translates to:
  /// **'Bersama Menuju\nLingkungan '**
  String get forgotPasswordMobileHeroLine1;

  /// No description provided for @forgotPasswordDesktopHeroLine1.
  ///
  /// In id, this message translates to:
  /// **'Bersama\nMenuju Lingkungan\n'**
  String get forgotPasswordDesktopHeroLine1;

  /// No description provided for @forgotPasswordHeroHighlight.
  ///
  /// In id, this message translates to:
  /// **'Yang Lebih Baik'**
  String get forgotPasswordHeroHighlight;

  /// No description provided for @forgotPasswordSubtitleMobile.
  ///
  /// In id, this message translates to:
  /// **'Pantau emisi, ambil aksi, wujudkan masa depan yang lebih bersih.'**
  String get forgotPasswordSubtitleMobile;

  /// No description provided for @forgotPasswordDesktopSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pantau emisi, ambil aksi, wujudkan masa depan yang lebih bersih dan berkelanjutan.'**
  String get forgotPasswordDesktopSubtitle;

  /// No description provided for @forgotPasswordQuote.
  ///
  /// In id, this message translates to:
  /// **'Langkah kecil hari ini,\nberdampak besar untuk bumi esok hari.'**
  String get forgotPasswordQuote;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In id, this message translates to:
  /// **'Lupa Password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordCardSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Masukkan email terdaftar untuk menerima kode OTP reset password.'**
  String get forgotPasswordCardSubtitle;

  /// No description provided for @forgotPasswordStepVerifyOtp.
  ///
  /// In id, this message translates to:
  /// **'Verifikasi OTP'**
  String get forgotPasswordStepVerifyOtp;

  /// No description provided for @forgotPasswordStepNewPassword.
  ///
  /// In id, this message translates to:
  /// **'Password Baru'**
  String get forgotPasswordStepNewPassword;

  /// No description provided for @forgotPasswordOtpButton.
  ///
  /// In id, this message translates to:
  /// **'Kirim kode OTP'**
  String get forgotPasswordOtpButton;

  /// No description provided for @forgotPasswordOtpHelperText.
  ///
  /// In id, this message translates to:
  /// **'Kami akan mengirimkan kode OTP ke email Anda\nuntuk mengatur ulang password secara aman.'**
  String get forgotPasswordOtpHelperText;

  /// No description provided for @forgotPasswordOrDivider.
  ///
  /// In id, this message translates to:
  /// **'atau'**
  String get forgotPasswordOrDivider;

  /// No description provided for @forgotPasswordBackToLogin.
  ///
  /// In id, this message translates to:
  /// **'Kembali ke login'**
  String get forgotPasswordBackToLogin;

  /// No description provided for @forgotPasswordInfoTitle.
  ///
  /// In id, this message translates to:
  /// **'Pastikan email yang Anda masukkan aktif dan terdaftar di sistem.'**
  String get forgotPasswordInfoTitle;

  /// No description provided for @forgotPasswordInfoSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Jika tidak menerima email, periksa folder spam atau hubungi administrator.'**
  String get forgotPasswordInfoSubtitle;

  /// No description provided for @authOtpTitle.
  ///
  /// In id, this message translates to:
  /// **'Verifikasi OTP'**
  String get authOtpTitle;

  /// No description provided for @authOtpSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kami telah mengirim kode 6 digit ke {email}'**
  String authOtpSubtitle(String email);

  /// No description provided for @authOtpEmptyError.
  ///
  /// In id, this message translates to:
  /// **'Silakan isi kode OTP'**
  String get authOtpEmptyError;

  /// No description provided for @authOtpVerifyButton.
  ///
  /// In id, this message translates to:
  /// **'Verifikasi Kode OTP'**
  String get authOtpVerifyButton;

  /// No description provided for @authOtpResendHelper.
  ///
  /// In id, this message translates to:
  /// **'Belum menerima kodenya?'**
  String get authOtpResendHelper;

  /// No description provided for @authOtpResendAction.
  ///
  /// In id, this message translates to:
  /// **'Kirim ulang'**
  String get authOtpResendAction;

  /// No description provided for @authOtpResendSuccess.
  ///
  /// In id, this message translates to:
  /// **'Kode OTP dikirim ulang. Cek email Anda.'**
  String get authOtpResendSuccess;

  /// No description provided for @authOtpExpiresIn.
  ///
  /// In id, this message translates to:
  /// **'OTP berlaku selama {time}'**
  String authOtpExpiresIn(Object time);

  /// No description provided for @authOtpExpired.
  ///
  /// In id, this message translates to:
  /// **'Waktu OTP telah habis. Silakan minta OTP lagi.'**
  String get authOtpExpired;

  /// No description provided for @authOtpResendAfterExpiry.
  ///
  /// In id, this message translates to:
  /// **'Kode dapat diminta ulang setelah waktu OTP habis.'**
  String get authOtpResendAfterExpiry;

  /// No description provided for @authOtpRequestLimitCountdown.
  ///
  /// In id, this message translates to:
  /// **'Batas 3 permintaan tercapai. Coba lagi dalam {time}'**
  String authOtpRequestLimitCountdown(Object time);

  /// No description provided for @authNewPasswordTitle.
  ///
  /// In id, this message translates to:
  /// **'Atur Password Baru'**
  String get authNewPasswordTitle;

  /// No description provided for @authNewPasswordSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Buat password baru yang kuat dan mudah Anda ingat'**
  String get authNewPasswordSubtitle;

  /// No description provided for @authNewPasswordHint.
  ///
  /// In id, this message translates to:
  /// **'Masukan password baru'**
  String get authNewPasswordHint;

  /// No description provided for @authConfirmPasswordHint.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi password baru Anda'**
  String get authConfirmPasswordHint;

  /// No description provided for @authSavePasswordButton.
  ///
  /// In id, this message translates to:
  /// **'Simpan Password'**
  String get authSavePasswordButton;

  /// No description provided for @authPasswordUpdatedSuccess.
  ///
  /// In id, this message translates to:
  /// **'Password berhasil diperbarui.'**
  String get authPasswordUpdatedSuccess;

  /// No description provided for @authPasswordRuleMinLength.
  ///
  /// In id, this message translates to:
  /// **'Minimal 8 karakter'**
  String get authPasswordRuleMinLength;

  /// No description provided for @mfaTitle.
  ///
  /// In id, this message translates to:
  /// **'Autentikasi Dua Faktor'**
  String get mfaTitle;

  /// No description provided for @mfaIntro.
  ///
  /// In id, this message translates to:
  /// **'Bersifat pilihan. Bila diaktifkan, setelah password atau akun Google Anda benar, Anda perlu satu langkah verifikasi tambahan saat login.'**
  String get mfaIntro;

  /// No description provided for @mfaOptionOff.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif'**
  String get mfaOptionOff;

  /// No description provided for @mfaOptionOffDesc.
  ///
  /// In id, this message translates to:
  /// **'Login hanya dengan password atau akun Google.'**
  String get mfaOptionOffDesc;

  /// No description provided for @mfaOptionEmail.
  ///
  /// In id, this message translates to:
  /// **'OTP via Email'**
  String get mfaOptionEmail;

  /// No description provided for @mfaOptionEmailDesc.
  ///
  /// In id, this message translates to:
  /// **'Kode 6 digit dikirim ke {email} setiap login.'**
  String mfaOptionEmailDesc(String email);

  /// No description provided for @mfaOptionPasskey.
  ///
  /// In id, this message translates to:
  /// **'Passkey'**
  String get mfaOptionPasskey;

  /// No description provided for @mfaPasskeyUnsupported.
  ///
  /// In id, this message translates to:
  /// **'Tersedia di CEMTrack Web pada browser modern.'**
  String get mfaPasskeyUnsupported;

  /// No description provided for @mfaPasskeyDescNew.
  ///
  /// In id, this message translates to:
  /// **'Face ID, sidik jari, atau PIN perangkat. Anda akan diminta mendaftarkan passkey.'**
  String get mfaPasskeyDescNew;

  /// No description provided for @mfaPasskeyDescRegistered.
  ///
  /// In id, this message translates to:
  /// **'Face ID, sidik jari, atau PIN perangkat (passkey terdaftar: {count}).'**
  String mfaPasskeyDescRegistered(int count);

  /// No description provided for @mfaActiveBadge.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get mfaActiveBadge;

  /// No description provided for @mfaClose.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get mfaClose;

  /// No description provided for @mfaSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get mfaSave;

  /// No description provided for @mfaRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get mfaRetry;

  /// No description provided for @mfaCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get mfaCancel;

  /// No description provided for @mfaEnable.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan'**
  String get mfaEnable;

  /// No description provided for @mfaVerify.
  ///
  /// In id, this message translates to:
  /// **'Verifikasi'**
  String get mfaVerify;

  /// No description provided for @mfaCurrentPassword.
  ///
  /// In id, this message translates to:
  /// **'Password saat ini'**
  String get mfaCurrentPassword;

  /// No description provided for @mfaCurrentPasswordHelper.
  ///
  /// In id, this message translates to:
  /// **'Diperlukan untuk menonaktifkan MFA.'**
  String get mfaCurrentPasswordHelper;

  /// No description provided for @mfaEnableConfirmHint.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi dulu bahwa Anda dapat menerima email di {email}.'**
  String mfaEnableConfirmHint(String email);

  /// No description provided for @mfaDisableConfirmHint.
  ///
  /// In id, this message translates to:
  /// **'Untuk menonaktifkan MFA, konfirmasi dengan kode yang dikirim ke {email}.'**
  String mfaDisableConfirmHint(String email);

  /// No description provided for @mfaCodeLabel.
  ///
  /// In id, this message translates to:
  /// **'Kode 6 digit'**
  String get mfaCodeLabel;

  /// No description provided for @mfaSendCode.
  ///
  /// In id, this message translates to:
  /// **'Kirim kode'**
  String get mfaSendCode;

  /// No description provided for @mfaSecondsShort.
  ///
  /// In id, this message translates to:
  /// **'{seconds} dtk'**
  String mfaSecondsShort(int seconds);

  /// No description provided for @mfaCodeSentTo.
  ///
  /// In id, this message translates to:
  /// **'Kode dikirim ke {email}.'**
  String mfaCodeSentTo(String email);

  /// No description provided for @mfaEnterPassword.
  ///
  /// In id, this message translates to:
  /// **'Masukkan password saat ini.'**
  String get mfaEnterPassword;

  /// No description provided for @mfaEnterCodeFromEmail.
  ///
  /// In id, this message translates to:
  /// **'Masukkan 6 digit kode dari email Anda.'**
  String get mfaEnterCodeFromEmail;

  /// No description provided for @mfaInvalidSettingsResponse.
  ///
  /// In id, this message translates to:
  /// **'Respons pengaturan tidak valid.'**
  String get mfaInvalidSettingsResponse;

  /// No description provided for @mfaDoneOff.
  ///
  /// In id, this message translates to:
  /// **'Autentikasi dua faktor dinonaktifkan.'**
  String get mfaDoneOff;

  /// No description provided for @mfaDoneEmail.
  ///
  /// In id, this message translates to:
  /// **'Autentikasi dua faktor memakai OTP email diaktifkan.'**
  String get mfaDoneEmail;

  /// No description provided for @mfaDonePasskey.
  ///
  /// In id, this message translates to:
  /// **'Autentikasi dua faktor memakai passkey diaktifkan.'**
  String get mfaDonePasskey;

  /// No description provided for @mfaLoginTitle.
  ///
  /// In id, this message translates to:
  /// **'Verifikasi Dua Langkah'**
  String get mfaLoginTitle;

  /// No description provided for @mfaBackToLogin.
  ///
  /// In id, this message translates to:
  /// **'Kembali ke Login'**
  String get mfaBackToLogin;

  /// No description provided for @mfaUseRecoveryCode.
  ///
  /// In id, this message translates to:
  /// **'Gunakan kode pemulihan'**
  String get mfaUseRecoveryCode;

  /// No description provided for @mfaUseOtpInstead.
  ///
  /// In id, this message translates to:
  /// **'Gunakan kode verifikasi'**
  String get mfaUseOtpInstead;

  /// No description provided for @mfaRecoveryLoginBody.
  ///
  /// In id, this message translates to:
  /// **'Masukkan satu kode pemulihan yang Anda simpan saat mengaktifkan autentikasi dua faktor.'**
  String get mfaRecoveryLoginBody;

  /// No description provided for @mfaRecoveryCodeLabel.
  ///
  /// In id, this message translates to:
  /// **'Kode pemulihan'**
  String get mfaRecoveryCodeLabel;

  /// No description provided for @mfaRecoveryEnterCode.
  ///
  /// In id, this message translates to:
  /// **'Masukkan kode pemulihan Anda.'**
  String get mfaRecoveryEnterCode;

  /// No description provided for @mfaRecoveryManage.
  ///
  /// In id, this message translates to:
  /// **'Kelola kode pemulihan'**
  String get mfaRecoveryManage;

  /// No description provided for @mfaRecoveryRemaining.
  ///
  /// In id, this message translates to:
  /// **'{count} kode tersisa. Tiap kode hanya dapat digunakan sekali.'**
  String mfaRecoveryRemaining(int count);

  /// No description provided for @mfaRecoveryGenerate.
  ///
  /// In id, this message translates to:
  /// **'Buat kode pemulihan baru'**
  String get mfaRecoveryGenerate;

  /// No description provided for @mfaRecoveryRegenerate.
  ///
  /// In id, this message translates to:
  /// **'Ganti semua kode pemulihan'**
  String get mfaRecoveryRegenerate;

  /// No description provided for @mfaRecoveryWarning.
  ///
  /// In id, this message translates to:
  /// **'Simpan kode ini di tempat aman. Kode hanya ditampilkan sekali; membuat ulang akan membatalkan kode lama.'**
  String get mfaRecoveryWarning;

  /// No description provided for @mfaRecoveryCopy.
  ///
  /// In id, this message translates to:
  /// **'Salin semua kode'**
  String get mfaRecoveryCopy;

  /// No description provided for @mfaRecoveryCopied.
  ///
  /// In id, this message translates to:
  /// **'Kode pemulihan disalin. Simpan di tempat aman.'**
  String get mfaRecoveryCopied;

  /// No description provided for @mfaLoginBody.
  ///
  /// In id, this message translates to:
  /// **'Kami mengirim kode 6 digit ke {email}. Masukkan kode tersebut untuk menyelesaikan login.'**
  String mfaLoginBody(String email);

  /// No description provided for @mfaYourEmail.
  ///
  /// In id, this message translates to:
  /// **'email Anda'**
  String get mfaYourEmail;

  /// No description provided for @mfaLoginCodeLabel.
  ///
  /// In id, this message translates to:
  /// **'Kode verifikasi'**
  String get mfaLoginCodeLabel;

  /// No description provided for @mfaEnter6Digits.
  ///
  /// In id, this message translates to:
  /// **'Masukkan 6 digit kode verifikasi.'**
  String get mfaEnter6Digits;

  /// No description provided for @mfaResend.
  ///
  /// In id, this message translates to:
  /// **'Kirim ulang kode'**
  String get mfaResend;

  /// No description provided for @mfaResendIn.
  ///
  /// In id, this message translates to:
  /// **'Kirim ulang kode ({seconds} dtk)'**
  String mfaResendIn(int seconds);

  /// No description provided for @mfaInvalidVerifyResponse.
  ///
  /// In id, this message translates to:
  /// **'Respons verifikasi tidak valid.'**
  String get mfaInvalidVerifyResponse;

  /// No description provided for @mfaSessionInvalid.
  ///
  /// In id, this message translates to:
  /// **'Sesi verifikasi tidak valid.'**
  String get mfaSessionInvalid;

  /// No description provided for @mfaVerificationCancelled.
  ///
  /// In id, this message translates to:
  /// **'Verifikasi dibatalkan.'**
  String get mfaVerificationCancelled;

  /// No description provided for @mfaPasskeyEnableTitle.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan Passkey'**
  String get mfaPasskeyEnableTitle;

  /// No description provided for @mfaPasskeyGoogleIntro.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi akun Google yang sama, lalu gunakan Face ID, Touch ID, sidik jari, atau PIN perangkat. Data biometrik tidak pernah dikirim ke CEMTrack.'**
  String get mfaPasskeyGoogleIntro;

  /// No description provided for @mfaPasskeyIntro.
  ///
  /// In id, this message translates to:
  /// **'Gunakan Face ID, Touch ID, sidik jari, atau PIN perangkat. Data biometrik tidak pernah dikirim ke CEMTrack.'**
  String get mfaPasskeyIntro;

  /// No description provided for @mfaGoogleConfirmed.
  ///
  /// In id, this message translates to:
  /// **'Akun Google berhasil dikonfirmasi.'**
  String get mfaGoogleConfirmed;

  /// No description provided for @mfaGoogleReauthNeeded.
  ///
  /// In id, this message translates to:
  /// **'Re-autentikasi Google diperlukan.'**
  String get mfaGoogleReauthNeeded;

  /// No description provided for @mfaPickGoogleAccount.
  ///
  /// In id, this message translates to:
  /// **'Pilih akun Google Anda di tombol berikut.'**
  String get mfaPickGoogleAccount;

  /// No description provided for @mfaPasskeyOptionsInvalid.
  ///
  /// In id, this message translates to:
  /// **'Pilihan passkey tidak valid.'**
  String get mfaPasskeyOptionsInvalid;

  /// No description provided for @mfaPasskeyRegistered.
  ///
  /// In id, this message translates to:
  /// **'Passkey berhasil didaftarkan.'**
  String get mfaPasskeyRegistered;

  /// No description provided for @mfaGoogleConfirmFirst.
  ///
  /// In id, this message translates to:
  /// **'Pilih dan konfirmasi akun Google Anda terlebih dahulu.'**
  String get mfaGoogleConfirmFirst;

  /// No description provided for @mfaGoogleNoToken.
  ///
  /// In id, this message translates to:
  /// **'Google tidak mengembalikan token verifikasi.'**
  String get mfaGoogleNoToken;

  /// No description provided for @mfaOptionTotp.
  ///
  /// In id, this message translates to:
  /// **'Aplikasi Autentikator'**
  String get mfaOptionTotp;

  /// No description provided for @mfaOptionTotpDescNew.
  ///
  /// In id, this message translates to:
  /// **'Google Authenticator, Microsoft Authenticator, atau aplikasi TOTP lainnya. Anda akan diminta memindai kode QR.'**
  String get mfaOptionTotpDescNew;

  /// No description provided for @mfaOptionTotpDescRegistered.
  ///
  /// In id, this message translates to:
  /// **'Google Authenticator, Microsoft Authenticator, atau aplikasi TOTP lainnya.'**
  String get mfaOptionTotpDescRegistered;

  /// No description provided for @mfaDoneTotp.
  ///
  /// In id, this message translates to:
  /// **'Autentikasi dua faktor memakai aplikasi autentikator diaktifkan.'**
  String get mfaDoneTotp;

  /// No description provided for @mfaTotpEnableTitle.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan Aplikasi Autentikator'**
  String get mfaTotpEnableTitle;

  /// No description provided for @mfaTotpResetTitle.
  ///
  /// In id, this message translates to:
  /// **'Ganti Aplikasi Autentikator'**
  String get mfaTotpResetTitle;

  /// No description provided for @mfaTotpIntro.
  ///
  /// In id, this message translates to:
  /// **'Pindai kode QR berikut dengan Google Authenticator, Microsoft Authenticator, atau aplikasi TOTP lainnya, lalu masukkan kode 6 digit yang muncul.'**
  String get mfaTotpIntro;

  /// No description provided for @mfaTotpGoogleIntro.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi akun Google yang sama, lalu pindai kode QR berikut dengan Google Authenticator, Microsoft Authenticator, atau aplikasi TOTP lainnya.'**
  String get mfaTotpGoogleIntro;

  /// No description provided for @mfaTotpManualEntry.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa memindai? Masukkan kunci ini secara manual di aplikasi Anda:'**
  String get mfaTotpManualEntry;

  /// No description provided for @mfaTotpSecretCopied.
  ///
  /// In id, this message translates to:
  /// **'Kunci disalin ke clipboard.'**
  String get mfaTotpSecretCopied;

  /// No description provided for @mfaTotpEnterCode.
  ///
  /// In id, this message translates to:
  /// **'Kode dari aplikasi autentikator'**
  String get mfaTotpEnterCode;

  /// No description provided for @mfaTotpOptionsInvalid.
  ///
  /// In id, this message translates to:
  /// **'Penyiapan aplikasi autentikator tidak valid.'**
  String get mfaTotpOptionsInvalid;

  /// No description provided for @mfaTotpConfirmed.
  ///
  /// In id, this message translates to:
  /// **'Aplikasi autentikator berhasil dikonfirmasi.'**
  String get mfaTotpConfirmed;

  /// No description provided for @mfaTotpManageReset.
  ///
  /// In id, this message translates to:
  /// **'Ganti perangkat autentikator'**
  String get mfaTotpManageReset;

  /// No description provided for @mfaLoginTotpBody.
  ///
  /// In id, this message translates to:
  /// **'Buka aplikasi autentikator Anda dan masukkan 6 digit kode yang ditampilkan untuk menyelesaikan login.'**
  String get mfaLoginTotpBody;

  /// No description provided for @unusualLoginTitle.
  ///
  /// In id, this message translates to:
  /// **'Login Tidak Lazim Terdeteksi'**
  String get unusualLoginTitle;

  /// No description provided for @unusualLoginBody.
  ///
  /// In id, this message translates to:
  /// **'Kami mendeteksi akses ke akun Anda dari perangkat dan lokasi yang belum pernah digunakan sebelumnya. Mohon konfirmasi apakah aktivitas ini memang Anda lakukan.'**
  String get unusualLoginBody;

  /// No description provided for @unusualLoginTime.
  ///
  /// In id, this message translates to:
  /// **'Waktu'**
  String get unusualLoginTime;

  /// No description provided for @unusualLoginDevice.
  ///
  /// In id, this message translates to:
  /// **'Perangkat'**
  String get unusualLoginDevice;

  /// No description provided for @unusualLoginLocation.
  ///
  /// In id, this message translates to:
  /// **'Lokasi'**
  String get unusualLoginLocation;

  /// No description provided for @unusualLoginIpAddress.
  ///
  /// In id, this message translates to:
  /// **'Alamat IP'**
  String get unusualLoginIpAddress;

  /// No description provided for @unusualLoginRiskLevel.
  ///
  /// In id, this message translates to:
  /// **'Tingkat Risiko'**
  String get unusualLoginRiskLevel;

  /// No description provided for @unusualLoginRiskHigh.
  ///
  /// In id, this message translates to:
  /// **'Tinggi'**
  String get unusualLoginRiskHigh;

  /// No description provided for @unusualLoginRiskMedium.
  ///
  /// In id, this message translates to:
  /// **'Sedang'**
  String get unusualLoginRiskMedium;

  /// No description provided for @unusualLoginUnknownLocation.
  ///
  /// In id, this message translates to:
  /// **'Tidak diketahui'**
  String get unusualLoginUnknownLocation;

  /// No description provided for @unusualLoginWarning.
  ///
  /// In id, this message translates to:
  /// **'Jika ini bukan Anda, segera amankan akun untuk melindungi data dan menghentikan sesi mencurigakan.'**
  String get unusualLoginWarning;

  /// No description provided for @unusualLoginSecureAccount.
  ///
  /// In id, this message translates to:
  /// **'Amankan Akun'**
  String get unusualLoginSecureAccount;

  /// No description provided for @unusualLoginConfirmItsMe.
  ///
  /// In id, this message translates to:
  /// **'Ya, Ini Saya'**
  String get unusualLoginConfirmItsMe;

  /// No description provided for @unusualLoginSecured.
  ///
  /// In id, this message translates to:
  /// **'Sesi lain berhasil dihentikan. Akun Anda sudah lebih aman.'**
  String get unusualLoginSecured;

  /// No description provided for @unusualLoginConfirmed.
  ///
  /// In id, this message translates to:
  /// **'Terima kasih sudah dikonfirmasi.'**
  String get unusualLoginConfirmed;

  /// No description provided for @historyExportPdf.
  ///
  /// In id, this message translates to:
  /// **'Export PDF'**
  String get historyExportPdf;

  /// No description provided for @historyExportSuccess.
  ///
  /// In id, this message translates to:
  /// **'PDF riwayat perjalanan sedang diunduh.'**
  String get historyExportSuccess;

  /// No description provided for @historyExportFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengekspor PDF. Silakan coba lagi.'**
  String get historyExportFailed;

  /// No description provided for @authApkDownloadLabel.
  ///
  /// In id, this message translates to:
  /// **'Aplikasi Android'**
  String get authApkDownloadLabel;

  /// No description provided for @authApkDownloadTooltip.
  ///
  /// In id, this message translates to:
  /// **'Unduh aplikasi Android (APK)'**
  String get authApkDownloadTooltip;

  /// No description provided for @authApkDialogTitle.
  ///
  /// In id, this message translates to:
  /// **'Unduh CEMTrack untuk Android'**
  String get authApkDialogTitle;

  /// No description provided for @authApkDialogBody.
  ///
  /// In id, this message translates to:
  /// **'File APK akan diunduh ke ponsel Anda. Setelah selesai, buka file tersebut dan izinkan \"Instal dari sumber ini\" saat Android memintanya. Aplikasi ini tidak dibagikan lewat Google Play, jadi pasang hanya dari cemtrack.id.'**
  String get authApkDialogBody;

  /// No description provided for @authApkDialogConfirm.
  ///
  /// In id, this message translates to:
  /// **'Unduh APK'**
  String get authApkDialogConfirm;

  /// No description provided for @authApkDialogCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get authApkDialogCancel;

  /// No description provided for @authApkDownloadFailed.
  ///
  /// In id, this message translates to:
  /// **'Tautan unduhan tidak bisa dibuka. Silakan coba lagi.'**
  String get authApkDownloadFailed;

  /// No description provided for @authApkHashTitle.
  ///
  /// In id, this message translates to:
  /// **'Verifikasi keaslian file (SHA-256)'**
  String get authApkHashTitle;

  /// No description provided for @authApkHashCopy.
  ///
  /// In id, this message translates to:
  /// **'Salin hash'**
  String get authApkHashCopy;

  /// No description provided for @authApkHashCopied.
  ///
  /// In id, this message translates to:
  /// **'Hash disalin'**
  String get authApkHashCopied;

  /// No description provided for @authApkHashHint.
  ///
  /// In id, this message translates to:
  /// **'Setelah diunduh, hash file harus sama dengan nilai ini. Jika berbeda, jangan dipasang.'**
  String get authApkHashHint;

  /// No description provided for @adminBackupMenuTitle.
  ///
  /// In id, this message translates to:
  /// **'Backup Data'**
  String get adminBackupMenuTitle;

  /// No description provided for @adminBackupMenuDesc.
  ///
  /// In id, this message translates to:
  /// **'Buat, unduh, dan pulihkan cadangan data aplikasi'**
  String get adminBackupMenuDesc;

  /// No description provided for @adminBackupTitle.
  ///
  /// In id, this message translates to:
  /// **'Backup Data'**
  String get adminBackupTitle;

  /// No description provided for @adminBackupSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola cadangan data aplikasi untuk menjaga keamanan dan kemudahan pemulihan.'**
  String get adminBackupSubtitle;

  /// No description provided for @adminBackupKpiTotal.
  ///
  /// In id, this message translates to:
  /// **'Total Backup'**
  String get adminBackupKpiTotal;

  /// No description provided for @adminBackupKpiTotalSubtitle.
  ///
  /// In id, this message translates to:
  /// **'cadangan tersimpan'**
  String get adminBackupKpiTotalSubtitle;

  /// No description provided for @adminBackupKpiLast.
  ///
  /// In id, this message translates to:
  /// **'Backup Terakhir'**
  String get adminBackupKpiLast;

  /// No description provided for @adminBackupKpiLastEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada'**
  String get adminBackupKpiLastEmpty;

  /// No description provided for @adminBackupKpiLastSize.
  ///
  /// In id, this message translates to:
  /// **'Ukuran Terakhir'**
  String get adminBackupKpiLastSize;

  /// No description provided for @adminBackupKpiLastSizeEmpty.
  ///
  /// In id, this message translates to:
  /// **'-'**
  String get adminBackupKpiLastSizeEmpty;

  /// No description provided for @adminBackupCreateTitle.
  ///
  /// In id, this message translates to:
  /// **'Buat Backup Data'**
  String get adminBackupCreateTitle;

  /// No description provided for @adminBackupCreateSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih data yang ingin dicadangkan dan buat file backup.'**
  String get adminBackupCreateSubtitle;

  /// No description provided for @adminBackupIncludeDatabase.
  ///
  /// In id, this message translates to:
  /// **'Database utama'**
  String get adminBackupIncludeDatabase;

  /// No description provided for @adminBackupIncludeDatabaseDesc.
  ///
  /// In id, this message translates to:
  /// **'Data pengguna, kendaraan, emisi, laporan, pengaturan aplikasi, dan log aktivitas.'**
  String get adminBackupIncludeDatabaseDesc;

  /// No description provided for @adminBackupIncludeUploads.
  ///
  /// In id, this message translates to:
  /// **'File upload'**
  String get adminBackupIncludeUploads;

  /// No description provided for @adminBackupIncludeUploadsDesc.
  ///
  /// In id, this message translates to:
  /// **'Foto profil, foto kendaraan, dan lampiran laporan bug yang diunggah pengguna.'**
  String get adminBackupIncludeUploadsDesc;

  /// No description provided for @adminBackupCreateButton.
  ///
  /// In id, this message translates to:
  /// **'Buat Backup Sekarang'**
  String get adminBackupCreateButton;

  /// No description provided for @adminBackupCreateSuccess.
  ///
  /// In id, this message translates to:
  /// **'Backup berhasil dibuat.'**
  String get adminBackupCreateSuccess;

  /// No description provided for @adminBackupCreateFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal membuat backup. Coba lagi.'**
  String get adminBackupCreateFailed;

  /// No description provided for @adminBackupValidationNoIncludes.
  ///
  /// In id, this message translates to:
  /// **'Pilih minimal satu jenis data untuk di-backup.'**
  String get adminBackupValidationNoIncludes;

  /// No description provided for @adminBackupRestoreTitle.
  ///
  /// In id, this message translates to:
  /// **'Pulihkan Data'**
  String get adminBackupRestoreTitle;

  /// No description provided for @adminBackupRestoreNotice.
  ///
  /// In id, this message translates to:
  /// **'Demi keamanan, pemulihan data HANYA bisa dilakukan dari cadangan yang sudah ada di Riwayat Backup di bawah - bukan dari file yang diunggah bebas. Klik ikon pulihkan pada baris yang ingin dipulihkan.'**
  String get adminBackupRestoreNotice;

  /// No description provided for @adminBackupHistoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat Backup'**
  String get adminBackupHistoryTitle;

  /// No description provided for @adminBackupHistorySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Daftar file backup yang pernah dibuat.'**
  String get adminBackupHistorySubtitle;

  /// No description provided for @adminBackupSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari nama file...'**
  String get adminBackupSearchHint;

  /// No description provided for @adminBackupFilterStatus.
  ///
  /// In id, this message translates to:
  /// **'Status'**
  String get adminBackupFilterStatus;

  /// No description provided for @adminBackupStatusSuccess.
  ///
  /// In id, this message translates to:
  /// **'Berhasil'**
  String get adminBackupStatusSuccess;

  /// No description provided for @adminBackupStatusFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal'**
  String get adminBackupStatusFailed;

  /// No description provided for @adminBackupColumnDate.
  ///
  /// In id, this message translates to:
  /// **'Tanggal & Waktu'**
  String get adminBackupColumnDate;

  /// No description provided for @adminBackupColumnFilename.
  ///
  /// In id, this message translates to:
  /// **'Nama File'**
  String get adminBackupColumnFilename;

  /// No description provided for @adminBackupColumnIncludes.
  ///
  /// In id, this message translates to:
  /// **'Jenis Data'**
  String get adminBackupColumnIncludes;

  /// No description provided for @adminBackupColumnSize.
  ///
  /// In id, this message translates to:
  /// **'Ukuran'**
  String get adminBackupColumnSize;

  /// No description provided for @adminBackupColumnStatus.
  ///
  /// In id, this message translates to:
  /// **'Status'**
  String get adminBackupColumnStatus;

  /// No description provided for @adminBackupColumnActions.
  ///
  /// In id, this message translates to:
  /// **'Aksi'**
  String get adminBackupColumnActions;

  /// No description provided for @adminBackupTypeManual.
  ///
  /// In id, this message translates to:
  /// **'Manual'**
  String get adminBackupTypeManual;

  /// No description provided for @adminBackupTypeAuto.
  ///
  /// In id, this message translates to:
  /// **'Otomatis (sebelum pulihkan)'**
  String get adminBackupTypeAuto;

  /// No description provided for @adminBackupDownload.
  ///
  /// In id, this message translates to:
  /// **'Unduh'**
  String get adminBackupDownload;

  /// No description provided for @adminBackupRestoreAction.
  ///
  /// In id, this message translates to:
  /// **'Pulihkan'**
  String get adminBackupRestoreAction;

  /// No description provided for @adminBackupDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get adminBackupDelete;

  /// No description provided for @adminBackupDeleteConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus backup ini?'**
  String get adminBackupDeleteConfirmTitle;

  /// No description provided for @adminBackupDeleteConfirmBody.
  ///
  /// In id, this message translates to:
  /// **'File {filename} akan dihapus permanen dari server dan tidak bisa dikembalikan.'**
  String adminBackupDeleteConfirmBody(String filename);

  /// No description provided for @adminBackupDeleteSuccess.
  ///
  /// In id, this message translates to:
  /// **'Backup berhasil dihapus.'**
  String get adminBackupDeleteSuccess;

  /// No description provided for @adminBackupDeleteFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menghapus backup. Coba lagi.'**
  String get adminBackupDeleteFailed;

  /// No description provided for @adminBackupDownloadFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal membuat tautan unduhan. Coba lagi.'**
  String get adminBackupDownloadFailed;

  /// No description provided for @adminBackupRestoreConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Pulihkan dari {filename}?'**
  String adminBackupRestoreConfirmTitle(String filename);

  /// No description provided for @adminBackupRestoreConfirmBody.
  ///
  /// In id, this message translates to:
  /// **'Ini akan MENIMPA data aplikasi saat ini dengan isi backup tersebut. Backup pengaman otomatis dari kondisi sekarang akan dibuat lebih dulu, tapi tindakan ini tetap berisiko tinggi. Ketik kode konfirmasi di bawah untuk melanjutkan.'**
  String get adminBackupRestoreConfirmBody;

  /// No description provided for @adminBackupRestoreConfirmCodeLabel.
  ///
  /// In id, this message translates to:
  /// **'Kode konfirmasi Anda:'**
  String get adminBackupRestoreConfirmCodeLabel;

  /// No description provided for @adminBackupRestoreConfirmInputLabel.
  ///
  /// In id, this message translates to:
  /// **'Ketik ulang kode di atas'**
  String get adminBackupRestoreConfirmInputLabel;

  /// No description provided for @adminBackupRestoreConfirmButton.
  ///
  /// In id, this message translates to:
  /// **'Ya, Pulihkan Data'**
  String get adminBackupRestoreConfirmButton;

  /// No description provided for @adminBackupRestoreSuccess.
  ///
  /// In id, this message translates to:
  /// **'Data berhasil dipulihkan.'**
  String get adminBackupRestoreSuccess;

  /// No description provided for @adminBackupRestoreFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memulihkan data. Coba lagi.'**
  String get adminBackupRestoreFailed;

  /// No description provided for @adminBackupRestoreWrongCode.
  ///
  /// In id, this message translates to:
  /// **'Kode konfirmasi tidak cocok.'**
  String get adminBackupRestoreWrongCode;

  /// No description provided for @adminBackupEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada backup yang dibuat.'**
  String get adminBackupEmpty;

  /// No description provided for @maintenanceBadge.
  ///
  /// In id, this message translates to:
  /// **'Pembaruan Sistem Berlangsung'**
  String get maintenanceBadge;

  /// No description provided for @maintenanceTitleLine1.
  ///
  /// In id, this message translates to:
  /// **'Sedang'**
  String get maintenanceTitleLine1;

  /// No description provided for @maintenanceTitleLine2.
  ///
  /// In id, this message translates to:
  /// **'Maintenance'**
  String get maintenanceTitleLine2;

  /// No description provided for @maintenanceIntro.
  ///
  /// In id, this message translates to:
  /// **'Kami sedang melakukan pemeliharaan sistem untuk meningkatkan performa dan kenyamanan penggunaan CEMTrack.'**
  String get maintenanceIntro;

  /// No description provided for @maintenanceFeatureServerTitle.
  ///
  /// In id, this message translates to:
  /// **'Optimalisasi server'**
  String get maintenanceFeatureServerTitle;

  /// No description provided for @maintenanceFeatureServerDesc.
  ///
  /// In id, this message translates to:
  /// **'Meningkatkan kecepatan dan stabilitas sistem.'**
  String get maintenanceFeatureServerDesc;

  /// No description provided for @maintenanceFeatureSecurityTitle.
  ///
  /// In id, this message translates to:
  /// **'Peningkatan keamanan'**
  String get maintenanceFeatureSecurityTitle;

  /// No description provided for @maintenanceFeatureSecurityDesc.
  ///
  /// In id, this message translates to:
  /// **'Perlindungan data yang lebih baik.'**
  String get maintenanceFeatureSecurityDesc;

  /// No description provided for @maintenanceFeatureFixesTitle.
  ///
  /// In id, this message translates to:
  /// **'Perbaikan bug minor'**
  String get maintenanceFeatureFixesTitle;

  /// No description provided for @maintenanceFeatureFixesDesc.
  ///
  /// In id, this message translates to:
  /// **'Pengalaman penggunaan yang lebih lancar.'**
  String get maintenanceFeatureFixesDesc;

  /// No description provided for @maintenanceEstimateLabel.
  ///
  /// In id, this message translates to:
  /// **'Estimasi selesai'**
  String get maintenanceEstimateLabel;

  /// No description provided for @maintenanceRemainingHM.
  ///
  /// In id, this message translates to:
  /// **'{hours} jam {minutes} menit lagi'**
  String maintenanceRemainingHM(int hours, int minutes);

  /// No description provided for @maintenanceRemainingM.
  ///
  /// In id, this message translates to:
  /// **'{minutes} menit lagi'**
  String maintenanceRemainingM(int minutes);

  /// No description provided for @maintenanceRemainingSoon.
  ///
  /// In id, this message translates to:
  /// **'Kurang dari 1 menit lagi'**
  String get maintenanceRemainingSoon;

  /// No description provided for @maintenanceRemainingUnknown.
  ///
  /// In id, this message translates to:
  /// **'Segera kembali'**
  String get maintenanceRemainingUnknown;

  /// No description provided for @maintenanceStartedAt.
  ///
  /// In id, this message translates to:
  /// **'Mulai'**
  String get maintenanceStartedAt;

  /// No description provided for @maintenanceEndsAt.
  ///
  /// In id, this message translates to:
  /// **'Perkiraan selesai'**
  String get maintenanceEndsAt;

  /// No description provided for @maintenanceTeamNote.
  ///
  /// In id, this message translates to:
  /// **'Catatan dari tim'**
  String get maintenanceTeamNote;

  /// No description provided for @maintenanceRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba Lagi'**
  String get maintenanceRetry;

  /// No description provided for @maintenanceChecking.
  ///
  /// In id, this message translates to:
  /// **'Memeriksa...'**
  String get maintenanceChecking;

  /// No description provided for @maintenanceAdminLogin.
  ///
  /// In id, this message translates to:
  /// **'Masuk sebagai Admin'**
  String get maintenanceAdminLogin;

  /// No description provided for @maintenanceThanks.
  ///
  /// In id, this message translates to:
  /// **'Terima kasih atas kesabaran Anda.'**
  String get maintenanceThanks;

  /// No description provided for @maintenanceStatusServer.
  ///
  /// In id, this message translates to:
  /// **'Server'**
  String get maintenanceStatusServer;

  /// No description provided for @maintenanceServerOnline.
  ///
  /// In id, this message translates to:
  /// **'Terhubung'**
  String get maintenanceServerOnline;

  /// No description provided for @maintenanceServerOffline.
  ///
  /// In id, this message translates to:
  /// **'Tidak terjangkau'**
  String get maintenanceServerOffline;

  /// No description provided for @maintenanceStatusAutoCheck.
  ///
  /// In id, this message translates to:
  /// **'Pemeriksaan otomatis'**
  String get maintenanceStatusAutoCheck;

  /// No description provided for @maintenanceEveryFifteenSeconds.
  ///
  /// In id, this message translates to:
  /// **'Tiap 15 detik'**
  String get maintenanceEveryFifteenSeconds;

  /// No description provided for @maintenanceStatusLastChecked.
  ///
  /// In id, this message translates to:
  /// **'Terakhir diperiksa'**
  String get maintenanceStatusLastChecked;

  /// No description provided for @maintenanceLoginNotice.
  ///
  /// In id, this message translates to:
  /// **'Mode maintenance sedang aktif. Hanya admin yang dapat masuk.'**
  String get maintenanceLoginNotice;

  /// No description provided for @adminMaintenanceMenuTitle.
  ///
  /// In id, this message translates to:
  /// **'Mode Maintenance'**
  String get adminMaintenanceMenuTitle;

  /// No description provided for @adminMaintenanceMenuDesc.
  ///
  /// In id, this message translates to:
  /// **'Tutup aplikasi sementara untuk pengguna biasa, atur jadwal dan pesan'**
  String get adminMaintenanceMenuDesc;

  /// No description provided for @adminMaintenanceTitle.
  ///
  /// In id, this message translates to:
  /// **'Mode Maintenance'**
  String get adminMaintenanceTitle;

  /// No description provided for @adminMaintenanceSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Atur penutupan sementara aplikasi untuk pengguna biasa. Admin tetap dapat mengakses selama maintenance.'**
  String get adminMaintenanceSubtitle;

  /// No description provided for @adminMaintenanceStateOff.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif'**
  String get adminMaintenanceStateOff;

  /// No description provided for @adminMaintenanceStateScheduled.
  ///
  /// In id, this message translates to:
  /// **'Terjadwal'**
  String get adminMaintenanceStateScheduled;

  /// No description provided for @adminMaintenanceStateActive.
  ///
  /// In id, this message translates to:
  /// **'Sedang berlangsung'**
  String get adminMaintenanceStateActive;

  /// No description provided for @adminMaintenanceStateOffDesc.
  ///
  /// In id, this message translates to:
  /// **'Aplikasi berjalan normal untuk semua pengguna.'**
  String get adminMaintenanceStateOffDesc;

  /// No description provided for @adminMaintenanceStateScheduledDesc.
  ///
  /// In id, this message translates to:
  /// **'Dimulai {time}'**
  String adminMaintenanceStateScheduledDesc(String time);

  /// No description provided for @adminMaintenanceStateActiveDesc.
  ///
  /// In id, this message translates to:
  /// **'Berakhir {time}'**
  String adminMaintenanceStateActiveDesc(String time);

  /// No description provided for @adminMaintenanceSectionSchedule.
  ///
  /// In id, this message translates to:
  /// **'Jadwal'**
  String get adminMaintenanceSectionSchedule;

  /// No description provided for @adminMaintenanceStartNow.
  ///
  /// In id, this message translates to:
  /// **'Mulai sekarang'**
  String get adminMaintenanceStartNow;

  /// No description provided for @adminMaintenanceStartLater.
  ///
  /// In id, this message translates to:
  /// **'Jadwalkan waktu mulai'**
  String get adminMaintenanceStartLater;

  /// No description provided for @adminMaintenanceStartAt.
  ///
  /// In id, this message translates to:
  /// **'Waktu mulai'**
  String get adminMaintenanceStartAt;

  /// No description provided for @adminMaintenanceEndAt.
  ///
  /// In id, this message translates to:
  /// **'Perkiraan selesai'**
  String get adminMaintenanceEndAt;

  /// No description provided for @adminMaintenanceQuickDuration.
  ///
  /// In id, this message translates to:
  /// **'Durasi cepat'**
  String get adminMaintenanceQuickDuration;

  /// No description provided for @adminMaintenanceDurationMinutes.
  ///
  /// In id, this message translates to:
  /// **'{count} menit'**
  String adminMaintenanceDurationMinutes(int count);

  /// No description provided for @adminMaintenanceDurationHours.
  ///
  /// In id, this message translates to:
  /// **'{count} jam'**
  String adminMaintenanceDurationHours(int count);

  /// No description provided for @adminMaintenancePickDate.
  ///
  /// In id, this message translates to:
  /// **'Pilih tanggal'**
  String get adminMaintenancePickDate;

  /// No description provided for @adminMaintenancePickTime.
  ///
  /// In id, this message translates to:
  /// **'Pilih jam'**
  String get adminMaintenancePickTime;

  /// No description provided for @adminMaintenanceMessageLabel.
  ///
  /// In id, this message translates to:
  /// **'Pesan untuk pengguna (opsional)'**
  String get adminMaintenanceMessageLabel;

  /// No description provided for @adminMaintenanceMessageHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Peningkatan kapasitas server'**
  String get adminMaintenanceMessageHint;

  /// No description provided for @adminMaintenanceBlockNote.
  ///
  /// In id, this message translates to:
  /// **'Selama aktif, pengguna biasa tidak dapat masuk atau memakai aplikasi dan unduhan APK ditutup. Admin tetap dapat mengakses.'**
  String get adminMaintenanceBlockNote;

  /// No description provided for @adminMaintenanceActivate.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan Maintenance'**
  String get adminMaintenanceActivate;

  /// No description provided for @adminMaintenanceSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan Perubahan'**
  String get adminMaintenanceSave;

  /// No description provided for @adminMaintenanceEndNow.
  ///
  /// In id, this message translates to:
  /// **'Akhiri Sekarang'**
  String get adminMaintenanceEndNow;

  /// No description provided for @adminMaintenanceConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan maintenance?'**
  String get adminMaintenanceConfirmTitle;

  /// No description provided for @adminMaintenanceConfirmBodyNow.
  ///
  /// In id, this message translates to:
  /// **'Pengguna biasa akan langsung tidak dapat memakai aplikasi sampai {time}.'**
  String adminMaintenanceConfirmBodyNow(String time);

  /// No description provided for @adminMaintenanceConfirmBodyLater.
  ///
  /// In id, this message translates to:
  /// **'Pengguna biasa tidak dapat memakai aplikasi mulai {start} sampai {end}.'**
  String adminMaintenanceConfirmBodyLater(String start, String end);

  /// No description provided for @adminMaintenanceConfirmAction.
  ///
  /// In id, this message translates to:
  /// **'Ya, Aktifkan'**
  String get adminMaintenanceConfirmAction;

  /// No description provided for @adminMaintenanceEndConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Akhiri maintenance sekarang?'**
  String get adminMaintenanceEndConfirmTitle;

  /// No description provided for @adminMaintenanceEndConfirmBody.
  ///
  /// In id, this message translates to:
  /// **'Aplikasi langsung dapat dipakai kembali oleh semua pengguna.'**
  String get adminMaintenanceEndConfirmBody;

  /// No description provided for @adminMaintenanceSaved.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan maintenance disimpan.'**
  String get adminMaintenanceSaved;

  /// No description provided for @adminMaintenanceEnded.
  ///
  /// In id, this message translates to:
  /// **'Maintenance diakhiri.'**
  String get adminMaintenanceEnded;

  /// No description provided for @adminMaintenanceLoadError.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat status maintenance.'**
  String get adminMaintenanceLoadError;

  /// No description provided for @adminMaintenanceEndInPast.
  ///
  /// In id, this message translates to:
  /// **'Waktu selesai harus di masa depan dan setelah waktu mulai.'**
  String get adminMaintenanceEndInPast;

  /// No description provided for @adminMaintenanceSuperadminOnly.
  ///
  /// In id, this message translates to:
  /// **'Hanya superadmin yang dapat mengubah pengaturan ini.'**
  String get adminMaintenanceSuperadminOnly;

  /// No description provided for @adminMaintenanceUpdatedBy.
  ///
  /// In id, this message translates to:
  /// **'Terakhir diubah oleh {name}'**
  String adminMaintenanceUpdatedBy(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
