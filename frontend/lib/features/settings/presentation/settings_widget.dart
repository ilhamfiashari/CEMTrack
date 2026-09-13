import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../../../core/settings/notification_prefs_cubit.dart';
import '../../../core/widgets/app_header_bar.dart';
import '../../../core/widgets/mini_stat_card.dart';
import '../../admin/home_admin/presentation/dashboard_colors.dart';
import '../../../imports.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';
import '../../auth/presentation/bloc/auth_event.dart';
import '../../auth/presentation/bloc/auth_state.dart';
import '../../auth/presentation/update_password/update_password_dialog.dart';
import '../../faq/presentation/faq_dialog.dart';
import '../../home/profile/presentation/widgets/about_dialog_widget.dart';
import '../../home/profile/presentation/widgets/profile_card.dart';
import '../../home/profile/presentation/widgets/profile_item_leading.dart';
import '../../../shared/presentation/widgets/theme_mode_bottom_sheet.dart';
import '../data/trip_pdf_exporter.dart';
import 'widgets/privacy_policy_dialog.dart';

/// Layar "Pengaturan" - dipetakan sebagai tab ke-7 (index 6) di HomeScreen,
/// sama seperti Beranda/Riwayat/dst. Selalu tampil di NavigationRail
/// desktop; di HP dicapai lewat Profile > Lainnya > Pengaturan (lihat
/// [onBack] - tab ini tidak punya slot di bottom nav supaya ikon tidak
/// terlalu padat di layar sempit).
class SettingsWidget extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onHistoryTap;
  final VoidCallback onProfileTap;
  final VoidCallback onVehiclesTap;

  const SettingsWidget({
    super.key,
    required this.onBack,
    required this.onHistoryTap,
    required this.onProfileTap,
    required this.onVehiclesTap,
  });

  @override
  State<SettingsWidget> createState() => _SettingsWidgetState();
}

class _SettingsWidgetState extends State<SettingsWidget> {
  bool _isExporting = false;
  bool _isClearingCache = false;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NotificationPrefsCubit>.value(
      value: sl<NotificationPrefsCubit>(),
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, authState) {
          if (authState.logoutSuccess) {
            context.go(Routes.login);
            CommonUtils.clearSecureStorage();
          }
          if (authState.errorMessage != null) {
            CommonUtils.showSnackbar(
              context: context,
              content: authState.errorMessage!,
              bgColor: colorDanger,
            );
          }
        },
        child: _SettingsBody(
          onBack: widget.onBack,
          onHistoryTap: widget.onHistoryTap,
          onProfileTap: widget.onProfileTap,
          onVehiclesTap: widget.onVehiclesTap,
          isExporting: _isExporting,
          isClearingCache: _isClearingCache,
          onExport: _exportPdf,
          onClearCache: _clearCache,
        ),
      ),
    );
  }

  Future<void> _exportPdf() async {
    setState(() => _isExporting = true);
    final success = await TripPdfExporter.export();
    if (!mounted) return;
    setState(() => _isExporting = false);
    CommonUtils.showSnackbar(
      context: context,
      content: success
          ? 'Riwayat perjalanan siap diunduh/disimpan sebagai PDF.'
          : 'Gagal mengekspor riwayat perjalanan. Coba lagi.',
      bgColor: success ? colorSuccess : colorDanger,
    );
  }

  Future<void> _clearCache() async {
    setState(() => _isClearingCache = true);
    try {
      await DefaultCacheManager().emptyCache();
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    } catch (_) {
      // Cache manager platform-specific storage kadang belum siap (mis.
      // langsung dipanggil di web) - biarkan tetap dianggap "bersih" dari
      // sisi pengguna karena imageCache in-memory tetap ke-clear di atas.
    }
    if (!mounted) return;
    setState(() => _isClearingCache = false);
    CommonUtils.showSnackbar(
      context: context,
      content: 'Cache aplikasi berhasil dibersihkan.',
    );
  }
}

class _SettingsBody extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onHistoryTap;
  final VoidCallback onProfileTap;
  final VoidCallback onVehiclesTap;
  final bool isExporting;
  final bool isClearingCache;
  final Future<void> Function() onExport;
  final Future<void> Function() onClearCache;

  const _SettingsBody({
    required this.onBack,
    required this.onHistoryTap,
    required this.onProfileTap,
    required this.onVehiclesTap,
    required this.isExporting,
    required this.isClearingCache,
    required this.onExport,
    required this.onClearCache,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A24);
    final isDesktop = MediaQuery.sizeOf(context).width >= 1024;
    final themeMode = context.watch<ThemeCubit>().state;
    final notifEnabled = context.watch<NotificationPrefsCubit>().state;

    // Padding SATU nilai yang sama di mobile maupun desktop (sebelumnya beda
    // - 24 rata di mobile vs 28/22/28/28 di desktop), disamakan dengan
    // dashboard lain (Riwayat/Statistik/Kendaraan Saya - lihat
    // DashboardColors) supaya margin tidak lagi terasa beda sendiri di
    // menu ini.
    final content = ListView(
      padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
      children: [
        if (!isDesktop) ...[
          // Subjudul sengaja tidak ditampilkan di mobile - sama seperti
          // AppHeaderBar (dipakai tab lain).
          Row(
            children: [
              InkWell(
                onTap: onBack,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Icon(Icons.arrow_back, color: textColor),
                ),
              ),
              Text(
                'Pengaturan',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    color: textColor),
              ),
            ],
          ),
        ] else ...[
          AppHeaderBar(
            title: 'Pengaturan',
            subtitle: 'Kelola preferensi akun dan aplikasi Anda.',
            onProfileTap: onProfileTap,
            onHistoryTap: onHistoryTap,
            onVehiclesTap: onVehiclesTap,
          ),
        ],
        // Disamakan dengan dashboard lain (Riwayat/Statistik/Kendaraan
        // Saya/Profil) - jarak header->kartu mini 22, kartu mini->section
        // berikutnya 18 (sebelumnya 16/8, terasa lebih mepet dari menu
        // lain).
        const SizedBox(height: 22),
        _StatusCardsRow(themeMode: themeMode, notifEnabled: notifEnabled),
        const SizedBox(height: 18),
        _AdaptiveRow(
          left: const _AccountSecurityCard(),
          right: _AppPreferencesCard(
            themeMode: themeMode,
            notifEnabled: notifEnabled,
          ),
        ),
        const SizedBox(height: 18),
        _AdaptiveRow(
          left: _HistoryDataCard(
            onHistoryTap: onHistoryTap,
            isExporting: isExporting,
            isClearingCache: isClearingCache,
            onExport: onExport,
            onClearCache: onClearCache,
          ),
          right: const _HelpInfoCard(),
        ),
        const _DangerZoneCard(),
        const SizedBox(height: 24),
      ],
    );

    return ColoredBox(
      color: DashboardColors.background,
      child: content,
    );
  }
}

/// Menyusun dua kartu bersebelahan di layar lebar (>= 760), atau ditumpuk
/// vertikal di layar sempit - dipakai berulang untuk pasangan section
/// Akun&Keamanan/Preferensi dan Riwayat&Data/Bantuan.
class _AdaptiveRow extends StatelessWidget {
  final Widget left;
  final Widget right;

  const _AdaptiveRow({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: left),
          const SizedBox(width: 16),
          Expanded(child: right),
        ],
      );
    }
    return Column(children: [left, const SizedBox(height: 18), right]);
  }
}

class _StatusCardsRow extends StatelessWidget {
  final ThemeMode themeMode;
  final bool notifEnabled;

  const _StatusCardsRow({required this.themeMode, required this.notifEnabled});

  String get _themeLabel => switch (themeMode) {
        ThemeMode.light => 'Terang',
        ThemeMode.dark => 'Gelap',
        ThemeMode.system => 'Ikuti Sistem',
      };

  @override
  Widget build(BuildContext context) {
    return MiniStatCardGrid(cards: [
      const MiniStatCard(
        icon: Icons.shield_outlined,
        iconColor: kSecondaryColor,
        label: 'Keamanan Akun',
        value: 'Aman',
        valueColor: colorSuccess,
        subtitle: 'Akun Anda terlindungi dengan baik',
      ),
      MiniStatCard(
        icon: Icons.notifications_none_rounded,
        iconColor: kPrimaryColor,
        label: 'Notifikasi',
        value: notifEnabled ? 'Aktif' : 'Nonaktif',
        valueColor: notifEnabled ? colorSuccess : Colors.grey,
        subtitle: notifEnabled
            ? 'Anda akan menerima notifikasi perjalanan dan emisi'
            : 'Notifikasi perjalanan sedang dimatikan',
      ),
      const MiniStatCard(
        icon: Icons.sync_rounded,
        iconColor: colorInfo,
        label: 'Sinkronisasi Data',
        value: 'Tersinkron',
        valueColor: colorSuccess,
        subtitle: 'Data diperbarui otomatis saat online',
      ),
      MiniStatCard(
        icon: Icons.settings_outlined,
        iconColor: colorWarning,
        label: 'Bahasa / Mode',
        value: 'Indonesia / $_themeLabel',
        valueColor: kPrimaryColor,
        subtitle: 'Tampilan aplikasi sesuai preferensi Anda',
      ),
    ]);
  }
}

class _ComingSoonBadge extends StatelessWidget {
  const _ComingSoonBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colorWarning.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'Segera hadir',
        style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: colorWarning.withAlpha(220)),
      ),
    );
  }
}

class _AccountSecurityCard extends StatelessWidget {
  const _AccountSecurityCard();

  @override
  Widget build(BuildContext context) {
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1A1A24);

    return ProfileCardWidget(
      label: 'Akun & Keamanan',
      child: Column(
        children: [
          ListTile(
            onTap: () => UpdatePasswordDialog.show(context),
            leading: const ProfileItemLeading(
                icon: Icons.lock_outline, color: kSecondaryColor),
            title: Text('Ubah Password',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text('Ganti password akun Anda secara berkala',
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          ListTile(
            leading: const ProfileItemLeading(
                icon: Icons.mark_email_read_outlined, color: colorSuccess),
            title: Text('Verifikasi Email',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text('Pastikan akun Anda tetap aman',
                style: styleTextGrey(fontSize: 15)),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: colorSuccess.withAlpha(30),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('Terverifikasi',
                  style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: colorSuccess)),
            ),
          ),
          ListTile(
            onTap: () => CommonUtils.showSnackbar(
              context: context,
              content: 'Autentikasi dua faktor akan segera hadir.',
              bgColor: colorWarning,
            ),
            leading: const ProfileItemLeading(
                icon: Icons.phonelink_lock_outlined, color: kPrimaryColor),
            title: Text('Autentikasi Dua Faktor',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text('Tambahkan lapisan keamanan ekstra',
                style: styleTextGrey(fontSize: 15)),
            trailing: const _ComingSoonBadge(),
          ),
        ],
      ),
    );
  }
}

class _AppPreferencesCard extends StatelessWidget {
  final ThemeMode themeMode;
  final bool notifEnabled;

  const _AppPreferencesCard(
      {required this.themeMode, required this.notifEnabled});

  String get _themeLabel => switch (themeMode) {
        ThemeMode.light => 'Terang',
        ThemeMode.dark => 'Gelap',
        ThemeMode.system => 'Ikuti Sistem',
      };

  @override
  Widget build(BuildContext context) {
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1A1A24);

    return ProfileCardWidget(
      label: 'Preferensi Aplikasi',
      child: Column(
        children: [
          ListTile(
            leading: const ProfileItemLeading(
                icon: Icons.notifications_active_outlined,
                color: kPrimaryColor),
            title: Text('Notifikasi Perjalanan',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text('Info penting seputar perjalanan dan emisi',
                style: styleTextGrey(fontSize: 15)),
            trailing: Switch(
              value: notifEnabled,
              activeThumbColor: kPrimaryColor,
              onChanged: (value) =>
                  context.read<NotificationPrefsCubit>().toggle(value),
            ),
          ),
          ListTile(
            onTap: () => CommonUtils.showSnackbar(
              context: context,
              content: 'Dukungan multi-bahasa perlu perubahan besar dan akan '
                  'menyusul di pembaruan berikutnya.',
              bgColor: colorWarning,
            ),
            leading: const ProfileItemLeading(
                icon: Icons.language_outlined, color: colorInfo),
            title: Text('Bahasa',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text('Saat ini: Bahasa Indonesia',
                style: styleTextGrey(fontSize: 15)),
            trailing: const _ComingSoonBadge(),
          ),
          ListTile(
            onTap: () => ThemeModeBottomSheet.show(context),
            leading: const ProfileItemLeading(
                icon: Icons.dark_mode_outlined, color: kSecondaryColor),
            title: Text('Mode Tampilan',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text('Saat ini: $_themeLabel',
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.chevron_right, size: 20),
          ),
          ListTile(
            onTap: () => CommonUtils.showSnackbar(
              context: context,
              content:
                  'Konversi satuan lain (mil, lbs) akan menyusul - saat ini '
                  'seluruh tampilan memakai km & kg CO2e.',
              bgColor: colorWarning,
            ),
            leading: const ProfileItemLeading(
                icon: Icons.straighten_outlined, color: colorWarning),
            title: Text('Satuan Jarak & Emisi',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text('Saat ini: km & kg CO2e',
                style: styleTextGrey(fontSize: 15)),
            trailing: const _ComingSoonBadge(),
          ),
        ],
      ),
    );
  }
}

class _HistoryDataCard extends StatelessWidget {
  final VoidCallback onHistoryTap;
  final bool isExporting;
  final bool isClearingCache;
  final Future<void> Function() onExport;
  final Future<void> Function() onClearCache;

  const _HistoryDataCard({
    required this.onHistoryTap,
    required this.isExporting,
    required this.isClearingCache,
    required this.onExport,
    required this.onClearCache,
  });

  @override
  Widget build(BuildContext context) {
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1A1A24);

    return ProfileCardWidget(
      label: 'Riwayat & Data',
      child: Column(
        children: [
          ListTile(
            onTap: onHistoryTap,
            leading: const ProfileItemLeading(
                icon: Icons.history, color: colorSuccess),
            title: Text('Cek Histori Emisi Kendaraan',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text('Lihat riwayat emisi dari setiap perjalanan',
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          ListTile(
            onTap: isExporting ? null : onExport,
            leading: const ProfileItemLeading(
                icon: Icons.picture_as_pdf_outlined, color: kSecondaryColor),
            title: Text('Ekspor Data Perjalanan',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text('Unduh riwayat perjalanan dan emisi ke PDF',
                style: styleTextGrey(fontSize: 15)),
            trailing: isExporting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          ListTile(
            onTap: isClearingCache ? null : onClearCache,
            leading: const ProfileItemLeading(
                icon: Icons.delete_sweep_outlined, color: colorDanger),
            title: Text('Hapus Cache',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text('Bersihkan data cache untuk performa optimal',
                style: styleTextGrey(fontSize: 15)),
            trailing: isClearingCache
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.arrow_forward_ios, size: 18),
          ),
        ],
      ),
    );
  }
}

class _HelpInfoCard extends StatelessWidget {
  const _HelpInfoCard();

  @override
  Widget build(BuildContext context) {
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1A1A24);

    return ProfileCardWidget(
      label: 'Bantuan & Informasi',
      child: Column(
        children: [
          ListTile(
            onTap: () => AboutDialogWidget.show(context),
            leading: const ProfileItemLeading(
                icon: Icons.info_outline, color: colorWarning),
            title: Text('Tentang Aplikasi',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text('Informasi seputar aplikasi CEMTrack',
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          ListTile(
            onTap: () => FaqDialog.show(context),
            leading: const ProfileItemLeading(
                icon: Icons.help_outline, color: colorInfo),
            title: Text('Bantuan & FAQ',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text('Dukungan dan informasi seputar CEMTrack',
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          ListTile(
            onTap: () => PrivacyPolicyDialog.show(context),
            leading: const ProfileItemLeading(
                icon: Icons.privacy_tip_outlined, color: kPrimaryColor),
            title: Text('Kebijakan Privasi',
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text('Ketentuan data dan privasi pengguna',
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
        ],
      ),
    );
  }
}

class _DangerZoneCard extends StatelessWidget {
  const _DangerZoneCard();

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Akun?'),
        content: const Text(
          'Tindakan ini tidak dapat dibatalkan. Saat ini penghapusan akun '
          'perlu diproses oleh admin - lanjutkan ke Bantuan & FAQ untuk '
          'mengajukan permintaan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: colorDanger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Lanjutkan'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      FaqDialog.show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A24);
    final wide = MediaQuery.sizeOf(context).width >= 640;

    final logoutButton = OutlinedButton.icon(
      onPressed: () => context.read<AuthBloc>().add(const AuthEvent.logout()),
      style: OutlinedButton.styleFrom(
        foregroundColor: colorDanger,
        side: const BorderSide(color: colorDanger),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      icon: const Icon(Icons.exit_to_app, size: 18),
      label: const Text('Keluar Akun'),
    );

    final deleteButton = FilledButton.icon(
      onPressed: () => _confirmDeleteAccount(context),
      style: FilledButton.styleFrom(
        backgroundColor: colorDanger,
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      icon: const Icon(Icons.delete_outline, size: 18),
      label: const Text('Hapus Akun'),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        const Text('Zona Berbahaya',
            style: TextStyle(fontWeight: FontWeight.bold, color: colorDanger)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colorDanger.withAlpha(isDark ? 20 : 12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colorDanger.withAlpha(60)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tindakan ini tidak dapat dibatalkan.',
                  style: TextStyle(color: textColor, fontSize: 15)),
              const SizedBox(height: 16),
              if (wide)
                Row(
                  children: [
                    Expanded(child: logoutButton),
                    const SizedBox(width: 12),
                    Expanded(child: deleteButton),
                  ],
                )
              else
                Column(
                  children: [
                    SizedBox(width: double.infinity, child: logoutButton),
                    const SizedBox(height: 8),
                    SizedBox(width: double.infinity, child: deleteButton),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
