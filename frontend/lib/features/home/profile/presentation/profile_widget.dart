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

import 'package:smart_emission_tracker/shared/presentation/widgets/theme_mode_bottom_sheet.dart';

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
    // Judul, nama, dan email di banner ini sengaja diwarnai manual (bukan
    // lewat styleTextBlack() yang selalu hitam) karena banner-nya sendiri
    // cuma tint tipis dari kPrimaryColor - di mode gelap tint setipis itu
    // di atas Scaffold gelap jadi nyaris hitam juga, bikin teks hitam di
    // atasnya tidak kebaca sama sekali.
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A24);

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
              // Judul polos (bold + subjudul abu-abu, tanpa garis aksen di
              // bawahnya) - disamakan dengan gaya header tab Home & Riwayat
              // (lihat HeaderWidget), yang sebelumnya beda-beda satu sama
              // lain (banner biru solid, garis aksen, dan polos).
              Text(
                'Profile',
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 20,
                    color: textColor),
              ),
              const SizedBox(height: 4),
              Text(
                'Kelola akun dan preferensi Anda',
                style: TextStyle(color: textColor),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: isDark
                            ? [
                                kPrimaryColor.withAlpha(90),
                                kPrimaryColor.withAlpha(65),
                                kPrimaryColor.withAlpha(45),
                              ]
                            : [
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
                                    imageUrl: profileState.userData!.imageUrl,
                                    width: 80,
                                    height: 80,
                                  )
                                : const AppLogo(
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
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
                                child: const Icon(Icons.edit,
                                    size: 16, color: Colors.black87),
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
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: textColor),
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
                            child: const Icon(Icons.edit,
                                size: 16, color: Colors.black87),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      profileState.userData?.email ?? '',
                      style: TextStyle(color: textColor),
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
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: textColor),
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
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: textColor),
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
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: textColor),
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
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: textColor),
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
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: textColor),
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
                      onTap: () => ThemeModeBottomSheet.show(context),
                      leading: const ProfileItemLeading(
                        icon: Icons.dark_mode_outlined,
                        color: kPrimaryColor,
                      ),
                      title: Text(
                        'Mode Tampilan',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: textColor),
                      ),
                      subtitle: Text(
                        'Terang, gelap, atau ikuti sistem',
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
                        style: TextStyle(fontSize: 12, color: textColor),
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
        backgroundColor:
            ThemeCubit.isDarkActive ? const Color(0xFF14162A) : Colors.white,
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
