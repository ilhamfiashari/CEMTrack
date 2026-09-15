import 'dart:convert';

import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/core/widgets/header_dropdown.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_emission_tracker/features/auth/domain/usecases/logout_usecase.dart';
import 'package:smart_emission_tracker/features/faq/presentation/faq_dialog.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_bloc.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/profile_refresh_controller.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/edit_profile_widget.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/language_bottom_sheet.dart';

/// Avatar profil di header yang membuka panel dropdown (desktop) / bottom
/// sheet (mobile) berisi ringkasan akun, pintasan "Lihat Profil"/"Edit
/// Profil", statistik singkat, dan menu navigasi - menggantikan perilaku
/// lama yang cuma langsung berpindah tab saat avatar ditekan.
class ProfileHeaderButton extends StatefulWidget {
  /// Null di layar yang tidak punya data rekap siap pakai (mis. Pengukuran
  /// Emisi) - baris statistik disembunyikan sepenuhnya saat keduanya null,
  /// alih-alih menampilkan angka nol yang menyesatkan.
  final int? totalTrips;
  final int? vehicleCount;
  final VoidCallback onProfileTap;
  final VoidCallback onHistoryTap;
  final VoidCallback onVehiclesTap;

  /// Kalau true, tombol trigger di header cuma menampilkan avatar bulat
  /// tanpa nama/peran di sebelahnya - dipakai AppHeaderBar di layar sempit
  /// (mobile) supaya tidak ikut menyumbang overflow bareng lonceng notifikasi
  /// (nama+peran teks bisa >100px, tidak muat lagi di HP sempit seperti
  /// 360-375px). Panel dropdown yang terbuka saat disentuh tetap menampilkan
  /// nama lengkap seperti biasa, cuma tombol trigger-nya yang diringkas.
  final bool compact;

  const ProfileHeaderButton({
    super.key,
    this.totalTrips,
    this.vehicleCount,
    required this.onProfileTap,
    required this.onHistoryTap,
    required this.onVehiclesTap,
    this.compact = false,
  });

  @override
  State<ProfileHeaderButton> createState() => _ProfileHeaderButtonState();
}

class _ProfileHeaderButtonState extends State<ProfileHeaderButton> {
  UserEntity? _user;

  @override
  void initState() {
    super.initState();
    _loadUser();
    // Avatar/nama ini sebelumnya cuma dibaca sekali di initState - kalau
    // profil diedit lewat halaman Profil (bukan lewat dropdown avatar ini
    // sendiri), tombol ini tidak pernah tahu ada data baru sampai widget-
    // nya dibuat ulang (mis. hard refresh). Dengarkan sinyal global supaya
    // avatar/nama di header tab mana pun langsung ikut ter-update.
    sl<ProfileRefreshController>().addListener(_loadUser);
  }

  @override
  void dispose() {
    sl<ProfileRefreshController>().removeListener(_loadUser);
    super.dispose();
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
      // Data pengguna opsional untuk tombol ini - kalau gagal dibaca,
      // avatar tetap tampil dengan placeholder generik.
    }
  }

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
          // Batas lebar supaya popup tidak melebar hampir seluruh layar
          // desktop - lihat penjelasan yang sama di ConfirmationDialogWidget.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: BlocProvider<ProfileBloc>(
              create: (_) => sl(),
              child: EditProfileWidget(user: userModel),
            ),
          ),
        ),
      );
      _loadUser();
    } catch (_) {
      // Abaikan - kalau data tersimpan rusak, biarkan pengguna membuka
      // "Lihat Profil" penuh yang sudah punya penanganan error sendiri.
    }
  }

  Future<void> _logout(BuildContext context) async {
    final result = await sl<LogoutUseCase>().call(NoParams());
    if (!context.mounted) return;
    result.fold(
      (failure) => CommonUtils.showSnackbar(
        context: context,
        content: failure.message,
        bgColor: colorDanger,
      ),
      (_) => context.go(Routes.login),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF102044);
    final mutedColor =
        ThemeCubit.isDarkActive ? Colors.white60 : const Color(0xFF71809D);
    // Context tombol header ini sendiri (BUKAN context di dalam panelBuilder
    // di bawah, yang dirender lewat OverlayEntry/bottom sheet dan langsung
    // unmount begitu close() dipanggil) - dipakai untuk _logout() karena
    // fungsi itu punya jeda async (menunggu LogoutUseCase), dan by the time
    // jeda itu selesai, context overlay sudah invalid (context.mounted jadi
    // false), jadi context.go(Routes.login) tidak pernah terpanggil walau
    // logout-nya sendiri berhasil (tombol terlihat tidak melakukan apa-apa).
    final rootContext = context;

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
                        _user?.name ?? l10n.profileDefaultName,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l10n.profileRoleUser,
                        style: TextStyle(color: mutedColor, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
      ),
      panelBuilder: (context, close) => HeaderDropdownPanel(
        // Isi panel ini TETAP (avatar, tombol, statistik, menu) - bukan
        // daftar yang wajar discroll, jadi maxHeight dilonggarkan supaya
        // tidak kepotong/perlu digulir.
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
                          _user?.name ?? l10n.profileDefaultName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          _user?.email ?? '-',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: mutedColor, fontSize: 13),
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
                        widget.onProfileTap();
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
              if (widget.totalTrips != null || widget.vehicleCount != null) ...[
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
                          icon: Icons.alt_route_rounded,
                          label: l10n.overviewTripsLabel,
                          value: '${widget.totalTrips ?? '-'}',
                        ),
                      ),
                      Container(
                          width: 1,
                          height: 30,
                          color: mutedColor.withAlpha(60)),
                      Expanded(
                        child: _StatItem(
                          icon: Icons.directions_car_filled_rounded,
                          label: l10n.profileRegisteredVehicles,
                          value: '${widget.vehicleCount ?? '-'}',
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
                  widget.onProfileTap();
                },
              ),
              _MenuTile(
                icon: Icons.history_rounded,
                label: l10n.navRiwayatPerjalanan,
                onTap: () {
                  close();
                  widget.onHistoryTap();
                },
              ),
              _MenuTile(
                icon: Icons.directions_car_filled_rounded,
                label: l10n.navKendaraanSaya,
                onTap: () {
                  close();
                  widget.onVehiclesTap();
                },
              ),
              _MenuTile(
                icon: Icons.settings_outlined,
                label: l10n.navPengaturan,
                onTap: () {
                  close();
                  widget.onProfileTap();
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
              _MenuTile(
                icon: Icons.language_rounded,
                label: l10n.settingsLanguage,
                onTap: () {
                  close();
                  LanguageBottomSheet.show(context);
                },
              ),
              const Divider(height: 18),
              _MenuTile(
                icon: Icons.logout_rounded,
                label: l10n.settingsLogout,
                color: colorDanger,
                onTap: () {
                  close();
                  _logout(rootContext);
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
