import 'package:smart_emission_tracker/core/widgets/app_header_bar.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/login_history_card.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_identity.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../../auth/domain/entities/user_entity.dart';

/// Layar Profil desktop - kartu ringkasan akun, Informasi Pribadi, dan
/// Aktivitas Akun berdampingan dua kolom (2 baris x 2 kolom: kiri banner +
/// Aktivitas Akun, kanan Informasi Pribadi + tips eco). Dipilih otomatis
/// oleh [ProfileWidget] di layar >= 1024px, mengikuti pola yang sama
/// seperti Riwayat/Statistik/Kendaraan Saya (lihat
/// DesktopHistoryDashboard/DesktopVehiclesDashboard).
///
/// Keamanan Akun & Preferensi Aplikasi SENGAJA tidak ada lagi di sini -
/// sebelumnya duplikat persis dengan kartu yang sama di menu Pengaturan
/// (lihat SettingsWidget), sekarang cuma ada satu tempat untuk itu supaya
/// Profil tidak berisi pengaturan aplikasi juga.
class DesktopProfileDashboard extends StatelessWidget {
  final UserEntity? user;
  final HistoryRecapEntity? recap;
  final VoidCallback onEditProfile;
  final VoidCallback onHistoryTap;
  final VoidCallback onVehiclesTap;

  const DesktopProfileDashboard({
    super.key,
    required this.user,
    required this.recap,
    required this.onEditProfile,
    required this.onHistoryTap,
    required this.onVehiclesTap,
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
              onProfileTap: () {},
              onHistoryTap: onHistoryTap,
              onVehiclesTap: onVehiclesTap,
            ),
            const SizedBox(height: 22),
            _StatusRow(user: user, recap: recap),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                final left = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProfileIdentityCard(
                      key: const Key('profile_banner_card'),
                      user: user,
                      roleLabel:
                          user?.role == 'admin' || user?.role == 'superadmin'
                          ? l10n.profileRoleAdmin
                          : l10n.profileRoleUser,
                      onEdit: onEditProfile,
                    ),
                    const SizedBox(height: 18),
                    const LoginHistoryCard(),
                  ],
                );
                final right = Column(
                  children: [
                    PersonalInfoCard(
                      key: const Key('personal_info_card'),
                      user: user,
                    ),
                  ],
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
        MiniStatCard(icon: AppDuotone.calendarBlank, label: l10n.profileJoinedSince, value: joinedLabel),
      ],
    );
  }
}
