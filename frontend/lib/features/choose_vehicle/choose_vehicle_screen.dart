import 'package:smart_emission_tracker/features/choose_vehicle/widgets/vehicle_list_item.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/bg_widgets.dart';

class ChooseVehicleScreen extends StatefulWidget {
  const ChooseVehicleScreen({super.key});

  @override
  State<ChooseVehicleScreen> createState() => _ChooseVehicleScreenState();
}

class _ChooseVehicleScreenState extends State<ChooseVehicleScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.zero,
        child: AppBar(),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 160,
            child: Stack(
              children: [
                const BgWidgets(),
                Padding(
                  padding: const EdgeInsetsGeometry.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Pilih Kendaraan Anda',
                        style: styleTextWhite(
                            fontSize: 20, weight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4, width: double.infinity),
                      Text(
                        'Kelola dan pantau beberapa kendaraan Anda',
                        style: styleTextWhite(),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
          Expanded(
            child: GridView.extent(
              padding: const EdgeInsets.all(16),
              maxCrossAxisExtent: 160,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: .9,
              children: [
                InkWell(
                  child: const VehicleListItem(
                      icon: Icons.motorcycle, label: 'Motor'),
                  onTap: () {
                    context.pop({'label': 'Motor', 'id': 1});
                  },
                ),
                InkWell(
                  child: const VehicleListItem(
                      icon: Icons.directions_car, label: 'Mobil'),
                  onTap: () {
                    context.pop({'label': 'Mobil', 'id': 2});
                  },
                ),
                InkWell(
                  child: const VehicleListItem(
                      icon: Icons.directions_bus, label: 'Bus'),
                  onTap: () {
                    context.pop({'label': 'Bus', 'id': 3});
                  },
                ),
                InkWell(
                  child: const VehicleListItem(
                      icon: Icons.directions_transit_rounded, label: 'Truk'),
                  onTap: () {
                    context.pop({'label': 'Truk', 'id': 4});
                  },
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
