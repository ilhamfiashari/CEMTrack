import 'dart:convert';

import 'package:smart_emission_tracker/core/widgets/app_header_bar.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/widgets/add_vehicle_dialog.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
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
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_item_leading.dart';
import 'package:smart_emission_tracker/imports.dart';

import 'package:smart_emission_tracker/shared/presentation/widgets/theme_mode_bottom_sheet.dart';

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
    context.read<ProfileBloc>().add(
          const ProfileEvent.getProfileData(),
        );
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
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A24);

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
      color: DashboardColors.background,
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, authState) {
          if (authState.logoutSuccess) {
            context.go(Routes.login);
            CommonUtils.clearSecureStorage();
          }

          if (authState.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(authState.errorMessage!)),
            );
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
            padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
            children: [
              AppHeaderBar(
                title: AppLocalizations.of(context)!.profileTitle,
                subtitle: AppLocalizations.of(context)!.profileSubtitle,
                totalTrips: widget.recap?.weeklyStats?.totalTrips.value.toInt(),
                vehicleCount: widget.recap?.vehicles.length,
                onProfileTap: () {},
                onHistoryTap: widget.onHistoryTap,
                onVehiclesTap: widget.onVehiclesTap,
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: isDark
                            ? [
                                kPrimaryColor.withAlpha(90),
                                kPrimaryColor.withAlpha(65),
                                kPrimaryColor.withAlpha(45),
                              ]
                            : [
                                kPrimaryColor.withAlpha(50),
                                kPrimaryColor.withAlpha(25),
                                kPrimaryColor.withAlpha(15),
                              ])),
                child: Column(
                  children: [
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadiusGeometry.circular(99),
                            child: profileState.userData?.imageUrl != null
                                ? WidgetNetworkImage(
                                    imageUrl: profileState.userData!.imageUrl,
                                    width: 80,
                                    height: 80,
                                  )
                                : const AppLogo(
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                  ),
                          ),
                          Align(
                            alignment: Alignment.bottomRight,
                            child: InkWell(
                              onTap: () =>
                                  _showEditProfileDialog(context: context),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: colorWhite,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 4,
                                        spreadRadius: 2,
                                      )
                                    ]),
                                child: const Icon(Icons.edit,
                                    size: 16, color: Colors.black87),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          profileState.userData?.name ?? '',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: textColor),
                        ),
                        const SizedBox(width: 12),
                        InkWell(
                          onTap: () => _showEditProfileDialog(
                            context: context,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: colorWhite,
                            ),
                            child: const Icon(Icons.edit,
                                size: 16, color: Colors.black87),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      profileState.userData?.email ?? '',
                      style: TextStyle(color: textColor),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ProfileCardWidget(
                label: l10n.profilePersonalInfoTitle,
                child: Column(
                  children: [
                    _MobileInfoTile(
                      icon: Icons.phone_outlined,
                      label: l10n.profilePhoneNumber,
                      value: profileState.userData?.phone,
                    ),
                    _MobileInfoTile(
                      icon: Icons.calendar_today_outlined,
                      label: l10n.profileDateOfBirth,
                      value: profileState.userData?.dateOfBirth != null
                          ? DateFormat('d MMMM yyyy')
                              .format(profileState.userData!.dateOfBirth!)
                          : null,
                    ),
                    _MobileInfoTile(
                      icon: Icons.wc_outlined,
                      label: l10n.profileGender,
                      value: profileState.userData?.gender,
                    ),
                    _MobileInfoTile(
                      icon: Icons.location_on_outlined,
                      label: l10n.profileAddress,
                      value: profileState.userData?.address,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: SizedBox(
                        width: double.infinity,
                        child: WidgetOutlinedButton(
                          label: l10n.profileEditProfileButton,
                          onPressed: () =>
                              _showEditProfileDialog(context: context),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ProfileCardWidget(
                label: l10n.profileAccountSectionLabel,
                child: Column(
                  children: [
                    ListTile(
                      onTap: () => AddVehicleDialog.show(context),
                      leading: const ProfileItemLeading(
                        icon: Icons.person,
                        color: kPrimaryColor,
                      ),
                      title: Text(
                        l10n.profileAddVehicle,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: textColor),
                      ),
                      subtitle: Text(
                        l10n.profileAddVehicleDesc,
                        style: styleTextGrey(fontSize: 15),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 20,
                      ),
                    ),
                    ListTile(
                      onTap: () => UpdatePasswordDialog.show(context),
                      leading: const ProfileItemLeading(
                        icon: Icons.lock_outline,
                        color: kSecondaryColor,
                      ),
                      title: Text(
                        l10n.settingsChangePassword,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: textColor),
                      ),
                      subtitle: Text(
                        l10n.profileChangePasswordDesc,
                        style: styleTextGrey(fontSize: 15),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ProfileCardWidget(
                label: l10n.settingsHistoryData,
                child: ListTile(
                  onTap: () => widget.onHistoryTap(),
                  leading: const ProfileItemLeading(
                    icon: Icons.history,
                    color: colorSuccess,
                  ),
                  title: Text(
                    l10n.settingsCheckHistory,
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: textColor),
                  ),
                  subtitle: Text(
                    l10n.settingsCheckHistoryDesc,
                    style: styleTextGrey(fontSize: 15),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              ProfileCardWidget(
                label: l10n.profileOtherSectionLabel,
                child: Column(
                  children: [
                    ListTile(
                      onTap: () => widget.onSettingsTap(),
                      leading: const ProfileItemLeading(
                        icon: Icons.settings_outlined,
                        color: kPrimaryColor,
                      ),
                      title: Text(
                        l10n.navPengaturan,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: textColor),
                      ),
                      subtitle: Text(
                        l10n.settingsSubtitle,
                        style: styleTextGrey(fontSize: 15),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 20,
                      ),
                    ),
                    ListTile(
                      onTap: () {
                        AboutDialogWidget.show(context);
                      },
                      leading: const ProfileItemLeading(
                        icon: Icons.info,
                        color: colorWarning,
                      ),
                      title: Text(
                        l10n.settingsAbout,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: textColor),
                      ),
                      subtitle: Text(
                        l10n.profileAboutDesc,
                        style: styleTextGrey(fontSize: 15),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 20,
                      ),
                    ),
                    ListTile(
                      onTap: () => FaqDialog.show(context),
                      leading: const ProfileItemLeading(
                        icon: Icons.help,
                        color: colorInfo,
                      ),
                      title: Text(
                        l10n.settingsFaq,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: textColor),
                      ),
                      subtitle: Text(
                        l10n.profileFaqDesc,
                        style: styleTextGrey(fontSize: 15),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 20,
                      ),
                    ),
                    ListTile(
                      onTap: () => ThemeModeBottomSheet.show(context),
                      leading: const ProfileItemLeading(
                        icon: Icons.dark_mode_outlined,
                        color: kPrimaryColor,
                      ),
                      title: Text(
                        l10n.settingsDisplayMode,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: textColor),
                      ),
                      subtitle: Text(
                        l10n.profileDisplayModeDesc,
                        style: styleTextGrey(fontSize: 15),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () {
                  context.read<AuthBloc>().add(const AuthEvent.logout());
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorDanger.withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.exit_to_app,
                            size: 16,
                            color: colorDanger,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.profileLogoutButton,
                            style: styleTextRed(weight: FontWeight.bold),
                          )
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.profileLogoutSubtitle,
                        style: TextStyle(fontSize: 15, color: textColor),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _showEditProfileDialog({required BuildContext context}) async {
    final savedUser =
        await CommonUtils.readFromSecureStorage(key: CommonConstants.userData);
    final userData = UserModel.fromJson(jsonDecode(savedUser));

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        backgroundColor:
            ThemeCubit.isDarkActive ? const Color(0xFF14162A) : Colors.white,
        // Batas lebar supaya popup tidak melebar hampir seluruh layar
        // desktop - lihat penjelasan yang sama di sisi Admin
        // (admin_header_controls.dart) dan ConfirmationDialogWidget.
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: BlocProvider.value(
            value: context.read<ProfileBloc>(),
            child: EditProfileWidget(
              user: userData,
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileInfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;

  const _MobileInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1A1A24);

    return ListTile(
      leading: ProfileItemLeading(icon: icon, color: kPrimaryColor),
      title: Text(label,
          style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
      subtitle: Text(
        value?.isNotEmpty == true
            ? value!
            : AppLocalizations.of(context)!.profileNotFilled,
        style: styleTextGrey(fontSize: 15),
      ),
    );
  }
}
