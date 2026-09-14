import 'dart:convert';

import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/about/presentation/about_screen.dart';
import 'package:smart_emission_tracker/features/admin/about/presentation/bloc/about_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_page_header.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_state.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/settings/admin_content_popup.dart';
import 'package:smart_emission_tracker/features/admin/question/presentation/bloc/question_bloc.dart';
import 'package:smart_emission_tracker/features/admin/question/questions_screen.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/entities/login_activity_entity.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/usecases/get_my_login_activity_usecase.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_card.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_item_leading.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/theme_mode_bottom_sheet.dart';

import 'widgets/edit_profile_widget.dart';

/// Layar "Profil" sisi Admin - SAMA PERSIS strukturnya dengan
/// DesktopProfileDashboard milik sisi User (kartu ringkasan, banner profil,
/// Aktivitas Akun, Informasi Pribadi), TAPI lebih detail karena ini akun
/// admin: kartu ringkasan menampilkan skala yang dikelola (Total User/
/// Kendaraan Terdaftar SISTEM, bukan data pribadi seperti "Total Perjalanan"
/// yang tidak relevan untuk admin), dan Informasi Pribadi menambah baris
/// Peran/Level Akses + Kata Sandi Terakhir Diubah yang tidak ada di sisi
/// User.
///
/// SATU widget responsif (bukan dipisah ProfileWidget mobile +
/// DesktopProfileDashboard desktop seperti sisi User) - mengikuti pola yang
/// sudah dipakai widget admin lain (mis. ReportSummaryGridWidget), cukup
/// LayoutBuilder internal untuk pindah dari 2 kolom ke ditumpuk.
class AdminProfileWidget extends StatefulWidget {
  const AdminProfileWidget({super.key});

  @override
  State<AdminProfileWidget> createState() => _AdminProfileWidgetState();
}

class _AdminProfileWidgetState extends State<AdminProfileWidget> {
  LoginActivityEntity? _activity;
  bool _isLoadingActivity = true;

  @override
  void initState() {
    super.initState();
    context.read<AdminProfileBloc>().add(const AdminProfileEvent.getUserData());
    _loadActivity();
  }

  Future<void> _loadActivity() async {
    final result = await sl<GetMyLoginActivityUseCase>().call(NoParams());
    if (!mounted) return;
    result.fold(
      (_) => setState(() => _isLoadingActivity = false),
      (activity) => setState(() {
        _isLoadingActivity = false;
        _activity = activity;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminProfileBloc, AdminProfileState>(
      listener: (context, state) {
        if (state.isProfileUpdated) {
          context.pop();
        }
        if (state.errorMessasge != null) {
          CommonUtils.showSnackbar(
            context: context,
            content: state.errorMessasge!,
            bgColor: colorDanger,
          );
        }
      },
      builder: (context, profileState) {
        final l10n = AppLocalizations.of(context)!;
        final user = profileState.userData;

        return ColoredBox(
          color: DashboardColors.background,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AdminPageHeader(
                  title: l10n.profileTitle,
                  subtitle: l10n.profileSubtitle,
                ),
                const SizedBox(height: 22),
                _StatusRow(user: user),
                const SizedBox(height: 18),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final left = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ProfileBanner(
                          user: user,
                          onEditProfile: () =>
                              _showEditProfileDialog(context: context),
                        ),
                        const SizedBox(height: 18),
                        _ActivityCard(
                          activity: _activity,
                          isLoadingActivity: _isLoadingActivity,
                        ),
                      ],
                    );
                    final right = _PersonalInfoCard(
                      user: user,
                      onEditProfile: () =>
                          _showEditProfileDialog(context: context),
                    );
                    if (constraints.maxWidth < 980) {
                      return Column(
                        children: [left, const SizedBox(height: 18), right],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: left),
                        const SizedBox(width: 18),
                        Expanded(flex: 2, child: right),
                      ],
                    );
                  },
                ),
                // Kartu "Lainnya" HANYA di layar sempit (< 1024, saat
                // NavigationRail desktop diganti bottom nav yang tidak
                // menyisakan slot untuk Pengaturan) - sama seperti flow
                // mobile ProfileWidget sisi User (Profil > Lainnya >
                // Pengaturan). Di layar lebar tidak perlu, karena
                // Pengaturan sudah selalu ada sebagai destinasi
                // NavigationRail sendiri.
                if (MediaQuery.sizeOf(context).width < 1024) ...[
                  const SizedBox(height: 18),
                  const _MobileMoreCard(),
                ],
              ],
            ),
          ),
        );
      },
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor:
            ThemeCubit.isDarkActive ? const Color(0xFF14162A) : Colors.white,
        // Batas lebar supaya popup tidak melebar hampir seluruh layar
        // desktop - lihat penjelasan yang sama di AdminProfileChip
        // (admin_header_controls.dart) dan ConfirmationDialogWidget.
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: BlocProvider.value(
            value: context.read<AdminProfileBloc>(),
            child: EditProfileWidget(user: userData),
          ),
        ),
      ),
    );
  }
}

String _roleLabel(String? role) => switch (role) {
      'superadmin' => 'Superadmin',
      'admin' => 'Administrator',
      _ => 'Administrator',
    };

class _StatusRow extends StatelessWidget {
  final UserEntity? user;

  const _StatusRow({required this.user});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dashboardData =
        context.select((HomeAdminBloc bloc) => bloc.state.dashboardData);
    final joinedLabel = user?.createdAt != null
        ? DateFormat('MMM yyyy').format(user!.createdAt!.toLocal())
        : '-';

    return MiniStatCardGrid(cards: [
      MiniStatCard(
        icon: Icons.verified_user_outlined,
        iconColor: colorSuccess,
        label: l10n.profileAccountStatus,
        value: (user?.isActive ?? true)
            ? l10n.adminStatusActive
            : l10n.adminStatusInactive,
        valueColor: (user?.isActive ?? true) ? colorSuccess : colorDanger,
        subtitle: (user?.isActive ?? true)
            ? l10n.profileAccountGoodCondition
            : l10n.adminContactSuperadmin,
      ),
      MiniStatCard(
        icon: Icons.people_alt_rounded,
        iconColor: kPrimaryColor,
        label: l10n.adminTotalUsers,
        value: '${(dashboardData?.summaryCards['total_user'] ?? 0).toInt()}',
        subtitle: l10n.adminAllSystemUsers,
      ),
      MiniStatCard(
        icon: Icons.directions_car_filled_rounded,
        iconColor: kSecondaryColor,
        label: l10n.adminTotalVehicles,
        value: '${(dashboardData?.summaryCards['total_vehicle'] ?? 0).toInt()}',
        subtitle: l10n.adminAllSystemVehicles,
      ),
      MiniStatCard(
        icon: Icons.calendar_month_outlined,
        iconColor: colorWarning,
        label: l10n.adminSinceLabel,
        value: joinedLabel,
        subtitle: l10n.profileJoinedSubtitle,
      ),
    ]);
  }
}

class _ProfileBanner extends StatelessWidget {
  final UserEntity? user;
  final VoidCallback onEditProfile;

  const _ProfileBanner({required this.user, required this.onEditProfile});

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A24);
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade600;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [kPrimaryColor.withAlpha(70), kPrimaryColor.withAlpha(30)]
              : [kPrimaryColor.withAlpha(30), kPrimaryColor.withAlpha(10)],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
            height: 84,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: user?.imageUrl != null
                      ? WidgetNetworkImage(
                          imageUrl: user!.imageUrl, width: 84, height: 84)
                      : const AppLogo(width: 84, height: 84, fit: BoxFit.cover),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: InkWell(
                    onTap: onEditProfile,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: colorWhite,
                        boxShadow: [
                          BoxShadow(color: Colors.black26, blurRadius: 4)
                        ],
                      ),
                      child: const Icon(Icons.camera_alt_outlined,
                          size: 14, color: Colors.black87),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Wrap (bukan Row+Flexible+ellipsis) - nama SELALU tampil
                // penuh, tidak pernah terpotong "..." walau panjang. Badge
                // otomatis turun ke baris berikutnya sendiri kalau nama+
                // badge tidak muat sebaris, bukan memaksa nama yang
                // mengalah dipotong.
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(user?.name ?? '-',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: textColor)),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: kPrimaryColor.withAlpha(30),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _roleLabel(user?.role),
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: kPrimaryColor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _IconText(
                    icon: Icons.email_outlined,
                    text: user?.email ?? '-',
                    color: greyColor,
                    textColor: textColor),
                const SizedBox(height: 4),
                _IconText(
                    icon: Icons.alternate_email,
                    text: user?.userName ?? '-',
                    color: greyColor,
                    textColor: textColor),
                if (user?.phone != null) ...[
                  const SizedBox(height: 4),
                  _IconText(
                      icon: Icons.phone_outlined,
                      text: user!.phone!,
                      color: greyColor,
                      textColor: textColor),
                ],
                const SizedBox(height: 10),
                Text(
                  AppLocalizations.of(context)!.adminProfileQuote,
                  style: TextStyle(
                      fontStyle: FontStyle.italic,
                      fontSize: 15,
                      color: greyColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonalInfoCard extends StatelessWidget {
  final UserEntity? user;
  final VoidCallback onEditProfile;

  const _PersonalInfoCard({required this.user, required this.onEditProfile});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A24);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashboardColors.border),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                    color: Color(0x0A0F172A),
                    blurRadius: 18,
                    offset: Offset(0, 5)),
              ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.badge_outlined, color: kPrimaryColor, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(l10n.profilePersonalInfoTitle,
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                        color: textColor)),
              ),
              TextButton.icon(
                onPressed: onEditProfile,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: Text(l10n.profileEditProfileButton),
              ),
            ],
          ),
          const Divider(height: 24),
          _InfoRow(
              icon: Icons.person_outline,
              label: l10n.profileFullName,
              value: user?.name ?? '-'),
          _InfoRow(
              icon: Icons.email_outlined,
              label: l10n.profileEmail,
              value: user?.email ?? '-'),
          _InfoRow(
              icon: Icons.phone_outlined,
              label: l10n.profilePhoneNumber,
              value: user?.phone ?? '-'),
          _InfoRow(
            icon: Icons.calendar_today_outlined,
            label: l10n.profileDateOfBirth,
            value: user?.dateOfBirth != null
                ? DateFormat('d MMMM yyyy').format(user!.dateOfBirth!)
                : '-',
          ),
          _InfoRow(
              icon: Icons.wc_outlined,
              label: l10n.profileGender,
              value: user?.gender ?? '-'),
          _InfoRow(
              icon: Icons.location_on_outlined,
              label: l10n.profileAddress,
              value: user?.address ?? '-'),
          // Dua baris di bawah ini TIDAK ada di kartu serupa milik sisi User
          // - level akses & kapan password terakhir diganti relevan untuk
          // akun admin (yang punya akses mengubah data pengguna lain),
          // tidak relevan untuk akun pengguna biasa.
          _InfoRow(
              icon: Icons.admin_panel_settings_outlined,
              label: l10n.adminRoleAccessLevel,
              value: _roleLabel(user?.role)),
          _InfoRow(
            icon: Icons.password_outlined,
            label: l10n.adminPasswordLastChanged,
            value: user?.passwordChangedAt != null
                ? DateFormat('d MMMM yyyy').format(user!.passwordChangedAt!)
                : l10n.adminNeverChanged,
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _IconText extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final Color textColor;

  const _IconText(
      {required this.icon,
      required this.text,
      required this.color,
      required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(text,
              style: TextStyle(fontSize: 15.5, color: textColor),
              overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isLast;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A24);

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: kPrimaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: styleTextGrey(fontSize: 14)),
                const SizedBox(height: 2),
                Text(value,
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16.5,
                        color: textColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final LoginActivityEntity? activity;
  final bool isLoadingActivity;

  const _ActivityCard({
    required this.activity,
    required this.isLoadingActivity,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ProfileCardWidget(
      label: l10n.profileActivityTitle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: isLoadingActivity
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              )
            : Column(
                children: [
                  _ActivityRow(
                    icon: Icons.login_rounded,
                    label: l10n.profileLastLogin,
                    value: activity?.loggedInAt != null
                        ? '${DateFormat('d MMM yyyy, HH:mm').format(activity!.loggedInAt!.toLocal())} WIB'
                        : l10n.profileNoHistory,
                  ),
                  _ActivityRow(
                    icon: Icons.devices_outlined,
                    label: l10n.profileDevice,
                    value: activity?.deviceLabel ?? '-',
                  ),
                  _ActivityRow(
                    icon: Icons.location_on_outlined,
                    label: l10n.profileEstimatedLocation,
                    value: activity?.location ?? l10n.profileUnknown,
                  ),
                  _ActivityRow(
                    icon: Icons.wifi_outlined,
                    label: l10n.profileIpAddress,
                    value: activity?.ipAddress ?? '-',
                  ),
                  _ActivityRow(
                    icon: Icons.circle,
                    iconColor: colorSuccess,
                    label: l10n.profileSessionStatus,
                    value: activity?.sessionStatus ?? '-',
                  ),
                  _ActivityRow(
                    icon: Icons.key_outlined,
                    label: l10n.profileLoginMethod,
                    value: activity?.loginMethod ?? '-',
                  ),
                  _ActivityRow(
                    icon: Icons.access_time_rounded,
                    label: l10n.profileLastActive,
                    value: activity?.lastActive ?? '-',
                    isLast: true,
                  ),
                ],
              ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String label;
  final String value;
  final bool isLast;

  const _ActivityRow({
    required this.icon,
    this.iconColor,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A24);
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade600;

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 8 : 14),
      child: Row(
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: Center(
              child: Icon(icon,
                  size: iconColor != null ? 10 : 16,
                  color: iconColor ?? greyColor),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child:
                Text(label, style: TextStyle(fontSize: 15.5, color: greyColor)),
          ),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: textColor),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Satu-satunya jalan mencapai Pengaturan di layar sempit (selain lewat
/// dropdown avatar header yang kecil/kurang terlihat) - dulu ADA di versi
/// lama halaman Profil admin (ListTile "Pengaturan" di kartu "Lainnya"),
/// tapi hilang saat halaman ini ditulis ulang jadi tata letak 2 kolom gaya
/// desktop. Tentang Aplikasi/Bantuan & FAQ juga dipertahankan di sini
/// sebagai pintasan cepat (tujuannya versi ADMIN yang bisa diedit, sama
/// dengan yang ada di kartu "Kelola Konten Aplikasi" milik halaman
/// Pengaturan - bukan duplikat konten baru).
class _MobileMoreCard extends StatelessWidget {
  const _MobileMoreCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1A1A24);

    return ProfileCardWidget(
      label: l10n.profileOtherSectionLabel,
      child: Column(
        children: [
          ListTile(
            onTap: () => context.go(Routes.adminHome, extra: 5),
            leading: const ProfileItemLeading(
                icon: Icons.settings_outlined, color: kPrimaryColor),
            title: Text(l10n.navPengaturan,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle:
                Text(l10n.settingsSubtitle, style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          ListTile(
            onTap: () => AdminContentPopup.show(
              context,
              BlocProvider<AboutBloc>(
                create: (_) => sl(),
                child: const AboutScreen(embedded: true),
              ),
            ),
            leading:
                const ProfileItemLeading(icon: Icons.info, color: colorWarning),
            title: Text(l10n.settingsAbout,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.adminEditAboutDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          ListTile(
            onTap: () => AdminContentPopup.show(
              context,
              BlocProvider<QuestionBloc>(
                create: (_) => sl(),
                child: const QuestionScreen(embedded: true),
              ),
            ),
            leading:
                const ProfileItemLeading(icon: Icons.help, color: colorInfo),
            title: Text(l10n.settingsFaq,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.adminManageFaqDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
          ListTile(
            onTap: () => ThemeModeBottomSheet.show(context),
            leading: const ProfileItemLeading(
                icon: Icons.dark_mode_outlined, color: kPrimaryColor),
            title: Text(l10n.settingsDisplayMode,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            subtitle: Text(l10n.profileDisplayModeDesc,
                style: styleTextGrey(fontSize: 15)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
          ),
        ],
      ),
    );
  }
}
