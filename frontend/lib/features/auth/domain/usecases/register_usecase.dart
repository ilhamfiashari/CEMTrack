import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase implements UseCase<String, RegisterParams> {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  @override
  Future<Either<Failure, String>> call(RegisterParams params) async {
    return await repository.register(
      name: params.name,
      userName: params.userName,
      email: params.email,
      password: params.password,
    );
  }
}

class RegisterParams {
  final String name;
  final String userName;
  final String email;
  final String password;

  RegisterParams({
    required this.name,
    required this.userName,
    required this.email,
    required this.password,
  });
}
