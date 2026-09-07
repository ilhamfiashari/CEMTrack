import 'package:smart_emission_tracker/imports.dart';

import '../../domain/entities/history_recap_entity.dart';
import '../bloc/history_bloc.dart';
import '../bloc/history_state.dart';
import 'vehicle_item_data.dart';

class VehicleListSection extends StatefulWidget {
  const VehicleListSection({super.key});

  @override
  State<VehicleListSection> createState() => _VehicleListSectionState();
}

class _VehicleListSectionState extends State<VehicleListSection> {
  // Default tampilan ringkas (kartu horizontal) - "Lihat Semua" membuka
  // daftar lengkap (vertikal) yang sudah ada sebelumnya, supaya aksi
  // lihat detail/edit/hapus kendaraan tetap bisa diakses tanpa menambah
  // layar baru.
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : Colors.black87;
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade500;

    return BlocBuilder<HistoryBloc, HistoryState>(
      builder: (context, state) {
        final vehicles = state.recap?.vehicles ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.directions_car_filled_rounded,
                        size: 18, color: kPrimaryColor),
                    const SizedBox(width: 8),
                    Text(
                      'Kendaraan Anda (${vehicles.length})',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
                if (vehicles.isNotEmpty)
                  GestureDetector(
                    onTap: () => setState(() => _showAll = !_showAll),
                    child: Text(
                      _showAll ? 'Ringkas' : 'Lihat Semua',
                      style: styleTextPrimary(
                          weight: FontWeight.w600, fontSize: 12),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Kendaraan berstatus "Nonaktif" tetap ditampilkan untuk riwayat '
              'emisi, namun tidak bisa dipilih untuk memulai tracking baru.',
              style: TextStyle(
                fontSize: 11,
                color: greyColor,
              ),
            ),
            const SizedBox(height: 12),
            if (_showAll)
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: vehicles.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return HistoryVehicle(
                    index: index + 1,
                    entity: vehicles[index],
                  );
                },
              )
            else
              SizedBox(
                height: 160,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: vehicles.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    return _CompactVehicleCard(entity: vehicles[index]);
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CompactVehicleCard extends StatelessWidget {
  final VehicleRecapEntity entity;

  const _CompactVehicleCard({required this.entity});

  @override
  Widget build(BuildContext context) {
    final isBensin = entity.fuelType.toLowerCase().contains('bensin');
    final accentColor = isBensin ? colorSuccess : kPrimaryColor;

    final hasPhoto = entity.photo != null && entity.photo!.isNotEmpty;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : Colors.black87;
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade600;

    return GestureDetector(
      onTap: () => context.push(Routes.vehicleHistory, extra: entity.id),
      child: Container(
        width: 140,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF14162A) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: entity.isActive
                ? accentColor.withAlpha(120)
                : (isDark ? Colors.white12 : Colors.grey.shade200),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: hasPhoto
                  ? WidgetNetworkImage(
                      imageUrl: entity.photo,
                      width: double.infinity,
                      height: 56,
                    )
                  : Container(
                      width: double.infinity,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: accentColor.withAlpha(20),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isBensin
                                ? Icons.local_gas_station_rounded
                                : Icons.oil_barrel_rounded,
                            size: 18,
                            color: accentColor,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isBensin ? 'Bensin' : 'Solar',
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              color: accentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            Text(
              entity.plateNumber ?? '-',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.bold, color: textColor),
            ),
            Text(
              entity.vehicleName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10, color: greyColor),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: entity.isActive
                    ? colorSuccess.withAlpha(25)
                    : colorDanger.withAlpha(25),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                entity.isActive ? 'Aktif' : 'Nonaktif',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: entity.isActive ? colorSuccess : colorDanger,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
