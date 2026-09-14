import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_state.dart';
import '../../../../../../imports.dart';
import '../../../domain/models/ai_report_model.dart';
import '../../dashboard_colors.dart';
import 'widgets/gas_prediction_detail_widget.dart';
import 'widgets/report_header_widget.dart';
import 'widgets/report_static_card.dart';
import 'widgets/report_summary_grid_widget.dart';
import 'widgets/report_filter_widget.dart';
import 'widgets/prediction_trend_widget.dart';
import 'widgets/report_expansion_list_widget.dart';

class AdminReportWidget extends StatefulWidget {
  const AdminReportWidget({super.key});

  @override
  State<AdminReportWidget> createState() => _AdminReportWidgetState();
}

class _AdminReportWidgetState extends State<AdminReportWidget> {
  @override
  void initState() {
    super.initState();
    // Memicu pengambilan data AI Report saat widget diinisialisasi
    context.read<HomeAdminBloc>().add(const HomeAdminEvent.fetchAiReport());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: DashboardColors.background,
      body: SafeArea(
        child: BlocBuilder<HomeAdminBloc, HomeAdminState>(
          builder: (context, state) {
            // Menangani state error
            if (state.errorMessage != null && state.aiReportData == null) {
              return Center(
                  child:
                      Text(l10n.adminReportErrorMessage(state.errorMessage!)));
            }

            return Skeletonizer(
              enabled: state.isLoadingAiReport,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isDesktop = constraints.maxWidth >= 1024;

                  // Padding luar SAMA PERSIS dengan Dashboard/Manajemen
                  // User/Kendaraan (dan sisi User) - sebelumnya halaman ini
                  // satu-satunya yang beda sendiri (28 desktop/0 mobile,
                  // plus tiap widget anak menambah padding horizontal 20
                  // sendiri-sendiri sehingga dobel).
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1440),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Bagian 1: Header (Judul & deskripsi)
                            const ReportHeaderWidget(),
                            const SizedBox(height: 24),

                            // Bagian 2: Grid Ringkasan Emisi
                            ReportSummaryGridWidget(
                              data: state.aiReportData ?? AiReportModel.dummy(),
                            ),
                            const SizedBox(height: 24),

                            // Bagian 3: Filter Periode & Tanggal
                            const ReportFilterWidget(),
                            const SizedBox(height: 24),

                            // Bagian 4: Grafik Tren Prediksi + Prediksi per
                            // Gas berdampingan (bukan ditumpuk) di layar
                            // lebar, menyamai mockup.
                            if (isDesktop)
                              // TIDAK pakai IntrinsicHeight - lihat catatan
                              // di ReportExpansionListWidget (LayoutBuilder
                              // di root PredictionTrendWidget/
                              // ReportStaticCard membuat IntrinsicHeight
                              // melempar exception & mem-blank-kan halaman).
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: PredictionTrendWidget(
                                      data: state.aiReportData ??
                                          AiReportModel.dummy(),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: ReportStaticCard(
                                      icon: Icons.cloud_outlined,
                                      iconColor: const Color(0xFF4F46E5),
                                      title: l10n.adminPredictionByGasTitle,
                                      child: GasPredictionDetailWidget(
                                        data: state.aiReportData ??
                                            AiReportModel.dummy(),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            else
                              Column(
                                children: [
                                  PredictionTrendWidget(
                                    data: state.aiReportData ??
                                        AiReportModel.dummy(),
                                  ),
                                  const SizedBox(height: 16),
                                  ReportStaticCard(
                                    icon: Icons.cloud_outlined,
                                    iconColor: const Color(0xFF4F46E5),
                                    title: l10n.adminPredictionByGasTitle,
                                    child: GasPredictionDetailWidget(
                                      data: state.aiReportData ??
                                          AiReportModel.dummy(),
                                    ),
                                  ),
                                ],
                              ),

                            const SizedBox(height: 24),

                            // Bagian 5: Menu Ekspansi Detail
                            ReportExpansionListWidget(
                              data: state.aiReportData ?? AiReportModel.dummy(),
                            ),

                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
