import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase implements UseCase<UserEntity, LoginParams> {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(LoginParams params) async {
    return await repository.login(
      email: params.email,
      password: params.password,
      authType: params.authType,
      idToken: params.idToken,
      provider: params.provider,
      providerId: params.providerId,
      name: params.name,
      userName: params.userName,
    );
  }
}

class LoginParams {
  final String email;
  final String? password;
  final String authType;
  final String? idToken;
  final String? provider;
  final String? providerId;
  final String? name;
  final String? userName;

  LoginParams({
    required this.email,
    this.password,
    required this.authType,
    this.idToken,
    this.provider,
    this.providerId,
    this.name,
    this.userName,
  });
}
