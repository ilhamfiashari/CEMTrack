import 'package:smart_emission_tracker/core/utils/form_validators.dart';
import 'package:smart_emission_tracker/features/admin/about/presentation/bloc/about_event.dart';

import '../../../../imports.dart';
import 'bloc/about_bloc.dart';
import 'bloc/about_state.dart';

class AboutScreen extends StatefulWidget {
  /// True kalau dibuka sebagai popup dari kartu "Kelola Konten Aplikasi" -
  /// menyembunyikan bottomNavigationBar bawaan layar ini.
  final bool embedded;

  const AboutScreen({super.key, this.embedded = false});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final _key = GlobalKey<FormState>();

  final TextEditingController _nameController =
      TextEditingController(text: 'CEMTrack');
  final TextEditingController _versionController =
      TextEditingController(text: '1.4.2');
  final TextEditingController _descController = TextEditingController(
      text:
          'CEMTrack adalah platform AI untuk prediksi dan analisis emisi gas rumah kaca berbasis LSTM, N-BEATS & XAI.');

  @override
  void initState() {
    context.read<AboutBloc>().add(
          const AboutEvent.initial(),
        );
    super.initState();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _versionController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n.adminEditAboutTitle,
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      bottomNavigationBar: widget.embedded
          ? null
          : BottomNavigationBar(
              currentIndex: 4,
              selectedItemColor: kPrimaryColor,
              unselectedItemColor: Colors.grey,
              type: BottomNavigationBarType.fixed,
              selectedFontSize: 10,
              unselectedFontSize: 10,
              iconSize: 22,
              onTap: (index) {
                if (index == 4) {
                  // Sudah di alur Profile (layar ini dibuka dari situ) -
                  // cukup kembali ke layar Profile, tidak perlu buat
                  // instance baru.
                  context.pop();
                  return;
                }
                context.go(Routes.adminHome, extra: index);
              },
              items: [
                const BottomNavigationBarItem(
                    icon: Icon(Icons.grid_view), label: 'Dashboard'),
                const BottomNavigationBarItem(
                    icon: Icon(Icons.person_outline), label: 'User'),
                BottomNavigationBarItem(
                    icon: const Icon(Icons.directions_car_outlined),
                    label: l10n.navKendaraanShort),
                BottomNavigationBarItem(
                    icon: const Icon(Icons.assignment_outlined),
                    label: l10n.adminBottomNavLaporan),
                BottomNavigationBarItem(
                    icon: const Icon(Icons.account_circle_outlined),
                    label: l10n.navProfileShort),
              ],
            ),
      body: SafeArea(
        child: Form(
          key: _key,
          child: BlocConsumer<AboutBloc, AboutState>(
            listener: (context, state) {
              if (state.errorMessage != null) {
                CommonUtils.showSnackbar(
                  context: context,
                  content: state.errorMessage!,
                  bgColor: colorDanger,
                );

                context.pop();
              }

              if (state.data != null) {
                _nameController.text = state.data!.appName;
                _versionController.text = state.data!.version;
                _descController.text = state.data!.description;
              }

              if (state.isUpdateSuccess) {
                CommonUtils.showSnackbar(
                  context: context,
                  content: l10n.adminDataUpdateSuccess,
                );
              }
            },
            builder: (context, state) {
              return Skeletonizer(
                enabled: state.isLoading,
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20.0, vertical: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildInfoBanner(l10n),
                            const SizedBox(height: 32),
                            _buildTextField(
                              label: l10n.adminAppNameLabel,
                              controller: _nameController,
                              maxLength: 30,
                              validator: FormValidators.requiredMinLength(
                                  l10n, 2,
                                  label: l10n.adminValidatorAppName),
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(
                              label: l10n.adminAppVersionLabel,
                              controller: _versionController,
                              maxLength: 20,
                              validator: (value) => FormValidators.version(
                                  l10n, value,
                                  label: l10n.adminValidatorAppVersion),
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(
                              label: l10n.adminAppDescLabel,
                              controller: _descController,
                              maxLength: 500,
                              maxLines: 4,
                              validator: FormValidators.requiredMinLength(
                                  l10n, 10,
                                  label: l10n.adminValidatorAppDesc),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Tombol Simpan Perubahan di bagian paling bawah
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            if (!(_key.currentState?.validate() ?? false)) {
                              return;
                            }

                            context.read<AboutBloc>().add(
                                  AboutEvent.updateData(
                                    appName: _nameController.text,
                                    version: _versionController.text,
                                    description: _descController.text,
                                  ),
                                );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(
                                0xFF4C35F5), // Warna ungu kebiruan sesuai gambar
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            l10n.adminSaveChanges,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBanner(AppLocalizations l10n) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1B33) : const Color(0xFFF6F6FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF14162A) : Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.article_outlined, // Icon dokumen
              color: Color(0xFF4C35F5),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.adminAboutBannerTitle,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.adminAboutBannerDesc,
                  style: TextStyle(
                    color: isDark ? Colors.white60 : const Color(0xFF8391A1),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required int maxLength,
    required String? Function(String?) validator,
    int maxLines = 1,
  }) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : const Color(0xFF8391A1);
    final borderColor = isDark ? Colors.white24 : const Color(0xFFE8ECF4);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLength: maxLength,
          maxLines: maxLines,
          style: TextStyle(
            color: textColor,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            counterStyle: TextStyle(
              color: greyColor,
              fontSize: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF4C35F5)),
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }
}
