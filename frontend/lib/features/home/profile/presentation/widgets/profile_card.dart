import 'package:smart_emission_tracker/imports.dart';

/// Panel berjudul yang berisi baris-baris [SettingsTile], dipakai di Profil
/// dan Pengaturan (pengguna dan admin).
class ProfileCardWidget extends StatelessWidget {
  final String label;
  final Widget child;

  const ProfileCardWidget({
    super.key,
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      width: double.infinity,
      decoration: AppPanel.decoration(p),
      clipBehavior: Clip.antiAlias,
      // Material transparan di antara kartu berwarna dan baris di dalamnya:
      // tanpa ini efek tekan dilukis di Material ANCESTOR yang tertutup
      // warna kartu.
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Text(label, style: appPanelTitleStyle(p)),
            ),
            child,
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// Satu baris pengaturan: ikon di bidang berwarna aksen, judul, keterangan, dan kontrol di kanan
/// (panah bila barisnya membuka sesuatu).
class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      horizontalTitleGap: 14,
      minLeadingWidth: 38,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: p.accentTint,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 21, color: p.accent),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: p.ink,
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              style: TextStyle(color: p.inkFaint, fontSize: 13, height: 1.4),
            ),
      trailing:
          trailing ??
          (onTap == null
              ? null
              : Icon(AppIcons.caretRight, size: 20, color: p.inkFaint)),
    );
  }
}

/// Putaran kecil di ujung baris selama aksinya berjalan.
class TileProgress extends StatelessWidget {
  const TileProgress({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 18,
    child: CircularProgressIndicator(strokeWidth: 2),
  );
}
