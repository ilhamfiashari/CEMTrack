import '../../../imports.dart';
import '../../add_vehicle/presentation/widgets/vehicle_picker_bottom_sheet.dart';
import '../profile/presentation/widgets/profile_card.dart';
import 'auto_drive_controller.dart';

/// Meminta persetujuan sekali sebelum lokasi dibaca di latar belakang.
/// True bila pengguna mengaktifkannya.
Future<bool> askForAutoDrive(BuildContext context) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _AutoDriveConsent(),
    ) ??
    false;

class _AutoDriveConsent extends StatelessWidget {
  const _AutoDriveConsent();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    Widget point(DuotoneIconData icon, String title, String text) => Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIconTile(icon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: p.ink,
                    fontSize: 14.5,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: TextStyle(
                    color: p.inkSoft,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return Material(
      color: p.surface,
      clipBehavior: Clip.antiAlias,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppPalette.panelRadius),
      ),
      child: SafeArea(
        top: false,
        child: AppDialogFrame(
          title: l10n.autoDriveAskTitle,
          closable: false,
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.autoDriveLater),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.autoDriveEnable),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.autoDriveAskBody,
                style: TextStyle(color: p.inkSoft, fontSize: 14, height: 1.5),
              ),
              point(
                AppDuotone.steeringWheel,
                l10n.autoDriveAskMotion,
                l10n.autoDriveAskMotionDesc,
              ),
              point(
                AppDuotone.bellRinging,
                l10n.autoDriveAskBackground,
                l10n.autoDriveAskBackgroundDesc,
              ),
              point(
                AppDuotone.lightning,
                l10n.autoDriveAskBattery,
                l10n.autoDriveAskBatteryDesc,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _statusOf(AutoDriveController auto, AppLocalizations l10n) {
  if (auto.endsItself) return l10n.autoDriveMeasuring;
  if (!auto.enabled) return l10n.autoDriveOff;
  return auto.phase == AutoDrivePhase.off
      ? l10n.autoDriveNoLocation
      : l10n.autoDriveOn;
}

/// Sakelar pengukuran otomatis dan kendaraan yang dipakainya, untuk layar
/// pengukuran. Kosong di perangkat yang tidak mendukungnya.
class AutoDriveCard extends StatelessWidget {
  const AutoDriveCard({super.key});

  @override
  Widget build(BuildContext context) {
    final auto = AutoDriveController.instance;
    if (auto == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    return ListenableBuilder(
      listenable: auto,
      builder: (context, _) {
        final vehicle = auto.vehicle;
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: AppPanel.decoration(p),
          clipBehavior: Clip.antiAlias,
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
                  child: Row(
                    children: [
                      AppIconTile(
                        AppDuotone.steeringWheel,
                        color: auto.enabled ? null : p.inkFaint,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.autoDriveTitle,
                              style: TextStyle(
                                color: p.ink,
                                fontSize: 14.5,
                                height: 1.35,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              _statusOf(auto, l10n),
                              style: TextStyle(
                                color: p.inkSoft,
                                fontSize: 12.5,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Switch(value: auto.enabled, onChanged: auto.setEnabled),
                    ],
                  ),
                ),
                if (auto.enabled && vehicle != null) ...[
                  const Divider(indent: 16, endIndent: 16),
                  InkWell(
                    onTap: () async {
                      final picked = await showVehiclePicker(context);
                      if (picked != null) await auto.remember(picked);
                    },
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 13),
                      child: Row(
                        children: [
                          Icon(
                            vehicleIconOf(
                              vehicle.vehicleName,
                              engineCapacity: vehicle.engineCapacity,
                            ),
                            size: 20,
                            color: p.accent,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${vehicle.vehicleName} · ${vehicle.plateNumber}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.ink,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Icon(
                            AppIcons.caretRight,
                            size: 16,
                            color: p.inkFaint,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Sakelar yang sama sebagai baris Pengaturan.
class AutoDriveTile extends StatelessWidget {
  const AutoDriveTile({super.key});

  @override
  Widget build(BuildContext context) {
    final auto = AutoDriveController.instance;
    if (auto == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: auto,
      builder: (context, _) => SettingsTile(
        icon: AppIcons.steeringWheel,
        title: l10n.autoDriveTitle,
        subtitle: _statusOf(auto, l10n),
        trailing: Switch(value: auto.enabled, onChanged: auto.setEnabled),
      ),
    );
  }
}
