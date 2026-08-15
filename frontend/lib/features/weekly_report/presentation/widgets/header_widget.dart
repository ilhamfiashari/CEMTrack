import 'package:smart_emission_tracker/imports.dart';

import '../../../../shared/presentation/widgets/bg_widgets.dart';
import '../bloc/weekly_bloc.dart';

class HeaderWidget extends StatelessWidget {
  final String selectedTab;

  const HeaderWidget({super.key, required this.selectedTab});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WeeklyBloc>();

    return SizedBox(
      height: 208,
      child: Stack(
        children: [
          const BgWidgets(),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  'Dashboard Emisi',
                  style: styleTextWhite(fontSize: 20, weight: FontWeight.bold),
                ),
                const SizedBox(
                  height: 4,
                  width: double.infinity,
                ),
                Text(
                  'Rekap emisi kendaraan anda',
                  style: styleTextWhite(),
                ),
                const SizedBox(height: 16),
                Skeletonizer(
                  enabled: bloc.state.isLoading,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${bloc.state.history?.totalCo2?.toStringAsFixed(1) ?? 0}g',
                          style: styleTextWhite(
                              fontSize: 20, weight: FontWeight.bold),
                        ),
                        Text(
                          'Ton Co2 '
                          '${selectedTab == 'weekly' ? 'Minggu' : selectedTab == 'monthly' ? 'Bulan' : 'Tahun'}'
                          ' Ini',
                          style: styleTextWhite(),
                        )
                      ],
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
