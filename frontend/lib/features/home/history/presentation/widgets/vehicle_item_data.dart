// ignore_for_file: deprecated_member_use

import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../../../../shared/presentation/widgets/confirmation_dialog_widget.dart';
import '../bloc/history_bloc.dart';
import '../bloc/history_event.dart';

class HistoryVehicle extends StatelessWidget {
  final VehicleRecapEntity entity;
  final int index;

  const HistoryVehicle({
    super.key,
    required this.entity,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : Colors.black87;
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade500;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14162A) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: const Color(0xFF3B14B7),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Center(
              child: Text(
                index.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          ClipRRect(
            borderRadius: BorderRadiusGeometry.circular(8),
            child: WidgetNetworkImage(
              imageUrl: entity.photo,
              width: 70,
              height: 50,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entity.vehicleName,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 2),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: entity.fuelType == 'Bensin'
                            ? colorSuccess.withAlpha(25)
                            : kPrimaryColor.withAlpha(25),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        entity.fuelType,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: entity.fuelType == 'Bensin'
                              ? colorSuccess
                              : kPrimaryColor,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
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
                const SizedBox(height: 4),
                Text(
                  'Rata-rata Harian',
                  style: TextStyle(fontSize: 10, color: greyColor),
                ),
                Row(
                  textBaseline: TextBaseline.alphabetic,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  children: [
                    Text(
                      entity.rataRataHarian.toStringAsFixed(2),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: entity.fuelType == ' Bensin'
                            ? colorSuccess
                            : kPrimaryColor,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      'g/hari',
                      style: TextStyle(fontSize: 10, color: greyColor),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Action Buttons (View, Edit & Delete)
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.visibility_outlined,
                    color: Color(0xFF3B14B7), size: 20),
                onPressed: () =>
                    context.push(Routes.vehicleHistory, extra: entity.id),
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(6),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined,
                    color: Colors.blue, size: 20),
                onPressed: () {
                  context.push(Routes.addVehicle, extra: entity.id).then(
                    (value) {
                      if (value != null && context.mounted) {
                        context.read<HistoryBloc>().add(
                              const HistoryEvent.fetchRecap(),
                            );
                      }
                    },
                  );
                },
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(6),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: Colors.redAccent, size: 20),
                onPressed: () {
                  _showConfirmationDialog(context: context);
                },
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(6),
              ),
            ],
          ),
        ],
      ),
    );
  }

  _showConfirmationDialog({required BuildContext context}) {
    showDialog(
      context: context,
      builder: (_) => ConfirmationDialogWidget(
          content: 'Anda yakin ingin menghapus kendaraan ini?',
          onConfirm: () {
            context.pop();

            context.read<HistoryBloc>().add(
                  HistoryEvent.deleteVehicle(vehicleId: entity.id),
                );
          }),
    );
  }
}
