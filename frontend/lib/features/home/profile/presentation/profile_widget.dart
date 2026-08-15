import 'dart:convert';

import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_bloc.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_event.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/edit_profile_widget.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_card.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_item_leading.dart';
import 'package:smart_emission_tracker/imports.dart';

import 'bloc/profile_state.dart';
import 'widgets/about_dialog_widget.dart';

class ProfileWidget extends StatefulWidget {
  final Function() onHistoryTap;

  const ProfileWidget({
    super.key,
    required this.onHistoryTap,
  });

  @override
  State<ProfileWidget> createState() => _ProfileWidgetState();
}

class _ProfileWidgetState extends State<ProfileWidget> {
  @override
  void initState() {
    context.read<ProfileBloc>().add(
          const ProfileEvent.getProfileData(),
        );

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, authState) {
          if (authState.logoutSuccess) {
            context.go(Routes.login);
            CommonUtils.clearSecureStorage();
          }

          if (authState.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(authState.errorMessage!)),
            );
          }
        },
        child: BlocConsumer<ProfileBloc, ProfileState>(
          listener: (context, profileState) {
            if (profileState.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(profileState.errorMessage!)),
              );
            }
          },
          builder: (context, profileState) => ListView(
            children: [
              Text(
                'Profile',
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
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          kPrimaryColor.withAlpha(50),
                          kPrimaryColor.withAlpha(25),
                          kPrimaryColor.withAlpha(15),
                        ])),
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
                                    imageLogo,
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          profileState.userData?.name ?? '',
                          style: styleTextBlack(
                              fontSize: 16, weight: FontWeight.bold),
                        ),
                        const SizedBox(width: 12),
                        InkWell(
                          onTap: () => _showEditProfileDialog(
                            context: context,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: colorWhite,
                            ),
                            child: const Icon(Icons.edit, size: 16),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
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
                      onTap: () => context.push(Routes.addVehicle),
                      leading: const ProfileItemLeading(
                        icon: Icons.person,
                        color: kPrimaryColor,
                      ),
                      title: Text(
                        'Tambah Kendaraan',
                        style: styleTextBlack(weight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Daftarkan kendaraan baru',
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
                label: 'Riwayat & Data',
                child: ListTile(
                  onTap: () => widget.onHistoryTap(),
                  leading: const ProfileItemLeading(
                    icon: Icons.history,
                    color: colorSuccess,
                  ),
                  title: Text(
                    'Cek Histori Emisi Kendaraan',
                    style: styleTextBlack(weight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Lihat riwayat emisi dari setiap perjalanan',
                    style: styleTextGrey(fontSize: 12),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 20,
                  ),
                ),
              ),
              ProfileCardWidget(
                label: 'Lainnya',
                child: Column(
                  children: [
                    ListTile(
                      onTap: () {
                        AboutDialogWidget.show(context);
                      },
                      leading: const ProfileItemLeading(
                        icon: Icons.info,
                        color: colorWarning,
                      ),
                      title: Text(
                        'Tentang Aplikasi',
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
                        context.push(Routes.userQuestions);
                      },
                      leading: const ProfileItemLeading(
                        icon: Icons.help,
                        color: colorInfo,
                      ),
                      title: Text(
                        'Bantuan & FAQ',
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
          value: context.read<ProfileBloc>(),
          child: EditProfileWidget(
            user: userData,
          ),
        ),
      ),
    );
  }
}
