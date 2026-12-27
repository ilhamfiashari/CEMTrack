import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/profile_form.dart';

import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

/// Isi popup "Edit Profil"; pemanggil yang menyediakan dialog dan bloc-nya.
class EditProfileWidget extends StatelessWidget {
  const EditProfileWidget({super.key, required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) => BlocConsumer<ProfileBloc, ProfileState>(
    listener: (context, state) {
      if (state.errorMessage != null) {
        CommonUtils.showSnackbar(
          context: context,
          content: state.errorMessage!,
          bgColor: colorDanger,
        );
      } else if (state.isprofileUpdated) {
        context.pop();
        CommonUtils.showSnackbar(
          context: context,
          content: AppLocalizations.of(context)!.profileUpdateSuccess,
        );
      }
    },
    builder: (context, state) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 480,
        maxHeight: MediaQuery.sizeOf(context).height * .85,
      ),
      child: ProfileForm(
        user: user,
        photoUrl: state.userData?.imageUrl ?? user.imageUrl,
        isLoading: state.isLoading,
        onSubmit: (data) => context.read<ProfileBloc>().add(
          ProfileEvent.updateProfile(
            name: data.name,
            photo: data.photo,
            phone: data.phone,
            dateOfBirth: data.dateOfBirth,
            gender: data.gender,
            address: data.address,
          ),
        ),
      ),
    ),
  );
}
