import 'dart:convert';

import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_state.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../../../../../auth/data/models/user_model.dart';
import '../../../../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../../../auth/presentation/bloc/auth_event.dart';
import 'widgets/edit_profile_widget.dart';
import 'widgets/profile_card.dart';
import 'widgets/profile_item_leading.dart';

class AdminProfileWidget extends StatefulWidget {
  const AdminProfileWidget({
    super.key,
  });

  @override
  State<AdminProfileWidget> createState() => _AdminProfileWidgetState();
}

class _AdminProfileWidgetState extends State<AdminProfileWidget> {
  @override
  void initState() {
    context.read<AdminProfileBloc>().add(
          const AdminProfileEvent.getUserData(),
        );

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: BlocConsumer<AdminProfileBloc, AdminProfileState>(
        listener: (context, state) {
          if (state.isProfileUpdated) {
            context.pop();
          }
        },
        builder: (context, profileState) => ListView(
          children: [
            Text(
              'Profile Admin',
              style: styleTextBlack(weight: FontWeight.bold, fontSize: 18),
            ),
            Align(
              alignment: Alignment.topLeft,
              child: Container(
                width: 40,
                height: 2,
                margin: const EdgeInsets.only(top: 8, bottom: 16),
                decoration: BoxDecoration(
                    color: kPrimaryColor,
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: kPrimaryColor.withAlpha(15),
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: 80,
                    height: 80,
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadiusGeometry.circular(99),
                          child: profileState.userData?.imageUrl != null
                              ? WidgetNetworkImage(
                                  imageUrl: '${NetworkConsts.baseUrlStorage}'
                                      '${profileState.userData!.imageUrl!}',
                                  width: 80,
                                  height: 80,
                                )
                              : Image.asset(
                                  'assets/icons/ic_logo.webp',
                                  width: 80,
                                  height: 80,
                                ),
                        ),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: InkWell(
                            onTap: () =>
                                _showEditProfileDialog(context: context),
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
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    profileState.userData?.name ?? '',
                    style:
                        styleTextBlack(fontSize: 16, weight: FontWeight.bold),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: kPrimaryColor.withAlpha(15),
                    ),
                    child: Text(
                      'Admin',
                      style: styleTextBlack(fontSize: 12),
                    ),
                  ),
                  Text(
                    profileState.userData?.email ?? '',
                    style: styleTextBlack(),
                  )
                ],
              ),
            ),
            ProfileCardWidget(
              label: 'Akun',
              child: Column(
                children: [
                  ListTile(
                    onTap: () => _showEditProfileDialog(context: context),
                    leading: const ProfileItemLeading(
                      icon: Icons.person_outline,
                      color: kPrimaryColor,
                    ),
                    title: Text(
                      'Edit Nama Lengkap',
                      style: styleTextBlack(weight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Ubah Nama Lengkap Anda',
                      style: styleTextGrey(fontSize: 12),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 20,
                    ),
                  ),
                  ListTile(
                    onTap: () => context.push(Routes.updatePassword),
                    leading: const ProfileItemLeading(
                      icon: Icons.lock_outline,
                      color: kSecondaryColor,
                    ),
                    title: Text(
                      'Ubah Password',
                      style: styleTextBlack(weight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Ganti password akun Anda',
                      style: styleTextGrey(fontSize: 12),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            ProfileCardWidget(
              label: 'Lainnya',
              child: Column(
                children: [
                  ListTile(
                    onTap: () {
                      context.push(Routes.about);
                    },
                    leading: const ProfileItemLeading(
                      icon: Icons.info,
                      color: colorWarning,
                    ),
                    title: Text(
                      'Edit Tentang Aplikasi',
                      style: styleTextBlack(weight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Informasi seputar aplikasi',
                      style: styleTextGrey(fontSize: 12),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 20,
                    ),
                  ),
                  ListTile(
                    onTap: () {
                      context.push(Routes.questions);
                    },
                    leading: const ProfileItemLeading(
                      icon: Icons.help,
                      color: colorInfo,
                    ),
                    title: Text(
                      'Edit Bantuan & FAQ',
                      style: styleTextBlack(weight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Pusat bantuan dan pertanyaan umum',
                      style: styleTextGrey(fontSize: 12),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 20,
                    ),
                  ),
                  ListTile(
                    onTap: () {
                      context.push(Routes.emissionInsight);
                    },
                    leading: const ProfileItemLeading(
                      icon: Icons.eco_outlined,
                      color: colorSuccess,
                    ),
                    title: Text(
                      'Kelola Insight Pengukuran Emisi',
                      style: styleTextBlack(weight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Teks "Tahukah Anda?" di halaman user',
                      style: styleTextGrey(fontSize: 12),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () {
                context.read<AuthBloc>().add(const AuthEvent.logout());
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorDanger.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.exit_to_app,
                          size: 16,
                          color: colorDanger,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Logout',
                          style: styleTextRed(weight: FontWeight.bold),
                        )
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Keluar dari akun Anda',
                      style: styleTextBlack(fontSize: 12),
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _showEditProfileDialog({required BuildContext context}) async {
    final savedUser =
        await CommonUtils.readFromSecureStorage(key: CommonConstants.userData);
    final userData = UserModel.fromJson(jsonDecode(savedUser));

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        backgroundColor: Colors.white,
        child: BlocProvider.value(
          value: context.read<AdminProfileBloc>(),
          child: EditProfileWidget(
            user: userData,
          ),
        ),
      ),
    );
  }
}
