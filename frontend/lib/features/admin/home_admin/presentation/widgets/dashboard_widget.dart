import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/dashboard/emission_chart_widget.dart';
import 'package:smart_emission_tracker/core/widgets/scene_hero.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../domain/models/admin_dashboard_response_model.dart';
import '../../domain/models/dashboard_dummy.dart';
import '../bloc/home_admin_state.dart';
import 'dashboard/gas_breakdown_widget.dart';
import 'dashboard/header_widget.dart';
import 'dashboard/ranking_widget.dart';
import 'dashboard/summary_widget.dart';
import 'dashboard/visits_chart_widget.dart';

class DashboardWidget extends StatefulWidget {
  const DashboardWidget({super.key});

  @override
  State<DashboardWidget> createState() => _DashboardWidgetState();
}

class _DashboardWidgetState extends State<DashboardWidget> {
  /// Bentuk kerangka (skeleton) saat data pertama kali dimuat. Isinya
  /// karangan, jadi tidak pernah ditampilkan sebagai data.
  final _placeholder = DashboardDummyData.getDummyData();

  /// Sudah ada satu permintaan yang selesai, berhasil atau gagal.
  bool _answered = false;

  void _load() => context.read<HomeAdminBloc>().add(
    const HomeAdminEvent.getDashboardData(),
  );

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => _load(),
      child: BlocConsumer<HomeAdminBloc, HomeAdminState>(
        listenWhen: (previous, current) =>
            previous.isLoading && !current.isLoading,
        listener: (context, state) => setState(() => _answered = true),
        builder: (context, state) {
          final data = state.dashboardData;
          final failed = data == null && _answered && !state.isLoading;
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppPanel.pagePadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const HeaderSection(),
                const SizedBox(height: 22),
                AdminHero(data: data),
                const SizedBox(height: 18),
                if (failed)
                  AppPanel(
                    child: AppMessage(
                      padding: const EdgeInsets.symmetric(vertical: 56),
                      text: AppLocalizations.of(
                        context,
                      )!.adminDashboardLoadError,
                      actionLabel: AppLocalizations.of(
                        context,
                      )!.profileRetryButton,
                      onAction: _load,
                    ),
                  )
                else
                  // Pointer tetap diterima agar halaman bisa digulir sewaktu
                  // refresh berlangsung.
                  Skeletonizer(
                    enabled: state.isLoading || data == null,
                    ignorePointers: false,
                    child: _sections(data ?? _placeholder),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sections(AdminDashboardResponse data) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: revealInOrder([
      // Di layar lebar skor eko melayang di atas pemandangan.
      LayoutBuilder(
        builder: (context, constraints) =>
            SceneHero.isWide(constraints.maxWidth)
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: EcoScoreCard(data: data, row: true),
              ),
      ),
      SummarySection(data: data),
      const SizedBox(height: 18),
      _Pair(
        firstFlex: 3,
        secondFlex: 2,
        first: EmissionsChartSection(data: data.emissionsChart),
        second: GasBreakdownSection(data: data),
      ),
      const SizedBox(height: 18),
      // Mandiri: datanya login_logs, bukan data emisi.
      const VisitsChartSection(),
      const SizedBox(height: 18),
      _Pair(
        first: TopVehiclesSection(data: data),
        second: TopUsersSection(data: data),
      ),
    ]),
  );
}

/// Dua panel sama tinggi berdampingan, atau ditumpuk kalau tidak muat.
class _Pair extends StatelessWidget {
  final Widget first;
  final Widget second;
  final int firstFlex;
  final int secondFlex;

  const _Pair({
    required this.first,
    required this.second,
    this.firstFlex = 1,
    this.secondFlex = 1,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 940) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [first, const SizedBox(height: 18), second],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: firstFlex, child: first),
              const SizedBox(width: 18),
              Expanded(flex: secondFlex, child: second),
            ],
          ),
        );
      },
    );
  }
}
