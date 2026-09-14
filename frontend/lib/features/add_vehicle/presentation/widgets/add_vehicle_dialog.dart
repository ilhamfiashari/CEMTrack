import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/core/utils/form_validators.dart';
import 'package:smart_emission_tracker/core/utils/image_file_validator.dart';
import 'package:smart_emission_tracker/features/add_vehicle/data/models/add_vehicle_request_model.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_bloc.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_event.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_state.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/data/model/edit_vehicle_request_model.dart';

import 'vehicle_form_field_widgets.dart';

/// Popup "Tambah/Ubah Kendaraan" untuk desktop - form yang sama (bloc,
/// validasi, dan endpoint) dengan [AddVehicleScreen] (dipakai mobile),
/// cuma ditata dua kolom sebagai dialog alih-alih halaman penuh.
class AddVehicleDialog {
  static Future<bool?> show(BuildContext context, {int? vehicleId}) {
    return showDialog<bool>(
      context: context,
      builder: (_) => BlocProvider<AddVehicleBloc>(
        create: (context) => sl(),
        child: _AddVehicleDialogBody(vehicleId: vehicleId),
      ),
    );
  }
}

class _AddVehicleDialogBody extends StatefulWidget {
  final int? vehicleId;
  const _AddVehicleDialogBody({this.vehicleId});

  @override
  State<_AddVehicleDialogBody> createState() => _AddVehicleDialogBodyState();
}

class _AddVehicleDialogBodyState extends State<_AddVehicleDialogBody> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtr = TextEditingController();
  final _ccCtr = TextEditingController();
  final _platCtr = TextEditingController();

  String? _selectedFuel;
  String? _selectedActive = 'Aktif';
  String? _selectedYear;
  XFile? _selectedImage;

  static final _plateFormatRegex = RegExp(r'^[A-Z]{1,2}[0-9]{1,4}[A-Z]{1,4}$');

  String _normalizePlate(String value) =>
      value.trim().toUpperCase().replaceAll(' ', '');

  String get _backendStatus =>
      _selectedActive?.toLowerCase() == 'aktif' ? 'aktif' : 'tidak aktif';

  @override
  void initState() {
    super.initState();
    context.read<AddVehicleBloc>().add(const AddVehicleEvent.fetchVehicles());
    if (widget.vehicleId != null) {
      context
          .read<AddVehicleBloc>()
          .add(AddVehicleEvent.fetchVehicle(vehicleId: widget.vehicleId!));
    }
  }

  @override
  void dispose() {
    _nameCtr.dispose();
    _ccCtr.dispose();
    _platCtr.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final image = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (image == null) return;

    // Validasi ukuran (kurang dari 1MB), ekstensi (JPG/PNG saja), DAN isi byte
    // file sungguhan (magic number) - bukan cuma percaya nama file/MIME
    // type yang bisa dipalsukan, supaya file yang ekstensinya diganti-ganti
    // (mis. bukan gambar asli) tetap ditolak.
    final error = await ImageFileValidator.validate(image);
    if (error != null) {
      if (mounted) {
        CommonUtils.showSnackbar(
          context: context,
          content: error,
          bgColor: colorDanger,
        );
      }
      return;
    }
    setState(() => _selectedImage = image);
  }

  void _submit(AddVehicleState state) {
    final l10n = AppLocalizations.of(context)!;
    final hasPhoto = _selectedImage != null ||
        (widget.vehicleId != null && state.vehicle?.photo != null);

    if (!_formKey.currentState!.validate() ||
        _selectedFuel == null ||
        _selectedYear == null ||
        !hasPhoto) {
      CommonUtils.showSnackbar(
        context: context,
        content: l10n.adminAllFieldsRequiredSnackbar,
        bgColor: colorDanger,
      );
      return;
    }

    if (widget.vehicleId == null) {
      context.read<AddVehicleBloc>().add(
            AddVehicleEvent.addVehicle(
              request: AddVehicleRequestModel(
                vehicleName: _nameCtr.text,
                fueType: _selectedFuel!,
                year: _selectedYear!,
                engineCapacity: _ccCtr.text,
                status: _backendStatus,
                plateNumber: _normalizePlate(_platCtr.text),
                photo: _selectedImage,
              ),
            ),
          );
    } else {
      context.read<AddVehicleBloc>().add(
            AddVehicleEvent.editVehicle(
              request: EditVehicleRequestModel(
                id: widget.vehicleId!,
                vehicleName: _nameCtr.text,
                fueType: _selectedFuel!,
                year: _selectedYear!,
                engineCapacity: _ccCtr.text,
                status: _backendStatus,
                plateNumber: _normalizePlate(_platCtr.text),
                photo: _selectedImage,
              ),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF102044);

    return Dialog(
      backgroundColor: isDark ? const Color(0xFF14162A) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860, maxHeight: 720),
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
                  context: context, content: l10n.vehicleAddSuccessMessage);
              Navigator.of(context).pop(true);
            }
            if (state.isEditSuccess) {
              CommonUtils.showSnackbar(
                  context: context, content: l10n.vehicleEditSuccessMessage);
              Navigator.of(context).pop(true);
            }
            if (state.vehicle != null &&
                _nameCtr.text.isEmpty &&
                widget.vehicleId != null) {
              final vehicle = state.vehicle!;
              _nameCtr.text = vehicle.vehicleName;
              _selectedFuel = vehicle.fuelType;
              _selectedYear = vehicle.year.toString();
              _ccCtr.text = vehicle.engineCapacity.toString();
              _selectedActive =
                  '${vehicle.status.substring(0, 1).toUpperCase()}${vehicle.status.substring(1)}' ==
                          'Tidak aktif'
                      ? 'Nonaktif'
                      : 'Aktif';
              _platCtr.text = vehicle.plateNumber;
            }
          },
          builder: (context, state) {
            return Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
                    child: Row(children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: kPrimaryColor.withAlpha(20),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.directions_car_filled_rounded,
                            color: kPrimaryColor),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.vehicleId == null
                                  ? l10n.vehicleAddDialogTitle
                                  : l10n.vehicleEditDialogTitle,
                              style: TextStyle(
                                  color: textColor,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800),
                            ),
                            Text(l10n.vehicleDialogSubtitle,
                                style: TextStyle(
                                    color: textColor.withAlpha(150),
                                    fontSize: 14)),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close, color: textColor),
                      ),
                    ]),
                  ),
                  const Divider(height: 1),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: LayoutBuilder(builder: (context, constraints) {
                        final left = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            VehicleFieldLabel(
                              icon: Icons.photo_camera_outlined,
                              title: l10n.vehiclePhotoSectionTitle,
                              subtitle: l10n.vehiclePhotoDialogSubtitle,
                            ),
                            const SizedBox(height: 8),
                            VehiclePhotoPicker(
                              selectedImage: _selectedImage,
                              existingUrl: state.vehicle?.photo,
                              onPick: _pickImage,
                              onClear: () =>
                                  setState(() => _selectedImage = null),
                            ),
                            const SizedBox(height: 18),
                            VehicleFieldLabel(
                              icon: Icons.local_offer_outlined,
                              title: l10n.vehicleNameSectionTitle,
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _nameCtr,
                              style: TextStyle(color: textColor),
                              decoration:
                                  _inputDecoration(l10n.vehicleNameDialogHint),
                              validator: (v) =>
                                  FormValidators.required(l10n, v),
                            ),
                            const SizedBox(height: 4),
                            Text(l10n.vehicleNameExampleHint,
                                style: TextStyle(
                                    color: textColor.withAlpha(140),
                                    fontSize: 13)),
                            const SizedBox(height: 18),
                            VehicleFieldLabel(
                              icon: Icons.confirmation_number_outlined,
                              title: l10n.vehiclePlateSectionTitle,
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _platCtr,
                              style: TextStyle(color: textColor),
                              decoration:
                                  _inputDecoration(l10n.vehiclePlateDialogHint),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return l10n.validatorRequiredField(
                                      l10n.validatorThisField);
                                }
                                final normalized = _normalizePlate(v);
                                if (!_plateFormatRegex.hasMatch(normalized)) {
                                  return l10n.vehiclePlateFormatErrorShort;
                                }
                                final isDuplicate = state.vehicles.any((veh) =>
                                    _normalizePlate(veh.plateNumber) ==
                                        normalized &&
                                    veh.id != widget.vehicleId);
                                if (isDuplicate) {
                                  return l10n.vehiclePlateDuplicateErrorShort;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 4),
                            Text(l10n.vehiclePlateExampleHint,
                                style: TextStyle(
                                    color: textColor.withAlpha(140),
                                    fontSize: 13)),
                          ],
                        );

                        final right = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            VehicleFieldLabel(
                              icon: Icons.local_gas_station_outlined,
                              title: l10n.vehicleFuelSectionTitle,
                              subtitle: l10n.vehicleFuelDialogSubtitle,
                            ),
                            const SizedBox(height: 8),
                            Row(children: [
                              Expanded(
                                child: VehicleSegmentOption(
                                  icon: Icons.local_gas_station_rounded,
                                  label: l10n.adminFuelGasoline,
                                  selected: _selectedFuel == 'Bensin',
                                  onTap: () =>
                                      setState(() => _selectedFuel = 'Bensin'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: VehicleSegmentOption(
                                  icon: Icons.local_gas_station_rounded,
                                  label: l10n.vehicleFuelSolarLabel,
                                  selected: _selectedFuel == 'Solar',
                                  onTap: () =>
                                      setState(() => _selectedFuel = 'Solar'),
                                ),
                              ),
                            ]),
                            const SizedBox(height: 18),
                            VehicleFieldLabel(
                              icon: Icons.calendar_today_outlined,
                              title: l10n.adminVehicleYearTitle,
                              subtitle: l10n.adminVehicleYearSubtitle,
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                border: Border.all(color: _borderColor(isDark)),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  isExpanded: true,
                                  value: _selectedYear,
                                  hint: Text(l10n.vehicleYearDialogHint,
                                      style: TextStyle(
                                          color: textColor.withAlpha(140),
                                          fontSize: 15)),
                                  style:
                                      TextStyle(color: textColor, fontSize: 15),
                                  items: List.generate(30, (i) {
                                    final year =
                                        (DateTime.now().year - i).toString();
                                    return DropdownMenuItem(
                                        value: year, child: Text(year));
                                  }),
                                  onChanged: (value) =>
                                      setState(() => _selectedYear = value),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            VehicleFieldLabel(
                              icon: Icons.settings_outlined,
                              title: l10n.vehicleEngineSectionTitle,
                              subtitle: l10n.vehicleEngineSectionSubtitle,
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _ccCtr,
                              keyboardType: TextInputType.number,
                              // keyboardType cuma memengaruhi keyboard di
                              // layar (dan itupun tidak berlaku di
                              // desktop/web) - inputFormatters ini yang
                              // benar-benar menolak huruf/simbol diketik
                              // atau ditempel ke field.
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(5),
                              ],
                              style: TextStyle(color: textColor),
                              decoration:
                                  _inputDecoration(l10n.vehicleEngineDialogHint)
                                      .copyWith(suffixText: 'cc'),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return l10n.validatorRequiredField(
                                      l10n.validatorThisField);
                                }
                                final cc = int.tryParse(v);
                                if (cc == null) {
                                  return l10n.vehicleEngineNotNumberError;
                                }
                                if (cc <= 0 || cc > 10000) {
                                  return l10n.vehicleEngineRangeError;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 4),
                            Text(l10n.vehicleEngineExampleHint,
                                style: TextStyle(
                                    color: textColor.withAlpha(140),
                                    fontSize: 13)),
                            const SizedBox(height: 18),
                            VehicleFieldLabel(
                              icon: Icons.eco_outlined,
                              title: l10n.vehicleStatusSectionTitle,
                              subtitle: l10n.vehicleStatusDialogSubtitle,
                            ),
                            const SizedBox(height: 8),
                            Row(children: [
                              Expanded(
                                child: VehicleSegmentOption(
                                  icon: Icons.circle,
                                  iconSize: 10,
                                  iconColor: colorSuccess,
                                  label: l10n.adminStatusActive,
                                  sublabel: l10n.vehicleStatusInUse,
                                  selected: _selectedActive == 'Aktif',
                                  activeColor: colorSuccess,
                                  onTap: () =>
                                      setState(() => _selectedActive = 'Aktif'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: VehicleSegmentOption(
                                  icon: Icons.circle_outlined,
                                  iconSize: 10,
                                  label: l10n.adminStatusInactive,
                                  sublabel: l10n.vehicleStatusNotInUse,
                                  selected: _selectedActive == 'Nonaktif',
                                  onTap: () => setState(
                                      () => _selectedActive = 'Nonaktif'),
                                ),
                              ),
                            ]),
                          ],
                        );

                        if (constraints.maxWidth < 700) {
                          return Column(children: [
                            left,
                            const SizedBox(height: 20),
                            right,
                          ]);
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: left),
                            const SizedBox(width: 28),
                            Expanded(child: right),
                          ],
                        );
                      }),
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(l10n.profileCancelButton),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FilledButton.icon(
                          onPressed:
                              state.isLoading ? null : () => _submit(state),
                          style: FilledButton.styleFrom(
                              backgroundColor: kPrimaryColor,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14)),
                          icon: state.isLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white),
                                )
                              : const Icon(Icons.save_outlined, size: 18),
                          label: Text(l10n.vehicleSaveButton),
                        ),
                      ),
                    ]),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        hintText: hint,
        hintStyle: TextStyle(
            color: (ThemeCubit.isDarkActive ? Colors.white : Colors.black)
                .withAlpha(100),
            fontSize: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _borderColor(ThemeCubit.isDarkActive)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _borderColor(ThemeCubit.isDarkActive)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kPrimaryColor),
        ),
      );

  Color _borderColor(bool isDark) =>
      isDark ? Colors.white24 : const Color(0xFFE4EAF3);
}
