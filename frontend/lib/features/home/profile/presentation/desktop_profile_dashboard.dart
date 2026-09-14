import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/core/widgets/app_header_bar.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/features/eco_tips/presentation/widgets/eco_tip_carousel.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/entities/login_activity_entity.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/usecases/get_my_login_activity_usecase.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_card.dart';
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
class DesktopProfileDashboard extends StatefulWidget {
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
  State<DesktopProfileDashboard> createState() =>
      _DesktopProfileDashboardState();
}

class _DesktopProfileDashboardState extends State<DesktopProfileDashboard> {
  LoginActivityEntity? _activity;
  bool _isLoadingActivity = true;

  @override
  void initState() {
    super.initState();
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
    final l10n = AppLocalizations.of(context)!;
    final user = widget.user;

    return ColoredBox(
      color: DashboardColors.background,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeaderBar(
              title: l10n.profileTitle,
              subtitle: l10n.profileSubtitle,
              totalTrips: widget.recap?.weeklyStats?.totalTrips.value.toInt(),
              vehicleCount: widget.recap?.vehicles.length,
              onProfileTap: () {},
              onHistoryTap: widget.onHistoryTap,
              onVehiclesTap: widget.onVehiclesTap,
            ),
            const SizedBox(height: 22),
            _StatusRow(user: user, recap: widget.recap),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                final left = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ProfileBanner(
                        user: user, onEditProfile: widget.onEditProfile),
                    const SizedBox(height: 18),
                    _ActivityCard(
                      activity: _activity,
                      isLoadingActivity: _isLoadingActivity,
                    ),
                  ],
                );
                final right = Column(
                  children: [
                    _PersonalInfoCard(
                        user: user, onEditProfile: widget.onEditProfile),
                    const SizedBox(height: 18),
                    const EcoTipCarousel(),
                  ],
                );
                if (constraints.maxWidth < 980) {
                  return Column(
                      children: [left, const SizedBox(height: 18), right]);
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
            : l10n.profileContactAdmin,
      ),
      MiniStatCard(
        icon: Icons.route_outlined,
        iconColor: kPrimaryColor,
        label: l10n.overviewTripsLabel,
        value: '${recap?.weeklyStats?.totalTrips.value.toInt() ?? 0}',
        subtitle: l10n.profileAllTime,
      ),
      MiniStatCard(
        icon: Icons.directions_car_filled_rounded,
        iconColor: kSecondaryColor,
        label: l10n.profileRegisteredVehicles,
        value: '${recap?.vehicles.length ?? 0}',
        subtitle: l10n.profileYourActiveVehicles,
      ),
      MiniStatCard(
        icon: Icons.calendar_month_outlined,
        iconColor: colorWarning,
        label: l10n.profileJoinedSince,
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
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A24);
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade600;

    return Container(
      key: const Key('profile_banner_card'),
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
                // penuh, sama seperti perbaikan di sisi Admin
                // (AdminProfileWidget._ProfileBanner).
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
                        user?.role == 'admin' || user?.role == 'superadmin'
                            ? l10n.profileRoleAdmin
                            : l10n.profileRoleUser,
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
                  l10n.profileQuote,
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
      key: const Key('personal_info_card'),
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
              value: user?.address ?? '-',
              isLast: true),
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
