import 'package:smart_emission_tracker/core/utils/image_file_validator.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_state.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../../../../../../auth/data/models/user_model.dart';
import '../bloc/admin_profile_event.dart';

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
  final _nameCtr = TextEditingController();

  XFile? _selectedImage;

  @override
  void initState() {
    _nameCtr.text = widget.user.name;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1A1A24);

    return BlocConsumer<AdminProfileBloc, AdminProfileState>(
        listener: (context, state) {
      // if (state.isprofileUpdated) {
      //   context.pop();
      //   CommonUtils.showSnackbar(
      //     context: context,
      //     content: 'Profile berhasil diperbarui',
      //   );
      // }
    }, builder: (context, state) {
      return Padding(
        padding: const EdgeInsets.all(24),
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
                        fontSize: 16,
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
            Text(
              l10n.profilePhotoLabel,
              style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
            ),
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
                              borderRadius: BorderRadiusGeometry.circular(99),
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
                                      BorderRadiusGeometry.circular(99),
                                  child: WidgetNetworkImage(
                                    imageUrl: widget.user.imageUrl,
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
                                        width: 1, color: kPrimaryColor),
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
              style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 8),
            WidgetTextformfield(
              controller: _nameCtr,
              mandatory: true,
            ),
            const SizedBox(height: 32),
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
                            context.read<AdminProfileBloc>().add(
                                  AdminProfileEvent.updateProfile(
                                    name: _nameCtr.text,
                                    photo: _selectedImage,
                                  ),
                                );
                          },
                          labelStyle: styleTextWhite(),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ],
                  )
          ],
        ),
      );
    });
  }

  _pickImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (image != null) {
      // Validasi ukuran (maks 1MB, sama seperti semua unggahan gambar
      // lain di app ini), ekstensi (JPG/PNG saja), DAN isi byte file
      // sungguhan (magic number) - sebelumnya di sini cuma dicek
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
