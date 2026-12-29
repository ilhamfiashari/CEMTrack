import 'dart:convert';

import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/core/widgets/header_panels.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_emission_tracker/features/auth/domain/usecases/logout_usecase.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/profile_refresh_controller.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Foto akun di header beserta menunya, lihat [AccountButton].
class ProfileHeaderButton extends StatefulWidget {
  /// Kalau true, tombol trigger di header cuma menampilkan avatar bulat
  /// tanpa nama/peran di sebelahnya - dipakai AppHeaderBar di layar sempit
  /// (mobile) supaya tidak ikut menyumbang overflow bareng lonceng notifikasi
  /// (nama+peran teks bisa >100px, tidak muat lagi di HP sempit seperti
  /// 360-375px). Panel dropdown yang terbuka saat disentuh tetap menampilkan
  /// nama lengkap seperti biasa, cuma tombol trigger-nya yang diringkas.
  final bool compact;

  const ProfileHeaderButton({
    super.key,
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
    return AccountButton(
      user: _user,
      fallbackName: l10n.profileDefaultName,
      role: l10n.profileRoleUser,
      compact: widget.compact,
      // Context tombol ini, bukan context panel: panel sudah dilepas begitu
      // ditutup, jadi tidak lagi mounted saat LogoutUseCase selesai.
      onLogout: () => _logout(context),
    );
  }
}
