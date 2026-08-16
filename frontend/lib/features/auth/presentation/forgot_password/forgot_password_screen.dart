import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/labeled_textformfield.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailCtr = TextEditingController();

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
            context.push(Routes.inputOtp, extra: _emailCtr.text);
          } else if (state.errorMessage != null) {
            CommonUtils.showSnackbar(
              context: context,
              content: state.errorMessage!,
              bgColor: colorDanger,
            );
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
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
                        'Lupa Password',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: textColor),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tenang, Kami siap membantu anda mengatur ulang password',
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
                            Icons.email_outlined,
                            color: kPrimaryColor,
                            size: 48,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Masukan Email Anda',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: textColor),
                      ),
                      Text(
                        'Kami akan mengirimkan kode OTP untuk mengatur ulang password ke email Anda',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: textColor),
                      ),
                      const SizedBox(height: 32),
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
                        trailing: Icon(
                          Icons.email_outlined,
                          size: 16,
                          color: textColor,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'field ini harus diisi';
                          }
                          if (value.contains('@')) {
                            if (!RegExp(
                                    r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
                                .hasMatch(value)) {
                              return 'format email tidak valid';
                            }
                          } else {
                            return 'format email tidak valid';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      BlocBuilder<AuthBloc, AuthState>(
                        builder: (context, state) {
                          return WidgetElevatedButton(
                            label: 'Kirim kode OTP',
                            isLoading: state.isLoading,
                            onPressed: () {
                              if (!_formKey.currentState!.validate()) {
                                return;
                              }

                              context.read<AuthBloc>().add(
                                    AuthEvent.requestOtp(email: _emailCtr.text),
                                  );
                            },
                            labelStyle: styleTextWhite(),
                          );
                        },
                      ),
                      const SizedBox(height: 32),
                      Center(
                        child: InkWell(
                          onTap: () {
                            context.pop();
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
              ),
            ),
          );
        },
      ),
    );
  }
}
