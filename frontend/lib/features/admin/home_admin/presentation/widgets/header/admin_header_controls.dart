import 'dart:convert';

import 'package:smart_emission_tracker/core/settings/notification_prefs_cubit.dart';
import 'package:smart_emission_tracker/core/widgets/header_quick_preferences.dart';
import 'package:smart_emission_tracker/core/widgets/header_dropdown.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/features/faq/presentation/faq_dialog.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../bloc/home_admin_bloc.dart';
import '../../bloc/home_admin_event.dart';
import '../../dashboard_colors.dart';
import '../dashboard/recent_activity_widget.dart';
import '../profile/presentation/bloc/admin_profile_bloc.dart';
import '../profile/presentation/widgets/edit_profile_widget.dart';
import 'admin_notification_dismiss_controller.dart';

/// Tiga kontrol pojok kanan atas (dropdown periode, lonceng notifikasi,
/// chip profil) yang SEHARUSNYA identik di setiap halaman admin (Dashboard,
/// Manajemen User, Kendaraan, Laporan AI) - sebelumnya cuma ada di Dashboard
/// dan gayanya beda-beda setiap tempat dipakai ulang secara manual. Dengan
/// satu widget gabungan ini, keempat halaman otomatis konsisten (font,
/// ukuran ikon, margin) karena benar-benar memakai instance yang sama,
/// bukan disalin-tempel.
class AdminHeaderTrailing extends StatelessWidget {
  /// Dipanggil SETELAH periode berubah, di luar refresh dashboard yang
  /// sudah otomatis - dipakai halaman Manajemen User/Kendaraan untuk ikut
  /// menarik ulang data mereka sendiri yang terkena filter periode.
  final VoidCallback? onPeriodChanged;

  /// Chip profil diringkas jadi lingkaran polos (tanpa nama+peran) di layar
  /// sempit - kombinasi dropdown periode+lonceng+avatar+teks nama
  /// sebelumnya overflow di HP sempit (mis. 375-390px). Sama seperti
  /// [ProfileHeaderButton.compact] di sisi User.
  final bool compact;

  const AdminHeaderTrailing({
    super.key,
    this.onPeriodChanged,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Dropdown periode dilepas sepenuhnya di layar sempit (bukan cuma
        // diringkas jadi ikon) atas permintaan langsung - baris kanan atas
        // di HP cukup lonceng+avatar saja, sama seperti header sisi User.
        if (!compact) ...[
          AdminPeriodDropdown(onChanged: onPeriodChanged),
          const SizedBox(width: 12),
        ],
        const AdminNotificationBell(),
        SizedBox(width: compact ? 2 : 4),
        HeaderThemeModeButton(compact: compact),
        SizedBox(width: compact ? 2 : 4),
        HeaderLanguageButton(compact: compact),
        SizedBox(width: compact ? 8 : 10),
        AdminProfileChip(compact: compact),
      ],
    );
  }
}

class AdminPeriodDropdown extends StatelessWidget {
  final VoidCallback? onChanged;

  const AdminPeriodDropdown({super.key, this.onChanged});

  static const _periodValues = ['weekly', 'monthly', 'yearly'];

  String _periodLabel(AppLocalizations l10n, String value) => switch (value) {
        'weekly' => l10n.adminPeriodLast7Days,
        'monthly' => l10n.statisticsPeriodMonthly,
        'yearly' => l10n.statisticsPeriodYearly,
        _ => value,
      };

  void _select(BuildContext context, String value) {
    context.read<HomeAdminBloc>().add(
          HomeAdminEvent.changePeriod(period: value),
        );
    context.read<HomeAdminBloc>().add(
          const HomeAdminEvent.getDashboardData(),
        );
    onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selectedPeriod =
        context.select((HomeAdminBloc bloc) => bloc.state.selectedPeriod);

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: DashboardColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedPeriod,
          padding: EdgeInsets.zero,
          isDense: true,
          icon: const Icon(Icons.keyboard_arrow_down, size: 18),
          style: TextStyle(fontSize: 13, color: DashboardColors.textPrimary),
          items: _periodValues
              .map((value) => DropdownMenuItem<String>(
                    value: value,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.calendar_today_outlined,
                            size: 14, color: DashboardColors.textSecondary),
                        const SizedBox(width: 6),
                        Text(_periodLabel(l10n, value)),
                      ],
                    ),
                  ))
              .toList(),
          onChanged: (value) {
            if (value == null) return;
            _select(context, value);
          },
        ),
      ),
    );
  }
}

/// Lonceng notifikasi berisi ringkasan tren asli (bukan data dummy) yang
/// sudah pernah diambil untuk kartu ringkasan Dashboard (summaryCards +
/// summaryTrends) - dipakai ulang di sini sebagai isi notifikasi, jadi
/// tidak ada satupun angka yang dikarang.
///
/// Status "sudah dibaca" dibaca dari [AdminNotificationDismissController]
/// (singleton bersama, bukan State lokal widget ini) - supaya "Tandai
/// semua sudah dibaca" di satu tab langsung terlihat di lonceng tab admin
/// lain juga (Dashboard/Manajemen User/Kendaraan/Laporan AI semuanya tetap
/// hidup bersamaan di IndexedStack), tanpa perlu hard refresh.
///
/// Badge disembunyikan total kalau toggle "Notifikasi Sistem" di Pengaturan
/// dimatikan (dibaca lewat StreamBuilder ke [NotificationPrefsCubit], BUKAN
/// context.watch - widget ini dirender di header SETIAP tab admin, bukan
/// cuma di dalam AdminSettingsWidget yang menyediakan BlocProvider-nya)
/// - sama seperti NotificationBadgeController di sisi User, supaya toggle
/// itu benar-benar berefek, bukan cuma dekorasi.
class AdminNotificationBell extends StatelessWidget {
  const AdminNotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dashboardData =
        context.select((HomeAdminBloc bloc) => bloc.state.dashboardData);
    final mutedColor =
        ThemeCubit.isDarkActive ? Colors.white60 : const Color(0xFF71809D);

    final items = buildAdminActivityItems(l10n, dashboardData);
    final notifPrefsCubit = sl<NotificationPrefsCubit>();

    return StreamBuilder<bool>(
      stream: notifPrefsCubit.stream,
      initialData: notifPrefsCubit.state,
      builder: (context, notifPrefsSnapshot) {
        final notifEnabled = notifPrefsSnapshot.data ?? true;

        return ValueListenableBuilder<Set<String>>(
          valueListenable: sl<AdminNotificationDismissController>(),
          builder: (context, dismissed, _) {
            final unreadCount = notifEnabled
                ? items
                    .where((i) => !dismissed.contains(i.dismissSignature))
                    .length
                : 0;

            return HeaderDropdownTrigger(
              panelWidth: 340,
              childBuilder: (context) => SizedBox(
                width: 42,
                height: 42,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Center(
                      child: Icon(Icons.notifications_none_rounded,
                          color: mutedColor, size: 23),
                    ),
                    if (unreadCount > 0)
                      Positioned(
                        right: 2,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          constraints:
                              const BoxConstraints(minWidth: 16, minHeight: 16),
                          decoration: const BoxDecoration(
                            color: colorDanger,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            unreadCount > 9 ? '9+' : '$unreadCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              panelBuilder: (context, close) => HeaderDropdownPanel(
                child: _NotificationPanelBody(items: items, onClose: close),
              ),
            );
          },
        );
      },
    );
  }
}

/// Isi panel lonceng - gayanya disamakan dengan panel notifikasi sisi User
/// (judul "Notifikasi", baris ikon-lingkaran + judul/subjudul + label kanan,
/// pintasan "Lihat Semua" di bawah). Satu-satunya beda ASLI (bukan cuma
/// gaya) adalah sumber datanya: sisi User punya tabel notifikasi per
/// kejadian dengan jam pastinya, sisi admin di sini memakai tren ringkasan
/// periode berjalan (tidak ada tabel audit-log kejadian di backend) - lihat
/// [buildAdminActivityItems]. Karena itu tidak ada status "sudah/belum
/// dibaca" yang bisa ditandai sungguhan.
///
/// Membungkus isinya sendiri dengan ValueListenableBuilder ke
/// [AdminNotificationDismissController] (bukan menerima `dismissed` sebagai
/// parameter tetap) - panel ini dirender lewat OverlayEntry yang dibuat
/// SEKALI saat dibuka, jadi kalau cuma menerima nilai tetap, menekan
/// "Tandai semua sudah dibaca" di dalamnya tidak akan pernah terlihat
/// berubah di panel yang sedang terbuka itu sendiri.
class _NotificationPanelBody extends StatelessWidget {
  final List<AdminActivityItem> items;
  final VoidCallback onClose;

  const _NotificationPanelBody({
    required this.items,
    required this.onClose,
  });

  void _openItem(BuildContext context, AdminActivityItem item) {
    sl<AdminNotificationDismissController>()
        .markAllRead([item.dismissSignature]);
    onClose();
    context.go(Routes.adminHome, extra: item.destinationTab);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF102044);
    final mutedColor = isDark ? Colors.white60 : const Color(0xFF71809D);

    return ValueListenableBuilder<Set<String>>(
      valueListenable: sl<AdminNotificationDismissController>(),
      builder: (context, dismissed, _) {
        bool isUnread(AdminActivityItem item) =>
            !dismissed.contains(item.dismissSignature);
        final hasUnread = items.any(isUnread);

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.adminNotificationsTitle,
                      style: TextStyle(
                          color: textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w800),
                    ),
                  ),
                  TextButton(
                    onPressed: hasUnread
                        ? () => sl<AdminNotificationDismissController>()
                            .markAllRead(items.map((i) => i.dismissSignature))
                        : null,
                    child: Text(l10n.adminMarkAllRead,
                        style: const TextStyle(fontSize: 11)),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: mutedColor.withAlpha(40)),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    l10n.adminNoSignificantChanges,
                    style: TextStyle(color: mutedColor, fontSize: 12),
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final unread = isUnread(item);
                    return InkWell(
                      onTap: () => _openItem(context, item),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (unread)
                              Container(
                                width: 7,
                                height: 7,
                                margin: const EdgeInsets.only(top: 5, right: 8),
                                decoration: const BoxDecoration(
                                  color: colorDanger,
                                  shape: BoxShape.circle,
                                ),
                              )
                            else
                              const SizedBox(width: 15),
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: item.color.withAlpha(24),
                                shape: BoxShape.circle,
                              ),
                              child:
                                  Icon(item.icon, size: 15, color: item.color),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.title,
                                      style: TextStyle(
                                          color: textColor,
                                          fontSize: 12,
                                          fontWeight: unread
                                              ? FontWeight.w700
                                              : FontWeight.w500)),
                                  const SizedBox(height: 2),
                                  Text(item.subtitle,
                                      style: TextStyle(
                                          color: mutedColor, fontSize: 11)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(item.trailing,
                                style:
                                    TextStyle(color: mutedColor, fontSize: 10)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            Divider(height: 1, color: mutedColor.withAlpha(40)),
            TextButton(
              onPressed: () {
                onClose();
                context.go(Routes.adminNotifications);
              },
              child: Text(l10n.adminViewAllNotifications),
            ),
          ],
        );
      },
    );
  }
}

/// Chip profil admin di header - avatar, nama, peran, plus dropdown "Profil
/// Saya"/"Keluar Akun". Sengaja jauh lebih ringkas dibanding
/// [ProfileHeaderButton] milik sisi User (tanpa statistik perjalanan/
/// kendaraan pribadi) karena akun admin tidak punya riwayat pengukuran
/// emisi pribadi yang relevan ditampilkan di sini.
class AdminProfileChip extends StatefulWidget {
  /// Kalau true, tombol trigger di header cuma menampilkan avatar bulat
  /// tanpa nama/peran di sebelahnya - dipakai [AdminHeaderTrailing] di
  /// layar sempit supaya tidak ikut menyumbang overflow bareng dropdown
  /// periode+lonceng. Panel dropdown yang terbuka tetap menampilkan nama
  /// lengkap seperti biasa.
  final bool compact;

  const AdminProfileChip({super.key, this.compact = false});

  @override
  State<AdminProfileChip> createState() => _AdminProfileChipState();
}

class _AdminProfileChipState extends State<AdminProfileChip> {
  UserEntity? _user;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final saved = await CommonUtils.readFromSecureStorage(
        key: CommonConstants.userData,
      );
      if (saved.isEmpty) return;
      final model = UserModel.fromJson(jsonDecode(saved));
      if (mounted) setState(() => _user = model.toEntity());
    } catch (_) {
      // Chip tetap tampil dengan placeholder generik kalau data tersimpan
      // gagal dibaca - avatar/nama bukan hal kritis untuk fungsi halaman.
    }
  }

  String get _roleLabel => switch (_user?.role) {
        'superadmin' => 'Superadmin',
        'admin' => 'Administrator',
        _ => 'Administrator',
      };

  Future<void> _editProfile(BuildContext context) async {
    try {
      final saved = await CommonUtils.readFromSecureStorage(
        key: CommonConstants.userData,
      );
      final userModel = UserModel.fromJson(jsonDecode(saved));
      if (!context.mounted) return;
      await showDialog(
        context: context,
        builder: (_) => Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor:
              ThemeCubit.isDarkActive ? const Color(0xFF14162A) : Colors.white,
          // sl<AdminProfileBloc>() (bukan context.read) - panel dropdown ini
          // dirender lewat OverlayEntry (lihat HeaderDropdownTrigger), yang
          // Element tree-nya BUKAN keturunan BlocProvider<AdminProfileBloc>
          // milik route /admin/home walau tampak begitu secara visual -
          // context.read di sini selalu melempar ProviderNotFoundError.
          // AdminProfileBloc didaftarkan sebagai registerFactory di GetIt
          // (instance baru tiap dipanggil, sama seperti route-nya sendiri
          // memanggil sl() untuk BlocProvider-nya), jadi mengambil langsung
          // dari sl() di sini perilakunya identik, cuma tidak terikat posisi
          // di widget tree.
          // Tanpa batas ini, Row(Batal, Simpan) di dalam EditProfileWidget
          // (dua Expanded) melebar mengikuti constraint LONGGAR bawaan
          // Dialog, jadi popupnya bisa selebar hampir seluruh layar desktop
          // - sama seperti perbaikan ConfirmationDialogWidget.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: BlocProvider.value(
              value: sl<AdminProfileBloc>(),
              child: EditProfileWidget(user: userModel),
            ),
          ),
        ),
      );
      _loadUser();
    } catch (_) {
      // Data tersimpan rusak - biarkan pengguna membuka "Lihat Profil"
      // penuh yang sudah punya penanganan error sendiri.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF102044);
    final mutedColor =
        ThemeCubit.isDarkActive ? Colors.white60 : const Color(0xFF71809D);
    final dashboardData =
        context.select((HomeAdminBloc bloc) => bloc.state.dashboardData);
    // Diambil dari context BUKAN-overlay ini (keturunan asli
    // BlocProvider<AuthBloc> milik route /admin/home) supaya event logout
    // sampai ke instance AuthBloc yang sama yang didengarkan
    // BlocListener<AuthBloc> di HomeAdminScreen - context di dalam
    // panelBuilder di bawah (dirender lewat OverlayEntry) BUKAN keturunan
    // BlocProvider itu walau tampak begitu secara visual, jadi
    // context.read<AuthBloc>() di sana selalu melempar ProviderNotFoundError
    // (tombol Keluar Akun terlihat tidak melakukan apa-apa).
    final authBloc = context.read<AuthBloc>();

    return HeaderDropdownTrigger(
      panelWidth: 300,
      childBuilder: (context) => Padding(
        padding: const EdgeInsets.all(5),
        child: widget.compact
            ? _Avatar(user: _user, radius: 19)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Avatar(user: _user, radius: 19),
                  const SizedBox(width: 9),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _user?.name ?? 'Admin',
                        style: TextStyle(
                            color: textColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w700),
                      ),
                      Text(_roleLabel,
                          style: TextStyle(color: mutedColor, fontSize: 12)),
                    ],
                  ),
                ],
              ),
      ),
      panelBuilder: (context, close) => HeaderDropdownPanel(
        // Isi panel ini TETAP (avatar, tombol, statistik, menu singkat) -
        // bukan daftar yang wajar discroll seperti notifikasi, jadi
        // maxHeight dilonggarkan supaya tidak pernah kepotong/perlu
        // digulir, "flat" apa adanya seperti yang diminta.
        maxHeight: 640,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Avatar(user: _user, radius: 26),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _user?.name ?? 'Admin',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: textColor,
                              fontSize: 17,
                              fontWeight: FontWeight.w800),
                        ),
                        Text(_roleLabel,
                            style: TextStyle(color: mutedColor, fontSize: 13)),
                        if (_user?.email != null)
                          Text(
                            _user!.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: mutedColor, fontSize: 12),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_user?.isActive ?? true)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: colorSuccess.withAlpha(20),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.circle, size: 7, color: colorSuccess),
                      const SizedBox(width: 5),
                      Text(l10n.profileAccountActive,
                          style: const TextStyle(
                              color: colorSuccess,
                              fontSize: 12,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        close();
                        context.go(Routes.adminHome, extra: 4);
                      },
                      child: Text(l10n.profileViewProfile,
                          style: const TextStyle(fontSize: 14)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        close();
                        _editProfile(context);
                      },
                      child: Text(l10n.profileEditProfileButton,
                          style: const TextStyle(fontSize: 14)),
                    ),
                  ),
                ],
              ),
              if (dashboardData != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: kPrimaryColor.withAlpha(8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _StatItem(
                          icon: Icons.people_alt_rounded,
                          label: l10n.adminTotalUsers,
                          value:
                              '${(dashboardData.summaryCards['total_user'] ?? 0).toInt()}',
                        ),
                      ),
                      Container(
                          width: 1,
                          height: 30,
                          color: mutedColor.withAlpha(60)),
                      Expanded(
                        child: _StatItem(
                          icon: Icons.directions_car_filled_rounded,
                          label: l10n.adminTotalVehicles,
                          value:
                              '${(dashboardData.summaryCards['total_vehicle'] ?? 0).toInt()}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 6),
              _MenuTile(
                icon: Icons.person_outline_rounded,
                label: l10n.profileMyProfile,
                onTap: () {
                  close();
                  context.go(Routes.adminHome, extra: 4);
                },
              ),
              _MenuTile(
                icon: Icons.people_outline_rounded,
                label: l10n.adminUsersTitle,
                onTap: () {
                  close();
                  context.go(Routes.adminHome, extra: 1);
                },
              ),
              _MenuTile(
                icon: Icons.directions_car_filled_outlined,
                label: l10n.adminVehiclesTitle,
                onTap: () {
                  close();
                  context.go(Routes.adminHome, extra: 2);
                },
              ),
              _MenuTile(
                icon: Icons.analytics_outlined,
                label: l10n.adminReportTitle,
                onTap: () {
                  close();
                  context.go(Routes.adminHome, extra: 3);
                },
              ),
              _MenuTile(
                icon: Icons.shield_outlined,
                label: l10n.navKeamananAkses,
                onTap: () {
                  close();
                  context.go(Routes.adminHome, extra: 5);
                },
              ),
              _MenuTile(
                icon: Icons.settings_outlined,
                label: l10n.navPengaturan,
                onTap: () {
                  close();
                  context.go(Routes.adminHome, extra: 6);
                },
              ),
              _MenuTile(
                icon: Icons.help_outline_rounded,
                label: l10n.settingsFaq,
                onTap: () {
                  close();
                  FaqDialog.show(context);
                },
              ),
              const Divider(height: 18),
              _MenuTile(
                icon: Icons.logout_rounded,
                label: l10n.settingsLogout,
                color: colorDanger,
                onTap: () {
                  close();
                  authBloc.add(const AuthEvent.logout());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final UserEntity? user;
  final double radius;

  const _Avatar({required this.user, required this.radius});

  @override
  Widget build(BuildContext context) {
    final photo = NetworkConsts.resolveStorageUrl(user?.imageUrl);
    if (photo != null) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: kPrimaryColor.withAlpha(25),
        child: ClipOval(
          child: WidgetNetworkImage(
            imageUrl: photo,
            width: radius * 2,
            height: radius * 2,
          ),
        ),
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: kPrimaryColor.withAlpha(25),
      child: Icon(Icons.person_rounded, color: kPrimaryColor, size: radius + 2),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF102044);
    final mutedColor =
        ThemeCubit.isDarkActive ? Colors.white60 : const Color(0xFF71809D);
    return Column(
      children: [
        Icon(icon, size: 16, color: kPrimaryColor),
        const SizedBox(height: 3),
        Text(value,
            style: TextStyle(
                color: textColor, fontSize: 15, fontWeight: FontWeight.w800)),
        Text(label,
            textAlign: TextAlign.center,
            style: TextStyle(color: mutedColor, fontSize: 11)),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = color ??
        (ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF102044));
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color ?? kPrimaryColor),
            const SizedBox(width: 12),
            Text(label,
                style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
