import 'package:smart_emission_tracker/core/utils/form_validators.dart';
import 'package:smart_emission_tracker/features/admin/content/admin_content_page.dart';
import 'package:smart_emission_tracker/shared/data/model/question_model.dart';

import '../../../../../imports.dart';
import '../bloc/question_bloc.dart';
import '../bloc/question_event.dart';
import '../bloc/question_state.dart';

/// Menambah FAQ, atau mengubah [question].
class AddQuestionScreen extends StatefulWidget {
  const AddQuestionScreen({super.key, this.question, this.embedded = false});

  final QuestionData? question;

  /// Dibuka sebagai popup dari [QuestionScreen].
  final bool embedded;

  @override
  State<AddQuestionScreen> createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends State<AddQuestionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.question?.title);
  late final _answer = TextEditingController(
    text: widget.question?.description,
  );

  @override
  void dispose() {
    _title.dispose();
    _answer.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final question = widget.question;
    context.read<QuestionBloc>().add(
      question == null
          ? QuestionEvent.addQuestion(
              title: _title.text,
              description: _answer.text,
            )
          : QuestionEvent.editQuestion(
              id: question.id,
              title: _title.text,
              description: _answer.text,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEditing = widget.question != null;
    return BlocConsumer<QuestionBloc, QuestionState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          CommonUtils.showSnackbar(
            context: context,
            content: state.errorMessage!,
            bgColor: colorDanger,
          );
        }
        if (state.isQuestionAdded || state.isQuestionEdited) context.pop(true);
      },
      builder: (context, state) => AdminContentPage(
        title: isEditing ? l10n.adminEditFaqTitleShort : l10n.adminAddFaqNew,
        embedded: widget.embedded,
        footer: [
          AppSubmitButton(
            label: isEditing ? l10n.adminSaveChanges : l10n.adminSaveFaq,
            isLoading: state.isLoading,
            onPressed: _save,
          ),
        ],
        child: AdminContentForm(
          formKey: _formKey,
          intro: isEditing
              ? l10n.adminEditFaqBannerDesc
              : l10n.adminCreateFaqBannerDesc,
          children: [
            AppTextField(
              label: l10n.adminQuestionFieldLabel,
              controller: _title,
              hint: l10n.adminQuestionHint,
              maxLength: 100,
              validator: FormValidators.requiredMinLength(
                l10n,
                5,
                label: l10n.adminValidatorQuestion,
              ),
            ),
            AppTextField(
              label: l10n.adminAnswerFieldLabel,
              controller: _answer,
              hint: l10n.adminAnswerHint,
              maxLength: 500,
              lines: 5,
              validator: FormValidators.requiredMinLength(
                l10n,
                10,
                label: l10n.adminValidatorAnswer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
