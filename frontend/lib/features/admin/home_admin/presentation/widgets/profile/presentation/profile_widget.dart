import 'dart:convert';

import 'package:smart_emission_tracker/core/widgets/account_scope.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_page_header.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_state.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_identity.dart';
import 'package:smart_emission_tracker/imports.dart';

import 'widgets/edit_profile_widget.dart';

/// Layar Profil admin: seperti ProfileDashboard milik pengguna, tetapi kartu
/// ringkasannya menghitung seluruh sistem, dan Informasi Pribadi menyebut level
/// akses serta kapan password terakhir diganti.
class AdminProfileWidget extends StatefulWidget {
  const AdminProfileWidget({super.key, this.onBack});

  /// Tombol kembali, hanya di layar tanpa sidebar.
  final VoidCallback? onBack;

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
                  onBack: AccountScope.hasSidebar(context)
                      ? null
                      : widget.onBack,
                ),
                const SizedBox(height: 22),
                ProfileLayout(
                  identity: ProfileIdentityCard(
                    user: user,
                    roleLabel: _roleLabel(user?.role),
                    onEdit: () => _showEditProfileDialog(context: context),
                  ),
                  stats: _StatusRow(user: user),
                  info: PersonalInfoCard(
                    user: user,
                    // Hanya untuk admin: kapan password terakhir diganti.
                    extra: {
                      l10n.adminPasswordLastChanged:
                          user?.passwordChangedAt != null
                          ? DateFormat(
                              'd MMMM yyyy',
                            ).format(user!.passwordChangedAt!)
                          : l10n.adminNeverChanged,
                    },
                  ),
                ),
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
