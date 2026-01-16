import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_contract.dart';
import '../models/auth_user_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResponse> login(String email, String password);
  Future<AuthResponse> register({
    required String name,
    required String lastName,
    required String email,
    required String password,
  });
}

class AuthResponse {
  final AuthUserModel user;
  final String token;
  const AuthResponse(this.user, this.token);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl(this.dio);

  @override
  Future<AuthResponse> login(String email, String password) async {
    try {
      final response = await dio.post(ApiConstants.login, data: {
        'email': email,
        'password': password,
      });

      final data = response.data;
      return AuthResponse(
        AuthUserModel.fromJson(data['user']),
        data['token'],
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw UserNotFoundException();
      }
      throw ServerException(message: e.message ?? "Login Failed"); // Define ServerException
    }
  }

  @override
  Future<AuthResponse> register({
    required String name,
    required String lastName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await dio.post(ApiConstants.register, data: {
        'name': name,
        'lastName': lastName,
        'email': email,
        'password': password,
      });

      return AuthResponse(
        AuthUserModel.fromJson(response.data['user']),
        response.data['token'],
      );
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? "Registration failed");
    }
  }
}
