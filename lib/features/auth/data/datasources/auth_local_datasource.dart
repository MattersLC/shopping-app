import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shopping_list_app/features/auth/data/models/auth_user_model.dart';
import '../../../../core/error/exceptions.dart';

abstract class AuthLocalDataSource {
  Future<void> saveToken(String token);
  Future<String?> getToken();
  Future<void> clearToken();

  Future<void> saveUser(AuthUserModel user);
  Future<AuthUserModel?> getUser();
  Future<void> clearUser();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final FlutterSecureStorage storage;

  AuthLocalDataSourceImpl(this.storage);

  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';

  @override
  Future<void> saveToken(String token) async {
    try {
      await storage.write(key: _tokenKey, value: token);
    } catch (e) {
      throw CacheException();
    }
  }

  @override
  Future<String?> getToken() async {
    try {
      return await storage.read(key: _tokenKey);
    } catch (e) {
      throw CacheException();
    }
  }

  @override
  Future<void> clearToken() async {
    try {
      await storage.delete(key: _tokenKey);
    } catch (e) {
      throw CacheException();
    }
  }

  @override
  Future<void> saveUser(AuthUserModel user) async {
    try {
      await storage.write(key: _userKey, value: jsonEncode(user.toJson()));
    } catch (e) {
      throw CacheException();
    }
  }

  @override
  Future<AuthUserModel?> getUser() async {
    try {
      final userJson = await storage.read(key: _userKey);
      if (userJson == null) {
        return null;
      }
      return AuthUserModel.fromJson(jsonDecode(userJson));
    } catch (e) {
      throw CacheException();
    }
  }

  @override
  Future<void> clearUser() async {
    try {
      await storage.delete(key: _userKey);
    } catch (e) {
      throw CacheException();
    }
  }
}
