import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/elevated_button_widget.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/labeled_textformfield.dart';

import '../../../../shared/presentation/widgets/bg_widgets.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtr = TextEditingController();
  final _usernameCtr = TextEditingController();
  final _emailCtr = TextEditingController();
  final _passwordCtr = TextEditingController();
  final _confirmPasswordCtr = TextEditingController();

  bool _showPassword = false;
  bool _showConfirmPassword = false;

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade600;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.zero,
        child: AppBar(),
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.registerSuccessMessage != null) {
            CommonUtils.showSnackbar(
              context: context,
              content: state.registerSuccessMessage!,
            );
            context.pop();
          }
          if (state.errorMessage != null) {
            CommonUtils.showSnackbar(
              context: context,
              content: state.errorMessage!,
              bgColor: Colors.red,
            );
          }
        },
        builder: (context, state) {
          final headerHeight = MediaQuery.of(context).size.height * .36;

          return SafeArea(
            child: SingleChildScrollView(
              child: Stack(
                children: [
                  SizedBox(
                    height: headerHeight,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        const BgWidgets(),
                        // Aksen lingkaran dekoratif untuk kedalaman visual.
                        Positioned(
                          top: -50,
                          right: -36,
                          child: Container(
                            width: 150,
                            height: 150,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color.fromRGBO(255, 255, 255, .08),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 4,
                          left: -46,
                          child: Container(
                            width: 110,
                            height: 110,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color.fromRGBO(255, 255, 255, .06),
                            ),
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: const BoxDecoration(
                                color: colorWhite,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color.fromRGBO(0, 0, 0, .18),
                                    blurRadius: 16,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Image.asset(
                                icLogo,
                                width: 64,
                                height: 64,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high,
                                cacheWidth: (64 *
                                        MediaQuery.of(context).devicePixelRatio)
                                    .round(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Smart Emission Tracker',
                              textAlign: TextAlign.center,
                              style: styleTextWhite(
                                  weight: FontWeight.w700, fontSize: 19),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Monitor emisi kendaraan pintar anda',
                              textAlign: TextAlign.center,
                              style: styleTextWhite(fontSize: 13)
                                  .copyWith(color: Colors.white70),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                    margin: EdgeInsets.only(top: headerHeight - 24),
                    decoration: BoxDecoration(
                      color: isDark ? colorBlackSolid : colorWhite,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(28),
                        topRight: Radius.circular(28),
                      ),
                      boxShadow: isDark
                          ? null
                          : const [
                              BoxShadow(
                                color: Color.fromRGBO(0, 0, 0, .06),
                                blurRadius: 20,
                                offset: Offset(0, -4),
                              ),
                            ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          Center(
                            child: Container(
                              width: 44,
                              height: 4,
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white24
                                    : Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          Text(
                            'Selamat Datang',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                                color: textColor),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Isi data dibawah untuk registrasi',
                            style: TextStyle(color: greyColor),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 28),
                          LabeledTextformfield(
                            label: 'Nama Lengkap',
                            controller: _nameCtr,
                            hint: 'Masukan nama lengkap anda',
                            keyboardType: TextInputType.name,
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
                          ),
                          const SizedBox(height: 16),
                          LabeledTextformfield(
                            label: 'Email',
                            controller: _emailCtr,
                            hint: 'Masukan email anda',
                            keyboardType: TextInputType.emailAddress,
                            labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: textColor),
                            textStyle: TextStyle(color: textColor),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'field ini harus diisi';
                              }
                              if (!RegExp(
                                      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
                                  .hasMatch(value)) {
                                return 'format email tidak valid';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          LabeledTextformfield(
                            label: 'Username',
                            controller: _usernameCtr,
                            hint: 'Masukan username anda',
                            keyboardType: TextInputType.text,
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
                          ),
                          const SizedBox(height: 16),
                          LabeledTextformfield(
                            label: 'Password',
                            controller: _passwordCtr,
                            hint: 'Masukan password anda',
                            obscure: _showPassword,
                            labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: textColor),
                            textStyle: TextStyle(color: textColor),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'field ini harus diisi';
                              }
                              if (value.length < 8) {
                                return 'password minimal 8 karakter';
                              }
                              return null;
                            },
                            trailing: InkWell(
                              onTap: () {
                                _showPassword = !_showPassword;
                                setState(() {});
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
                          const SizedBox(height: 16),
                          LabeledTextformfield(
                            label: 'Konfirmasi Password',
                            controller: _confirmPasswordCtr,
                            hint: 'Masukan password anda',
                            obscure: _showConfirmPassword,
                            labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: textColor),
                            textStyle: TextStyle(color: textColor),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'field ini harus diisi';
                              }
                              if (value != _passwordCtr.text) {
                                return 'konfirmasi password tidak sesuai';
                              }
                              return null;
                            },
                            trailing: InkWell(
                              onTap: () {
                                _showConfirmPassword = !_showConfirmPassword;
                                setState(() {});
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
                          const SizedBox(height: 48),
                          ElevatedButtonWidget(
                            label: 'Daftar',
                            onTap: state.isLoading
                                ? null
                                : () {
                                    if (!_formKey.currentState!.validate()) {
                                      CommonUtils.showSnackbar(
                                        context: context,
                                        content: 'semua field harus diisi',
                                        bgColor: Colors.red,
                                      );
                                      return;
                                    }

                                    context.read<AuthBloc>().add(
                                          AuthEvent.register(
                                            name: _nameCtr.text,
                                            userName: _usernameCtr.text,
                                            email: _emailCtr.text,
                                            password: _passwordCtr.text,
                                          ),
                                        );
                                  },
                            isLoading: state.isLoading,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
