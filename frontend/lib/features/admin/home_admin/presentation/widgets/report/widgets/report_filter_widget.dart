import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_state.dart';

import '../../../../../../../imports.dart';
import '../report_colors.dart';

class ReportFilterWidget extends StatelessWidget {
  const ReportFilterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeAdminBloc, HomeAdminState>(
      builder: (context, state) {
        final cardBg = ReportColors.cardBg;
        final cardBorder = ReportColors.border;
        final textPrimary = ReportColors.textPrimary;
        final textSecondary = ReportColors.textSecondary;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Pilih Periode Prediksi",
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cardBorder),
                ),
                child: Row(
                  children: [
                    _buildTab(
                      context,
                      "Minggu",
                      "weekly",
                      state.selectedPeriod == "weekly",
                      state,
                      textSecondary,
                    ),
                    _buildTab(
                      context,
                      "Bulan",
                      "monthly",
                      state.selectedPeriod == "monthly",
                      state,
                      textSecondary,
                    ),
                    _buildTab(
                      context,
                      "Tahun",
                      "yearly",
                      state.selectedPeriod == "yearly",
                      state,
                      textSecondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cardBorder),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_outlined,
                        size: 18, color: textPrimary),
                    const SizedBox(width: 8),
                    Text(
                      _getDropdownText(state.selectedPeriod),
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.keyboard_arrow_down,
                        size: 20, color: textPrimary),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getDropdownText(String period) {
    switch (period) {
      case 'weekly':
        return "7 Hari Terakhir";
      case 'monthly':
        return "30 Hari Terakhir";
      case 'yearly':
        return "1 Tahun Terakhir";
      default:
        return "30 Hari Terakhir";
    }
  }

  Widget _buildTab(
    BuildContext context,
    String label,
    String value,
    bool isSelected,
    HomeAdminState state,
    Color inactiveColor,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          // 1. Ubah period di state
          context
              .read<HomeAdminBloc>()
              .add(HomeAdminEvent.changePeriod(period: value));
          // 2. Fetch ulang AI Report dengan periode baru dan model type yang sedang aktif
          context.read<HomeAdminBloc>().add(
              HomeAdminEvent.fetchAiReport(modelType: state.selectedModelType));
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF4F46E5) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : inactiveColor,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
