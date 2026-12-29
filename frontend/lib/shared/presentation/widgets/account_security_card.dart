import 'package:smart_emission_tracker/features/auth/presentation/mfa/mfa_settings_dialog.dart';
import 'package:smart_emission_tracker/features/auth/presentation/update_password/update_password_dialog.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_card.dart';
import 'package:smart_emission_tracker/imports.dart';

/// "Akun & Keamanan" di Pengaturan, untuk pengguna dan admin.
class AccountSecurityCard extends StatelessWidget {
  final VoidCallback onActivityHistoryTap;

  const AccountSecurityCard({super.key, required this.onActivityHistoryTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ProfileCardWidget(
      label: l10n.settingsAccountSecurity,
      child: Column(
        children: [
          SettingsTile(
            icon: AppIcons.lockKey,
            title: l10n.settingsChangePassword,
            subtitle: l10n.settingsChangePasswordDesc,
            onTap: () => UpdatePasswordDialog.show(context),
          ),
          SettingsTile(
            icon: AppIcons.envelopeSimpleOpen,
            title: l10n.settingsEmailVerif,
            subtitle: l10n.settingsEmailVerifDesc,
            trailing: AppStatus(
              label: l10n.settingsVerified,
              color: AppPalette.of(context).accent,
            ),
          ),
          SettingsTile(
            icon: AppIcons.fingerprint,
            title: l10n.settings2fa,
            subtitle: l10n.settings2faDesc,
            onTap: () => MfaSettingsDialog.show(context),
          ),
          SettingsTile(
            icon: AppIcons.clockCounterClockwise,
            title: l10n.settingsActivityHistory,
            subtitle: l10n.settingsActivityHistoryDesc,
            onTap: onActivityHistoryTap,
          ),
        ],
      ),
    );
  }
}
