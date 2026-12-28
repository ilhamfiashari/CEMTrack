import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/theme/app_icons.dart';

class AvailableVehicleBottomSheet extends StatelessWidget {
  const AvailableVehicleBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final vehicles = [
      {
        'name': 'Mirage',
        'plate': 'Z1234AH',
        'fuel': 'Bensin',
        'selected': true,
      },
      {
        'name': 'Avanza',
        'plate': 'E4321AB',
        'fuel': 'Bensin',
        'selected': false,
      },
      {
        'name': 'Ertiga',
        'plate': 'B8765CD',
        'fuel': 'Bensin',
        'selected': false,
      },
      {
        'name': 'Luxio',
        'plate': 'D9988EF',
        'fuel': 'Solar',
        'selected': false,
      },
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            20,
            12,
            20,
            24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Pilih Kendaraan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Pilih kendaraan yang ingin ditampilkan',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF66756C),
                ),
              ),
              const SizedBox(height: 20),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: vehicles.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, index) {
                  final item = vehicles[index];

                  return _VehicleItem(
                    name: item['name'] as String,
                    plate: item['plate'] as String,
                    fuel: item['fuel'] as String,
                    selected: item['selected'] as bool,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VehicleItem extends StatelessWidget {
  final String name;
  final String plate;
  final String fuel;
  final bool selected;

  const _VehicleItem({
    required this.name,
    required this.plate,
    required this.fuel,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF5F7F5) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? const Color(0xFF178045) : const Color(0xFFE1E7E2),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7F5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                AppIcons.carProfileFill,
                color: Color(0xFFB0BCB5),
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    plate,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF66756C),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBF0DC),
                      borderRadius: BorderRadius.circular(
                        100,
                      ),
                    ),
                    child: Text(
                      fuel,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFE09A2B),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(
                AppIcons.checkCircleFill,
                color: Color(0xFF178045),
              ),
          ],
        ),
      ),
    );
  }
}
