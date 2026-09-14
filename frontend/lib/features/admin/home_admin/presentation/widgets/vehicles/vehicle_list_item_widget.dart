// ignore_for_file: deprecated_member_use

import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_vehicle_response_model.dart';

import '../../../../../../imports.dart';
import '../../../../../../shared/presentation/widgets/confirmation_dialog_widget.dart';
import '../../../../edit_vehicle/presentation/widgets/admin_edit_vehicle_dialog.dart';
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
  // Baris SELALU mulai tertutup - lihat penjelasan yang sama di
  // UserListItemWidget.
  bool _expanded = false;

  VehicleData get vehicle => widget.vehicle;
  Function(bool, int) get onStatusChanged => widget.onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final Color textPrimary = UserColors.textPrimary;
    final Color textSecondary = UserColors.textSecondary;
    const Color activeGreen = Color(0xFF00B050);
    const Color inactiveRed = Color(0xFFFF3B30);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
                  width: 48,
                  height: 48,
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
                              text: l10n.adminOwnerLabel,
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
              // Status + tombol aksi ditumpuk vertikal (bukan sebaris penuh
              // di kanan) - disamakan dengan pola UserListItemWidget
              // (dropdown status di atas, baris ikon di bawahnya dengan
              // jarak 10px, jarak antar ikon 14px), sebelumnya beda sendiri
              // (semuanya sebaris horizontal dengan padding top manual per
              // ikon untuk menyamakan tinggi).
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildItemStatusDropdown(l10n, activeGreen, inactiveRed),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      InkWell(
                        onTap: () {
                          AdminEditVehicleDialog.show(context,
                                  vehicleId: vehicle.id)
                              .then((value) {
                            if (value == true) {
                              widget.onImageUpdated();
                            }
                          });
                        },
                        child: const Icon(Icons.edit_outlined,
                            color: UserColors.bluePrimary, size: 20),
                      ),
                      const SizedBox(width: 14),
                      InkWell(
                        onTap: () {
                          _showConfirmationDialog(context: context);
                        },
                        child: const Icon(Icons.block,
                            color: inactiveRed, size: 20),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: UserColors.border),
          const SizedBox(height: 16),

          // Row Bawah (Metrik Kendaraan) - font & posisi (nilai di atas,
          // label di bawah) disamakan dengan UserListItemWidget.
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildMetricItem(
                  vehicle.metrics.co2Kg.toStringAsFixed(1),
                  l10n.adminMetricCo2,
                  colorSuccess,
                ),
                _divider(),
                _buildMetricItem(
                  vehicle.metrics.ch4Kg.toStringAsFixed(1),
                  l10n.adminMetricCh4,
                  colorInfo,
                ),
                _divider(),
                _buildMetricItem(
                  vehicle.metrics.n2oKg.toStringAsFixed(2),
                  l10n.adminMetricN2o,
                  kPrimaryColor,
                ),
                _divider(),
                _buildMetricItem(
                  vehicle.metrics.distanceKm.toStringAsFixed(2),
                  l10n.adminMetricDistanceKm,
                  colorWarning,
                ),
                _divider(),
                _buildMetricItem(
                  _fuelTypeLabel(l10n, vehicle.fuelType),
                  l10n.adminFuelTypeLabel,
                  UserColors.textPrimary,
                  isCount: true,
                ),
                _divider(),
                _buildMetricItem(
                  vehicle.metrics.tripCount.toString(),
                  l10n.adminMetricTripCount,
                  UserColors.textPrimary,
                  isCount: true,
                ),
              ],
            ),
          ),
          if (_expanded) VehicleEmissionDetailWidget(vehicle: vehicle),
        ],
      ),
    );
  }

  Widget _buildItemStatusDropdown(
      AppLocalizations l10n, Color activeGreen, Color inactiveRed) {
    final isActive = vehicle.status == 'aktif';

    Color bgColor =
        isActive ? activeGreen.withOpacity(0.1) : inactiveRed.withOpacity(0.1);
    Color textColor = isActive ? activeGreen : inactiveRed;
    String text = isActive ? l10n.adminStatusActive : l10n.adminStatusInactive;

    return PopupMenuButton<bool>(
      initialValue: isActive,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      itemBuilder: (context) => [
        PopupMenuItem(
            value: true,
            child: Text(l10n.adminStatusActive,
                style: TextStyle(
                    color: activeGreen, fontWeight: FontWeight.bold))),
        PopupMenuItem(
            value: false,
            child: FittedBox(
              child: Text(l10n.adminStatusInactive,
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
              child: Text(text,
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

  // Font size & posisi (nilai di atas, label di bawah) disamakan dengan
  // UserListItemWidget._buildMetricItem.
  Widget _buildMetricItem(String value, String label, Color valueColor,
      {bool isCount = false}) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontWeight: FontWeight.bold,
            fontSize: isCount ? 15 : 17,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            color: UserColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _fuelTypeLabel(AppLocalizations l10n, String value) => switch (value) {
        'Bensin' => l10n.adminFuelGasoline,
        'Solar' => l10n.adminFuelDiesel,
        _ => value,
      };

  _showConfirmationDialog({required BuildContext context}) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => ConfirmationDialogWidget(
          content: l10n.adminConfirmDeleteVehicle,
          onConfirm: () {
            context.pop();

            context.read<HomeAdminBloc>().add(
                  HomeAdminEvent.deleteVehicle(id: vehicle.id),
                );
          }),
    );
  }
}
