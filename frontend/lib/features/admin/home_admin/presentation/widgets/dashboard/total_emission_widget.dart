import '../../../../../../imports.dart';
import '../../../domain/models/admin_dashboard_response_model.dart';
import '../../dashboard_colors.dart';

/// Kartu "Total Emisi per Gas" - satu kartu ringkas berisi 3 baris (CO₂,
/// CH₄, N₂O) dengan rincian Diesel/Bensin di kanan setiap baris.
/// Sebelumnya masing-masing gas jadi kartu BESAR sendiri-sendiri ditumpuk
/// vertikal (jauh lebih makan tempat) - dipadatkan supaya muat sejajar
/// dengan grafik tren & donut distribusi di baris yang sama seperti
/// mockup, alih-alih jadi satu bongkah panjang di bawahnya.
class TotalEmissionsSection extends StatelessWidget {
  final AdminDashboardResponse data;

  const TotalEmissionsSection({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashboardColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.adminTotalEmissionPerGas,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: DashboardColors.textPrimary)),
          const SizedBox(height: 16),
          _buildGasRow(
            l10n: l10n,
            label: 'CO₂',
            total: data.totalEmissionsKg['co2']?.total ?? 0,
            diesel: data.totalEmissionsKg['co2']?.diesel ?? 0,
            bensin: data.totalEmissionsKg['co2']?.bensin ?? 0,
            color: DashboardColors.co2Green,
          ),
          Divider(height: 24, color: DashboardColors.border),
          _buildGasRow(
            l10n: l10n,
            label: 'CH₄',
            total: data.totalEmissionsKg['ch4']?.total ?? 0,
            diesel: data.totalEmissionsKg['ch4']?.diesel ?? 0,
            bensin: data.totalEmissionsKg['ch4']?.bensin ?? 0,
            color: DashboardColors.ch4Blue,
          ),
          Divider(height: 24, color: DashboardColors.border),
          _buildGasRow(
            l10n: l10n,
            label: 'N₂O',
            total: data.totalEmissionsKg['n2o']?.total ?? 0,
            diesel: data.totalEmissionsKg['n2o']?.diesel ?? 0,
            bensin: data.totalEmissionsKg['n2o']?.bensin ?? 0,
            color: DashboardColors.n2oPurple,
          ),
        ],
      ),
    );
  }

  Widget _buildGasRow({
    required AppLocalizations l10n,
    required String label,
    required num total,
    required num diesel,
    required num bensin,
    required Color color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.cloud_outlined, color: color, size: 16),
                  const SizedBox(width: 6),
                  Text(label,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: color)),
                ],
              ),
              const SizedBox(height: 4),
              Text('${total.toStringAsFixed(2)} kg',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: DashboardColors.textPrimary)),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _buildBreakdownLine('Diesel', diesel),
            const SizedBox(height: 4),
            _buildBreakdownLine(l10n.adminFuelGasoline, bensin),
          ],
        ),
      ],
    );
  }

  Widget _buildBreakdownLine(String label, num value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label,
            style:
                TextStyle(fontSize: 11, color: DashboardColors.textSecondary)),
        const SizedBox(width: 8),
        Text('${value.toStringAsFixed(2)} kg',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: DashboardColors.textPrimary)),
      ],
    );
  }
}
