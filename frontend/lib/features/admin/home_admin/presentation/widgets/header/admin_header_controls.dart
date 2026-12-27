import 'dart:convert';

import 'package:smart_emission_tracker/core/settings/notification_prefs_cubit.dart';
import 'package:smart_emission_tracker/core/widgets/header_quick_preferences.dart';
import 'package:smart_emission_tracker/core/widgets/header_dropdown.dart';
import 'package:smart_emission_tracker/core/widgets/header_panels.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/features/faq/presentation/faq_dialog.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../bloc/home_admin_bloc.dart';
import '../../bloc/home_admin_event.dart';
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

  /// Pilihan periode hanya di halaman yang angkanya mengikuti pilihan itu.
  final bool showPeriod;

  /// Chip profil diringkas jadi lingkaran polos (tanpa nama+peran) di layar
  /// sempit - kombinasi dropdown periode+lonceng+avatar+teks nama
  /// sebelumnya overflow di HP sempit (mis. 375-390px). Sama seperti
  /// [ProfileHeaderButton.compact] di sisi User.
  final bool compact;

  const AdminHeaderTrailing({
    super.key,
    this.onPeriodChanged,
    this.showPeriod = false,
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
        if (showPeriod && !compact) ...[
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

    return AppSelect<String>(
      options: {
        for (final value in _periodValues) value: _periodLabel(l10n, value),
      },
      selected: selectedPeriod,
      onChanged: (value) => _select(context, value),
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
              panelWidth: 360,
              childBuilder: (context) => HeaderBell(unread: unreadCount),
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
    final controller = sl<AdminNotificationDismissController>();

    return ValueListenableBuilder<Set<String>>(
      valueListenable: controller,
      builder: (context, dismissed, _) {
        bool isUnread(AdminActivityItem item) =>
            !dismissed.contains(item.dismissSignature);

        return HeaderNotificationPanel(
          emptyText: l10n.adminNoSignificantChanges,
          onMarkAllRead: items.any(isUnread)
              ? () => controller
                  .markAllRead(items.map((i) => i.dismissSignature))
              : null,
          onOpenAll: () {
            onClose();
            context.go(Routes.adminNotifications);
          },
          rows: [
            for (final item in items)
              HeaderNotificationRow(
                title: item.title,
                detail: item.subtitle,
                trailing: item.trailing,
                unread: isUnread(item),
                onTap: () => _openItem(context, item),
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
              ThemeCubit.isDarkActive ? const Color(0xFF171C19) : Colors.white,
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
    // Diambil dari context tombol ini (keturunan asli BlocProvider<AuthBloc>
    // milik route /admin/home), bukan dari context panel: panel dirender
    // lewat OverlayEntry di luar provider itu, sehingga context.read di sana
    // melempar ProviderNotFoundError.
    final authBloc = context.read<AuthBloc>();
    final rootContext = context;

    return AccountButton(
      user: _user,
      fallbackName: 'Admin',
      role: _roleLabel,
      compact: widget.compact,
      onLogout: () => authBloc.add(const AuthEvent.logout()),
      entries: (context, close) {
        AccountMenuEntry go(IconData icon, String label, VoidCallback action) =>
            AccountMenuEntry(icon, label, () {
              close();
              action();
            });
        AccountMenuEntry tab(IconData icon, String label, int index) => go(
              icon,
              label,
              () => rootContext.go(Routes.adminHome, extra: index),
            );
        return [
          tab(Icons.person_outline_rounded, l10n.profileMyProfile, 4),
          go(
            Icons.edit_outlined,
            l10n.profileEditProfileButton,
            () => _editProfile(rootContext),
          ),
          tab(Icons.shield_outlined, l10n.navKeamananAkses, 5),
          tab(Icons.settings_outlined, l10n.navPengaturan, 6),
          go(
            Icons.help_outline_rounded,
            l10n.settingsFaq,
            () => FaqDialog.show(rootContext),
          ),
        ];
      },
    );
  }
}
