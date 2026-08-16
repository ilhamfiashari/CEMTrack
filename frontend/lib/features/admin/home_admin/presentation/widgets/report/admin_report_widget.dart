import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_state.dart';
import '../../../../../../imports.dart';
import '../../../domain/models/ai_report_model.dart';
import '../../dashboard_colors.dart';
import 'widgets/report_header_widget.dart';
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
    return Scaffold(
      backgroundColor: DashboardColors.background,
      body: SafeArea(
        child: BlocBuilder<HomeAdminBloc, HomeAdminState>(
          builder: (context, state) {
            // Menangani state error
            if (state.errorMessage != null && state.aiReportData == null) {
              return Center(
                  child: Text('Terjadi kesalahan: ${state.errorMessage}'));
            }

            return Skeletonizer(
              enabled: state.isLoadingAiReport,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Bagian 1: Header (Judul & Export PDF)
                    const ReportHeaderWidget(),

                    // Bagian 2: Grid Ringkasan Emisi (Data dinamis dari state)
                    ReportSummaryGridWidget(
                      data: state.aiReportData ?? AiReportModel.dummy(),
                    ),

                    const SizedBox(height: 16),

                    // Bagian 3: Filter Periode & Tanggal
                    const ReportFilterWidget(),

                    const SizedBox(height: 16),

                    // Bagian 4: Grafik Tren Prediksi (Data dinamis dari state)
                    PredictionTrendWidget(
                      data: state.aiReportData ?? AiReportModel.dummy(),
                    ),

                    const SizedBox(height: 16),

                    // Bagian 5: Menu Ekspansi Detail
                    ReportExpansionListWidget(
                      data: state.aiReportData ?? AiReportModel.dummy(),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
