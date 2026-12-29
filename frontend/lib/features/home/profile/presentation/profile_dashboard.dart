import 'package:smart_emission_tracker/core/widgets/app_header_bar.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_identity.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../../auth/domain/entities/user_entity.dart';

/// Isi layar Profil: identitas, ringkasan akun, dan informasi pribadi.
///
/// Keamanan akun, riwayat login dan preferensi aplikasi sengaja tidak ada di
/// sini; satu-satunya tempatnya di Pengaturan.
class ProfileDashboard extends StatelessWidget {
  final UserEntity? user;
  final HistoryRecapEntity? recap;
  final VoidCallback onEditProfile;
  final VoidCallback? onBack;

  const ProfileDashboard({
    super.key,
    required this.user,
    required this.recap,
    required this.onEditProfile,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ColoredBox(
      color: AppPalette.of(context).ground,
      child: SingleChildScrollView(
        padding: AppPanel.pagePadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeaderBar(
              title: l10n.profileTitle,
              subtitle: l10n.profileSubtitle,
              onBack: onBack,
            ),
            const SizedBox(height: 22),
            ProfileLayout(
              identity: ProfileIdentityCard(
                key: const Key('profile_banner_card'),
                user: user,
                roleLabel: user?.role == 'admin' || user?.role == 'superadmin'
                    ? l10n.profileRoleAdmin
                    : l10n.profileRoleUser,
                onEdit: onEditProfile,
              ),
              stats: _StatusRow(user: user, recap: recap),
              info: PersonalInfoCard(
                key: const Key('personal_info_card'),
                user: user,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  final UserEntity? user;
  final HistoryRecapEntity? recap;

  const _StatusRow({required this.user, required this.recap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
          subtitle: (user?.isActive ?? true) ? null : l10n.profileContactAdmin,
        ),
        MiniStatCard(
          icon: AppDuotone.path,
          label: l10n.overviewTripsLabel,
          value: '${recap?.weeklyStats?.totalTrips.value.toInt() ?? 0}',
          subtitle: l10n.profileThisWeek,
        ),
        MiniStatCard(
          icon: AppDuotone.carProfile,
          label: l10n.profileRegisteredVehicles,
          value: '${recap?.vehicles.length ?? 0}',
        ),
        MiniStatCard(
          icon: AppDuotone.calendarBlank,
          label: l10n.profileJoinedSince,
          value: joinedLabel,
        ),
      ],
    );
  }
}
