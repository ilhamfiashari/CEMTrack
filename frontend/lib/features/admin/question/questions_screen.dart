// ignore_for_file: deprecated_member_use

import 'package:smart_emission_tracker/imports.dart';

import '../../../shared/data/model/question_model.dart';
import 'presentation/bloc/question_bloc.dart';
import 'presentation/bloc/question_event.dart';
import 'presentation/bloc/question_state.dart';

class QuestionScreen extends StatefulWidget {
  const QuestionScreen({super.key});

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  // Tampungan list lokal untuk menangani perubahan urutan secara instan di UI
  List<QuestionData> faqData = [];

  @override
  void initState() {
    super.initState();
    // Memanggil data FAQ pertama kali saat halaman dibuka
    context.read<QuestionBloc>().add(const QuestionEvent.started());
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
          'Edit Bantuan & FAQ',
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
        child: BlocConsumer<QuestionBloc, QuestionState>(
          listener: (context, state) {
            if (state.errorMessage != null) {
              CommonUtils.showSnackbar(
                  context: context,
                  content: state.errorMessage!,
                  bgColor: colorDanger);
            }

            // Setiap kali database sukses memperbarui data, sinkronisasikan list lokal
            if (!state.isLoading && state.list.isNotEmpty) {
              setState(() {
                faqData = List.from(state.list);
              });
            }
          },
          builder: (context, state) {
            // Menampilkan loading indikator jika data pertama kali dimuat dan list lokal masih kosong
            if (state.isLoading && faqData.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4C35F5)),
                ),
              );
            }

            return Column(
              children: [
                Expanded(
                  child: ReorderableListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20.0, vertical: 16.0),
                    header: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeaderBanner(),
                        const SizedBox(height: 24),
                        Text(
                          'Daftar FAQ',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                    itemCount: faqData.length,
                    buildDefaultDragHandles: false,
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        // 1. Logika lokal merubah posisi item di UI secara instan
                        if (newIndex > oldIndex) {
                          newIndex -= 1;
                        }
                        final item = faqData.removeAt(oldIndex);
                        faqData.insert(newIndex, item);
                      });

                      // 2. Mengambil semua ID dari susunan urutan list yang baru
                      final List<int> orderedIds =
                          faqData.map((item) => item.id).toList();

                      // 3. Mengirimkan list ID tersebut ke backend via BLoC Event
                      context.read<QuestionBloc>().add(
                            QuestionEvent.changeOrder(ids: orderedIds),
                          );
                    },
                    itemBuilder: (context, index) {
                      final faq = faqData[index];
                      return _buildFaqCard(
                        // Menggunakan faq.id sebagai ValueKey agar widget tree stabil saat di-drag
                        key: ValueKey(faq.id),
                        index: index,
                        faq: faq,
                      );
                    },
                  ),
                ),
                // Tombol Tambah FAQ Baru
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () {
                        context.push(Routes.addQuestions).then(
                          (value) {
                            if (value != null && context.mounted) {
                              context.read<QuestionBloc>().add(
                                    const QuestionEvent.started(),
                                  );
                            }
                          },
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                            color: Color(0xFF4C35F5), width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add,
                            color: Color(0xFF4C35F5),
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Tambah FAQ Baru',
                            style: TextStyle(
                              color: Color(0xFF4C35F5),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderBanner() {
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
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF14162A) : Colors.white,
              shape: BoxShape.circle,
            ),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFF2CB5D3),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.question_mark_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kelola pertanyaan & jawaban',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tambah, ubah, atau hapus FAQ yang\nsering ditanyakan pengguna.',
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

  Widget _buildFaqCard({
    required Key key,
    required int index,
    required QuestionData faq,
  }) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : const Color(0xFF8391A1);

    return Dismissible(
      key: key,
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: colorDanger,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Colors.white,
        ),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('Hapus FAQ'),
                content: const Text(
                  'Apakah Anda yakin ingin menghapus FAQ ini?',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: const Text('Batal'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    child: const Text(
                      'Hapus',
                      style: TextStyle(color: colorDanger),
                    ),
                  ),
                ],
              ),
            ) ??
            false;
      },
      onDismissed: (direction) {
        setState(() {
          faqData.removeWhere((item) => item.id == faq.id);
        });
        context.read<QuestionBloc>().add(
              QuestionEvent.deleteQuestion(id: faq.id),
            );
      },
      child: GestureDetector(
        onTap: () async {
          final value = await context.push(Routes.editQuestions, extra: faq);
          if (value != null && mounted) {
            context.read<QuestionBloc>().add(
                  const QuestionEvent.started(),
                );
          }
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF14162A) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: const EdgeInsets.only(top: 2.0),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.grab,
                    child: Icon(
                      Icons.format_list_bulleted_rounded,
                      color: greyColor,
                      size: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      faq.title,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      faq.description,
                      style: TextStyle(
                        color: greyColor,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: greyColor,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
