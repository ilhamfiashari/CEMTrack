import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_state.dart';

import '../../../../../../imports.dart';
import '../../../domain/models/ai_report_model.dart';
import '../header/admin_page_header.dart';
import 'widgets/fuel_prediction_widget.dart';
import 'widgets/prediction_trend_widget.dart';
import 'widgets/report_summary_grid_widget.dart';
import 'widgets/xai_factors_widget.dart';

/// Laporan prediksi: satu pilihan periode untuk seluruh halaman, lalu hasil
/// per gas, tren satu gas, rincian per bahan bakar, dan faktor model.
class AdminReportWidget extends StatefulWidget {
  const AdminReportWidget({super.key});

  @override
  State<AdminReportWidget> createState() => _AdminReportWidgetState();
}

class _AdminReportWidgetState extends State<AdminReportWidget> {
  @override
  void initState() {
    super.initState();
    context.read<HomeAdminBloc>().add(const HomeAdminEvent.fetchAiReport());
  }

  /// Periode dipakai bersama Dashboard, jadi angkanya di sana ikut dimuat
  /// ulang; laporannya sendiri dimuat oleh pendengar di [build].
  void _changePeriod(String period) => context.read<HomeAdminBloc>()
    ..add(HomeAdminEvent.changePeriod(period: period))
    ..add(const HomeAdminEvent.getDashboardData());

  void _load({String? model}) {
    final bloc = context.read<HomeAdminBloc>();
    bloc.add(
      HomeAdminEvent.fetchAiReport(
        modelType: model ?? bloc.state.selectedModelType,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ColoredBox(
      color: AppPalette.of(context).ground,
      child: SafeArea(
        child: BlocConsumer<HomeAdminBloc, HomeAdminState>(
          listenWhen: (before, after) =>
              before.selectedPeriod != after.selectedPeriod,
          listener: (context, state) => _load(),
          builder: (context, state) => SingleChildScrollView(
            padding: AppPanel.pagePadding(context),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AdminPageHeader(
                      title: l10n.adminReportHeaderTitle,
                      subtitle: l10n.adminReportHeaderSubtitle,
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        AppSegmented<String>(
                          options: {
                            'weekly': l10n.adminNext4Days,
                            'monthly': l10n.adminNext4Months,
                            'yearly': l10n.adminNext4Years,
                          },
                          selected: state.selectedPeriod,
                          onChanged: _changePeriod,
                        ),
                        AppSegmented<String>(
                          options: const {'LSTM': 'LSTM', 'N-BEATS': 'N-BEATS'},
                          selected: state.selectedModelType,
                          onChanged: (model) => _load(model: model),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (state.errorMessage != null &&
                        !state.isLoadingAiReport &&
                        state.aiReportData == null)
                      AppPanel(
                        child: AppMessage(
                          text: l10n.adminReportErrorMessage(
                            state.errorMessage!,
                          ),
                          actionLabel: l10n.activityHistoryRetry,
                          onAction: _load,
                        ),
                      )
                    else
                      Skeletonizer(
                        // Angka contoh hanya menjadi bentuk kerangka.
                        enabled:
                            state.isLoadingAiReport ||
                            state.aiReportData == null,
                        child: _Report(
                          data: state.aiReportData ?? AiReportModel.dummy(),
                          period: state.selectedPeriod,
                          model: state.selectedModelType,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Report extends StatelessWidget {
  const _Report({
    required this.data,
    required this.period,
    required this.model,
  });

  final AiReportModel data;
  final String period;
  final String model;

  @override
  Widget build(BuildContext context) {
    final trend = PredictionTrendWidget(
      data: data,
      period: period,
      model: model,
    );
    final fuel = FuelPredictionWidget(data: data);
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReportSummaryGridWidget(data: data),
          const SizedBox(height: 16),
          if (constraints.maxWidth >= 960)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: trend),
                const SizedBox(width: 16),
                Expanded(flex: 2, child: fuel),
              ],
            )
          else ...[
            trend,
            const SizedBox(height: 16),
            fuel,
          ],
          const SizedBox(height: 16),
          XaiFactorsWidget(data: data),
        ],
      ),
    );
  }
}
