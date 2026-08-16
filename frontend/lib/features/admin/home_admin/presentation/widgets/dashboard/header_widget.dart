import '../../../../../../imports.dart';
import '../../bloc/home_admin_bloc.dart';
import '../../bloc/home_admin_event.dart';
import '../../bloc/home_admin_state.dart';
import '../../dashboard_colors.dart';

class HeaderSection extends StatelessWidget {
  const HeaderSection({super.key});

  static const _periods = <Map<String, String>>[
    {'value': 'weekly', 'name': '7 Hari Terakhir'},
    {'value': 'monthly', 'name': 'Bulanan'},
    {'value': 'yearly', 'name': 'Tahunan'},
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeAdminBloc, HomeAdminState>(
      builder: (context, state) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 500;

            final greeting = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Selamat datang,',
                    style: TextStyle(
                        fontSize: 16, color: DashboardColors.textPrimary)),
                Text('Admin',
                    style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: DashboardColors.textPrimary)),
                const SizedBox(height: 6),
                Text(
                  'Pantau analisis emisi dan aktivitas pengguna',
                  style: TextStyle(
                      fontSize: 14, color: DashboardColors.textSecondary),
                  maxLines: isMobile ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            );

            final dropdown =
                _buildPeriodDropdown(context, state.selectedPeriod);

            if (isMobile) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  greeting,
                  const SizedBox(height: 12),
                  dropdown,
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: greeting),
                const SizedBox(width: 12),
                dropdown,
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildPeriodDropdown(BuildContext context, String selectedPeriod) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: DashboardColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedPeriod,
          padding: EdgeInsets.zero,
          isDense: true,
          icon: const Icon(Icons.keyboard_arrow_down, size: 18),
          style: TextStyle(fontSize: 13, color: DashboardColors.textPrimary),
          items: _periods
              .map((e) => DropdownMenuItem<String>(
                    value: e['value'],
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.calendar_today_outlined,
                            size: 14, color: DashboardColors.textSecondary),
                        const SizedBox(width: 6),
                        Text(e['name']!),
                      ],
                    ),
                  ))
              .toList(),
          onChanged: (value) {
            if (value == null) return;

            context.read<HomeAdminBloc>().add(
                  HomeAdminEvent.changePeriod(period: value),
                );
            context.read<HomeAdminBloc>().add(
                  const HomeAdminEvent.getDashboardData(),
                );
          },
        ),
      ),
    );
  }
}
