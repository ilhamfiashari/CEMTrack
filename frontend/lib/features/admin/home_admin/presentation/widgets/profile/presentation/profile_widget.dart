import 'dart:convert';

import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/about/presentation/about_screen.dart';
import 'package:smart_emission_tracker/features/admin/about/presentation/bloc/about_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_page_header.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_state.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/settings/admin_content_popup.dart';
import 'package:smart_emission_tracker/features/admin/question/presentation/bloc/question_bloc.dart';
import 'package:smart_emission_tracker/features/admin/question/questions_screen.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/login_history_card.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_identity.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_card.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/preference_dialogs.dart';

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
  @override
  void initState() {
    super.initState();
    context.read<AdminProfileBloc>().add(const AdminProfileEvent.getUserData());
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
          color: AppPalette.of(context).ground,
          child: SingleChildScrollView(
            padding: AppPanel.pagePadding(context),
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
                        ProfileIdentityCard(
                          user: user,
                          roleLabel: _roleLabel(user?.role),
                          onEdit: () =>
                              _showEditProfileDialog(context: context),
                        ),
                        const SizedBox(height: 18),
                        const LoginHistoryCard(),
                      ],
                    );
                    final right = PersonalInfoCard(
                      user: user,
                      // Hanya untuk admin: level akses & kapan password
                      // terakhir diganti.
                      extra: {
                        l10n.adminRoleAccessLevel: _roleLabel(user?.role),
                        l10n.adminPasswordLastChanged:
                            user?.passwordChangedAt != null
                            ? DateFormat(
                                'd MMMM yyyy',
                              ).format(user!.passwordChangedAt!)
                            : l10n.adminNeverChanged,
                      },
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
    final dashboardData = context.select(
      (HomeAdminBloc bloc) => bloc.state.dashboardData,
    );
    final joinedLabel = user?.createdAt != null
        ? DateFormat('MMM yyyy').format(user!.createdAt!.toLocal())
        : '-';

    return MiniStatCardGrid(
      cards: [
        MiniStatCard(
          icon: AppDuotone.shieldCheck,
          label: l10n.profileAccountStatus,
          value: (user?.isActive ?? true)
              ? l10n.adminStatusActive
              : l10n.adminStatusInactive,
          valueColor: (user?.isActive ?? true)
              ? AppPalette.of(context).co2
              : AppPalette.of(context).danger,
          subtitle: (user?.isActive ?? true)
              ? null
              : l10n.adminContactSuperadmin,
        ),
        MiniStatCard(
          icon: AppDuotone.usersThree,
          label: l10n.adminTotalUsers,
          value: '${(dashboardData?.summaryCards['total_user'] ?? 0).toInt()}',
        ),
        MiniStatCard(
          icon: AppDuotone.carProfile,
          label: l10n.adminTotalVehicles,
          value:
              '${(dashboardData?.summaryCards['total_vehicle'] ?? 0).toInt()}',
        ),
        MiniStatCard(icon: AppDuotone.calendarBlank, label: l10n.adminSinceLabel, value: joinedLabel),
      ],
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

    return ProfileCardWidget(
      label: l10n.profileOtherSectionLabel,
      child: Column(
        children: [
          SettingsTile(
            icon: AppIcons.shieldCheck,
            title: l10n.navKeamananAkses,
            subtitle: l10n.securityAccessSubtitle,
            onTap: () => context.go(Routes.adminHome, extra: 5),
          ),
          SettingsTile(
            icon: AppIcons.gearSix,
            title: l10n.navPengaturan,
            subtitle: l10n.settingsSubtitle,
            onTap: () => context.go(Routes.adminHome, extra: 6),
          ),
          SettingsTile(
            icon: AppIcons.info,
            title: l10n.settingsAbout,
            subtitle: l10n.adminEditAboutDesc,
            onTap: () => AdminContentPopup.show(
              context,
              BlocProvider<AboutBloc>(
                create: (_) => sl(),
                child: const AboutScreen(embedded: true),
              ),
            ),
          ),
          SettingsTile(
            icon: AppIcons.question,
            title: l10n.settingsFaq,
            subtitle: l10n.adminManageFaqDesc,
            onTap: () => AdminContentPopup.show(
              context,
              BlocProvider<QuestionBloc>(
                create: (_) => sl(),
                child: const QuestionScreen(embedded: true),
              ),
            ),
          ),
          SettingsTile(
            icon: AppIcons.moon,
            title: l10n.settingsDisplayMode,
            subtitle: l10n.profileDisplayModeDesc,
            onTap: () => ThemeModeDialog.show(context),
          ),
        ],
      ),
    );
  }
}
