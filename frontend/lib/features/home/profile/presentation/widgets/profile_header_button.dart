import 'dart:convert';

import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/core/widgets/header_panels.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_emission_tracker/features/auth/domain/usecases/logout_usecase.dart';
import 'package:smart_emission_tracker/features/faq/presentation/faq_dialog.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_bloc.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/profile_refresh_controller.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/edit_profile_widget.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Avatar profil di header yang membuka panel dropdown (desktop) / bottom
/// sheet (mobile) berisi ringkasan akun, pintasan "Lihat Profil"/"Edit
/// Profil", statistik singkat, dan menu navigasi - menggantikan perilaku
/// lama yang cuma langsung berpindah tab saat avatar ditekan.
class ProfileHeaderButton extends StatefulWidget {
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: ThemeCubit.isDarkActive
              ? const Color(0xFF171C19)
              : Colors.white,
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
    // Context tombol header ini sendiri dipakai untuk _logout(): panel menu
    // sudah dilepas begitu ditutup, sehingga context-nya tidak lagi mounted
    // saat LogoutUseCase selesai dan perpindahan ke login tidak terjadi.
    final rootContext = context;

    return AccountButton(
      user: _user,
      fallbackName: l10n.profileDefaultName,
      role: l10n.profileRoleUser,
      compact: widget.compact,
      onLogout: () => _logout(rootContext),
      entries: (context, close) {
        AccountMenuEntry go(IconData icon, String label, VoidCallback action) =>
            AccountMenuEntry(icon, label, () {
              close();
              action();
            });
        return [
          go(
            Icons.person_outline_rounded,
            l10n.profileMyProfile,
            widget.onProfileTap,
          ),
          go(
            Icons.edit_outlined,
            l10n.profileEditProfileButton,
            () => _editProfile(rootContext),
          ),
          go(
            Icons.history_rounded,
            l10n.navRiwayatPerjalanan,
            widget.onHistoryTap,
          ),
          go(
            Icons.directions_car_outlined,
            l10n.navKendaraanSaya,
            widget.onVehiclesTap,
          ),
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
