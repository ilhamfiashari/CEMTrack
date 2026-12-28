import 'dart:convert';

import 'package:smart_emission_tracker/core/widgets/app_header_bar.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/widgets/add_vehicle_dialog.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/auth/presentation/update_password/update_password_dialog.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/features/faq/presentation/faq_dialog.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_bloc.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_event.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/desktop_profile_dashboard.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/profile_refresh_controller.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/edit_profile_widget.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_card.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_identity.dart';
import 'package:smart_emission_tracker/imports.dart';

import 'package:smart_emission_tracker/shared/presentation/widgets/preference_dialogs.dart';

import 'bloc/profile_state.dart';
import 'widgets/about_dialog_widget.dart';

class ProfileWidget extends StatefulWidget {
  final Function() onHistoryTap;
  final Function() onSettingsTap;
  final Function() onVehiclesTap;
  final HistoryRecapEntity? recap;

  const ProfileWidget({
    super.key,
    required this.onHistoryTap,
    required this.onSettingsTap,
    required this.onVehiclesTap,
    this.recap,
  });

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
  Widget build(BuildContext context) {
    // Judul, nama, dan email di banner ini sengaja diwarnai manual (bukan
    // lewat styleTextBlack() yang selalu hitam) karena banner-nya sendiri
    // cuma tint tipis dari kPrimaryColor - di mode gelap tint setipis itu
    // di atas Scaffold gelap jadi nyaris hitam juga, bikin teks hitam di
    // atasnya tidak kebaca sama sekali.
    final l10n = AppLocalizations.of(context)!;

    if (MediaQuery.sizeOf(context).width >= 1024) {
      return BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) => DesktopProfileDashboard(
          user: state.userData,
          recap: widget.recap,
          onEditProfile: () => _showEditProfileDialog(context: context),
          onHistoryTap: widget.onHistoryTap,
          onVehiclesTap: widget.onVehiclesTap,
        ),
      );
    }

    return ColoredBox(
      color: AppPalette.of(context).ground,
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, authState) {
          if (authState.logoutSuccess) {
            context.go(Routes.login);
            sl<AuthSession>().signOut();
          }

          if (authState.errorMessage != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(authState.errorMessage!)));
          }
        },
        child: BlocConsumer<ProfileBloc, ProfileState>(
          listener: (context, profileState) {
            if (profileState.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(profileState.errorMessage!)),
              );
            }
          },
          builder: (context, profileState) => ListView(
            // Disamakan dengan dashboard lain (Statistik/Kendaraan Saya/
            // Riwayat/Pengukuran Emisi) - sebelumnya cuma judul polos tanpa
            // AppHeaderBar (jadi tidak ada lonceng/avatar/pencarian seperti
            // menu lain, dan jarak tepinya beda sendiri).
            padding: AppPanel.pagePadding(context),
            children: [
              AppHeaderBar(
                title: AppLocalizations.of(context)!.profileTitle,
                subtitle: AppLocalizations.of(context)!.profileSubtitle,
                onProfileTap: () {},
                onHistoryTap: widget.onHistoryTap,
                onVehiclesTap: widget.onVehiclesTap,
              ),
              const SizedBox(height: 14),
              ProfileIdentityCard(
                user: profileState.userData,
                roleLabel: l10n.profileRoleUser,
                onEdit: () => _showEditProfileDialog(context: context),
              ),
              const SizedBox(height: 14),
              PersonalInfoCard(user: profileState.userData),
              const SizedBox(height: 14),
              ProfileCardWidget(
                label: l10n.profileAccountSectionLabel,
                child: Column(
                  children: [
                    SettingsTile(
                      icon: AppIcons.carProfile,
                      title: l10n.profileAddVehicle,
                      subtitle: l10n.profileAddVehicleDesc,
                      onTap: () => AddVehicleDialog.show(context),
                    ),
                    SettingsTile(
                      icon: AppIcons.lockKey,
                      title: l10n.settingsChangePassword,
                      subtitle: l10n.profileChangePasswordDesc,
                      onTap: () => UpdatePasswordDialog.show(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ProfileCardWidget(
                label: l10n.settingsHistoryData,
                child: SettingsTile(
                  icon: AppIcons.clockCounterClockwise,
                  title: l10n.settingsCheckHistory,
                  subtitle: l10n.settingsCheckHistoryDesc,
                  onTap: () => widget.onHistoryTap(),
                ),
              ),
              const SizedBox(height: 14),
              ProfileCardWidget(
                label: l10n.profileOtherSectionLabel,
                child: Column(
                  children: [
                    SettingsTile(
                      icon: AppIcons.gearSix,
                      title: l10n.navPengaturan,
                      subtitle: l10n.settingsSubtitle,
                      onTap: () => widget.onSettingsTap(),
                    ),
                    SettingsTile(
                      icon: AppIcons.info,
                      title: l10n.settingsAbout,
                      subtitle: l10n.profileAboutDesc,
                      onTap: () {
                        AboutDialogWidget.show(context);
                      },
                    ),
                    SettingsTile(
                      icon: AppIcons.question,
                      title: l10n.settingsFaq,
                      subtitle: l10n.profileFaqDesc,
                      onTap: () => FaqDialog.show(context),
                    ),
                    SettingsTile(
                      icon: AppIcons.moon,
                      title: l10n.settingsDisplayMode,
                      subtitle: l10n.profileDisplayModeDesc,
                      onTap: () => ThemeModeDialog.show(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () =>
                    context.read<AuthBloc>().add(const AuthEvent.logout()),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppPalette.of(context).danger,
                ),
                child: Text(l10n.profileLogoutButton),
              ),
            ],
          ),
        ),
      ),
    );
  }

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
