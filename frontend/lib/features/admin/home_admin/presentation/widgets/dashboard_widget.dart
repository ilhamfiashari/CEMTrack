import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/dashboard/emission_chart_widget.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../domain/models/dashboard_dummy.dart';
import '../bloc/home_admin_state.dart';
import 'dashboard/distribution_widget.dart';
import 'dashboard/header_widget.dart';
import 'dashboard/summary_widget.dart';
import 'dashboard/top_users_widget.dart';
import 'dashboard/total_emission_widget.dart';

class DashboardWidget extends StatefulWidget {
  const DashboardWidget({super.key});

  @override
  State<DashboardWidget> createState() => _DashboardWidgetState();
}

class _DashboardWidgetState extends State<DashboardWidget> {
  final dummy = DashboardDummyData.getDummyData();

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<HomeAdminBloc>().add(
              const HomeAdminEvent.getDashboardData(),
            );
      },
      child: BlocBuilder<HomeAdminBloc, HomeAdminState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const HeaderSection(),
                const SizedBox(height: 24),
                SummarySection(data: state.dashboardData ?? dummy),
                const SizedBox(height: 24),
                TotalEmissionsSection(data: state.dashboardData ?? dummy),
                const SizedBox(height: 24),
                const EmissionsChartSection(),
                const SizedBox(height: 24),
                DistributionAndTopVehiclesSection(
                    data: state.dashboardData ?? dummy),
                const SizedBox(height: 24),
                TopUsersSection(data: state.dashboardData ?? dummy),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }
}
