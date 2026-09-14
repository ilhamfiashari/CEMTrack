import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_state.dart';

import '../../../../../../../imports.dart';
import '../report_colors.dart';

class ReportFilterWidget extends StatelessWidget {
  const ReportFilterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<HomeAdminBloc, HomeAdminState>(
      builder: (context, state) {
        final cardBg = ReportColors.cardBg;
        final cardBorder = ReportColors.border;
        final textPrimary = ReportColors.textPrimary;
        final textSecondary = ReportColors.textSecondary;

        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 900;
            final title = Text(
              l10n.adminSelectPredictionPeriod,
              style: TextStyle(
                color: textPrimary,
                fontSize: isDesktop ? 16 : 14,
                fontWeight: FontWeight.bold,
              ),
            );
            final periodTabs = _buildPeriodTabs(
              context,
              l10n,
              state,
              cardBg,
              cardBorder,
              textSecondary,
              isDesktop,
            );
            final dateSelector = _buildDateSelector(
              l10n,
              state,
              cardBg,
              cardBorder,
              textPrimary,
              isDesktop,
            );

            return Container(
              padding: EdgeInsets.all(isDesktop ? 20 : 16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cardBorder),
              ),
              child: isDesktop
                  ? Row(
                      children: [
                        Expanded(child: title),
                        SizedBox(width: 380, child: periodTabs),
                        const SizedBox(width: 16),
                        SizedBox(width: 250, child: dateSelector),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        title,
                        const SizedBox(height: 12),
                        periodTabs,
                        const SizedBox(height: 12),
                        dateSelector,
                      ],
                    ),
            );
          },
        );
      },
    );
  }

  Widget _buildPeriodTabs(
    BuildContext context,
    AppLocalizations l10n,
    HomeAdminState state,
    Color cardBg,
    Color cardBorder,
    Color textSecondary,
    bool isDesktop,
  ) {
    return Container(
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
            l10n.adminPeriodTabWeek,
            "weekly",
            state.selectedPeriod == "weekly",
            state,
            textSecondary,
            isDesktop,
          ),
          _buildTab(
            context,
            l10n.adminPeriodTabMonth,
            "monthly",
            state.selectedPeriod == "monthly",
            state,
            textSecondary,
            isDesktop,
          ),
          _buildTab(
            context,
            l10n.adminPeriodTabYear,
            "yearly",
            state.selectedPeriod == "yearly",
            state,
            textSecondary,
            isDesktop,
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector(
    AppLocalizations l10n,
    HomeAdminState state,
    Color cardBg,
    Color cardBorder,
    Color textPrimary,
    bool isDesktop,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 16 : 12,
        vertical: isDesktop ? 13 : 10,
      ),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cardBorder),
      ),
      child: Row(
        children: [
          Icon(Icons.calendar_today_outlined,
              size: isDesktop ? 20 : 18, color: textPrimary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _getDropdownText(l10n, state.selectedPeriod),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textPrimary,
                fontSize: isDesktop ? 14 : 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Icon(Icons.keyboard_arrow_down,
              size: isDesktop ? 22 : 20, color: textPrimary),
        ],
      ),
    );
  }

  String _getDropdownText(AppLocalizations l10n, String period) {
    switch (period) {
      case 'weekly':
        return l10n.adminPeriodLast7Days;
      case 'monthly':
        return l10n.adminLast30DaysDropdown;
      case 'yearly':
        return l10n.adminLast1YearDropdown;
      default:
        return l10n.adminLast30DaysDropdown;
    }
  }

  Widget _buildTab(
    BuildContext context,
    String label,
    String value,
    bool isSelected,
    HomeAdminState state,
    Color inactiveColor,
    bool isDesktop,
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
          padding: EdgeInsets.symmetric(vertical: isDesktop ? 11 : 8),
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
              fontSize: isDesktop ? 14 : 13,
            ),
          ),
        ),
      ),
    );
  }
}
