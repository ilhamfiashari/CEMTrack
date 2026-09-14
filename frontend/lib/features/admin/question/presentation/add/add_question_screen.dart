import 'package:smart_emission_tracker/core/utils/form_validators.dart';
import 'package:smart_emission_tracker/features/admin/question/presentation/bloc/question_event.dart';
import 'package:smart_emission_tracker/shared/data/model/question_model.dart';

import '../../../../../imports.dart';
import '../bloc/question_bloc.dart';
import '../bloc/question_state.dart';

class AddQuestionScreen extends StatefulWidget {
  final QuestionData? question;

  /// True kalau dibuka sebagai popup dari [QuestionScreen] (yang sendiri
  /// bisa dibuka sebagai popup dari kartu "Kelola Konten Aplikasi") -
  /// menyembunyikan bottomNavigationBar bawaan layar ini, sama seperti
  /// About/EcoTips/dst.
  final bool embedded;

  const AddQuestionScreen({
    super.key,
    this.question,
    this.embedded = false,
  });

  @override
  State<AddQuestionScreen> createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends State<AddQuestionScreen> {
  final _key = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  bool get _isEditMode => widget.question != null;

  @override
  void initState() {
    super.initState();
    final question = widget.question;
    if (question != null) {
      _titleController.text = question.title;
      _descController.text = question.description;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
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
          _isEditMode ? l10n.adminEditFaqTitleShort : l10n.adminAddFaqNew,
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
          child: BlocConsumer<QuestionBloc, QuestionState>(
            listener: (context, state) {
              if (state.errorMessage != null) {
                CommonUtils.showSnackbar(
                    context: context,
                    content: state.errorMessage!,
                    bgColor: colorDanger);
              }

              if (state.isQuestionAdded || state.isQuestionEdited) {
                context.pop(true);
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
                              label: l10n.adminQuestionFieldLabel,
                              controller: _titleController,
                              maxLength: 100,
                              hintText: l10n.adminQuestionHint,
                              validator: FormValidators.requiredMinLength(
                                  l10n, 5,
                                  label: l10n.adminValidatorQuestion),
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(
                              label: l10n.adminAnswerFieldLabel,
                              controller: _descController,
                              maxLength: 500,
                              maxLines: 5,
                              hintText: l10n.adminAnswerHint,
                              validator: FormValidators.requiredMinLength(
                                  l10n, 10,
                                  label: l10n.adminValidatorAnswer),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Tombol Simpan di bagian paling bawah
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

                            final question = widget.question;
                            if (question != null) {
                              context.read<QuestionBloc>().add(
                                    QuestionEvent.editQuestion(
                                      id: question.id,
                                      title: _titleController.text,
                                      description: _descController.text,
                                    ),
                                  );
                            } else {
                              context.read<QuestionBloc>().add(
                                    QuestionEvent.addQuestion(
                                      title: _titleController.text,
                                      description: _descController.text,
                                    ),
                                  );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(0xFF4C35F5), // Warna ungu kebiruan
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            _isEditMode
                                ? l10n.adminSaveChanges
                                : l10n.adminSaveFaq,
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
              Icons.post_add_rounded, // Icon tambah dokumen/data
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
                  _isEditMode
                      ? l10n.adminEditFaqTitleShort
                      : l10n.adminCreateFaqBannerTitle,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isEditMode
                      ? l10n.adminEditFaqBannerDesc
                      : l10n.adminCreateFaqBannerDesc,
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
    String? hintText,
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
            hintText: hintText,
            hintStyle: TextStyle(
              color: greyColor,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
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
