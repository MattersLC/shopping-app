import 'package:equatable/equatable.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/result.dart';
import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase implements UseCase<AuthUser, RegisterParams> {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  @override
  Future<Result<AuthUser>> call(RegisterParams params) async {
    return await repository.register(
      name: params.name,
      lastName: params.lastName,
      email: params.email,
      password: params.password,
    );
  }
}

class RegisterParams extends Equatable {
  final String name;
  final String lastName;
  final String email;
  final String password;

  const RegisterParams({
    required this.name, 
    required this.lastName,
    required this.email, 
    required this.password,
  });

  @override
  List<Object?> get props => [name, lastName, email, password];
}
