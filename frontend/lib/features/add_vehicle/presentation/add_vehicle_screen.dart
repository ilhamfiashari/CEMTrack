import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/core/utils/image_file_validator.dart';
import 'package:smart_emission_tracker/features/add_vehicle/data/models/add_vehicle_request_model.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_bloc.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_event.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/widgets/section_widget.dart';

import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/elevated_button_widget.dart';

import '../../../shared/data/model/edit_vehicle_request_model.dart';
import '../../../shared/presentation/widgets/bg_widgets.dart';
import 'bloc/add_vehicle_state.dart';

class AddVehicleScreen extends StatefulWidget {
  final int? vehicleId;

  const AddVehicleScreen({
    super.key,
    this.vehicleId,
  });

  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtr = TextEditingController();
  final _ccCtr = TextEditingController();
  final _platCtr = TextEditingController();

  String? _selectedFuel;
  String? _selectedActive;
  String? _selectedYear;
  XFile? _selectedImage;

  static final _plateFormatRegex = RegExp(r'^[A-Z]{1,2}[0-9]{1,4}[A-Z]{1,4}$');

  String _normalizePlate(String value) =>
      value.trim().toUpperCase().replaceAll(' ', '');

  // Backend hanya menerima persis 'aktif' atau 'tidak aktif' (lihat
  // validasi 'status' => 'required|in:aktif,tidak aktif' di
  // VehicleController); label dropdown di UI ('Aktif' / 'Non aktif')
  // tidak boleh dikirim mentah-mentah karena formatnya berbeda.
  String get _backendStatus =>
      _selectedActive?.toLowerCase() == 'aktif' ? 'aktif' : 'tidak aktif';

  @override
  void initState() {
    context.read<AddVehicleBloc>().add(
          const AddVehicleEvent.fetchVehicles(),
        );

    if (widget.vehicleId != null) {
      context.read<AddVehicleBloc>().add(
            AddVehicleEvent.fetchVehicle(vehicleId: widget.vehicleId!),
          );
    }

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final borderColor = isDark ? Colors.white24 : Colors.grey.shade300;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.zero,
        child: AppBar(),
      ),
      body: SafeArea(
        child: BlocConsumer<AddVehicleBloc, AddVehicleState>(
          listener: (context, state) {
            if (state.errorMessage != null) {
              CommonUtils.showSnackbar(
                context: context,
                content: state.errorMessage!,
                bgColor: colorDanger,
              );
            }

            if (state.isAddSuccess) {
              CommonUtils.showSnackbar(
                context: context,
                content: 'Kendaraan berhasil ditambahkan',
              );

              context.pop(true);
            }

            if (state.isEditSuccess) {
              CommonUtils.showSnackbar(
                context: context,
                content: 'Kendaraan berhasil diubah',
              );

              context.pop(true);
            }

            if (state.vehicle != null) {
              final vehicle = state.vehicle!;
              _nameCtr.text = vehicle.vehicleName;
              _selectedFuel = vehicle.fuelType;
              _selectedYear = vehicle.year.toString();
              _ccCtr.text = vehicle.engineCapacity.toString();
              _selectedActive =
                  '${vehicle.status.substring(0, 1).toUpperCase()}'
                  '${vehicle.status.substring(1)}';
              _platCtr.text = vehicle.plateNumber;
            }
          },
          builder: (context, state) {
            return SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Stack(
                  children: [
                    const BgWidgets(height: 112),
                    Padding(
                      padding: const EdgeInsetsGeometry.all(16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Kelola Kendaraan',
                            style: styleTextWhite(
                                fontSize: 20, weight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4, width: double.infinity),
                          Text(
                            'Tambahkan informasi kendaraan anda',
                            style: styleTextWhite(),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 96),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? colorBlackSolid : Colors.white,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                      ),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SectionWidget(
                              no: 1,
                              title: 'Foto Kendaraan',
                              subtitle:
                                  'Upload foto kendaraan untuk indentifikasi',
                              children: DottedBorder(
                                options: RoundedRectDottedBorderOptions(
                                    radius: const Radius.circular(12),
                                    color: kPrimaryColor.withAlpha(50),
                                    dashPattern: [12, 1]),
                                child: InkWell(
                                  onTap: () async {
                                    final image = await ImagePicker().pickImage(
                                      source: ImageSource.gallery,
                                      imageQuality: 50,
                                    );

                                    if (image != null) {
                                      // Validasi ukuran (kurang dari 1MB), ekstensi
                                      // (JPG/PNG saja), DAN isi byte file
                                      // sungguhan (magic number) - bukan
                                      // cuma percaya nama file/MIME type
                                      // yang bisa dipalsukan.
                                      final error =
                                          await ImageFileValidator.validate(
                                              image);
                                      if (error != null) {
                                        if (context.mounted) {
                                          CommonUtils.showSnackbar(
                                            context: context,
                                            content: error,
                                            bgColor: colorDanger,
                                          );
                                        }
                                        return;
                                      }

                                      _selectedImage = image;
                                      setState(() {});
                                    }
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(12),
                                                margin: const EdgeInsets.only(
                                                    bottom: 12),
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: kPrimaryColor
                                                      .withAlpha(25),
                                                ),
                                                child: const Icon(
                                                  Icons.camera_alt_outlined,
                                                  color: kPrimaryColor,
                                                ),
                                              ),
                                              Text(
                                                'Upload Foto Kendaraan',
                                                style: styleTextPrimary(
                                                  weight: FontWeight.bold,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'JPG, PNG (maks. 1MB)',
                                                style:
                                                    styleTextGrey(fontSize: 12),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        _selectedImage != null
                                            ? Expanded(
                                                child: AspectRatio(
                                                  aspectRatio: 1,
                                                  // Di web, path XFile dari
                                                  // image_picker adalah blob
                                                  // URL - dart:io.File tidak
                                                  // bisa membacanya, jadi
                                                  // pakai Image.network yang
                                                  // mendukung blob: URL.
                                                  child: kIsWeb
                                                      ? Image.network(
                                                          _selectedImage!.path,
                                                          fit: BoxFit.fitWidth,
                                                        )
                                                      : Image.file(
                                                          File(
                                                            _selectedImage!
                                                                .path,
                                                          ),
                                                          fit: BoxFit.fitWidth,
                                                        ),
                                                ),
                                              )
                                            : state.vehicle?.photo != null
                                                ? Expanded(
                                                    child: AspectRatio(
                                                      aspectRatio: 1,
                                                      child: WidgetNetworkImage(
                                                        imageUrl: state
                                                            .vehicle!.photo,
                                                      ),
                                                    ),
                                                  )
                                                : const SizedBox.shrink()
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SectionWidget(
                              no: 2,
                              title: 'Nama Kendaraan',
                              subtitle: 'Nama Kendaraan Anda',
                              children: TextFormField(
                                controller: _nameCtr,
                                style: TextStyle(color: textColor),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'field ini harus diisi';
                                  }

                                  return null;
                                },
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  contentPadding: const EdgeInsets.all(12),
                                  isDense: true,
                                  hintText: 'Masukan Nama Kendaraan',
                                  hintStyle: styleTextGrey(fontSize: 12),
                                ),
                                onChanged: (value) {
                                  setState(() {});
                                },
                              ),
                            ),
                            const SizedBox(height: 16),
                            SectionWidget(
                              no: 3,
                              title: 'Jenis Bahan Bakar',
                              subtitle:
                                  'Pilih jenis bahan bakar yang digunakan kendaraan anda',
                              children: Row(
                                children: [
                                  ...['Bensin', 'Solar (Diesel)'].map(
                                    (e) => Expanded(
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 4),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: _selectedFuel == e
                                                ? kSecondaryColor
                                                : borderColor,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          color: _selectedFuel == e
                                              ? kSecondaryColor.withAlpha(25)
                                              : (isDark
                                                  ? const Color(0xFF14162A)
                                                  : Colors.white),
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
                                            value: e.contains('Solar')
                                                ? 'Solar'
                                                : 'Bensin',
                                            title: Text(
                                              e,
                                              style:
                                                  TextStyle(color: textColor),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            SectionWidget(
                              no: 4,
                              title: 'Tahun Pembuatan',
                              subtitle:
                                  'Tahun pembuatan mempengaruhi tingkat emisi',
                              children: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: borderColor,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  color: isDark
                                      ? const Color(0xFF14162A)
                                      : Colors.white,
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.date_range_outlined,
                                      color: kPrimaryColor,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton(
                                          value: _selectedYear,
                                          dropdownColor: isDark
                                              ? const Color(0xFF14162A)
                                              : null,
                                          hint: Text(
                                            'Pilih Tahun Pembuatan',
                                            style: styleTextGrey(),
                                          ),
                                          items: [
                                            ...List.generate(
                                              30,
                                              (index) {
                                                final year =
                                                    (DateTime.now().year -
                                                            index)
                                                        .toString();
                                                return DropdownMenuItem(
                                                  value: year,
                                                  child: Text(
                                                    year,
                                                    style: TextStyle(
                                                        color: textColor),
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
                            ),
                            const SizedBox(height: 16),
                            SectionWidget(
                              no: 5,
                              title: 'Kapasitas Mesin',
                              subtitle:
                                  'Kapasitas mesin berpengaruh pada emisi gas buang',
                              children: TextFormField(
                                controller: _ccCtr,
                                keyboardType: TextInputType.number,
                                // keyboardType cuma memengaruhi keyboard di
                                // layar (tidak berlaku di desktop/web) -
                                // inputFormatters ini yang benar-benar
                                // menolak huruf/simbol diketik atau
                                // ditempel ke field.
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(5),
                                ],
                                style: TextStyle(color: textColor),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'field ini harus diisi';
                                  }
                                  final cc = int.tryParse(value);
                                  if (cc == null) {
                                    return 'hanya boleh menerima angka';
                                  }
                                  if (cc <= 0 || cc > 10000) {
                                    return 'Kapasitas mesin tidak wajar (1-10000 cc)';
                                  }
                                  return null;
                                },
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(
                                    Icons.car_repair_outlined,
                                    color: kPrimaryColor,
                                  ),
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
                            ),
                            const SizedBox(height: 16),
                            SectionWidget(
                              no: 6,
                              title: 'Status Kendaraan',
                              subtitle:
                                  'Tentuka status aktif kendaraan untuk pengukuran emisi',
                              children: Row(
                                children: [
                                  ...['Aktif', 'Non aktif'].map(
                                    (e) => Expanded(
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 4),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: _selectedActive == e
                                                ? kSecondaryColor
                                                : borderColor,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          color: _selectedActive == e
                                              ? kSecondaryColor.withAlpha(25)
                                              : (isDark
                                                  ? const Color(0xFF14162A)
                                                  : Colors.white),
                                        ),
                                        child: RadioGroup(
                                          groupValue: _selectedActive,
                                          onChanged: (value) {
                                            if (value != null) {
                                              _selectedActive = value;

                                              setState(() {});
                                            }
                                          },
                                          child: RadioListTile(
                                            value: e,
                                            title: Text(
                                              e,
                                              style:
                                                  TextStyle(color: textColor),
                                            ),
                                            subtitle: Text(
                                              e == 'Aktif'
                                                  ? 'Digunakan'
                                                  : 'Tidak digunakan',
                                              style: TextStyle(
                                                  fontSize: 10,
                                                  color: textColor),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            SectionWidget(
                              no: 7,
                              title: 'Plat Kendaraan',
                              subtitle:
                                  'Masukan plat kendaraan untuk memudahkan identifikasi kendaraan',
                              children: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: kPrimaryColor.withAlpha(20),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.info_outline_rounded,
                                          size: 16,
                                          color: kPrimaryColor,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: RichText(
                                            text: TextSpan(
                                              style: styleTextPrimary(
                                                  fontSize: 11),
                                              children: [
                                                const TextSpan(
                                                  text: 'Contoh format: ',
                                                ),
                                                TextSpan(
                                                  text: 'B1234XYZ',
                                                  style: styleTextPrimary(
                                                    fontSize: 11,
                                                    weight: FontWeight.bold,
                                                  ),
                                                ),
                                                const TextSpan(
                                                  text: ' (huruf wilayah, '
                                                      'angka, huruf sub '
                                                      'wilayah)',
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TextFormField(
                                    controller: _platCtr,
                                    style: TextStyle(color: textColor),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'field ini harus diisi';
                                      }

                                      final normalized = _normalizePlate(value);

                                      if (!_plateFormatRegex
                                          .hasMatch(normalized)) {
                                        return 'Format plat tidak sesuai. Gunakan '
                                            '1-2 huruf wilayah, 1-4 angka, lalu '
                                            '1-4 huruf sub wilayah (contoh: B1234ABC)';
                                      }

                                      final isDuplicate = state.vehicles.any(
                                        (v) =>
                                            _normalizePlate(v.plateNumber) ==
                                                normalized &&
                                            v.id != widget.vehicleId,
                                      );

                                      if (isDuplicate) {
                                        return 'Plat nomor ini sudah terdaftar '
                                            'sebelumnya';
                                      }

                                      return null;
                                    },
                                    decoration: InputDecoration(
                                      prefixIcon: const Icon(
                                        Icons.abc,
                                        color: kPrimaryColor,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      contentPadding: const EdgeInsets.all(12),
                                      isDense: true,
                                      hintText:
                                          'Plat Kendaraan (contoh: B1234ABC)',
                                      hintStyle: styleTextGrey(fontSize: 12),
                                    ),
                                    onChanged: (value) {
                                      setState(() {});
                                    },
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsetsGeometry.all(16),
                              decoration: BoxDecoration(
                                color: isDark ? colorBlackSolid : colorWhite,
                                border: Border.symmetric(
                                  horizontal:
                                      BorderSide(color: borderColor, width: 1),
                                ),
                              ),
                              child: ElevatedButtonWidget(
                                label: 'Simpan',
                                isLoading: state.isLoading,
                                onTap: () {
                                  final hasPhoto = _selectedImage != null ||
                                      (widget.vehicleId != null &&
                                          state.vehicle?.photo != null);

                                  if (!_formKey.currentState!.validate() ||
                                      _selectedFuel == null ||
                                      _selectedYear == null ||
                                      !hasPhoto) {
                                    CommonUtils.showSnackbar(
                                      context: context,
                                      content: 'semua field harus diisi',
                                      bgColor: colorDanger,
                                    );
                                    return;
                                  }

                                  if (widget.vehicleId == null) {
                                    final request = AddVehicleRequestModel(
                                      vehicleName: _nameCtr.text,
                                      fueType: _selectedFuel!,
                                      year: _selectedYear!,
                                      engineCapacity: _ccCtr.text,
                                      status: _backendStatus,
                                      plateNumber:
                                          _normalizePlate(_platCtr.text),
                                      photo: _selectedImage,
                                    );

                                    context.read<AddVehicleBloc>().add(
                                          AddVehicleEvent.addVehicle(
                                            request: request,
                                          ),
                                        );
                                  } else {
                                    final request = EditVehicleRequestModel(
                                      id: widget.vehicleId!,
                                      vehicleName: _nameCtr.text,
                                      fueType: _selectedFuel!,
                                      year: _selectedYear!,
                                      engineCapacity: _ccCtr.text,
                                      status: _backendStatus,
                                      plateNumber:
                                          _normalizePlate(_platCtr.text),
                                      photo: _selectedImage,
                                    );

                                    context.read<AddVehicleBloc>().add(
                                          AddVehicleEvent.editVehicle(
                                            request: request,
                                          ),
                                        );
                                  }
                                },
                              ),
                            ),
                          ]),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
