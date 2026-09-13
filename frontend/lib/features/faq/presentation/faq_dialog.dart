import '../../../../imports.dart';

import 'bloc/question_bloc.dart';
import 'bloc/question_event.dart';
import 'bloc/question_state.dart';
import '../../../shared/data/model/question_model.dart';

/// Popup "Bantuan & FAQ" - versi dialog dari [FaqScreen] (masih dipertahankan
/// sebagai halaman penuh di Routes.userQuestions untuk deep link), dipakai
/// dari Profile (mobile/desktop) dan Pengaturan supaya membuka FAQ tidak
/// perlu berpindah halaman, sama seperti UpdatePasswordDialog/
/// AboutDialogWidget.
class FaqDialog {
  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider<FaqBloc>(
        create: (context) => sl(),
        child: const _FaqDialogBody(),
      ),
    );
  }
}

class _FaqDialogBody extends StatefulWidget {
  const _FaqDialogBody();

  @override
  State<_FaqDialogBody> createState() => _FaqDialogBodyState();
}

class _FaqDialogBodyState extends State<_FaqDialogBody> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<FaqBloc>().add(const FaqEvent.started());
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<QuestionData> _filterFaqData(List<QuestionData> originalList) {
    if (_searchQuery.isEmpty) return originalList;
    final query = _searchQuery.toLowerCase();
    return originalList.where((faq) {
      final matchTitle = faq.title.toLowerCase().contains(query);
      final matchDesc = faq.description.toLowerCase().contains(query);
      return matchTitle || matchDesc;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : const Color(0xFF8391A1);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: isDark ? const Color(0xFF14162A) : Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 480,
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    'Bantuan & FAQ',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: textColor),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child:
                          Icon(Icons.close_rounded, color: textColor, size: 24),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1B1D33)
                      : const Color(0xFFF7F8F9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: isDark ? Colors.white24 : const Color(0xFFE8ECF4)),
                ),
                child: TextField(
                  controller: _searchController,
                  style: TextStyle(color: textColor),
                  decoration: InputDecoration(
                    hintText: 'Cari pertanyaan...',
                    hintStyle: TextStyle(color: greyColor, fontSize: 16),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    suffixIcon: Icon(Icons.search_rounded, color: greyColor),
                  ),
                ),
              ),
            ),
            Flexible(
              child: BlocBuilder<FaqBloc, FaqState>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (state.errorMessage != null) {
                    return Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                        child: Text(state.errorMessage!,
                            style: const TextStyle(color: colorDanger)),
                      ),
                    );
                  }

                  final filteredList = _filterFaqData(state.list);

                  return ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    children: [
                      if (filteredList.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: Text('Pertanyaan tidak ditemukan.',
                                style:
                                    TextStyle(color: greyColor, fontSize: 16)),
                          ),
                        )
                      else
                        ...filteredList.map(_buildFaqAccordionItem),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqAccordionItem(QuestionData faq) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : const Color(0xFF6B7280);

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1B1D33) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: isDark ? Colors.white12 : const Color(0xFFF3F4F6),
              width: 1.5),
        ),
        child: ExpansionTile(
          title: Text(
            faq.title,
            style: TextStyle(
                color: textColor, fontSize: 16, fontWeight: FontWeight.w600),
          ),
          iconColor: textColor,
          collapsedIconColor: textColor,
          childrenPadding:
              const EdgeInsets.only(left: 16, right: 16, bottom: 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              faq.description,
              style: TextStyle(color: greyColor, fontSize: 15, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
