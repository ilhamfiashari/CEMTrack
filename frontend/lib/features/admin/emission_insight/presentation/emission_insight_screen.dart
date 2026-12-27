import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/admin/content/admin_content_items_page.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/create_emission_insight_usecase.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/delete_emission_insight_usecase.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/get_admin_emission_insights_usecase.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/update_emission_insight_usecase.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Halaman admin untuk insight "Tahukah Anda?" di Pengukuran Emisi.
class EmissionInsightScreen extends StatelessWidget {
  const EmissionInsightScreen({super.key, this.embedded = false});

  /// Dibuka sebagai popup dari "Kelola Konten Aplikasi".
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdminContentItemsPage(
      embedded: embedded,
      labels: (
        page: l10n.adminManageInsightTitle,
        add: l10n.adminAddInsight,
        edit: l10n.adminEditInsight,
        empty: l10n.adminNoInsightsYet,
        deleteTitle: l10n.adminDeleteInsightConfirmTitle,
        deleted: l10n.adminInsightDeleted,
        titleField: l10n.adminInsightTitleLabel,
        bodyField: l10n.adminInsightContentLabel,
      ),
      load: () async =>
          (await sl<GetAdminEmissionInsightsUseCase>().call(NoParams())).map(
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
        null => sl<CreateEmissionInsightUseCase>().call(
          CreateEmissionInsightParams(
            title: item.title,
            description: item.description,
            sortOrder: item.sortOrder,
            isActive: item.isActive,
          ),
        ),
        final id => sl<UpdateEmissionInsightUseCase>().call(
          UpdateEmissionInsightParams(
            id: id,
            title: item.title,
            description: item.description,
            sortOrder: item.sortOrder,
            isActive: item.isActive,
          ),
        ),
      },
      delete: (id) => sl<DeleteEmissionInsightUseCase>().call(id),
    );
  }
}
