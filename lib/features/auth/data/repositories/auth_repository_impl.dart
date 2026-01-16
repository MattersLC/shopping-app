import 'dart:async';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  
  // Simple StreamController for auth state. 
  // In a real app we might verify token validty on startup and emit based on that.
  final _controller = StreamController<AuthUser?>.broadcast();

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Stream<AuthUser?> get authStateChanges => _controller.stream;

  @override
  Future<Result<AuthUser>> login(String email, String password) async {
    try {
      final response = await remoteDataSource.login(email, password);
      await localDataSource.saveToken(response.token);
      await localDataSource.saveUser(response.user);
      _controller.add(response.user);
      return Success(response.user);
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    } on UserNotFoundException {
      return const FailureResult(UserNotFoundFailure());
    } catch (e) {
      return const FailureResult(ServerFailure());
    }
  }

  @override
  Future<Result<AuthUser>> register({
    required String name,
    required String lastName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await remoteDataSource.register(
        name: name,
        lastName: lastName,
        email: email,
        password: password,
      );
      await localDataSource.saveToken(response.token);
      await localDataSource.saveUser(response.user);
      _controller.add(response.user);
      return Success(response.user);
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    } catch (e) {
      return const FailureResult(ServerFailure());
    }
  }

  @override
  Future<void> logout() async {
    await localDataSource.clearToken();
    await localDataSource.clearUser();
    _controller.add(null);
  }

  @override
  Future<Result<AuthUser?>> getCurrentUser() async {
    try {
      final token = await localDataSource.getToken();
      if (token == null) return const Success(null);
      
      // In a real app, we might call proper endpoint /me using the token.
      final user = await localDataSource.getUser();
      _controller.add(user);
      return Success(user);
    } catch (e) {
      // If simple check fails, we might just return null (not logged in)
      return const Success(null); 
    }
  }
}
