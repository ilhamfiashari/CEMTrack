import 'package:smart_emission_tracker/features/home/dashboard/domain/home_tracking_entity.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:smart_emission_tracker/features/input_vehicle_data/widgets/input_vehicle_item_widget.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/elevated_button_widget.dart';

import '../../shared/presentation/widgets/bg_widgets.dart';

class InputVehicleDataScreen extends StatefulWidget {
  final String selectedVehicle;
  final int selectedVehicleId;

  const InputVehicleDataScreen({
    super.key,
    required this.selectedVehicle,
    required this.selectedVehicleId,
  });

  @override
  State<InputVehicleDataScreen> createState() => _InputVehicleDataScreenState();
}

class _InputVehicleDataScreenState extends State<InputVehicleDataScreen> {
  final _formKey = GlobalKey<FormState>();
  final _consumptionCtr = TextEditingController();
  final _ccCtr = TextEditingController();

  String? _selectedFuel;
  String? _selectedYear;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.zero,
        child: AppBar(),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView(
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
                                  'Input Data Kendaraan',
                                  style: styleTextWhite(
                                      fontSize: 20, weight: FontWeight.bold),
                                ),
                                const SizedBox(
                                    height: 4, width: double.infinity),
                                Text(
                                  'Masukan informasi kendaraan untuk analisis emisi yang akurat',
                                  style: styleTextWhite(),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsetsGeometry.all(16),
                      child: Card(
                        color: colorWhite,
                        shadowColor: Colors.black12,
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadiusGeometry.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 4,
                              decoration: const BoxDecoration(
                                color: kSecondaryColor,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(16),
                                  topRight: Radius.circular(16),
                                ),
                              ),
                            ),
                            Container(
                              margin: const EdgeInsets.all(16),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: Colors.grey.shade50,
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: InputVehicleItemWidget(
                                            title: 'TIPE BBM',
                                            subtitle: _selectedFuel ?? '-'),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: InputVehicleItemWidget(
                                            title: 'KONSUMSI',
                                            subtitle:
                                                '${_consumptionCtr.text.isEmpty ? '-' : _consumptionCtr.text} km/L'),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: InputVehicleItemWidget(
                                            title: 'KAPASITAS',
                                            subtitle:
                                                '${_ccCtr.text.isNotEmpty ? _ccCtr.text : '-'} '
                                                'CC'),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: InputVehicleItemWidget(
                                            title: 'TAHUN',
                                            subtitle: _selectedYear ?? '-'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Padding(
                              padding: const EdgeInsetsGeometry.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Jenis Bahan Bakar',
                                    style: styleTextBlack(
                                        weight: FontWeight.bold, fontSize: 16),
                                  ),
                                  Row(
                                    children: [
                                      ...['Bensin', 'Solar'].map(
                                        (e) => Expanded(
                                          child: Container(
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                              vertical: 16,
                                            ),
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: _selectedFuel == e
                                                    ? kSecondaryColor
                                                    : Colors.grey.shade300,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              color: _selectedFuel == e
                                                  ? kSecondaryColor
                                                      .withAlpha(25)
                                                  : Colors.grey.shade50,
                                            ),
                                            child: RadioGroup(
                                              groupValue: _selectedFuel,
                                              onChanged: (value) {
                                                if (value != null) {
                                                  _selectedFuel = value;

                                                  setState(() {});
                                                }
                                              },
                                              child: RadioListTile(
                                                value: e,
                                                title: Text(
                                                  e,
                                                  style: styleTextBlack(),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    'Pilih jenis bahan bakar yang digunakan kendaraan anda',
                                    style: styleTextBlack(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsetsGeometry.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tahun Pembuatan',
                                    style: styleTextBlack(
                                        weight: FontWeight.bold, fontSize: 16),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Tahun pembuatan mempengaruhi tingkat emisi kendaraan',
                                    style: styleTextBlack(fontSize: 12),
                                  ),
                                  const SizedBox(height: 16),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.grey.shade300,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                      color: Colors.grey.shade50,
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton(
                                        value: _selectedYear,
                                        hint: Text(
                                          'Pilih Tahun',
                                          style: styleTextGrey(),
                                        ),
                                        items: [
                                          ...List.generate(
                                            30,
                                            (index) {
                                              final year =
                                                  (DateTime.now().year - index)
                                                      .toString();
                                              return DropdownMenuItem(
                                                value: year,
                                                child: Text(
                                                  year,
                                                  style: styleTextBlack(),
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                        onChanged: (value) {
                                          _selectedYear = value;
                                          setState(() {});
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsetsGeometry.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Kapasitas Mesin',
                                    style: styleTextBlack(
                                        weight: FontWeight.bold, fontSize: 16),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Kapasitas mesin berpengaruh pada emisi gas buang',
                                    style: styleTextBlack(fontSize: 12),
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    controller: _ccCtr,
                                    keyboardType: TextInputType.number,
                                    style: styleTextBlack(),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'field ini harus diisi';
                                      }
                                      if (int.tryParse(value) == null) {
                                        return 'hanya boleh menerima angka';
                                      }
                                      return null;
                                    },
                                    decoration: InputDecoration(
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      contentPadding: const EdgeInsets.all(12),
                                      isDense: true,
                                      hintText: 'Masukan Kapasitas Mesin',
                                      hintStyle: styleTextGrey(fontSize: 12),
                                    ),
                                    onChanged: (value) {
                                      setState(() {});
                                    },
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsetsGeometry.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Konsumsi BBM',
                                    style: styleTextBlack(
                                        weight: FontWeight.bold, fontSize: 16),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Konsumsi BBM berpengaruh pada emisi gas buang',
                                    style: styleTextBlack(fontSize: 12),
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    controller: _consumptionCtr,
                                    keyboardType: TextInputType.number,
                                    style: styleTextBlack(),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'field ini harus diisi';
                                      }
                                      if (double.tryParse(value) == null) {
                                        return 'hanya boleh menerima angka';
                                      }
                                      return null;
                                    },
                                    decoration: InputDecoration(
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      contentPadding: const EdgeInsets.all(12),
                                      isDense: true,
                                      hintText: 'Masukan Konsumsi BBM',
                                      hintStyle: styleTextGrey(fontSize: 12),
                                    ),
                                    onChanged: (value) {
                                      setState(() {});
                                    },
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsetsGeometry.all(16),
                decoration: BoxDecoration(
                  color: colorWhite,
                  border: Border.symmetric(
                    horizontal:
                        BorderSide(color: Colors.grey.shade300, width: 1),
                  ),
                ),
                child: ElevatedButtonWidget(
                  label: 'Simpan',
                  onTap: () {
                    if (!_formKey.currentState!.validate() ||
                        _selectedFuel == null ||
                        _selectedYear == null) {
                      CommonUtils.showSnackbar(
                        context: context,
                        content: 'semua field harus diisi',
                        bgColor: colorDanger,
                      );
                      return;
                    }

                    context.read<DashboardBloc>().add(
                          DashboardEvent.updateTrackingData(
                            isStop: false,
                            trackingEntity: HomeTrackingEntity(
                              vehicleId: widget.selectedVehicleId,
                            ),
                          ),
                        );
                    context.pop(true);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
