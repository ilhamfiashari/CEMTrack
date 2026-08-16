import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/get_emission_insight_usecase.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/update_emission_insight_usecase.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Halaman admin untuk mengelola teks insight yang tampil di kartu
/// "Tahukah Anda?" pada halaman Pengukuran Emisi (Home) sisi pengguna.
class EmissionInsightScreen extends StatefulWidget {
  const EmissionInsightScreen({super.key});

  @override
  State<EmissionInsightScreen> createState() => _EmissionInsightScreenState();
}

class _EmissionInsightScreenState extends State<EmissionInsightScreen> {
  final _key = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);

    final result = await sl<GetEmissionInsightUseCase>().call(NoParams());
    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() => _isLoading = false);
        CommonUtils.showSnackbar(
          context: context,
          content: failure.message,
          bgColor: colorDanger,
        );
      },
      (insight) {
        setState(() {
          _isLoading = false;
          _titleController.text = insight.title;
          _descController.text = insight.description;
        });
      },
    );
  }

  Future<void> _save() async {
    if (!(_key.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);

    final result = await sl<UpdateEmissionInsightUseCase>().call(
      UpdateEmissionInsightParams(
        title: _titleController.text,
        description: _descController.text,
      ),
    );
    if (!mounted) return;

    setState(() => _isSaving = false);

    result.fold(
      (failure) => CommonUtils.showSnackbar(
        context: context,
        content: failure.message,
        bgColor: colorDanger,
      ),
      (_) => CommonUtils.showSnackbar(
        context: context,
        content: 'Sukses mengubah data',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          'Kelola Insight Pengukuran Emisi',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 4,
        selectedItemColor: kPrimaryColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        iconSize: 22,
        onTap: (index) {
          if (index == 4) {
            // Sudah di alur Profile (layar ini dibuka dari situ) - cukup
            // kembali ke layar Profile, tidak perlu buat instance baru.
            context.pop();
            return;
          }
          context.go(Routes.adminHome, extra: index);
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.grid_view), label: 'Dashboard'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'User'),
          BottomNavigationBarItem(
              icon: Icon(Icons.directions_car_outlined), label: 'Kendaraan'),
          BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined), label: 'Laporan'),
          BottomNavigationBarItem(
              icon: Icon(Icons.account_circle_outlined), label: 'Profile'),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _key,
          child: Skeletonizer(
            enabled: _isLoading,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20.0, vertical: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoBanner(),
                        const SizedBox(height: 32),
                        _buildTextField(
                          label: 'Judul Insight',
                          controller: _titleController,
                          maxLength: 100,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          label: 'Isi Insight',
                          controller: _descController,
                          maxLength: 500,
                          maxLines: 4,
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4C35F5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Text(
                              'Simpan Perubahan',
                              style: TextStyle(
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
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBanner() {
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
              Icons.eco_outlined,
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
                  'Insight Pengukuran Emisi',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Teks ini akan ditampilkan di kartu "Tahukah Anda?"\n'
                  'pada halaman Pengukuran Emisi milik pengguna.',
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
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Field Harus Diisi';
            }

            return null;
          },
        ),
      ],
    );
  }
}
