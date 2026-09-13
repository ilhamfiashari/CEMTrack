import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/core/utils/image_file_validator.dart';
import 'package:smart_emission_tracker/features/add_vehicle/data/models/add_vehicle_request_model.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_bloc.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_event.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_state.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/data/model/edit_vehicle_request_model.dart';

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
    final hasPhoto = _selectedImage != null ||
        (widget.vehicleId != null && state.vehicle?.photo != null);

    if (!_formKey.currentState!.validate() ||
        _selectedFuel == null ||
        _selectedYear == null ||
        !hasPhoto) {
      CommonUtils.showSnackbar(
        context: context,
        content: 'Semua field harus diisi',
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
                  context: context, content: 'Kendaraan berhasil ditambahkan');
              Navigator.of(context).pop(true);
            }
            if (state.isEditSuccess) {
              CommonUtils.showSnackbar(
                  context: context, content: 'Kendaraan berhasil diubah');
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
                                  ? 'Tambah Kendaraan Baru'
                                  : 'Ubah Kendaraan',
                              style: TextStyle(
                                  color: textColor,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800),
                            ),
                            Text('Lengkapi informasi kendaraan Anda',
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
                            const _FieldLabel(
                              icon: Icons.photo_camera_outlined,
                              title: 'Foto Kendaraan',
                              subtitle:
                                  'Upload foto kendaraan untuk memudahkan identifikasi (Maks. 1MB, JPG/PNG)',
                            ),
                            const SizedBox(height: 8),
                            _PhotoPicker(
                              selectedImage: _selectedImage,
                              existingUrl: state.vehicle?.photo,
                              onPick: _pickImage,
                              onClear: () =>
                                  setState(() => _selectedImage = null),
                            ),
                            const SizedBox(height: 18),
                            const _FieldLabel(
                              icon: Icons.local_offer_outlined,
                              title: 'Nama Kendaraan',
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _nameCtr,
                              style: TextStyle(color: textColor),
                              decoration: _inputDecoration(
                                  'Masukkan nama kendaraan Anda'),
                              validator: (v) => (v == null || v.isEmpty)
                                  ? 'Field ini harus diisi'
                                  : null,
                            ),
                            const SizedBox(height: 4),
                            Text('Contoh: Honda Beat 2021, Toyota Avanza, dll.',
                                style: TextStyle(
                                    color: textColor.withAlpha(140),
                                    fontSize: 13)),
                            const SizedBox(height: 18),
                            const _FieldLabel(
                              icon: Icons.confirmation_number_outlined,
                              title: 'Plat Kendaraan',
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _platCtr,
                              style: TextStyle(color: textColor),
                              decoration:
                                  _inputDecoration('Masukkan plat kendaraan'),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Field ini harus diisi';
                                }
                                final normalized = _normalizePlate(v);
                                if (!_plateFormatRegex.hasMatch(normalized)) {
                                  return 'Format plat tidak sesuai (contoh: B1234ABC)';
                                }
                                final isDuplicate = state.vehicles.any((veh) =>
                                    _normalizePlate(veh.plateNumber) ==
                                        normalized &&
                                    veh.id != widget.vehicleId);
                                if (isDuplicate) {
                                  return 'Plat nomor ini sudah terdaftar';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 4),
                            Text(
                                'Contoh: B1234XYZ (huruf wilayah, angka, huruf sub wilayah)',
                                style: TextStyle(
                                    color: textColor.withAlpha(140),
                                    fontSize: 13)),
                          ],
                        );

                        final right = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _FieldLabel(
                              icon: Icons.local_gas_station_outlined,
                              title: 'Jenis Bahan Bakar',
                              subtitle:
                                  'Pilih jenis bahan bakar yang digunakan',
                            ),
                            const SizedBox(height: 8),
                            Row(children: [
                              Expanded(
                                child: _SegmentOption(
                                  icon: Icons.local_gas_station_rounded,
                                  label: 'Bensin',
                                  selected: _selectedFuel == 'Bensin',
                                  onTap: () =>
                                      setState(() => _selectedFuel = 'Bensin'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _SegmentOption(
                                  icon: Icons.local_gas_station_rounded,
                                  label: 'Solar (Diesel)',
                                  selected: _selectedFuel == 'Solar',
                                  onTap: () =>
                                      setState(() => _selectedFuel = 'Solar'),
                                ),
                              ),
                            ]),
                            const SizedBox(height: 18),
                            const _FieldLabel(
                              icon: Icons.calendar_today_outlined,
                              title: 'Tahun Pembuatan',
                              subtitle:
                                  'Tahun pembuatan mempengaruhi tingkat emisi',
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
                                  hint: Text('Pilih tahun pembuatan',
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
                            const _FieldLabel(
                              icon: Icons.settings_outlined,
                              title: 'Kapasitas Mesin',
                              subtitle:
                                  'Kapasitas mesin berpengaruh pada emisi gas buang',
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
                                  _inputDecoration('Masukkan kapasitas mesin')
                                      .copyWith(suffixText: 'cc'),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Field ini harus diisi';
                                }
                                final cc = int.tryParse(v);
                                if (cc == null) {
                                  return 'Hanya boleh menerima angka';
                                }
                                if (cc <= 0 || cc > 10000) {
                                  return 'Kapasitas mesin tidak wajar (1-10000 cc)';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 4),
                            Text('Contoh: 110, 150, 200, dll.',
                                style: TextStyle(
                                    color: textColor.withAlpha(140),
                                    fontSize: 13)),
                            const SizedBox(height: 18),
                            const _FieldLabel(
                              icon: Icons.eco_outlined,
                              title: 'Status Kendaraan',
                              subtitle:
                                  'Tentukan status kendaraan untuk pengukuran emisi',
                            ),
                            const SizedBox(height: 8),
                            Row(children: [
                              Expanded(
                                child: _SegmentOption(
                                  icon: Icons.circle,
                                  iconSize: 10,
                                  iconColor: colorSuccess,
                                  label: 'Aktif',
                                  sublabel: 'Digunakan',
                                  selected: _selectedActive == 'Aktif',
                                  activeColor: colorSuccess,
                                  onTap: () =>
                                      setState(() => _selectedActive = 'Aktif'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _SegmentOption(
                                  icon: Icons.circle_outlined,
                                  iconSize: 10,
                                  label: 'Nonaktif',
                                  sublabel: 'Tidak digunakan',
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
                          child: const Text('Batal'),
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
                          label: const Text('Simpan Kendaraan'),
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

class _FieldLabel extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  const _FieldLabel({required this.icon, required this.title, this.subtitle});
  @override
  Widget build(BuildContext context) {
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF102044);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 18, color: kPrimaryColor),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w700)),
            if (subtitle != null)
              Text(subtitle!,
                  style:
                      TextStyle(color: textColor.withAlpha(140), fontSize: 13)),
          ],
        ),
      ),
    ]);
  }
}

class _PhotoPicker extends StatelessWidget {
  final XFile? selectedImage;
  final String? existingUrl;
  final VoidCallback onPick;
  final VoidCallback onClear;
  const _PhotoPicker({
    required this.selectedImage,
    required this.existingUrl,
    required this.onPick,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final hasPreview = selectedImage != null || existingUrl != null;
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF102044);

    // Sebelumnya kotak dropzone besar TETAP ditampilkan penuh lebar bahkan
    // saat foto sudah dipilih, dengan thumbnail kecil ditempel terpisah di
    // sampingnya - jaraknya jadi lebar & terlihat "kedua elemen tidak
    // berhubungan". Begitu ada foto, dropzone besar diganti satu kartu
    // ringkas (foto menempel langsung ke label/aksi di sebelahnya, tanpa
    // ruang kosong berlebih) - dropzone besar cuma tampil saat memang belum
    // ada foto.
    if (hasPreview) {
      return InkWell(
        onTap: onPick,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: ThemeCubit.isDarkActive
                    ? Colors.white12
                    : Colors.grey.shade300),
          ),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 64,
                      height: 64,
                      child: selectedImage != null
                          ? (kIsWeb
                              ? Image.network(selectedImage!.path,
                                  fit: BoxFit.cover)
                              : Image.file(File(selectedImage!.path),
                                  fit: BoxFit.cover))
                          : WidgetNetworkImage(
                              imageUrl: existingUrl, width: 64, height: 64),
                    ),
                  ),
                  if (selectedImage != null)
                    Positioned(
                      top: -6,
                      right: -6,
                      child: InkWell(
                        onTap: onClear,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                              color: Colors.black54, shape: BoxShape.circle),
                          child: const Icon(Icons.close,
                              size: 14, color: Colors.white),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Foto kendaraan dipilih',
                        style: TextStyle(
                            color: textColor,
                            fontSize: 15,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('Ketuk untuk mengganti foto',
                        style: TextStyle(color: _mutedText(), fontSize: 13.5)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: _mutedText()),
            ],
          ),
        ),
      );
    }

    return DottedBorder(
      options: RoundedRectDottedBorderOptions(
        radius: const Radius.circular(12),
        color: kPrimaryColor.withAlpha(90),
        dashPattern: const [8, 4],
      ),
      child: InkWell(
        onTap: onPick,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  shape: BoxShape.circle, color: kPrimaryColor.withAlpha(20)),
              child:
                  const Icon(Icons.camera_alt_outlined, color: kPrimaryColor),
            ),
            const SizedBox(height: 8),
            Text('Klik untuk upload foto',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text('atau seret dan lepas di sini',
                textAlign: TextAlign.center,
                style: TextStyle(color: _mutedText(), fontSize: 12)),
          ]),
        ),
      ),
    );
  }

  Color _mutedText() =>
      ThemeCubit.isDarkActive ? Colors.white60 : const Color(0xFF71809D);
}

class _SegmentOption extends StatelessWidget {
  final IconData icon;
  final double? iconSize;
  final Color? iconColor;
  final String label;
  final String? sublabel;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;
  const _SegmentOption({
    required this.icon,
    this.iconSize,
    this.iconColor,
    required this.label,
    this.sublabel,
    required this.selected,
    this.activeColor = kPrimaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF102044);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withAlpha(18)
              : (isDark ? const Color(0xFF1B1D33) : Colors.white),
          border: Border.all(
              color: selected
                  ? activeColor
                  : (isDark ? Colors.white24 : const Color(0xFFE4EAF3))),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          Icon(icon,
              size: iconSize ?? 18,
              color: selected ? activeColor : _muted(isDark)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
                if (sublabel != null)
                  Text(sublabel!,
                      style: TextStyle(color: _muted(isDark), fontSize: 12)),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Color _muted(bool isDark) =>
      isDark ? Colors.white60 : const Color(0xFF71809D);
}
