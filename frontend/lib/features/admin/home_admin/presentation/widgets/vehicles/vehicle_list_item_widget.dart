// ignore_for_file: deprecated_member_use

import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_vehicle_response_model.dart';

import '../../../../../../imports.dart';
import '../../../../../../shared/presentation/widgets/confirmation_dialog_widget.dart';
import '../../bloc/home_admin_bloc.dart';
import '../../bloc/home_admin_event.dart';
import '../users/user_colors.dart';
import 'vehicle_emission_detail_widget.dart';

class VehicleListItemWidget extends StatefulWidget {
  final VehicleData vehicle;
  final Function(bool, int) onStatusChanged;
  final Function() onImageUpdated;

  const VehicleListItemWidget({
    super.key,
    required this.vehicle,
    required this.onStatusChanged,
    required this.onImageUpdated,
  });

  @override
  State<VehicleListItemWidget> createState() => _VehicleListItemWidgetState();
}

class _VehicleListItemWidgetState extends State<VehicleListItemWidget> {
  bool _expanded = false;

  VehicleData get vehicle => widget.vehicle;
  Function(bool, int) get onStatusChanged => widget.onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final Color textPrimary = UserColors.textPrimary;
    final Color textSecondary = UserColors.textSecondary;
    const Color activeGreen = Color(0xFF00B050);
    const Color inactiveRed = Color(0xFFFF3B30);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: UserColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: UserColors.border),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadiusGeometry.circular(99),
                child: WidgetNetworkImage(
                  width: 56,
                  height: 56,
                  imageUrl: vehicle.photo,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Plat nomor dulunya berbagi baris dengan label
                      // "Pemilik" lewat Expanded, jadi kalau plat nomornya
                      // agak panjang, lebar yang tersisa terlalu sempit dan
                      // teksnya kepaksa wrap per-karakter ("B\n434\n3..."),
                      // bukan word-wrap normal. Sekarang plat nomor dapat
                      // baris sendiri penuh.
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              vehicle.plateNumber,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: textPrimary),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            _expanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            size: 18,
                            color: textSecondary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        vehicle.vehicleName,
                        style: TextStyle(color: textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 2),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Pemilik: ',
                              style:
                                  TextStyle(fontSize: 10, color: textSecondary),
                            ),
                            TextSpan(
                              text: vehicle.ownerName,
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: textPrimary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _buildItemStatusDropdown(activeGreen, inactiveRed),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: InkWell(
                  onTap: () {
                    context
                        .push(Routes.editVehicle, extra: vehicle.id)
                        .then((value) {
                      if (value != null) {
                        widget.onImageUpdated();
                      }
                    });
                  },
                  child: const Icon(Icons.edit_outlined,
                      color: UserColors.bluePrimary, size: 20),
                ),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: InkWell(
                  onTap: () {
                    _showConfirmationDialog(context: context);
                  },
                  child: const Icon(Icons.block, color: inactiveRed, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: UserColors.border),
          const SizedBox(height: 16),

          // Row Bawah (Metrik Kendaraan)
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildMetricItem(
                  vehicle.metrics.co2Kg.toStringAsFixed(1),
                  'CO₂',
                  ' (g)',
                  colorSuccess,
                ),
                _divider(),
                _buildMetricItem(
                  vehicle.metrics.ch4Kg.toStringAsFixed(1),
                  'CH₄',
                  '(g)',
                  colorInfo,
                ),
                _divider(),
                _buildMetricItem(
                  vehicle.metrics.n2oKg.toStringAsFixed(2),
                  'N₂O',
                  '(g)',
                  kPrimaryColor,
                ),
                _divider(),
                _buildMetricItem(
                  vehicle.metrics.distanceKm.toStringAsFixed(2),
                  'Jarak',
                  '(Km)',
                  colorWarning,
                ),
                _divider(),
                _buildMetricItem(
                  vehicle.fuelType,
                  '',
                  'Jenis BBM',
                  colorWarning,
                ),
                _divider(),
                _buildMetricItem(
                  vehicle.metrics.tripCount.toString(),
                  '',
                  'Perjalanan',
                  colorWarning,
                ),
              ],
            ),
          ),
          if (_expanded) VehicleEmissionDetailWidget(vehicle: vehicle),
        ],
      ),
    );
  }

  Widget _buildItemStatusDropdown(Color activeGreen, Color inactiveRed) {
    final isActive = vehicle.status == 'aktif';

    Color bgColor =
        isActive ? activeGreen.withOpacity(0.1) : inactiveRed.withOpacity(0.1);
    Color textColor = isActive ? activeGreen : inactiveRed;
    String text = isActive ? 'aktif' : 'non-aktif';

    return PopupMenuButton<bool>(
      initialValue: isActive,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      itemBuilder: (context) => [
        PopupMenuItem(
            value: true,
            child: Text('Aktif',
                style: TextStyle(
                    color: activeGreen, fontWeight: FontWeight.bold))),
        PopupMenuItem(
            value: false,
            child: FittedBox(
              child: Text('Non-aktif',
                  style: TextStyle(
                      color: inactiveRed, fontWeight: FontWeight.bold)),
            )),
      ],
      onSelected: (value) => onStatusChanged(value, vehicle.id),
      child: Container(
        margin: const EdgeInsets.only(top: 2),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
            color: bgColor, borderRadius: BorderRadius.circular(6)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              child: Text(
                  '${text.substring(0, 1).toUpperCase()}'
                  '${text.substring(1)}',
                  style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12)),
            ),
            const SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down, color: textColor, size: 14),
          ],
        ),
      ),
    );
  }

  Container _divider() {
    return Container(
      width: 1,
      height: 24,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      color: UserColors.border,
    );
  }

  Widget _buildMetricItem(
      String value, String label, String metric, Color valueColor) {
    return Column(
      children: [
        Row(
          children: [
            Text(
              '$label ',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
            Text(
              metric,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: UserColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: UserColors.textPrimary,
          ),
        ),
      ],
    );
  }

  _showConfirmationDialog({required BuildContext context}) {
    showDialog(
      context: context,
      builder: (_) => ConfirmationDialogWidget(
          content: 'Anda yakin ingin kendaraan user ini?',
          onConfirm: () {
            context.pop();

            context.read<HomeAdminBloc>().add(
                  HomeAdminEvent.deleteVehicle(id: vehicle.id),
                );
          }),
    );
  }
}
