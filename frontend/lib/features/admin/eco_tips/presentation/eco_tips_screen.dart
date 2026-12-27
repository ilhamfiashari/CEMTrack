import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/admin/content/admin_content_items_page.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/usecases/create_eco_tip_usecase.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/usecases/delete_eco_tip_usecase.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/usecases/get_admin_eco_tips_usecase.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/usecases/update_eco_tip_usecase.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Halaman admin untuk tips "Tips Ramah Lingkungan" di sisi pengguna.
class EcoTipsScreen extends StatelessWidget {
  const EcoTipsScreen({super.key, this.embedded = false});

  /// Dibuka sebagai popup dari "Kelola Konten Aplikasi".
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdminContentItemsPage(
      embedded: embedded,
      labels: (
        page: l10n.adminManageEcoTipsTitle,
        add: l10n.adminAddTip,
        edit: l10n.adminEditTip,
        empty: l10n.adminNoTipsYet,
        deleteTitle: l10n.adminDeleteTipConfirmTitle,
        deleted: l10n.adminTipDeleted,
        titleField: l10n.adminTipTitleLabel,
        bodyField: l10n.adminTipContentLabel,
      ),
      load: () async =>
          (await sl<GetAdminEcoTipsUseCase>().call(NoParams())).map(
            (items) => [
              for (final item in items)
                (
                  id: item.id,
                  title: item.title,
                  description: item.description,
                  sortOrder: item.sortOrder,
                  isActive: item.isActive,
                ),
            ],
          ),
      save: (item) => switch (item.id) {
        null => sl<CreateEcoTipUseCase>().call(
          CreateEcoTipParams(
            title: item.title,
            description: item.description,
            sortOrder: item.sortOrder,
            isActive: item.isActive,
          ),
        ),
        final id => sl<UpdateEcoTipUseCase>().call(
          UpdateEcoTipParams(
            id: id,
            title: item.title,
            description: item.description,
            sortOrder: item.sortOrder,
            isActive: item.isActive,
          ),
        ),
      },
      delete: (id) => sl<DeleteEcoTipUseCase>().call(id),
    );
  }
}
