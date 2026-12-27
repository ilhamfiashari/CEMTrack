import '../../../../imports.dart';
import '../../../shared/data/model/question_model.dart';
import 'bloc/question_bloc.dart';
import 'bloc/question_event.dart';
import 'bloc/question_state.dart';

/// Pencarian dan daftar tanya jawab, untuk popup maupun halaman FAQ.
class FaqView extends StatefulWidget {
  const FaqView({super.key, this.shrinkWrap = false});

  final bool shrinkWrap;

  @override
  State<FaqView> createState() => _FaqViewState();
}

class _FaqViewState extends State<FaqView> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<FaqBloc>().add(const FaqEvent.started());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<QuestionData> _matching(List<QuestionData> all) {
    final query = _search.text.trim().toLowerCase();
    return [
      for (final faq in all)
        if (faq.title.toLowerCase().contains(query) ||
            faq.description.toLowerCase().contains(query))
          faq,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: widget.shrinkWrap ? MainAxisSize.min : MainAxisSize.max,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
          child: AppSearchField(
            controller: _search,
            hint: l10n.faqSearchHint,
            onChanged: (_) => setState(() {}),
          ),
        ),
        Flexible(
          fit: widget.shrinkWrap ? FlexFit.loose : FlexFit.tight,
          child: BlocBuilder<FaqBloc, FaqState>(
            builder: (context, state) {
              final questions = _matching(state.list);
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
                child: AppListBody(
                  isLoading: state.isLoading,
                  hasError: state.errorMessage != null,
                  isEmpty: questions.isEmpty,
                  emptyText: l10n.faqNotFound,
                  onRetry: () =>
                      context.read<FaqBloc>().add(const FaqEvent.started()),
                  child: Column(
                    children: [
                      for (final (i, faq) in questions.indexed) ...[
                        if (i > 0) const Divider(indent: 16, endIndent: 16),
                        _Question(key: ValueKey(faq.id), faq: faq),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({super.key, required this.faq});

  final QuestionData faq;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Material(
      type: MaterialType.transparency,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: p.inkSoft,
        collapsedIconColor: p.inkSoft,
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 40, 18),
        expandedAlignment: Alignment.centerLeft,
        title: Text(
          faq.title,
          style: TextStyle(
            color: p.ink,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [
          Text(
            faq.description,
            style: TextStyle(color: p.inkSoft, fontSize: 14, height: 1.55),
          ),
        ],
      ),
    );
  }
}
