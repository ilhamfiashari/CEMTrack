import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';

class InputOtpScreen extends StatefulWidget {
  final String email;

  const InputOtpScreen({
    super.key,
    required this.email,
  });

  @override
  State<InputOtpScreen> createState() => _InputOtpScreenState();
}

class _InputOtpScreenState extends State<InputOtpScreen> {
  final _otpCtr = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final textColor =
        ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF1E232C);

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.zero,
        child: AppBar(),
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.requestOtpSuccess) {
            context.push(Routes.changePassword, extra: widget.email);
          } else if (state.errorMessage != null) {
            CommonUtils.showSnackbar(
                context: context,
                content: state.errorMessage!,
                bgColor: colorDanger);
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 56, left: 24, right: 24),
              child: Column(
                children: [
                  Center(
                    child: Image.asset(
                      'assets/images/in_app_logo.webp',
                      width: 144,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Masukan Kode OTP',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: textColor),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Kami telah mengirimkan kode OTP ke email anda',
                    style: TextStyle(color: textColor),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: kPrimaryColor.withAlpha(25),
                          shape: BoxShape.circle),
                      child: const Icon(
                        Icons.password,
                        color: kPrimaryColor,
                        size: 48,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  OtpTextField(
                    numberOfFields: 6,
                    onSubmit: (value) {
                      _otpCtr.text = value;
                    },
                  ),
                  const SizedBox(height: 24),
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      return WidgetElevatedButton(
                        label: 'Kirim kode OTP',
                        isLoading: state.isLoading,
                        onPressed: () {
                          if (_otpCtr.text.isEmpty) {
                            CommonUtils.showSnackbar(
                                context: context,
                                content: 'Silahkan isi kode OTP',
                                bgColor: colorDanger);

                            return;
                          }

                          context.read<AuthBloc>().add(
                                AuthEvent.submitOtp(
                                  email: widget.email,
                                  otp: _otpCtr.text,
                                ),
                              );
                        },
                        labelStyle: styleTextWhite(),
                      );
                    },
                  ),
                  const Spacer(),
                  Center(
                    child: InkWell(
                      onTap: () {
                        context.go(Routes.login);
                      },
                      child: Text(
                        'Kembali ke login',
                        style: styleTextBlue(
                            fontSize: 12, weight: FontWeight.bold),
                      ),
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
