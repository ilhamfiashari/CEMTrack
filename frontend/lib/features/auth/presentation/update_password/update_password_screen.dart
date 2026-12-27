import 'package:smart_emission_tracker/imports.dart';

import 'update_password_form.dart';

/// "Ubah Password" sebagai halaman penuh, untuk tautan langsung ke
/// Routes.updatePassword; dari dalam aplikasi dipakai popup-nya.
class UpdatePasswordScreen extends StatefulWidget {
  const UpdatePasswordScreen({super.key});

  @override
  State<UpdatePasswordScreen> createState() => _UpdatePasswordScreenState();
}

class _UpdatePasswordScreenState extends State<UpdatePasswordScreen> {
  // Halaman ini dipakai pengguna dan admin, jadi menu bawahnya mengikuti
  // peran yang sedang masuk.
  String? _role;

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    final role = await CommonUtils.readFromSecureStorage(
      key: CommonConstants.role,
    );
    if (mounted) setState(() => _role = role);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return UpdatePasswordForm(
      builder: (context, fields, submit) => AppPage(
        title: l10n.updatePasswordTitle,
        maxWidth: 520,
        navigation: _buildBottomNav(),
        footer: [submit],
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: AppPanel(child: fields),
        ),
      ),
    );
  }

  Widget? _buildBottomNav() {
    // Sambil role belum selesai dibaca dari secure storage, jangan
    // tampilkan nav bar dulu daripada sempat salah render varian user/admin.
    if (_role == null) return null;

    final isAdmin = _role == 'admin' || _role == 'superadmin';

    if (isAdmin) {
      return AppBottomBar(
        destinations: adminDestinations(
          AppLocalizations.of(context)!,
          short: true,
        ),
        selectedIndex: 4,
        onSelected: (index) {
          if (index == 4) {
            context.pop();
            return;
          }
          context.go(Routes.adminHome, extra: index);
        },
      );
    }

    return AppBottomBar(
      destinations: userDestinations(
        AppLocalizations.of(context)!,
        short: true,
      ),
      selectedIndex: 5,
      onSelected: (index) {
        if (index == 5) {
          context.pop();
          return;
        }
        context.go(Routes.home, extra: index);
      },
    );
  }
}
