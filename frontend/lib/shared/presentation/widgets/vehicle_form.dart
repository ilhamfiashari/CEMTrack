import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/core/utils/form_validators.dart';
import 'package:smart_emission_tracker/core/utils/image_file_validator.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/widgets/vehicle_form_field_widgets.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Isi [VehicleForm]; [status] memakai nilai yang diterima backend, 'aktif'
/// atau 'tidak aktif'.
typedef VehicleFormData = ({
  String name,
  String fuelType,
  String year,
  String engineCapacity,
  String status,
  String plateNumber,
});

/// Formulir kendaraan untuk tambah dan ubah, di sisi User dan Admin, sebagai
/// popup maupun halaman penuh. Pengirimannya milik pemanggil.
class VehicleForm extends StatefulWidget {
  const VehicleForm({
    super.key,
    required this.isEdit,
    this.initial,
    this.photoUrl,
    this.takenPlates = const {},
    required this.isLoading,
    required this.onSubmit,
  });

  final bool isEdit;

  /// Data yang diubah; boleh datang belakangan, setelah selesai dimuat.
  final VehicleFormData? initial;
  final String? photoUrl;

  /// Plat kendaraan lain, dalam bentuk [normalizePlate].
  final Set<String> takenPlates;
  final bool isLoading;
  final void Function(VehicleFormData data, XFile? photo) onSubmit;

  static String normalizePlate(String value) =>
      value.trim().toUpperCase().replaceAll(' ', '');

  @override
  State<VehicleForm> createState() => _VehicleFormState();
}

class _VehicleFormState extends State<VehicleForm> {
  static final _plateFormat = RegExp(r'^[A-Z]{1,2}[0-9]{1,4}[A-Z]{1,4}$');

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _engine = TextEditingController();
  final _plate = TextEditingController();
  String? _fuel;
  String? _year;
  bool _active = true;
  XFile? _photo;

  @override
  void initState() {
    super.initState();
    _fill(widget.initial);
  }

  @override
  void didUpdateWidget(VehicleForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initial == null) _fill(widget.initial);
  }

  void _fill(VehicleFormData? data) {
    if (data == null) return;
    _name.text = data.name;
    _engine.text = data.engineCapacity;
    _plate.text = data.plateNumber;
    _fuel = data.fuelType;
    _year = data.year;
    _active = data.status.toLowerCase() == 'aktif';
  }

  @override
  void dispose() {
    _name.dispose();
    _engine.dispose();
    _plate.dispose();
    super.dispose();
  }

  void _fail(String message) => CommonUtils.showSnackbar(
    context: context,
    content: message,
    bgColor: colorDanger,
  );

  Future<void> _pickPhoto() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );
    if (image == null) return;
    // Ukuran, ekstensi, dan isi byte-nya; nama file saja bisa dipalsukan.
    final error = await ImageFileValidator.validate(image);
    if (!mounted) return;
    if (error != null) return _fail(error);
    setState(() => _photo = image);
  }

  void _submit() {
    final hasPhoto = _photo != null || widget.photoUrl != null;
    final valid = _formKey.currentState!.validate();
    if (!valid || _fuel == null || _year == null || !hasPhoto) {
      return _fail(
        AppLocalizations.of(context)!.adminAllFieldsRequiredSnackbar,
      );
    }
    widget.onSubmit((
      name: _name.text,
      fuelType: _fuel!,
      year: _year!,
      engineCapacity: _engine.text,
      status: _active ? 'aktif' : 'tidak aktif',
      plateNumber: VehicleForm.normalizePlate(_plate.text),
    ), _photo);
  }

  String? _checkPlate(AppLocalizations l10n, String? value) {
    if (value == null || value.trim().isEmpty) {
      return l10n.validatorRequiredField(l10n.validatorThisField);
    }
    final plate = VehicleForm.normalizePlate(value);
    if (!_plateFormat.hasMatch(plate)) return l10n.vehiclePlateFormatErrorShort;
    if (widget.takenPlates.contains(plate)) {
      return l10n.vehiclePlateDuplicateErrorShort;
    }
    return null;
  }

  String? _checkEngine(AppLocalizations l10n, String? value) {
    if (value == null || value.isEmpty) {
      return l10n.validatorRequiredField(l10n.validatorThisField);
    }
    final cc = int.tryParse(value);
    if (cc == null) return l10n.vehicleEngineNotNumberError;
    if (cc <= 0 || cc > 10000) return l10n.vehicleEngineRangeError;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final input = TextStyle(color: p.ink, fontSize: 14);
    final thisYear = DateTime.now().year;
    final years = {
      for (var i = 0; i < 30; i++) '${thisYear - i}',
      // Kendaraan lama tetap bisa dibuka.
      ?_year,
    };

    Widget pair(Widget a, Widget b) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: a),
        const SizedBox(width: 10),
        Expanded(child: b),
      ],
    );

    final identity = [
      AppField(
        label: l10n.vehiclePhotoSectionTitle,
        child: AppPhotoPicker(
          emptyTitle: l10n.vehicleUploadPhotoLabel,
          emptyHint: l10n.vehiclePhotoFormatHint,
          selectedTitle: l10n.vehiclePhotoSelectedTitle,
          selectedHint: l10n.vehiclePhotoTapToChange,
          selectedImage: _photo,
          existingUrl: widget.photoUrl,
          onPick: _pickPhoto,
          onClear: () => setState(() => _photo = null),
        ),
      ),
      AppField(
        label: l10n.vehicleNameSectionTitle,
        child: TextFormField(
          controller: _name,
          style: input,
          decoration: appInputDecoration(
            context,
            hint: l10n.vehicleNameDialogHint,
          ),
          validator: (value) => FormValidators.required(l10n, value),
        ),
      ),
      AppField(
        label: l10n.vehiclePlateSectionTitle,
        note: l10n.vehiclePlateExampleHint,
        child: TextFormField(
          controller: _plate,
          style: input,
          textCapitalization: TextCapitalization.characters,
          decoration: appInputDecoration(
            context,
            hint: l10n.vehiclePlateDialogHint,
          ),
          validator: (value) => _checkPlate(l10n, value),
        ),
      ),
    ];
    final specs = [
      AppField(
        label: l10n.vehicleFuelSectionTitle,
        child: pair(
          VehicleSegmentOption(
            label: l10n.adminFuelGasoline,
            selected: _fuel == 'Bensin',
            onTap: () => setState(() => _fuel = 'Bensin'),
          ),
          VehicleSegmentOption(
            label: l10n.vehicleFuelSolarLabel,
            selected: _fuel == 'Solar',
            onTap: () => setState(() => _fuel = 'Solar'),
          ),
        ),
      ),
      pair(
        AppField(
          label: l10n.adminVehicleYearTitle,
          child: DropdownButtonFormField<String>(
            // Kunci ikut nilainya: datanya bisa datang setelah tampil.
            key: ValueKey(_year),
            initialValue: _year,
            isExpanded: true,
            icon: Icon(Icons.expand_more_rounded, size: 18, color: p.inkSoft),
            dropdownColor: p.surface,
            style: input.copyWith(fontFamily: kAppFontFamily),
            decoration: appInputDecoration(context),
            hint: Text(
              l10n.vehicleYearDialogHint,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.inkFaint, fontSize: 14),
            ),
            items: [
              for (final year in years)
                DropdownMenuItem(value: year, child: Text(year)),
            ],
            onChanged: (value) => setState(() => _year = value),
          ),
        ),
        AppField(
          label: l10n.vehicleEngineSectionTitle,
          child: TextFormField(
            controller: _engine,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(5),
            ],
            style: input,
            decoration: appInputDecoration(context, suffixText: 'cc'),
            validator: (value) => _checkEngine(l10n, value),
          ),
        ),
      ),
      AppField(
        label: l10n.vehicleStatusSectionTitle,
        child: pair(
          VehicleSegmentOption(
            label: l10n.adminStatusActive,
            sublabel: l10n.vehicleStatusInUse,
            selected: _active,
            onTap: () => setState(() => _active = true),
          ),
          VehicleSegmentOption(
            label: l10n.adminStatusInactive,
            sublabel: l10n.vehicleStatusNotInUse,
            selected: !_active,
            onTap: () => setState(() => _active = false),
          ),
        ),
      ),
    ];
    Widget column(List<Widget> fields) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, field) in fields.indexed) ...[
          if (i > 0) const SizedBox(height: 20),
          field,
        ],
      ],
    );

    return Form(
      key: _formKey,
      child: AppDialogFrame(
        title: widget.isEdit
            ? l10n.vehicleEditDialogTitle
            : l10n.vehicleAddDialogTitle,
        subtitle: l10n.vehicleDialogSubtitle,
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.profileCancelButton),
          ),
          AppSubmitButton(
            label: l10n.vehicleSaveButton,
            isLoading: widget.isLoading,
            onPressed: _submit,
          ),
        ],
        child: LayoutBuilder(
          builder: (context, constraints) => constraints.maxWidth < 640
              ? column([...identity, ...specs])
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: column(identity)),
                    const SizedBox(width: 32),
                    Expanded(child: column(specs)),
                  ],
                ),
        ),
      ),
    );
  }
}
