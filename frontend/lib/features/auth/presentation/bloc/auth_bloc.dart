import 'package:smart_emission_tracker/features/auth/domain/usecases/login_usecase.dart';
import 'package:smart_emission_tracker/features/auth/domain/usecases/logout_usecase.dart';
import 'package:smart_emission_tracker/features/auth/domain/usecases/register_usecase.dart';
import 'package:smart_emission_tracker/features/auth/domain/usecases/resend_verification_usecase.dart';
import 'package:smart_emission_tracker/features/auth/domain/usecases/submit_otp_usecase.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:smart_emission_tracker/imports.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/error/failures.dart';
import '../../domain/usecases/change_password_usecase.dart';
import '../../domain/usecases/request_otp_usecase.dart';
import '../../domain/usecases/update_password_usecase.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final LogoutUseCase logoutUseCase;
  final RequestOtpUsecase requestOtpUsecase;
  final SubmitOtpUsecase submitOtpUsecase;
  final ChangePasswordUsecase changePasswordUsecase;
  final UpdatePasswordUsecase updatePasswordUsecase;
  final ResendVerificationUsecase resendVerificationUsecase;

  AuthBloc({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.logoutUseCase,
    required this.requestOtpUsecase,
    required this.submitOtpUsecase,
    required this.changePasswordUsecase,
    required this.updatePasswordUsecase,
    required this.resendVerificationUsecase,
  }) : super(AuthState.initial()) {
    on<AuthEvent>(
      (event, emit) async {
        await event.map(
          login: (value) async {
            emit(state.copyWith(isLoading: true, errorMessage: null));
            final result = await loginUseCase(
              LoginParams(
                email: value.email,
                password: value.password,
                authType: value.authType,
                idToken: value.idToken,
                provider: value.provider,
                providerId: value.providerId,
                name: value.name,
                userName: value.userName,
              ),
            );
            result.fold(
              (failure) => emit(state.copyWith(
                isLoading: false,
                errorMessage: failure.message,
              )),
              (user) => emit(state.copyWith(
                isLoading: false,
                user: user,
              )),
            );
          },
          register: (value) async {
            emit(state.copyWith(
              isLoading: true,
              errorMessage: null,
              registerSuccessMessage: null,
            ));
            final result = await registerUseCase(
              RegisterParams(
                name: value.name,
                userName: value.userName,
                email: value.email,
                password: value.password,
              ),
            );
            result.fold(
              (failure) => emit(state.copyWith(
                isLoading: false,
                errorMessage: failure.message,
              )),
              (message) => emit(state.copyWith(
                isLoading: false,
                registerSuccessMessage: message,
              )),
            );
          },
          resendVerification: (value) async {
            emit(state.copyWith(
              isLoading: true,
              errorMessage: null,
              resendVerificationMessage: null,
            ));
            final result = await resendVerificationUsecase(value.email);
            result.fold(
              (failure) => emit(state.copyWith(
                isLoading: false,
                errorMessage: failure.message,
              )),
              (message) => emit(state.copyWith(
                isLoading: false,
                resendVerificationMessage: message,
              )),
            );
          },
          logout: (value) async {
            emit(state.copyWith(isLoading: true, errorMessage: null));
            final result = await logoutUseCase(NoParams());
            result.fold(
              (failure) => emit(state.copyWith(
                isLoading: false,
                errorMessage: failure.message,
              )),
              (_) => emit(state.copyWith(
                isLoading: false,
                logoutSuccess: true,
                user: null,
              )),
            );
          },
          requestOtp: (value) async {
            emit(
              state.copyWith(
                isLoading: true,
                changePasswordSuccess: false,
                otpVerifiedSuccess: false,
                logoutSuccess: false,
                errorMessage: null,
                requestOtpSuccess: false,
                otpRequest: null,
                otpRequestCooldownUntil: null,
                user: null,
              ),
            );

            final response = await requestOtpUsecase.call(value.email);
            response.fold(
              (l) {
                emit(state.copyWith(
                  isLoading: false,
                  errorMessage: l.message,
                  otpRequestCooldownUntil: l is OtpRequestLimitFailure
                      ? DateTime.now().add(
                          Duration(seconds: l.retryAfterSeconds),
                        )
                      : null,
                ));
              },
              (r) {
                emit(state.copyWith(
                  isLoading: false,
                  requestOtpSuccess: true,
                  otpRequest: r,
                ));
              },
            );
          },
          submitOtp: (value) async {
            emit(
              state.copyWith(
                isLoading: true,
                changePasswordSuccess: false,
                otpVerifiedSuccess: false,
                logoutSuccess: false,
                errorMessage: null,
                requestOtpSuccess: false,
                user: null,
              ),
            );

            final params = SubmitOtpParams(email: value.email, otp: value.otp);
            final response = await submitOtpUsecase.call(params);
            response.fold(
              (l) {
                emit(state.copyWith(
                  isLoading: false,
                  errorMessage: l.message,
                ));
              },
              (r) {
                emit(state.copyWith(
                  isLoading: false,
                  otpVerifiedSuccess: true,
                ));
              },
            );
          },
          changePassword: (value) async {
            emit(
              state.copyWith(
                isLoading: true,
                changePasswordSuccess: false,
                otpVerifiedSuccess: false,
                logoutSuccess: false,
                errorMessage: null,
                requestOtpSuccess: false,
                user: null,
              ),
            );

            final params = ChangePasswordParams(
              email: value.email,
              password: value.newPassword,
              confirmPassword: value.confirmPassword,
            );

            final response = await changePasswordUsecase.call(params);
            response.fold(
              (l) {
                emit(state.copyWith(
                  isLoading: false,
                  errorMessage: l.message,
                ));
              },
              (r) {
                emit(state.copyWith(
                  isLoading: false,
                  changePasswordSuccess: true,
                ));
              },
            );
          },
          updatePassword: (value) async {
            emit(state.copyWith(
              isLoading: true,
              passwordUpdateSuccess: false,
              errorMessage: null,
            ));

            final params = UpdatePasswordParams(
              currentPassword: value.currentPassword,
              newPassword: value.newPassword,
              confirmPassword: value.confirmPassword,
            );

            final response = await updatePasswordUsecase.call(params);
            response.fold(
              (l) {
                emit(state.copyWith(
                  isLoading: false,
                  errorMessage: l.message,
                ));
              },
              (r) {
                emit(state.copyWith(
                  isLoading: false,
                  passwordUpdateSuccess: true,
                ));
              },
            );
          },
        );
      },
    );
  }
}
