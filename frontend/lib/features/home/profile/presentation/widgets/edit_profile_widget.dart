import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/core/utils/image_file_validator.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_event.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/labeled_textformfield.dart';

import '../../../../auth/data/models/user_model.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_state.dart';

class EditProfileWidget extends StatefulWidget {
  final UserModel user;

  const EditProfileWidget({
    super.key,
    required this.user,
  });

  @override
  State<EditProfileWidget> createState() => _EditProfileWidgetState();
}

class _EditProfileWidgetState extends State<EditProfileWidget> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtr = TextEditingController();
  final _phoneCtr = TextEditingController();
  final _addressCtr = TextEditingController();

  XFile? _selectedImage;
  DateTime? _dateOfBirth;
  String? _gender;

  @override
  void initState() {
    _nameCtr.text = widget.user.name;
    _phoneCtr.text = widget.user.phone ?? '';
    _addressCtr.text = widget.user.address ?? '';
    _dateOfBirth = widget.user.dateOfBirth;
    _gender = widget.user.gender;
    super.initState();
  }

  @override
  void dispose() {
    _nameCtr.dispose();
    _phoneCtr.dispose();
    _addressCtr.dispose();
    super.dispose();
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 20),
      firstDate: DateTime(now.year - 100),
      lastDate: now,
    );
    if (picked != null) setState(() => _dateOfBirth = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1A1A24);

    return BlocConsumer<ProfileBloc, ProfileState>(listener: (context, state) {
      if (state.errorMessage != null) {
        CommonUtils.showSnackbar(
          context: context,
          content: state.errorMessage!,
          bgColor: colorDanger,
        );
        return;
      }
      if (state.isprofileUpdated) {
        context.pop();
        CommonUtils.showSnackbar(
          context: context,
          content: l10n.profileUpdateSuccess,
        );
      }
    }, builder: (context, state) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          // maxWidth - pemanggil (profile_widget/desktop_profile_dashboard)
          // membungkus ini dengan Dialog polos tanpa batas lebar sendiri,
          // jadi di layar desktop field-field form melebar penuh mengikuti
          // Dialog default (nyaris selebar layar) alih-alih tetap seperti
          // popup wajar.
          //
          // maxHeight - form sekarang lebih panjang (nomor telepon, tanggal
          // lahir, gender, alamat) - tanpa batas tinggi + scroll ini, di
          // layar HP pendek field-field bawah/tombol Simpan bisa terpotong
          // di luar layar (popup ini tidak pernah dibuka lewat halaman
          // penuh sendiri, jadi tidak ada SafeArea/scaffold yang
          // menahannya).
          constraints: BoxConstraints(
            maxWidth: 480,
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Center(
                    child: Text(
                      l10n.profileEditProfileButton,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: textColor),
                    ),
                  ),
                  Align(
                    alignment: Alignment.topRight,
                    child: InkWell(
                      onTap: () => context.pop(),
                      child: Icon(Icons.close, color: textColor),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.profilePhotoLabel,
                          style: TextStyle(
                              fontWeight: FontWeight.bold, color: textColor),
                        ),
                        const SizedBox(height: 2),
                        Text(l10n.profilePhotoHint,
                            style: styleTextGrey(fontSize: 12)),
                        const SizedBox(height: 8),
                        Center(
                          child: InkWell(
                            onTap: () => _pickImage(),
                            child: SizedBox(
                              width: 80,
                              height: 80,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  _selectedImage != null
                                      ? ClipRRect(
                                          borderRadius:
                                              BorderRadiusGeometry.circular(99),
                                          // Di web, path XFile adalah blob URL -
                                          // dart:io.File tidak bisa membacanya.
                                          child: kIsWeb
                                              ? Image.network(
                                                  _selectedImage!.path,
                                                  width: 80,
                                                  height: 80,
                                                  fit: BoxFit.cover,
                                                )
                                              : Image.file(
                                                  File(_selectedImage!.path),
                                                  width: 80,
                                                  height: 80,
                                                  fit: BoxFit.cover,
                                                ),
                                        )
                                      : state.userData?.imageUrl != null
                                          ? ClipRRect(
                                              borderRadius:
                                                  BorderRadiusGeometry.circular(
                                                      99),
                                              child: WidgetNetworkImage(
                                                // state.userData (reaktif),
                                                // BUKAN widget.user (nilai
                                                // beku saat dialog pertama
                                                // dibuka) - sebelumnya foto
                                                // baru yang baru saja
                                                // tersimpan tidak langsung
                                                // terlihat di sini walau
                                                // state sudah ter-update.
                                                imageUrl:
                                                    state.userData!.imageUrl,
                                                width: 80,
                                                height: 80,
                                              ),
                                            )
                                          : Container(
                                              width: 80,
                                              height: 80,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                    width: 1,
                                                    color: kPrimaryColor),
                                              ),
                                              child: const Icon(
                                                Icons.photo_camera_outlined,
                                                color: kPrimaryColor,
                                              ),
                                            ),
                                  Align(
                                    alignment: Alignment.bottomRight,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: colorWhite,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black26,
                                              blurRadius: 4,
                                              spreadRadius: 2,
                                            )
                                          ]),
                                      child: const Icon(Icons.edit,
                                          size: 16, color: Colors.black87),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.profileFullName,
                          style: TextStyle(
                              fontWeight: FontWeight.bold, color: textColor),
                        ),
                        const SizedBox(height: 8),
                        WidgetTextformfield(
                          controller: _nameCtr,
                          mandatory: true,
                          // "mandatory" sendiri cuma menolak string kosong -
                          // validator ini menambah batas panjang wajar (nama
                          // 1 huruf atau ratusan karakter jelas bukan nama
                          // asli), dan keduanya baru benar-benar dijalankan
                          // sekarang lewat Form.validate() di tombol Simpan
                          // (sebelumnya field ini TIDAK dibungkus Form sama
                          // sekali, jadi validator manapun di sini tidak
                          // pernah dipanggil - nama kosong bisa tersimpan).
                          validator: (value) {
                            final trimmed = value?.trim() ?? '';
                            if (trimmed.length < 2) {
                              return l10n.profileNameMinLength;
                            }
                            if (trimmed.length > 50) {
                              return l10n.profileNameMaxLength;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        LabeledTextformfield(
                          label: l10n.profilePhoneNumber,
                          controller: _phoneCtr,
                          hint: l10n.profilePhoneHint,
                          keyboardType: TextInputType.phone,
                          // Cuma menerima digit - sebelumnya field ini bebas
                          // ketik apa saja (termasuk huruf), padahal harus
                          // benar-benar nomor telepon.
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(15),
                          ],
                          textStyle: TextStyle(color: textColor),
                          labelStyle: TextStyle(
                              fontWeight: FontWeight.bold, color: textColor),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.profileDateOfBirth,
                          style: TextStyle(
                              fontWeight: FontWeight.bold, color: textColor),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: _pickDateOfBirth,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 14),
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: ThemeCubit.isDarkActive
                                      ? Colors.white24
                                      : Colors.grey.shade400),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.calendar_today_outlined,
                                    size: 18, color: textColor),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _dateOfBirth != null
                                        ? DateFormat('d MMMM yyyy')
                                            .format(_dateOfBirth!)
                                        : l10n.profileSelectDateOfBirth,
                                    style: TextStyle(color: textColor),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.profileGender,
                          style: TextStyle(
                              fontWeight: FontWeight.bold, color: textColor),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            // Nilai (option) tetap Bahasa Indonesia - dikirim
                            // apa adanya ke backend - hanya label yang
                            // ditampilkan yang diterjemahkan.
                            for (final option in ['Laki-laki', 'Perempuan'])
                              ChoiceChip(
                                label: Text(option == 'Laki-laki'
                                    ? l10n.profileGenderMale
                                    : l10n.profileGenderFemale),
                                selected: _gender == option,
                                onSelected: (_) =>
                                    setState(() => _gender = option),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        LabeledTextformfield(
                          label: l10n.profileAddress,
                          controller: _addressCtr,
                          hint: l10n.profileAddressHint,
                          // Alamat sebelumnya tidak dibatasi sama sekali -
                          // batas wajar biar tidak ada yang menempel ribuan
                          // karakter sembarangan (Alamat opsional, jadi
                          // string kosong tetap boleh).
                          validator: (value) {
                            if (value != null && value.trim().length > 200) {
                              return l10n.profileAddressMaxLength;
                            }
                            return null;
                          },
                          textStyle: TextStyle(color: textColor),
                          labelStyle: TextStyle(
                              fontWeight: FontWeight.bold, color: textColor),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              state.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: WidgetOutlinedButton(
                            label: l10n.profileCancelButton,
                            onPressed: () => context.pop(),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: WidgetElevatedButton(
                            label: l10n.profileSaveButton,
                            onPressed: () {
                              if (!_formKey.currentState!.validate()) return;
                              final phone = _phoneCtr.text.trim();
                              // digitsOnly di inputFormatters sudah menolak
                              // huruf saat mengetik, cek panjang di sini
                              // sebagai jaring pengaman kedua (mis. kalau
                              // ada cara lain nilainya jadi tidak wajar,
                              // seperti tempel/paste "12").
                              if (phone.isNotEmpty &&
                                  (phone.length < 8 || phone.length > 15)) {
                                CommonUtils.showSnackbar(
                                  context: context,
                                  content: l10n.profilePhoneDigitsError,
                                  bgColor: colorDanger,
                                );
                                return;
                              }
                              context.read<ProfileBloc>().add(
                                    ProfileEvent.updateProfile(
                                      name: _nameCtr.text,
                                      photo: _selectedImage,
                                      phone: phone.isEmpty ? null : phone,
                                      dateOfBirth: _dateOfBirth != null
                                          ? DateFormat('yyyy-MM-dd')
                                              .format(_dateOfBirth!)
                                          : null,
                                      gender: _gender,
                                      address: _addressCtr.text.trim().isEmpty
                                          ? null
                                          : _addressCtr.text.trim(),
                                    ),
                                  );
                            },
                            labelStyle: styleTextWhite(),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ],
                    ),
            ],
          ),
        ),
      );
    });
  }

  _pickImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (image != null) {
      // Validasi ukuran (maks 1MB, sama seperti semua unggahan gambar
      // lain di app ini), ekstensi (JPG/PNG saja), DAN isi byte file
      // sungguhan (magic number) - sebelumnya foto profil cuma dicek
      // ukurannya saja (dan batasnya beda sendiri, 5MB).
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

      _selectedImage = image;
    }

    setState(() {});
  }
}
