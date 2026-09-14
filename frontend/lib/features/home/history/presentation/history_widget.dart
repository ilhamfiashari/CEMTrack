import 'package:smart_emission_tracker/core/widgets/app_header_bar.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_bloc.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_event.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_state.dart';

import 'package:smart_emission_tracker/imports.dart';
import 'widgets/trip_history_explorer.dart';
import 'widgets/desktop_history_dashboard.dart';

class HistoryWidget extends StatefulWidget {
  final VoidCallback? onProfileTap;
  final VoidCallback? onVehiclesTap;

  const HistoryWidget({super.key, this.onProfileTap, this.onVehiclesTap});

  @override
  State<HistoryWidget> createState() => _HistoryWidgetState();
}

class _HistoryWidgetState extends State<HistoryWidget> {
  final _explorerKey = GlobalKey<TripHistoryExplorerState>();

  @override
  void initState() {
    context.read<HistoryBloc>().add(const HistoryEvent.fetchRecap());

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: DashboardColors.background,
      child: BlocConsumer<HistoryBloc, HistoryState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            CommonUtils.showSnackbar(
              context: context,
              content: state.errorMessage!,
              bgColor: colorDanger,
            );
          }

          if (state.isDeleteSuccess) {
            CommonUtils.showSnackbar(
              context: context,
              content:
                  AppLocalizations.of(context)!.historyDeleteVehicleSuccess,
            );

            context.read<HistoryBloc>().add(
                  const HistoryEvent.fetchRecap(),
                );
          }
        },
        builder: (context, state) {
          if (MediaQuery.sizeOf(context).width >= 1024) {
            return DesktopHistoryDashboard(
              recap: state.recap,
              isLoading: state.isLoading,
              onRefresh: () async {
                context
                    .read<HistoryBloc>()
                    .add(const HistoryEvent.fetchRecap());
              },
              onProfileTap: widget.onProfileTap ?? () {},
              onVehiclesTap: widget.onVehiclesTap ?? () {},
            );
          }
          // Isinya sengaja SAMA dengan desktop (header bersama + pencarian +
          // filter + daftar trip berpaginasi lewat TripHistoryExplorer) -
          // cuma tata letaknya yang disesuaikan lebar HP (kartu bertumpuk,
          // bukan tabel/panel berdampingan). Header pakai AppHeaderBar yang
          // sama seperti Beranda/Statistik/Kendaraan Saya (lonceng &
          // avatar profil selalu ada, bukan cuma judul polos seperti
          // sebelumnya).
          return RefreshIndicator(
            onRefresh: () async {
              context.read<HistoryBloc>().add(const HistoryEvent.fetchRecap());
              await _explorerKey.currentState?.refresh();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                // Disamakan dengan dashboard lain (Statistik/Kendaraan Saya/
                // Pengukuran Emisi desktop) - sebelumnya cuma 16 rata.
                padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppHeaderBar(
                      title: AppLocalizations.of(context)!.historyTitle,
                      subtitle: AppLocalizations.of(context)!.historySubtitle,
                      totalTrips:
                          state.recap?.weeklyStats?.totalTrips.value.toInt(),
                      vehicleCount: state.recap?.vehicles.length,
                      onProfileTap: widget.onProfileTap ?? () {},
                      onHistoryTap: () {},
                      onVehiclesTap: widget.onVehiclesTap ?? () {},
                    ),
                    const SizedBox(height: 16),
                    TripHistoryExplorer(
                      key: _explorerKey,
                      vehicles: state.recap?.vehicles ?? const [],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
