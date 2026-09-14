import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/core/utils/form_validators.dart';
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
    final l10n = AppLocalizations.of(context)!;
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
                content: l10n.vehicleAddSuccessMessage,
              );

              context.pop(true);
            }

            if (state.isEditSuccess) {
              CommonUtils.showSnackbar(
                context: context,
                content: l10n.vehicleEditSuccessMessage,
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
                            l10n.vehicleManageFormTitle,
                            style: styleTextWhite(
                                fontSize: 20, weight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4, width: double.infinity),
                          Text(
                            l10n.vehicleManageFormSubtitle,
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
                              title: l10n.vehiclePhotoSectionTitle,
                              subtitle: l10n.vehiclePhotoSectionSubtitle,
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
                                                l10n.vehicleUploadPhotoLabel,
                                                style: styleTextPrimary(
                                                  weight: FontWeight.bold,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                l10n.vehiclePhotoFormatHintMax,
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
                              title: l10n.vehicleNameSectionTitle,
                              subtitle: l10n.vehicleNameSectionSubtitle,
                              children: TextFormField(
                                controller: _nameCtr,
                                style: TextStyle(color: textColor),
                                validator: (value) =>
                                    FormValidators.required(l10n, value),
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  contentPadding: const EdgeInsets.all(12),
                                  isDense: true,
                                  hintText: l10n.vehicleNameHint,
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
                              title: l10n.vehicleFuelSectionTitle,
                              subtitle: l10n.vehicleFuelSectionSubtitle,
                              children: Row(
                                children: [
                                  ...[
                                    (
                                      id: 'Bensin',
                                      label: l10n.adminFuelGasoline
                                    ),
                                    (
                                      id: 'Solar',
                                      label: l10n.vehicleFuelSolarLabel
                                    ),
                                  ].map(
                                    (option) => Expanded(
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 4),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: _selectedFuel == option.id
                                                ? kSecondaryColor
                                                : borderColor,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          color: _selectedFuel == option.id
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
                                            value: option.id,
                                            title: Text(
                                              option.label,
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
                              title: l10n.adminVehicleYearTitle,
                              subtitle: l10n.adminVehicleYearSubtitle,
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
                                            l10n.vehicleYearHint,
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
                              title: l10n.vehicleEngineSectionTitle,
                              subtitle: l10n.vehicleEngineSectionSubtitle,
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
                                    return l10n.validatorRequiredField(
                                        l10n.validatorThisField);
                                  }
                                  final cc = int.tryParse(value);
                                  if (cc == null) {
                                    return l10n.vehicleEngineNotNumberError;
                                  }
                                  if (cc <= 0 || cc > 10000) {
                                    return l10n.vehicleEngineRangeError;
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
                                  hintText: l10n.vehicleEngineHint,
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
                              title: l10n.vehicleStatusSectionTitle,
                              subtitle: l10n.vehicleStatusSectionSubtitle,
                              children: Row(
                                children: [
                                  ...[
                                    (
                                      id: 'Aktif',
                                      label: l10n.adminStatusActive,
                                      subtitle: l10n.vehicleStatusInUse,
                                    ),
                                    (
                                      id: 'Nonaktif',
                                      label: l10n.adminStatusInactive,
                                      subtitle: l10n.vehicleStatusNotInUse,
                                    ),
                                  ].map(
                                    (option) => Expanded(
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 4),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: _selectedActive == option.id
                                                ? kSecondaryColor
                                                : borderColor,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          color: _selectedActive == option.id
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
                                            value: option.id,
                                            title: Text(
                                              option.label,
                                              style:
                                                  TextStyle(color: textColor),
                                            ),
                                            subtitle: Text(
                                              option.subtitle,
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
                              title: l10n.vehiclePlateSectionTitle,
                              subtitle: l10n.vehiclePlateSectionSubtitle,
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
                                                TextSpan(
                                                  text: l10n
                                                      .vehiclePlateFormatExamplePrefix,
                                                ),
                                                TextSpan(
                                                  text: 'B1234XYZ',
                                                  style: styleTextPrimary(
                                                    fontSize: 11,
                                                    weight: FontWeight.bold,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text: l10n
                                                      .vehiclePlateFormatExampleSuffix,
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
                                        return l10n.validatorRequiredField(
                                            l10n.validatorThisField);
                                      }

                                      final normalized = _normalizePlate(value);

                                      if (!_plateFormatRegex
                                          .hasMatch(normalized)) {
                                        return l10n.vehiclePlateFormatError;
                                      }

                                      final isDuplicate = state.vehicles.any(
                                        (v) =>
                                            _normalizePlate(v.plateNumber) ==
                                                normalized &&
                                            v.id != widget.vehicleId,
                                      );

                                      if (isDuplicate) {
                                        return l10n.vehiclePlateDuplicateError;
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
                                      hintText: l10n.vehiclePlateHint,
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
                                label: l10n.profileSaveButton,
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
                                      content:
                                          l10n.adminAllFieldsRequiredSnackbar,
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
