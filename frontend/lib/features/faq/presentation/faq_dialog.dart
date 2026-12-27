import '../../../../imports.dart';
import 'bloc/question_bloc.dart';
import 'faq_view.dart';

/// Popup "Bantuan & FAQ" dari Profil dan Pengaturan; halaman penuhnya
/// ([FaqScreen]) tetap ada untuk tautan langsung.
class FaqDialog {
  static void show(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => BlocProvider<FaqBloc>(
      create: (_) => sl(),
      child: AppDialog(
        title: AppLocalizations.of(context)!.settingsFaq,
        maxWidth: 560,
        scrollable: false,
        padding: EdgeInsets.zero,
        child: const FaqView(shrinkWrap: true),
      ),
    ),
  );
}
