import 'package:smart_emission_tracker/imports.dart'; // Menyesuaikan base import project Anda

import 'bloc/question_bloc.dart';
import 'bloc/question_event.dart';
import 'bloc/question_state.dart';
import '../../../../shared/data/model/question_model.dart'; // Menyesuaikan path model QuestionData

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // Memicu pengambilan data FAQ dari backend saat screen pertama kali dibuka
    context.read<FaqBloc>().add(const FaqEvent.started());

    // Listen perubahan pada kolom pencarian untuk memperbarui filter secara lokal
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Fungsi untuk menyaring data secara lokal.
  /// Jika query kosong, fungsi langsung mengembalikan seluruh list asli dari bloc.
  List<QuestionData> _filterFaqData(List<QuestionData> originalList) {
    if (_searchQuery.isEmpty) {
      return originalList;
    }

    return originalList.where((faq) {
      final query = _searchQuery.toLowerCase();
      final matchTitle = faq.title.toLowerCase().contains(query);
      final matchDesc = faq.description.toLowerCase().contains(query);
      return matchTitle || matchDesc;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          'Bantuan & FAQ',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.close_rounded, color: textColor, size: 24),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        selectedItemColor: kPrimaryColor,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          if (index == 2) {
            // Sudah di alur Profile (layar ini dibuka dari situ) - cukup
            // kembali ke layar Profile, tidak perlu buat instance baru.
            context.pop();
            return;
          }
          context.go(Routes.home, extra: index == 0 ? 0 : index + 1);
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.history_outlined), label: 'Riwayat'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Search Bar Section
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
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
                    hintStyle: TextStyle(
                        color:
                            isDark ? Colors.white60 : const Color(0xFF9CA3AF),
                        fontSize: 14),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    suffixIcon: Icon(Icons.search_rounded,
                        color:
                            isDark ? Colors.white60 : const Color(0xFF8391A1)),
                  ),
                ),
              ),
            ),

            // 2. FAQ List Section handled by BLoC & Local Filtering
            Expanded(
              child: BlocBuilder<FaqBloc, FaqState>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Color(0xFF4C35F5)),
                      ),
                    );
                  }

                  if (state.errorMessage != null) {
                    return Center(
                      child: Text(
                        state.errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  // Terapkan fungsi filter lokal pada list dari State Bloc
                  final filteredList = _filterFaqData(state.list);

                  return ListView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20.0, vertical: 16.0),
                    children: [
                      Text(
                        'Pertanyaan Umum',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (filteredList.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 32.0),
                          child: Center(
                            child: Text(
                              'Pertanyaan tidak ditemukan.',
                              style: TextStyle(
                                  color: isDark
                                      ? Colors.white60
                                      : const Color(0xFF8391A1),
                                  fontSize: 14),
                            ),
                          ),
                        )
                      else
                        ...filteredList
                            .map((faq) => _buildFaqAccordionItem(faq)),

                      // const SizedBox(height: 16),

                      // // 3. Bottom Banner "Masih butuh bantuan?"
                      // _buildContactBanner(),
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

  /// Widget Item Accordion / ExpansionTile dengan kustomisasi border radius & garis divider hilang
  Widget _buildFaqAccordionItem(QuestionData faq) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : const Color(0xFF6B7280);

    return Theme(
      data: Theme.of(context).copyWith(
        dividerColor: Colors
            .transparent, // Menghilangkan garis pembatas default ExpansionTile
      ),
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
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          iconColor: textColor,
          collapsedIconColor: textColor,
          childrenPadding:
              const EdgeInsets.only(left: 16, right: 16, bottom: 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              faq.description,
              style: TextStyle(
                color: greyColor,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
