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
                    'Edit Profil',
                    style:
                        styleTextBlack(weight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                Align(
                  alignment: Alignment.topRight,
                  child: InkWell(
                    onTap: () => context.pop(),
                    child: const Icon(Icons.close),
                  ),
                )
              ],
            ),
            Text(
              'Foto Profil',
              style: styleTextBlack(weight: FontWeight.bold),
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
                                    imageUrl: '${NetworkConsts.baseUrlStorage}'
                                        '${widget.user.imageUrl}',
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
                          child: const Icon(Icons.edit, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Nama Lengkap',
              style: styleTextBlack(weight: FontWeight.bold),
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
                          label: 'Batal',
                          onPressed: () => context.pop(),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: WidgetElevatedButton(
                          label: 'Simpan',
                          onPressed: () {
                            context.read<AdminProfileBloc>().add(
                                  AdminProfileEvent.updateProfile(
                                    name: _nameCtr.text,
                                    photoPath: _selectedImage?.path,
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
      if (!CommonUtils.isFileSizeValid(await image.length())) {
        if (mounted) {
          CommonUtils.showSnackbar(
            context: context,
            content: 'Ukuran gambar maksimal 5MB',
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
