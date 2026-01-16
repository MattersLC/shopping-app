import '../../../../core/utils/result.dart';
import '../entities/auth_user.dart';

abstract class AuthRepository {
  Future<Result<AuthUser>> login(String email, String password);
  Future<Result<AuthUser>> register({
    required String name,
    required String lastName,
    required String email,
    required String password,
  });
  Future<void> logout();
  Future<Result<AuthUser?>> getCurrentUser();
  Stream<AuthUser?> get authStateChanges;
}
