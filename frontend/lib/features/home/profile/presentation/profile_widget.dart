import 'dart:convert';

import 'package:smart_emission_tracker/core/widgets/account_scope.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_bloc.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_event.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/profile_dashboard.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/profile_refresh_controller.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/edit_profile_widget.dart';
import 'package:smart_emission_tracker/imports.dart';

import 'bloc/profile_state.dart';

/// Data akun: identitas, informasi pribadi, dan riwayat login. Setelan dan
/// jalan pintas ke halaman lain tidak ada di sini; tempatnya di Pengaturan.
class ProfileWidget extends StatefulWidget {
  const ProfileWidget({super.key, required this.onBack, this.recap});

  /// Tombol kembali, hanya di layar tanpa sidebar.
  final VoidCallback onBack;
  final HistoryRecapEntity? recap;

  @override
  State<ProfileWidget> createState() => _ProfileWidgetState();
}

class _ProfileWidgetState extends State<ProfileWidget> {
  @override
  void initState() {
    context.read<ProfileBloc>().add(const ProfileEvent.getProfileData());
    // Update profil bisa dipicu lewat instance ProfileBloc LAIN (mis.
    // dropdown avatar di header, yang punya bloc sendiri) - dengarkan
    // sinyal global supaya halaman ini ikut menarik ulang data terbaru
    // dari secure storage walau perubahannya bukan dari bloc halaman ini.
    sl<ProfileRefreshController>().addListener(_onProfileRefreshed);

    super.initState();
  }

  void _onProfileRefreshed() {
    if (!mounted) return;
    context.read<ProfileBloc>().add(const ProfileEvent.getProfileData());
  }

  @override
  void dispose() {
    sl<ProfileRefreshController>().removeListener(_onProfileRefreshed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<ProfileBloc, ProfileState>(
    listener: (context, state) {
      if (state.errorMessage case final message?) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    },
    builder: (context, state) => ProfileDashboard(
      user: state.userData,
      recap: widget.recap,
      onBack: AccountScope.hasSidebar(context) ? null : widget.onBack,
      onEditProfile: () => _showEditProfileDialog(context: context),
    ),
  );

  _showEditProfileDialog({required BuildContext context}) async {
    final savedUser = await CommonUtils.readFromSecureStorage(
      key: CommonConstants.userData,
    );
    final userData = UserModel.fromJson(jsonDecode(savedUser));

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: ThemeCubit.isDarkActive
            ? const Color(0xFF171C19)
            : Colors.white,
        // Batas lebar supaya popup tidak melebar hampir seluruh layar
        // desktop - lihat penjelasan yang sama di sisi Admin
        // (admin_header_controls.dart) dan ConfirmationDialogWidget.
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: BlocProvider.value(
            value: context.read<ProfileBloc>(),
            child: EditProfileWidget(user: userData),
          ),
        ),
      ),
    );
  }
}
