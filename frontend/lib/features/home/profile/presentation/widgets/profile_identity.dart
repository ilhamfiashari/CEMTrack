import 'package:smart_emission_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Susunan halaman Profil, sama untuk pengguna dan admin: siapa pemilik akunnya
/// lebih dulu, lalu angka ringkasnya, lalu data pribadinya. Di layar lebar data
/// pribadi berdiri di kolom kanan.
class ProfileLayout extends StatelessWidget {
  const ProfileLayout({
    super.key,
    required this.identity,
    required this.stats,
    required this.info,
  });

  final Widget identity;
  final Widget stats;
  final Widget info;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final main = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [identity, const SizedBox(height: 18), stats],
      );
      if (constraints.maxWidth < 980) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [main, const SizedBox(height: 18), info],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: main),
          const SizedBox(width: 18),
          Expanded(flex: 2, child: info),
        ],
      );
    },
  );
}

/// Foto, nama, peran dan email pemilik akun; sama untuk pengguna dan admin.
class ProfileIdentityCard extends StatelessWidget {
  final UserEntity? user;
  final String roleLabel;
  final VoidCallback onEdit;

  const ProfileIdentityCard({
    super.key,
    required this.user,
    required this.roleLabel,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final soft = TextStyle(color: p.inkSoft, fontSize: 14, height: 1.5);
    final edit = OutlinedButton(
      onPressed: onEdit,
      child: Text(l10n.profileEditProfileButton),
    );
    return AppPanel(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 480;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AppThumbnail(
                    imageUrl: user?.imageUrl,
                    name: user?.name ?? '',
                    size: 72,
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Nama selalu tampil penuh, membungkus bila panjang.
                        Text(
                          user?.name ?? '-',
                          style: TextStyle(
                            color: p.ink,
                            fontSize: 20,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -.2,
                          ),
                        ),
                        Text(
                          [
                            roleLabel,
                            if (user?.userName.isNotEmpty ?? false)
                              '@${user!.userName}',
                          ].join(' · '),
                          style: soft,
                        ),
                        Text(user?.email ?? '-', style: soft),
                      ],
                    ),
                  ),
                  if (wide) ...[const SizedBox(width: 14), edit],
                ],
              ),
              if (!wide) ...[const SizedBox(height: 16), edit],
            ],
          );
        },
      ),
    );
  }
}

/// Data pribadi sebagai daftar label dan nilai; [extra] ditambahkan di bawah.
class PersonalInfoCard extends StatelessWidget {
  final UserEntity? user;
  final Map<String, String> extra;

  const PersonalInfoCard({
    super.key,
    required this.user,
    this.extra = const {},
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String filled(String? value) =>
        value == null || value.isEmpty ? l10n.profileNotFilled : value;
    return AppPanel(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.profilePersonalInfoTitle,
            style: appPanelTitleStyle(AppPalette.of(context)),
          ),
          const SizedBox(height: 6),
          AppDetailList(
            items: {
              l10n.profileFullName: filled(user?.name),
              l10n.profileEmail: filled(user?.email),
              l10n.profilePhoneNumber: filled(user?.phone),
              l10n.profileDateOfBirth: user?.dateOfBirth == null
                  ? l10n.profileNotFilled
                  : DateFormat('d MMMM yyyy').format(user!.dateOfBirth!),
              l10n.profileGender: filled(user?.gender),
              l10n.profileAddress: filled(user?.address),
              ...extra,
            },
          ),
        ],
      ),
    );
  }
}
