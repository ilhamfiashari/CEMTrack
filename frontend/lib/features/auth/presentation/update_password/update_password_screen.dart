import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/labeled_textformfield.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';

class UpdatePasswordScreen extends StatefulWidget {
  const UpdatePasswordScreen({super.key});

  @override
  State<UpdatePasswordScreen> createState() => _UpdatePasswordScreenState();
}

class _UpdatePasswordScreenState extends State<UpdatePasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final _oldPasswordCtr = TextEditingController();
  final _passwordCtr = TextEditingController();
  final _confirmPasswordCtr = TextEditingController();

  bool _showOldPassword = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _characterValid = false;
  bool _capsCharacterValid = false;
  bool _symbolValid = false;

  // Route ini dipakai bersama oleh Profile user maupun Profile admin, jadi
  // bottom nav yang ditampilkan harus menyesuaikan role yang sedang login -
  // supaya admin yang tap "Home" di sini tidak nyasar ke Home milik user.
  String? _role;

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    final role =
        await CommonUtils.readFromSecureStorage(key: CommonConstants.role);
    if (mounted) setState(() => _role = role);
  }

  @override
  void dispose() {
    _oldPasswordCtr.dispose();
    _passwordCtr.dispose();
    _confirmPasswordCtr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A24);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Ubah Password',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
      body: SafeArea(
        child: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state.passwordUpdateSuccess) {
              CommonUtils.showSnackbar(
                context: context,
                content: 'Password berhasil diperbarui.',
              );
              context.pop();
            } else if (state.errorMessage != null) {
              CommonUtils.showSnackbar(
                context: context,
                content: state.errorMessage!,
                bgColor: colorDanger,
              );
            }
          },
          builder: (context, state) {
            return Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                            color: kSecondaryColor.withAlpha(25),
                            shape: BoxShape.circle),
                        child: const Icon(
                          Icons.lock_outline,
                          color: kSecondaryColor,
                          size: 48,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Ubah Password',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: textColor),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Masukan password lama dan password baru anda',
                      style: TextStyle(color: textColor),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    LabeledTextformfield(
                      label: 'Password Lama',
                      controller: _oldPasswordCtr,
                      hint: 'Masukan password lama',
                      obscure: !_showOldPassword,
                      labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: textColor),
                      textStyle: TextStyle(color: textColor),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'field ini harus diisi';
                        }
                        return null;
                      },
                      trailing: InkWell(
                        onTap: () {
                          setState(() => _showOldPassword = !_showOldPassword);
                        },
                        child: Icon(
                          _showOldPassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: textColor,
                          size: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    LabeledTextformfield(
                      label: 'Password Baru',
                      controller: _passwordCtr,
                      hint: 'Masukan password baru',
                      obscure: !_showPassword,
                      labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: textColor),
                      textStyle: TextStyle(color: textColor),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'field ini harus diisi';
                        } else if (value.length < 8) {
                          return 'password minimal 8 karakter';
                        } else if (!RegExp(r'[A-Z]').hasMatch(value) ||
                            !RegExp(r'[a-z]').hasMatch(value)) {
                          return 'password harus mengandung huruf besar dan kecil';
                        } else if (!RegExp(r'[\d\W]').hasMatch(value)) {
                          return 'password harus mengandung angka atau simbol';
                        } else if (value == _oldPasswordCtr.text) {
                          return 'password baru tidak boleh sama dengan password lama';
                        }
                        return null;
                      },
                      onChange: (value) {
                        final hasUpper = value.contains(RegExp(r'[A-Z]'));
                        final hasLower = value.contains(RegExp(r'[a-z]'));
                        final hasNumber = value.contains(RegExp(r'\d'));
                        final hasSymbol =
                            value.contains(RegExp(r'[^A-Za-z0-9]'));

                        setState(() {
                          _characterValid = value.length >= 8;
                          _capsCharacterValid = hasUpper && hasLower;
                          _symbolValid = hasNumber || hasSymbol;
                        });
                      },
                      trailing: InkWell(
                        onTap: () {
                          setState(() => _showPassword = !_showPassword);
                        },
                        child: Icon(
                          _showPassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: textColor,
                          size: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Visibility(
                          visible: _characterValid,
                          child: const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child:
                                Icon(Icons.done, color: colorSuccess, size: 16),
                          ),
                        ),
                        Text(
                          'Minimal 8 karakter',
                          style: _characterValid
                              ? styleTextGreen()
                              : styleTextGrey(),
                        )
                      ],
                    ),
                    Row(
                      children: [
                        Visibility(
                          visible: _capsCharacterValid,
                          child: const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child:
                                Icon(Icons.done, color: colorSuccess, size: 16),
                          ),
                        ),
                        Text(
                          'Mengandung huruf besar dan kecil',
                          style: _capsCharacterValid
                              ? styleTextGreen()
                              : styleTextGrey(),
                        )
                      ],
                    ),
                    Row(
                      children: [
                        Visibility(
                          visible: _symbolValid,
                          child: const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child:
                                Icon(Icons.done, color: colorSuccess, size: 16),
                          ),
                        ),
                        Text(
                          'Mengandung angka dan simbol',
                          style:
                              _symbolValid ? styleTextGreen() : styleTextGrey(),
                        )
                      ],
                    ),
                    const SizedBox(height: 16),
                    LabeledTextformfield(
                      label: 'Konfirmasi Password Baru',
                      controller: _confirmPasswordCtr,
                      hint: 'Konfirmasi password baru',
                      obscure: !_showConfirmPassword,
                      labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: textColor),
                      textStyle: TextStyle(color: textColor),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'field ini harus diisi';
                        } else if (value != _passwordCtr.text) {
                          return 'password tidak sama';
                        }
                        return null;
                      },
                      trailing: InkWell(
                        onTap: () {
                          setState(() =>
                              _showConfirmPassword = !_showConfirmPassword);
                        },
                        child: Icon(
                          _showConfirmPassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: textColor,
                          size: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    WidgetElevatedButton(
                      label: 'Simpan Password',
                      isLoading: state.isLoading,
                      onPressed: () {
                        if (!_formKey.currentState!.validate()) {
                          return;
                        }

                        context.read<AuthBloc>().add(
                              AuthEvent.updatePassword(
                                currentPassword: _oldPasswordCtr.text,
                                newPassword: _passwordCtr.text,
                                confirmPassword: _confirmPasswordCtr.text,
                              ),
                            );
                      },
                      labelStyle: styleTextWhite(),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget? _buildBottomNav() {
    // Sambil role belum selesai dibaca dari secure storage, jangan
    // tampilkan nav bar dulu daripada sempat salah render varian user/admin.
    if (_role == null) return null;

    final isAdmin = _role == 'admin' || _role == 'superadmin';

    if (isAdmin) {
      return BottomNavigationBar(
        currentIndex: 4,
        selectedItemColor: kPrimaryColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        iconSize: 22,
        onTap: (index) {
          if (index == 4) {
            context.pop();
            return;
          }
          context.go(Routes.adminHome, extra: index);
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.grid_view), label: 'Dashboard'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'User'),
          BottomNavigationBarItem(
              icon: Icon(Icons.directions_car_outlined), label: 'Kendaraan'),
          BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined), label: 'Laporan'),
          BottomNavigationBarItem(
              icon: Icon(Icons.account_circle_outlined), label: 'Profile'),
        ],
      );
    }

    return BottomNavigationBar(
      currentIndex: 2,
      selectedItemColor: kPrimaryColor,
      unselectedItemColor: Colors.grey,
      onTap: (index) {
        if (index == 2) {
          context.pop();
          return;
        }
        context.go(Routes.home, extra: index == 0 ? 0 : index + 1);
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
        BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined), label: 'Riwayat'),
        BottomNavigationBarItem(
            icon: Icon(Icons.person_outline), label: 'Profile'),
      ],
    );
  }
}
