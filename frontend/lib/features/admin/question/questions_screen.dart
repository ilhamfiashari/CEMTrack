import 'package:smart_emission_tracker/features/admin/content/admin_content_page.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/confirmation_dialog_widget.dart';

import '../../../shared/data/model/question_model.dart';
import '../home_admin/presentation/widgets/settings/admin_content_popup.dart';
import 'presentation/add/add_question_screen.dart';
import 'presentation/bloc/question_bloc.dart';
import 'presentation/bloc/question_event.dart';
import 'presentation/bloc/question_state.dart';

/// Halaman admin untuk "Bantuan & FAQ"; urutannya diatur dengan menyeret.
class QuestionScreen extends StatefulWidget {
  const QuestionScreen({super.key, this.embedded = false});

  /// Dibuka sebagai popup dari "Kelola Konten Aplikasi".
  final bool embedded;

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  /// Salinan lokal supaya urutan dan penghapusan langsung terlihat.
  List<QuestionData> _questions = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() =>
      context.read<QuestionBloc>().add(const QuestionEvent.started());

  Future<void> _openForm([QuestionData? question]) async {
    final saved = await AdminContentPopup.show<bool>(
      context,
      BlocProvider<QuestionBloc>(
        create: (_) => sl(),
        child: AddQuestionScreen(embedded: true, question: question),
      ),
    );
    if (saved == true && mounted) _load();
  }

  void _confirmDelete(QuestionData question) {
    final l10n = AppLocalizations.of(context)!;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => ConfirmationDialogWidget(
        title: l10n.adminDeleteFaqTitle,
        content: l10n.adminDeleteFaqConfirmContent,
        confirmLabel: l10n.vehiclesDeleteButton,
        danger: true,
        onConfirm: () {
          Navigator.of(dialogContext).pop();
          setState(() => _questions.remove(question));
          context.read<QuestionBloc>().add(
            QuestionEvent.deleteQuestion(id: question.id),
          );
        },
      ),
    );
  }

  void _reorder(int from, int to) {
    setState(() => _questions.insert(to, _questions.removeAt(from)));
    context.read<QuestionBloc>().add(
      QuestionEvent.changeOrder(ids: [for (final q in _questions) q.id]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdminContentPage(
      title: l10n.adminEditFaqTitle,
      embedded: widget.embedded,
      action: FilledButton.icon(
        onPressed: _openForm,
        icon: const Icon(Icons.add_rounded, size: 18),
        label: Text(l10n.adminAddFaqNew),
      ),
      child: BlocConsumer<QuestionBloc, QuestionState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            CommonUtils.showSnackbar(
              context: context,
              content: state.errorMessage!,
              bgColor: colorDanger,
            );
          }
          if (!state.isLoading && state.list.isNotEmpty) {
            setState(() => _questions = List.of(state.list));
          }
        },
        builder: (context, state) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: AppPanel(
            padding: const EdgeInsets.fromLTRB(8, 20, 8, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: AdminContentIntro(l10n.adminManageFaqBannerDesc),
                ),
                const SizedBox(height: 10),
                AppListBody(
                  isLoading: state.isLoading && _questions.isEmpty,
                  hasError: state.errorMessage != null && _questions.isEmpty,
                  isEmpty: _questions.isEmpty,
                  onRetry: _load,
                  child: ReorderableListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    buildDefaultDragHandles: false,
                    itemCount: _questions.length,
                    onReorderItem: _reorder,
                    itemBuilder: (context, i) => _QuestionRow(
                      key: ValueKey(_questions[i].id),
                      index: i,
                      question: _questions[i],
                      onEdit: () => _openForm(_questions[i]),
                      onDelete: () => _confirmDelete(_questions[i]),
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
}

class _QuestionRow extends StatelessWidget {
  const _QuestionRow({
    super.key,
    required this.index,
    required this.question,
    required this.onEdit,
    required this.onDelete,
  });

  final int index;
  final QuestionData question;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    return Material(
      color: p.surface,
      child: Column(
        children: [
          if (index > 0) const Divider(indent: 12, endIndent: 12),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ReorderableDragStartListener(
                  index: index,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.grab,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: Icon(
                        Icons.drag_indicator_rounded,
                        size: 20,
                        color: p.inkFaint,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        question.title,
                        style: TextStyle(
                          color: p.ink,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        question.description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.inkSoft,
                          fontSize: 13.5,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: l10n.vehiclesEditButton,
                  onPressed: onEdit,
                  icon: Icon(Icons.edit_outlined, size: 18, color: p.inkSoft),
                ),
                IconButton(
                  tooltip: l10n.vehiclesDeleteButton,
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: p.danger,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
